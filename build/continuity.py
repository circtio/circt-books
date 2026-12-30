#!/usr/bin/env python3
"""Check teaching order across the series: continuity.py [VOLUME ...]

Every concept in concepts.toml must be taught before it is used. A concept is taught where the
manuscript says [[term]] (which also makes an index entry) or <!-- teach: name -->. Prose terms are
checked by paragraph, code by section, since a listing and its explanation share a section."""
import os, re, sys, tomllib
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import build
MAN = os.path.join(ROOT, 'manuscript')
cfg = tomllib.load(open(os.path.join(ROOT, 'concepts.toml'), 'rb'))
want = sys.argv[1:]
vols = sorted(d for d in os.listdir(MAN) if os.path.isdir(os.path.join(MAN, d)) and os.path.exists(os.path.join(MAN, d, 'book.toml')))
if want: vols = [v for v in vols if v[:2] <= max(want)]
paras = []   # (volume, file, section number, line, kind, text)
for v in vols:
    b = tomllib.load(open(os.path.join(MAN, v, 'book.toml'), 'rb')); build.PREFER[:] = b.get('prefer', [])
    for item in b['contents']:
        name = item.rpartition(':')[2]; f = os.path.join(MAN, v, name)
        if item.startswith('app:') or not os.path.exists(f): continue
        sec, buf, start, fence = 0, [], 1, None
        def flush(kind='prose'):
            global paras
            if buf: paras.append((v, name, sec, start, kind, '\n'.join(buf))); buf.clear()
        for n, line in enumerate(open(f), 1):
            line = line.rstrip('\n')
            if line.startswith('```'):
                if fence is None: flush(); fence = line[3:].split()[0] if line[3:].strip() else 'text'; start = n
                else: flush('code' if fence == 'ruby' else 'prose' if fence not in ('sh', 'out') else 'out'); fence = None
                continue
            if fence is not None:
                if fence in ('blocks', 'gates', 'wave'): line = ' '.join(re.findall(r'"([^"]*)"', line)).replace('|', ' ')
                buf.append(line); continue
            if line.startswith('## '): flush(); sec += 1; start = n; buf.append(line[3:]); flush('head'); continue
            if line.startswith(':::exercises'): flush(); sec += 1; continue
            m = re.match(r'@(lab|src|exr) (\S+)(?: (\d+)-(\d+))?(.*)', line)
            if m:
                flush(); start = n
                p = {'lab': os.path.join(ROOT, 'labs', b['number'], m[2]), 'exr': os.path.join(ROOT, 'exercises', b['number'], m[2])}.get(m[1]) or build.source(m[2])
                L = open(p).read().split('\n'); a, z = (int(m[3]), int(m[4])) if m[3] else (1, len(L))
                buf.append('\n'.join(re.sub(r'#(?!\{).*', '', l) for l in L[a-1:z])); flush('code')
                buf.append(m[5]); flush(); continue
            if not line.strip(): flush(); start = n + 1; continue
            if not buf: start = n
            buf.append(line)
        flush()
taught = {}
for i, (v, f, s, n, k, t) in enumerate(paras):
    for m in re.finditer(r'\[\[(.*?)\]\]', t):
        vis, _, key = m[1].partition('|'); taught.setdefault((key or vis).lower().strip('`'), i)
    for m in re.finditer(r'<!-- teach: (.*?) -->', t):
        for key in m[1].split(','): taught.setdefault(key.strip().lower(), i)
code = {k.lower() for k in cfg['code']}; ordinary = set(cfg['ordinary']['words'])
cfg['prose'] = {**{k: '' for k in taught if k and k not in code and k not in ordinary}, **{k.lower(): v for k, v in cfg['prose'].items()}}
bad = 0
for kind in ('prose', 'code'):
    for name, pat in cfg.get(kind, {}).items():
        fl = re.I if kind == 'prose' and not pat.isupper() and not re.search(r'[A-Z]{2}', pat) and name not in ('ram', 'rom') else re.M if kind == 'code' else 0
        rx = re.compile(pat if pat else r'\b' + re.escape(name).replace(r'\ ', r'[\s-]+') + r'(?:s|es)?\b', fl)
        at = taught.get(name.lower()); where = paras[at] if at is not None else None
        for i, (v, f, s, n, k, t) in enumerate(paras):
            if (k == 'code') != (kind == 'code') and not (kind == 'code' and k == 'code'): continue
            if k == 'out': continue
            if at is not None and (i >= at if kind == 'prose' else (v, f, s) == where[:3] or i >= at): break
            if at is not None and k == 'head' and (v, f, s) == where[:3]: break
            t2 = re.sub(r'<!--.*?-->|\{[@#][\w-]+\}|(?<= )#[\w-]+ \|', '', t, flags=re.S)
            if kind == 'prose': t2 = re.sub(r'`[^`]*`', '`', t2)
            m = rx.search(t2)
            if m:
                bad += 1; w = f'taught {where[1]}:{where[3]}' if where else 'NEVER TAUGHT'
                print(f'{v[:2]}/{f}:{n + t2[:m.start()].count(chr(10))}: {kind} "{m[0].strip()}" ({name}) — {w}'); break
print(f'{bad} concepts used before they are taught; {len(taught)} taught'); sys.exit(bool(bad))
