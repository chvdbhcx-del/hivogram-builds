"""Keeps Hivogram Desktop builds incremental across cloud runs.

The source tree is cloned fresh every run, so every file is newer than the
objects restored from the cache and MSBuild would compile everything again.
`save` writes a hash of every source file next to the objects; `restore`
gives every file whose hash did not change an old modification time, so only
changed files (and what includes them) get compiled.

`mark` (just before the build) and `rebuilt` (after it) count the objects the
build had to compile again, so the workflow refreshes the cached objects when
that number is large, not only when many sources changed: 70 changed sources
(a header included everywhere) once meant 805 objects and ~2 h, run after run.

`prune` deletes all but the newest cache of each family (tdesktop-*, Rust
caches v0-rust-*, ccache-*), so the repository's 10 GB cache limit never
pushes out the libraries or the compiled objects.
"""
import hashlib
import json
import os
import subprocess
import sys
import time

OLD = 978307200  # 2001-01-01: older than any object file.
MANIFEST = 'hivogram_sources.json'
ICONS = 'hivogram_icons.txt'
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


def icons_key(hashes):
    """One hash for all icons: they are compiled into the generated styles, but the build does not know that."""
    h = hashlib.sha1()
    for rel in sorted(hashes):
        if '/icons/' in rel and rel.endswith(('.png', '.svg')):
            h.update(f'{rel} {hashes[rel]}\n'.encode())
    return h.hexdigest()


def save(root):
    result = {rel: digest(os.path.join(root, rel)) for rel in files(root)}
    with open(os.path.join(root, 'out', MANIFEST), 'w') as f:
        json.dump(result, f)
    with open(os.path.join(root, 'out', ICONS), 'w') as f:
        f.write(icons_key(result))
    print(f'{len(result)} source files hashed')


def restore(root):
    path = os.path.join(root, 'out', MANIFEST)
    if not os.path.exists(path):
        print('No manifest: full build')
        return
    with open(path) as f:
        known = json.load(f)
    now = {rel: digest(os.path.join(root, rel)) for rel in files(root)}
    # A changed icon alone would leave the old one in the exe (2026-12-24: white squares instead of icons):
    # new .style files make the build generate the styles again.
    path = os.path.join(root, 'out', ICONS)
    built = open(path).read() if os.path.exists(path) else ''
    restyle = built != icons_key(now)
    if restyle:
        print('icons changed: the styles are generated again')
    same = changed = 0
    for rel, hashed in now.items():
        full = os.path.join(root, rel)
        if restyle and rel.endswith('.style'):
            os.utime(full)
        elif known.get(rel) == hashed:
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


def env_out(line):
    env = os.environ.get('GITHUB_ENV')
    if env:
        with open(env, 'a') as f:
            f.write(line + '\n')
    print(line)


def mark(_root):
    env_out(f'WARM_START={int(time.time())}')


def rebuilt(root):
    start = int(os.environ.get('WARM_START') or 0)
    count = 0
    for base, _dirs, names in os.walk(os.path.join(root, 'out')):
        for name in names:
            if name.endswith('.obj') and os.path.getmtime(os.path.join(base, name)) > start:
                count += 1
    env_out(f'WARM_REBUILT={count}')


def family(key):
    """Caches that replace each other: every key of a family but the newest is stale."""
    if key.startswith('v0-rust-'):
        # Swatinem/rust-cache: v0-rust-<key>-<job>-<os>-<arch>-<env hash>-<lock hash>
        return key.rsplit('-', 2)[0]
    if key.startswith('apt-'):
        # apt-<name>-<image os>-<image version>: one per runner image
        return key.rsplit('-', 1)[0]
    if key.startswith(('tdesktop-', 'ccache-')):
        # <name>-<run id>
        return key.rsplit('-', 1)[0]
    return None


def prune(repo, drop=None):
    """Keep the newest cache of each family; with `drop` (a key prefix), delete every cache starting with it.

    `drop` runs just before a big save: the repository has 10 GB of caches, and the new 2 GB of objects on top of
    the old ones once pushed the libraries out (2026-12-16: the next build rebuilt them for hours)."""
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
    # Caches belong to a branch (ref): a family is pruned within its branch only
    group = lambda cache: (cache.get('ref'), family(cache['key']))
    newest = {}
    for cache in caches:
        if family(cache['key']) is None:
            continue
        g = group(cache)
        if g not in newest or cache['created_at'] > newest[g]['created_at']:
            newest[g] = cache
    freed = 0
    for cache in caches:
        key = cache['key']
        if drop:
            if not key.startswith(drop):
                continue
        elif family(key) is None or newest[group(cache)]['id'] == cache['id']:
            continue
        api('-X', 'DELETE', f'repos/{repo}/actions/caches/{cache["id"]}')
        freed += cache.get('size_in_bytes', 0)
        print('deleted', key)
    print(f'freed {freed / 1e9:.1f} GB')


if __name__ == '__main__':
    {'save': save, 'restore': restore, 'mark': mark, 'rebuilt': rebuilt, 'prune': prune}[sys.argv[1]](*sys.argv[2:])
