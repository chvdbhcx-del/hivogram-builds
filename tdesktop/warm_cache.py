"""Keeps Hivogram Desktop builds incremental across cloud runs.

The source tree is cloned fresh every run, so every file is newer than the
objects restored from the cache and MSBuild would compile everything again.
`save` writes a hash of every source file next to the objects; `restore`
gives every file whose hash did not change an old modification time, so only
changed files (and what includes them) get compiled.

`prune` deletes all but the newest cache of each tdesktop-* family, so the
repository's 10 GB cache limit never pushes out the libraries cache.
"""
import hashlib
import json
import os
import subprocess
import sys

OLD = 978307200  # 2001-01-01: older than any object file.
MANIFEST = 'hivogram_sources.json'
SKIP_DIRS = {'.git', 'out'}


def files(root):
    for base, dirs, names in os.walk(root):
        dirs[:] = [d for d in dirs if not (base == root and d in SKIP_DIRS) and d != '.git']
        for name in names:
            path = os.path.join(base, name)
            if os.path.isfile(path) and not os.path.islink(path):
                yield os.path.relpath(path, root).replace('\\', '/')


def digest(path):
    h = hashlib.sha1()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def save(root):
    result = {rel: digest(os.path.join(root, rel)) for rel in files(root)}
    with open(os.path.join(root, 'out', MANIFEST), 'w') as f:
        json.dump(result, f)
    print(f'{len(result)} source files hashed')


def restore(root):
    path = os.path.join(root, 'out', MANIFEST)
    if not os.path.exists(path):
        print('No manifest: full build')
        return
    with open(path) as f:
        known = json.load(f)
    same = changed = 0
    for rel in files(root):
        full = os.path.join(root, rel)
        if known.get(rel) == digest(full):
            os.utime(full, (OLD, OLD))
            same += 1
        else:
            changed += 1
            print('changed:', rel)
    print(f'{same} unchanged, {changed} changed or new')
    # Saving the objects again takes ~15 min: only worth it after a big change.
    env = os.environ.get('GITHUB_ENV')
    if env:
        with open(env, 'a') as f:
            f.write(f'WARM_CHANGED={changed}\n')


def prune(repo):
    def api(*args):
        return subprocess.run(['gh', 'api', *args], check=True, capture_output=True, text=True).stdout
    caches = []
    page = 1
    while True:
        data = json.loads(api(f'repos/{repo}/actions/caches?per_page=100&page={page}'))
        caches += data.get('actions_caches', [])
        if len(data.get('actions_caches', [])) < 100:
            break
        page += 1
    newest = {}
    for cache in caches:
        key = cache['key']
        if not key.startswith('tdesktop-'):
            continue
        family = key.rsplit('-', 1)[0]
        if family not in newest or cache['created_at'] > newest[family]['created_at']:
            newest[family] = cache
    freed = 0
    for cache in caches:
        key = cache['key']
        if not key.startswith('tdesktop-'):
            continue
        if newest[key.rsplit('-', 1)[0]]['id'] == cache['id']:
            continue
        api('-X', 'DELETE', f'repos/{repo}/actions/caches/{cache["id"]}')
        freed += cache.get('size_in_bytes', 0)
        print('deleted', key)
    print(f'freed {freed / 1e9:.1f} GB')


if __name__ == '__main__':
    {'save': save, 'restore': restore, 'prune': prune}[sys.argv[1]](sys.argv[2])
