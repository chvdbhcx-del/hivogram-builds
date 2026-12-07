#!/usr/bin/env python3
"""UX loop build tweaks: x86_64 only; with PREBUILT=1 drop the CMake build (native libs come prebuilt from cache)."""
import os, re, sys
src = sys.argv[1]
for rel in ('TMessagesProj/build.gradle', 'TMessagesProj_App/build.gradle'):
    p = os.path.join(src, rel)
    s = open(p, encoding='utf-8').read()
    s = re.sub(r'abiFilters\s+"armeabi-v7a",\s*"arm64-v8a"[^\n]*', 'abiFilters "x86_64"', s)
    if os.environ.get('PREBUILT') == '1':
        out, i = [], 0
        while True:
            j = s.find('externalNativeBuild', i)
            if j < 0:
                out.append(s[i:]); break
            k = s.find('{', j); depth = 0; e = k
            while True:
                if s[e] == '{': depth += 1
                elif s[e] == '}':
                    depth -= 1
                    if depth == 0: break
                e += 1
            out.append(s[i:j]); i = e + 1
        s = ''.join(out)
    open(p, 'w', encoding='utf-8').write(s)
    print(rel, 'abi x86_64', 'prebuilt' if os.environ.get('PREBUILT') == '1' else 'cmake')
