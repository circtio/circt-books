#!/usr/bin/env python3
"""Quick preview of one volume without LaTeX: build.py VOLUME [out.pdf]

Reads VOLUME/manuscript/book.toml and its Markdown chapters. Listings are pulled from the volume's labs
and exercises and from the pinned circt-workspace checkout, so printed code is the code that runs."""
import functools, glob, html, os, re, sys, tomllib
from markdown_it import MarkdownIt
from figures import RENDER

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
WORK = os.path.abspath(os.environ.get('CIRCT_WORKSPACE', os.path.join(ROOT, '..', 'circt-workspace')))
esc = lambda s: html.escape(s, quote=False)
problems = []

@functools.lru_cache
def all_sources():
    out = []
    for base in ('packages', 'examples'):
        for d, ds, fs in os.walk(os.path.join(WORK, base)):
            ds[:] = [x for x in ds if x not in ('.git', 'node_modules', 'target', 'reference')]
            out += [os.path.join(d, f) for f in fs if f.endswith(('.rb', '.rs', '.asm', '.s', '.S', '.c', '.h', '.json', '.sv', '.v', '.md', '.dts', '.ld'))]
    return out

PREFER = []
@functools.lru_cache
def source(path):
    """Find a source file from a short path such as circt-dsl/dsl/ports.rb or gates/and_gate.rb."""
    p = os.path.join(WORK, path)
    if os.path.isfile(p): return p
    gem, _, rest = path.partition('/')
    if gem.startswith('circt-'): hits = [f for f in all_sources() if f'/gems/{gem}/' in f and f.endswith('/' + rest)]
    else: hits = [f for f in all_sources() if f.endswith('/' + path)]
    rank = lambda f: (min([i for i, w in enumerate(PREFER) if w in f] or [9]), 'packages/circt-rb' not in f, len(f), f)
    if not hits: problems.append(f'no source {path}'); return None
    return min(hits, key=rank)

KW = r'\b(class|module|def|end|if|unless|else|elsif|do|return|raise|require_relative|require|while|until|case|when|then|begin|rescue|ensure|next|break|yield|and|or|not|self|nil|true|false|include|input|output|wire|instance|port|parameter|behavior|sequential)\b'
def hl(line):
    out, i = [], 0
    for m in re.finditer(r"(?P<s>'(?:[^'\\]|\\.)*'|\"(?:[^\"\\]|\\.)*\")|(?P<c>#(?!\{).*$)|(?P<y>:\w+)|(?P<k>" + KW + ")", line):
        out.append(esc(line[i:m.start()])); t = esc(m.group())
        k = m.lastgroup
        out.append(f'<span class="{k}">{t}</span>' if k in 'sck' else t); i = m.end()
    return ''.join(out) + esc(line[i:])

def code_html(text, first=1, ruby=True):
    rows = []
    for n, l in enumerate(text.split('\n')):
        ind = len(l) - len(l.lstrip())
        rows.append(f'<div class="l"><i class="no">{first+n}</i>{hl(l) if ruby else esc(l)}</div>')
    return '<div class="code">' + ''.join(rows) + '</div>'

def volumes():
    return sorted(d for d in os.listdir(ROOT) if os.path.exists(os.path.join(ROOT, d, 'manuscript', 'book.toml')))

def volume(prefix):
    return next((v for v in volumes() if v.startswith(prefix)), None) or sys.exit(f'no manuscript for volume {prefix}')

class Book:
    def __init__(s, vol):
        s.vol = os.path.join(ROOT, vol); s.dir = os.path.join(s.vol, 'manuscript')
        s.cfg = tomllib.load(open(os.path.join(s.dir, 'book.toml'), 'rb'))
        PREFER[:] = s.cfg.get('prefer', [])
        s.labs = os.path.join(s.vol, 'labs'); s.ex = os.path.join(s.vol, 'exercises')
        s.md = MarkdownIt('commonmark', {'html': True, 'typographer': True}).enable(['smartquotes', 'table']).enable('strikethrough')
        s.labels, s.index, s.toc, s.used = {}, {}, [], set()

    def inline(s, t):
        def idx(m):
            vis, _, key = m[1].partition('|')
            key = key or vis; k = f'ix{sum(map(len, s.index.values()))}'
            s.index.setdefault(key, []).append(k)
            return f'<a id="{k}"></a>' + (f'<em>{vis}</em>' if vis else '')
        t = re.sub(r'\[\[(.*?)\]\]', idx, t)
        return t

    def cap(s, kind, label, caption):
        s.counts[kind] = s.counts.get(kind, 0) + 1
        num = f'{s.ch}.{s.counts[kind]}'
        if label: 
            if label in s.labels: problems.append(f'duplicate label {label}')
            s.labels[label] = (kind, num)
        name = {'fig': 'Figure', 'lst': 'Listing', 'tab': 'Table', 'exa': 'Example'}[kind]
        return f'id="{label}"' if label else '', f'<b>{name} {num}</b>', s.md.renderInline(s.inline(caption)) if caption else ''

    def listing(s, m):
        kind, path, rng, label, caption = m['kind'], m['path'], m['rng'], m['label'], m['cap'] or ''
        if kind == 'lab': f = os.path.join(s.labs, path); s.used.add(path)
        elif kind == 'exr': f = os.path.join(s.ex, path)
        else: f = source(path)
        if not f or not os.path.isfile(f): problems.append(f'missing {kind} {path}'); return ''
        L = open(f, encoding='utf8').read().rstrip('\n').split('\n')
        a, b = (map(int, rng.split('-')) if rng and '-' in rng else (1, len(L)))
        if b > len(L): problems.append(f'range {path} {rng} > {len(L)}')
        body = L[a-1:b]
        if kind == 'src':
            ind = min((len(l) - len(l.lstrip()) for l in body if l.strip()), default=0); body = [l[ind:] for l in body]
        code = code_html('\n'.join(body), a, f.endswith('.rb'))
        name = os.path.basename(path) if kind != 'src' else path
        if caption or label:
            i, n, c = s.cap('lst', label, caption)
            head = f'<div class="cap"><span class="file">{esc(name)}</span>{n}&ensp;{c}</div>'
        else: i = ''; head = f'<div class="cap"><span class="file">{esc(name)}</span>&nbsp;</div>'
        cls = 'listing' + (' keep' if len(body) <= 26 else '')
        return f'\n\n<div class="{cls}" {i}>{head}{code}</div>\n\n'

    def body(s, text):
        text = re.sub(r'<!--.*?-->', '', text, flags=re.S)
        stash = []
        def put(h): stash.append(h); return f'\n\n@@STASH{len(stash)-1}@@\n\n'
        def fence(m):
            lang, label, caption, src = m[1], m[2], m[3], m[4]
            if lang in RENDER:
                try: svg = RENDER[lang](src)
                except Exception as e: problems.append(f'{s.ch} figure {label}: {e!r}'); return ''
                i, n, c = s.cap('fig', label, caption)
                return put(f'<figure {i}>{svg}<figcaption>{n}&ensp;{c}</figcaption></figure>')
            return put(f'<pre class="{"long" if src.count(chr(10)) > 28 else lang or ""}">{esc(src.rstrip())}</pre>')
        text = re.sub(r'^```(\w*)[ \t]*(?:#([\w-]+))?[ \t]*(?:\|[ \t]*([^\n]*))?\n(.*?)^```[ \t]*$', fence, text, flags=re.S | re.M)
        text = re.sub(r'^@(?P<kind>lab|src|exr) (?P<path>\S+)(?: (?P<rng>\d+-\d+))?(?: #(?P<label>[\w-]+))?(?: \| (?P<cap>.*))?$',
                      lambda m: put(s.listing(m)), text, flags=re.M)
        def picture(m):
            f = os.path.join(s.vol, 'results', 'pictures', m[1])
            if not os.path.isfile(f): problems.append(f'missing picture {m[1]}'); return ''
            i, n, c = s.cap('fig', m[3], m[4])
            return put(f'<figure {i}><img src="file://{f}" data-name="{m[1]}" data-width="{m[2] or 80}" style="width:{m[2] or 80}%"><figcaption>{n}&ensp;{c}</figcaption></figure>')
        text = re.sub(r'^@pic (\S+)(?: (\d+))?(?: #([\w-]+))? \| (.*)$', picture, text, flags=re.M)
        def table(m):
            label, caption, src = m[1], m[2], m[3]
            h = s.md.render(s.inline(src)); 
            if caption is None: return put(f'<div class="tablewrap">{h}</div>')
            i, n, c = s.cap('tab', label, caption); long = ' long' if src.count('\n') > 26 else ''
            return put(f'<div class="tablewrap{long}" {i}><div class="cap">{n}&ensp;{c}</div>{h}</div>')
        text = re.sub(r'^@table(?: #([\w-]+))?(?: \| (.*))?\n\n?((?:\|.*\n?)+)', table, text, flags=re.M)
        def example(m):
            i, n, c = s.cap('exa', m[2], m[3])
            return f'\n\n<div class="example" {i}><div class="h">{n}&ensp;{c}</div>\n\n{m[4]}\n\n</div>\n\n'
        text = re.sub(r'^:::(example)(?: #([\w-]+))? \| (.*?)\n(.*?)^:::[ \t]*$', example, text, flags=re.S | re.M)
        text = re.sub(r'^:::note(?: \| (.*?))?\n(.*?)^:::[ \t]*$', lambda m: '\n\n<div class="note">' + (f'<div class="h">{m[1]}</div>' if m[1] else '') + f'\n\n{m[2]}\n\n</div>\n\n', text, flags=re.S | re.M)
        def exercises(m):
            out, n = [], 0
            for chunk in re.split(r'^(?=\d+\. |=== )', m[1], flags=re.M):
                chunk = chunk.strip()
                if not chunk: continue
                if chunk.startswith('=== '): out.append(f'<p class="exlevel">{chunk[4:].strip()}</p>'); continue
                n += 1; t = re.sub(r'^\d+\. ', '', chunk); lm = re.match(r'\{#([\w-]+)\} ?', t)
                if lm: t = t[lm.end():]; s.labels[lm[1]] = ('ex', f'{s.ch}.{n}')
                t = re.sub(r'\n {1,4}', '\n', t)
                h = s.md.render(s.inline(t)); s.exn[(str(s.ch), n)] = 1
                h = h.replace('<p>', f'<p><span class="en">{s.ch}.{n}</span>', 1)
                out.append(f'<div class="ex" id="ex-{s.ch}-{n}">{h}</div>')
            return put(f'<h2 class="exh"><span class="n">{s.ch}.{{SEC}}</span>Exercises</h2><div class="exercises">' + ''.join(out) + '</div>')
        text = re.sub(r'^:::exercises\n(.*?)^:::[ \t]*$', exercises, text, flags=re.S | re.M)
        h = s.md.render(s.inline(text))
        for _ in range(3): h = re.sub(r'(?:<p>)?@@STASH(\d+)@@(?:</p>)?', lambda m: stash[int(m[1])], h)
        def h2(m):
            s.sec += 1
            num = f'<span class="n">{s.ch}.{s.sec}</span>' if s.numbered else ''
            return f'<h2>{num}{m[1]}</h2>'
        h = re.sub(r'<h2>(.*?)</h2>', h2, h)
        return h.replace('{SEC}', str(s.sec + 1))

    def refs(s, h):
        def r(m):
            k = m[1]
            if k not in s.labels: problems.append(f'unresolved {k}'); return '??'
            kind, num = s.labels[k]; nm = {'fig': 'Figure', 'lst': 'Listing', 'tab': 'Table', 'exa': 'Example', 'ex': 'Exercise', 'ch': 'Chapter', 'app': 'Appendix'}[kind]
            return f'<a href="#{k}">{nm}&nbsp;{num}</a>' if kind != 'ex' else f'<a href="#ex-{num.replace(".", "-")}">{nm}&nbsp;{num}</a>'
        return re.sub(r'\{@([\w-]+)\}', r, h)

    def compose(s):
        """The whole book as one HTML document."""
        c = s.cfg; parts = []; s.exn = {}; chn = 0; pn = 0; app = 0
        add = parts.append
        for item in c['contents']:
            if item.startswith('part:'):
                pn += 1; f = os.path.join(s.dir, item[5:])
                if not os.path.exists(f): problems.append(f'no part {f}'); continue
                t = open(f).read(); title, rest = re.match(r'# ([^\n]*)\n(.*)', t, re.S).groups()
                s.ch, s.counts, s.sec, s.numbered = 'P', {}, 0, False
                rn = 'I II III IV V VI VII VIII'.split()[pn - 1]
                s.toc.append(('p', '', f'Part {rn}. {title}', f'part{pn}'))
                add(f'<section class="part" id="part{pn}"><div class="pn">Part {rn}</div><h1>{esc(title)}</h1>{s.body(rest)}</section>'); continue
            kind, _, name = item.rpartition(':')
            f = os.path.join(s.dir, name); 
            if not os.path.exists(f): problems.append(f'no chapter {name}'); continue
            t = open(f).read(); title, rest = re.match(r'# ([^\n]*)\n(.*)', t, re.S).groups()
            lm = re.search(r'\s*\{#([\w-]+)\}', title); lab = lm[1] if lm else os.path.splitext(name)[0]; title = re.sub(r'\s*\{#.*\}', '', title)
            s.counts, s.sec = {}, 0
            if kind == '': chn += 1; s.ch = str(chn); s.numbered = True; head = f'Chapter {chn}'; s.labels[lab] = ('ch', s.ch); cls = 'chapter'; s.toc.append(('c', s.ch, title, lab))
            elif kind == 'app': app += 1; s.ch = chr(64 + app); s.numbered = True; head = f'Appendix {s.ch}'; s.labels[lab] = ('app', s.ch); cls = 'chapter back'; s.toc.append(('c' if app > 1 else 'cb', s.ch, title, lab))
            else: s.ch = '0'; s.numbered = False; head = ''; cls = 'chapter ' + kind; s.toc.append(('f', '', title, lab))
            rest = re.sub(r'^@include-(\w+)$', lambda m: getattr(s, 'inc_' + m[1])(), rest, flags=re.M)
            b = s.body(rest)
            tt = s.md.renderInline(title)
            add(f'<section class="{cls}" id="{lab}"><div class="head">' + (f'<div class="cn">{head}</div>' if head else '') + f'<h1>{tt}</h1></div>{b}</section>')
        toc = ['<section class="chapter front" id="toc"><div class="head"><h1>Contents</h1></div><div class="toc">']
        for k, n, t, i in s.toc:
            if k == 'cb': toc.append('<div class="p"><a>Appendices</a></div>')
            toc.append(f'<div class="{"p" if k == "p" else "c"}"><a href="#{i}">' + (f'<span class="num">{n}</span>' if n else '') + f'{s.md.renderInline(t)}</a></div>')
        if s.index: toc.append('<div class="c"><a href="#index">Index</a></div>')
        toc.append('</div></section>')
        ix = ['<section class="chapter back" id="index"><div class="head"><h1>Index</h1></div><div class="index">']
        for k in sorted(s.index, key=lambda k: re.sub(r'[`\W]', '', k).lower()):
            ix.append(f'<p>{s.md.renderInline(k)}, ' + ', '.join(f'<a href="#{i}"></a>' for i in s.index[k]) + '</p>')
        ix.append('</div></section>')
        cover = os.path.join(s.dir, 'cover.svg'); png = os.path.join(s.dir, 'cover.png')
        cov = f'<div class="cover"><img src="file://{png if os.path.exists(png) else cover}"></div>' if os.path.exists(cover) or os.path.exists(png) else ''
        faces = []
        for f in sorted(glob.glob(os.path.join(ROOT, 'fonts', '*.woff2'))):
            m = re.match(r'(source-\w+(?:-\w+)?-\d|source-code-pro)-latin-(\d+)-(\w+)', os.path.basename(f))
            fam = {'source-serif-4': 'Source Serif 4', 'source-sans-3': 'Source Sans 3', 'source-code-pro': 'Source Code Pro'}[m[1]]
            faces.append(f"@font-face{{font-family:'{fam}';font-weight:{m[2]};font-style:{m[3]};src:url(file://{f})}}")
        front = (f'<div class="titlepage"><p class="v booktitle" style="font-size:0;margin:0">{esc(c["title"])}</p><p class="v">Hardware Systems with circt-rb&ensp;·&ensp;Volume {int(c["number"])}</p>'
                 f'<p class="t">{esc(c["title"])}</p><p class="s">{esc(c["subtitle"])}</p></div>'
                 f'<div class="colophon">{s.md.render(open(os.path.join(HERE, "colophon.md")).read())}</div>')
        nfront = next((i for i, p in enumerate(parts) if 'class="chapter front"' not in p), 0)
        doc = (f'<!doctype html><html lang="en"><head><meta charset="utf-8"><title>{esc(c["title"])}</title><meta name="author" content="{esc(c.get("author", "CIRCT project"))}">'
               f'<style>{"".join(faces)}{open(os.path.join(HERE, "book.css")).read()}</style></head><body>{cov}{front}{"".join(toc)}{s.refs("".join(parts))}{"".join(ix) if s.index else ""}</body></html>')
        return doc

    def build(s, out):
        doc = s.compose()
        unused = sorted(set(os.path.basename(f) for f in glob.glob(s.labs + '/*.rb')) - s.used)
        from weasyprint import HTML
        d = HTML(string=doc, base_url=ROOT).render(); d.write_pdf(out)
        print(f'{out}: {len(d.pages)} pages, {len(re.sub("<[^>]+>", " ", doc).split())} words, {len(s.exn)} exercises')
        print('labs without a listing:', ' '.join(unused) or 'none')
        for p in problems: print('PROBLEM', p)

    def inc_labs(s):
        rows = ['@table #tab-labs | Lab files for this volume, in the order they are used.', '| File | What it needs beyond the Ruby interpreter |', '| --- | --- |']
        for l in open(os.path.join(s.labs, 'commands.tsv')):
            p = l.rstrip('\n').split('\t')
            if len(p) > 1: rows.append(f'| `{p[0]}` | {(p[2] if len(p) > 2 and p[2] else "—")} |')
        return '\n'.join(rows) + '\n'

    def inc_ports(s):
        import json
        t = open(os.path.join(s.vol, 'results', 'wiring.txt')).read()
        d = json.loads(t); out = ['<div class="ports">\n']; seen = set()
        for k, v in d.items():
            nm = v['type'].split('::')[-1]
            if nm in seen: continue
            seen.add(nm)
            r = [f'\n| {nm} | Bits | |', '| --- | --- | --- |']
            for dr in ('inputs', 'outputs'):
                for p, w in v[dr].items(): r.append(f'| `{p}` | {w} | {dr[:-4]} |')
            out.append('\n@table\n' + '\n'.join(r[0:1]).strip() + '\n' + '\n'.join(r[1:]) + '\n')
        return '\n'.join(out) + '\n\n</div>\n'

if __name__ == '__main__':
    b = Book(volume(sys.argv[1])); os.makedirs(os.path.join(ROOT, 'preview'), exist_ok=True)
    b.build(sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'preview', b.cfg['file']))
