#!/usr/bin/env python3
"""Write one volume as LaTeX: latex.py VOLUME

Fills VOLUME/latex from the same manuscript that build.py typesets. Program listings are read from the
volume's own labs and exercises when LaTeX runs. Compile with `latexmk` in that folder."""
import os, re, shutil, sys
import lxml.html
import build
from build import Book, HERE, ROOT, problems, volume

SPECIAL = {'\\': r'\textbackslash{}', '{': r'\{', '}': r'\}', '$': r'\$', '&': r'\&', '#': r'\#', '%': r'\%', '_': r'\_',
           '^': r'\textasciicircum{}', '~': r'\textasciitilde{}', '\u00a0': '~', '\u2002': r'\enspace{}', '−': '$-$', '←': r'$\leftarrow$', '²': r'\textsuperscript{2}'}
tex = lambda t: ''.join(SPECIAL.get(c, c) for c in t)
CODE = {**SPECIAL, "'": r'\textquotesingle{}', '"': r'\textquotedbl{}', '`': r'\textasciigrave{}', '-': '-{}', '<': '<{}', '>': '>{}', '−': '-'}
code = lambda t: re.sub(r'-\{\}(?![->])', '-', re.sub(r'([<>])\{\}(?![<>])', r'\1', ''.join(CODE.get(c, c) for c in t)))
KIND = {'fig': 'Figure', 'lst': 'Listing', 'tab': 'Table', 'exa': 'Example', 'ex': 'Exercise', 'ch': 'Chapter', 'app': 'Appendix'}
num = lambda v: f'{v:.2f}'.rstrip('0').rstrip('.').replace('-0', '0') if abs(v) < .005 else f'{v:.2f}'.rstrip('0').rstrip('.')

class Latex(Book):
    def listing(s, m):
        f = os.path.join(s.labs if m['kind'] == 'lab' else s.ex, m['path']) if m['kind'] != 'src' else build.source(m['path'])
        h = super().listing(m)
        if not h: return h
        cap = re.search(r'</b>&ensp;(.*?)</div>', h); n = len(open(f).read().rstrip('\n').split('\n'))
        a, b = map(int, m['rng'].split('-')) if m['rng'] else (1, n)
        return (f'<div class="lst" id="{m["label"] or ""}" data-kind="{m["kind"]}" data-path="{m["path"]}" data-file="{f}" data-a="{a}" data-b="{b}">'
                f'{cap[1] if cap else ""}</div>')

    # ---- inline
    def text(s, el, skip=()):
        out = [tex(el.text or '')]
        for c in el:
            if c not in skip: out.append(s.span(c))
            out.append(tex(c.tail or ''))
        return ''.join(out)

    def span(s, c):
        t = c.tag
        if t == 'code': return r'\code{' + code(c.text_content()) + '}'
        if t == 'em': return r'\emph{' + s.text(c) + '}'
        if t in ('strong', 'b'): return r'\textbf{' + s.text(c) + '}'
        if t == 'sup': return r'\textsuperscript{' + s.text(c) + '}'
        if t == 'sub': return r'\textsubscript{' + s.text(c) + '}'
        if t == 'br': return '\\\\\n'
        if t == 'span' and c.get('class') == 'en': return ''
        if t == 'a' and c.get('id'): return s.entry[c.get('id')]
        if t == 'a':
            k = s.exname.get(c.get('href')[1:], c.get('href')[1:])
            return f'{KIND[s.labels[k][0]]}~\\ref{{{k}}}'
        problems.append(f'inline <{t}>'); return s.text(c)

    # ---- blocks
    def blocks(s, el):
        out, kids = [], [c for c in el if isinstance(c.tag, str)]
        for i, c in enumerate(kids):
            t = s.block(c); nxt = kids[i + 1] if i + 1 < len(kids) else None; prev = kids[i - 1] if i else None
            # a heading moves to the next page together with the listing below it
            if c.tag == 'h2' and nxt is not None and nxt.get('class') == 'lst': t = f'\\roomfor{{{nxt.get("data-a")}}}{{{int(nxt.get("data-b")) + 4}}}\n' + t
            if c.tag == 'p' and c.get('class') != 'exlevel' and prev is not None and prev.tag not in ('p', 'h2') and not t.startswith('\\'): t = '\\noindent ' + t
            elif c.tag == 'p' and prev is not None and prev.tag not in ('p', 'h2') and t.startswith(('\\code', '\\emph', '\\textbf')): t = '\\noindent ' + t
            out.append(t)
        return ''.join(out)

    def block(s, e):
        t, c = e.tag, e.get('class') or ''
        if t == 'p': return (f'\\exlevel{{{s.text(e)}}}\n\n' if c == 'exlevel' else s.text(e).strip() + '\n\n')
        if t == 'h2':
            star = '' if s.numbered_now else '*'; n = [x for x in e if x.get('class') == 'n']
            room = '\\needspace{8\\baselineskip}\n' if c == 'exh' else ''
            return room + f'\\section{star}{{{(s.text(e, n)).strip()}}}\n\n'
        if t in ('ul', 'ol'):
            env = {'ul': 'itemize', 'ol': 'enumerate'}[t]; rows = []
            for li in e:
                rows.append('  \\item ' + ((s.text(li, [x for x in li if x.tag in ('p', 'ul', 'ol', 'pre')]).strip() + '\n' + s.blocks(li)).strip()
                            if any(x.tag in ('p', 'ul', 'ol', 'pre') for x in li) else s.text(li).strip()))
            return f'\\begin{{{env}}}\n' + '\n'.join(rows) + f'\n\\end{{{env}}}\n\n'
        if t == 'blockquote': return '\\begin{quote}\n' + s.blocks(e).strip() + '\n\\end{quote}\n\n'
        if t == 'pre': return '\\begin{terminal}\n' + e.text_content().rstrip('\n') + '\n\\end{terminal}\n\n'
        if t == 'table': return '\\begin{center}\n' + s.table(e) + '\\end{center}\n\n'
        if t == 'figure': return s.figure(e)
        if t != 'div': problems.append(f'block <{t}>'); return s.text(e) + '\n\n'
        if c == 'lst': return s.lst(e)
        if c.startswith('tablewrap'):
            tb = e.find('table'); cap = e.find('div')
            if cap is None: return ('\\begin{center}\n' + s.table(tb) + '\\end{center}\n\n') if not s.ports else s.table(tb) + '\\par\\medskip\n'
            cp = s.text(cap, [cap.find('b')]).replace(r'\enspace{}', '', 1).strip(); lab = f'\\label{{{e.get("id")}}}' if e.get('id') else ''
            if 'long' in c: return s.table(tb, f'\\caption{{{cp}}}{lab}') + '\n'
            return f'\\begin{{table}}[H]\n\\caption{{{cp}}}{lab}\n' + s.table(tb) + '\\end{table}\n\n'
        if c in ('example', 'note'):
            h = e[0]; ttl = s.text(h, [x for x in h if x.tag == 'b']).replace(r'\enspace{}', '', 1).strip()
            lab = f'\\label{{{e.get("id")}}}' if e.get('id') else ''; h.getparent().remove(h)
            return f'\\begin{{{c}}}{{{ttl}}}{lab}\n' + s.blocks(e).strip() + f'\n\\end{{{c}}}\n\n'
        if c == 'exercises': return s.blocks(e)
        if c == 'ex':
            k = s.exname.get(e.get('id')); lab = f'\\label{{{k}}}' if k else ''
            return f'\\begin{{exercise}}{lab}\n' + s.blocks(e).strip() + '\n\\end{exercise}\n\n'
        if c == 'ports':
            s.ports = True; b = s.blocks(e); s.ports = False
            return '\\begin{multicols}{2}\n\\raggedcolumns\n' + b + '\\end{multicols}\n\n'
        problems.append(f'block <div {c}>'); return s.blocks(e)

    def lst(s, e):
        k, f, a, b, cap = e.get('data-kind'), e.get('data-file'), e.get('data-a'), e.get('data-b'), s.text(e)
        if k == 'src':
            L = open(f).read().split('\n')[int(a) - 1:int(b)]; ind = min(len(l) - len(l.lstrip()) for l in L if l.strip())
            name = os.path.basename(e.get('data-path')); os.makedirs(os.path.join(s.out, 'library'), exist_ok=True)
            open(os.path.join(s.out, 'library', name), 'w').write('\n'.join(l[ind:] for l in L) + '\n')
            return f'\\librarylisting{{{e.get("id")}}}{{{cap}}}{{{name}}}{{{a}}}{{{len(L)}}}\n\n'
        p = f'../{"labs" if k == "lab" else "exercises"}/{e.get("data-path")}'
        # inside a <<~END ... END the lines are a program for one of our processors
        above = open(f).read().split('\n')[:int(a) - 1]; inside = False
        for l in above: inside = "<<~'END'" in l or (inside and not re.match(r'\s*END\b', l))
        sort = {'.c': 'inC', '.h': 'inC', '.S': 'riscv', '.ld': 'inC'}.get(os.path.splitext(f)[1])
        if inside: sort = 'riscv' if '/06-' in f else 'assembly'
        if sort: return '{\\' + sort + s.listed(e, cap, p, a, b) + '}\n\n'
        return s.listed(e, cap, p, a, b) + '\n\n'

    def listed(s, e, cap, p, a, b):
        return (f'\\listing{{{e.get("id")}}}{{{cap}}}{{{p}}}{{{a}}}{{{b}}}' if e.get('id') else f'\\piece{{{p}}}{{{a}}}{{{b}}}')

    def table(s, tb, caption=''):
        rows = [[c for c in r] for r in tb.iter('tr')]; n = max(map(len, rows))
        width = [max(len(r[i].text_content()) if i < len(r) else 0 for r in rows) for i in range(n)]
        room = 48 if s.ports else 88 - 3 * n
        if sum(width) <= room: spec = 'l' * n
        else:
            wide = [i for i in range(n) if width[i] > room / n]; left = room - sum(w for i, w in enumerate(width) if i not in wide)
            tot = sum(width[i] for i in wide); spec = ''.join(f'P{{{max(.1, left * width[i] / tot / 95):.2f}\\linewidth}}' if i in wide else 'l' for i in range(n))
        line = lambda r: '  ' + ' & '.join(s.text(c).strip() for c in r) + r' \\'
        head, rest = line(rows[0]), '\n'.join(map(line, rows[1:]))
        if caption:
            return (f'{{\\sans\\small\n\\begin{{longtable}}{{@{{}}{spec}@{{}}}}\n{caption}\\\\\n\\toprule\n{head}\n\\midrule\n\\endfirsthead\n\\toprule\n{head}\n\\midrule\n\\endhead\n'
                    f'\\bottomrule\n\\endfoot\n{rest}\n\\end{{longtable}}}}\n')
        return f'\\begin{{booktable}}\n\\begin{{tabular}}{{@{{}}{spec}@{{}}}}\n\\toprule\n{head}\n\\midrule\n{rest}\n\\bottomrule\n\\end{{tabular}}\n\\end{{booktable}}\n'

    # ---- figures: the small SVG drawings of figures.py, as TikZ
    def figure(s, e):
        lab = e.get('id') or f'fig-{s.key}-{len(s.figs) + 1}'; s.figs.append(lab)
        cap = e.find('figcaption'); cp = s.text(cap, [cap.find('b')]).replace(r'\enspace{}', '', 1).strip()
        img = e.find('img')
        if img is not None:  # a picture that a lab made, from results/pictures
            return (f'\\begin{{figure}}[H]\n\\centering\n\\includegraphics[width={int(img.get("data-width")) / 100:.2f}\\linewidth]{{../results/pictures/{img.get("data-name")}}}\n'
                    f'\\caption{{{cp}}}\\label{{{lab}}}\n\\end{{figure}}\n\n')
        open(os.path.join(s.out, 'figures', lab + '.tex'), 'w').write(tikz(e.find('svg')))
        return f'\\begin{{figure}}[H]\n\\centering\n\\input{{figures/{lab}}}\n\\caption{{{cp}}}\\label{{{lab}}}\n\\end{{figure}}\n\n'

    def write(s):
        s.ports, s.figs = False, []; s.out = os.path.join(s.vol, 'latex')
        for d in ('chapters', 'figures', 'library'): shutil.rmtree(os.path.join(s.out, d), ignore_errors=True)
        for d in ('chapters', 'figures'): os.makedirs(os.path.join(s.out, d))
        doc = lxml.html.fromstring(s.compose())
        s.exname = {f'ex-{n.replace(".", "-")}': k for k, (kind, n) in s.labels.items() if kind == 'ex'}
        s.entry = {}
        for key, ids in s.index.items():
            plain = re.sub(r'[`"!@|]', '', key); shown = s.text(lxml.html.fromstring(f'<p>{s.md.renderInline(key)}</p>'))
            shown = re.sub(r'(["!@|])', r'"\1', shown)
            s.entry.update({i: f'\\index{{{plain}}}' if shown == plain else f'\\index{{{tex(plain)}@{shown}}}' for i in ids})
        body, app = [], False
        for sec in doc.iter('section'):
            cls, i = sec.get('class'), sec.get('id')
            if i in ('toc', 'index'): continue
            s.key = i; s.numbered_now = cls in ('chapter', 'chapter back'); h1 = next(sec.iter('h1')); title = s.text(h1)
            if cls == 'part': cmd = f'\\part{{{title}}}\n\n'; kids = [c for c in sec if c.tag != 'h1' and c.get('class') != 'pn']
            else:
                kids = [c for c in sec if c.get('class') != 'head']
                cmd = f'\\chapter{{{title}}}\\label{{{i}}}\n\n' if s.numbered_now else f'\\chapter*{{{title}}}\n\\markboth{{{title}}}{{}}\n\\addcontentsline{{toc}}{{chapter}}{{{title}}}\n\n'
            t = cmd + s.blocks(kids)
            open(os.path.join(s.out, 'chapters', i + '.tex'), 'w').write(t.rstrip() + '\n')
            if cls == 'chapter back' and not app: app = True; body.append('\n\\appendix')
            body.append(f'\\include{{chapters/{i}}}')
        colophon = ''.join(s.block(c) for c in doc.xpath('//div[@class="colophon"]')[0]); c = s.cfg; name = c['file'][:-4]
        front = [b for b in body if 'preface' in b]; body = [b for b in body if b not in front]
        shutil.copy(os.path.join(HERE, 'circtbook.cls'), s.out); shutil.copy(os.path.join(s.dir, 'cover.png'), s.out)
        open(os.path.join(s.out, 'latexmkrc'), 'w').write("$pdf_mode = 5;  # XeLaTeX\n@default_files = ('%s.tex');\n" % name)
        open(os.path.join(s.out, name + '.tex'), 'w').write(
            f'% Volume {int(c["number"])} of the CIRCT books. Compile with latexmk (XeLaTeX) in this folder.\n'
            f'% Written by build/latex.py from ../manuscript. Edits made here are lost when that is run again.\n'
            f'\\documentclass{{circtbook}}\n\\makeindex[intoc]\n\\begin{{document}}\n\\frontmatter\n'
            f'\\bookfront{{{int(c["number"])}}}{{{tex(c["title"])}}}{{{tex(c["subtitle"])}}}\n\\begin{{colophon}}\n{colophon.strip()}\n\\end{{colophon}}\n'
            f'\\tableofcontents\n' + '\n'.join(front) + '\n\n\\mainmatter\n' + '\n'.join(body) + '\n\n\\backmatter\n\\printindex\n\\end{document}\n')
        print(f'{s.out}: {len(body) + len(front)} parts and chapters, {len(s.figs)} figures')
        for p in problems: print('PROBLEM', p)

COLOUR = {'#1b1b1b': 'ink', '#dfe6f2': 'register', '#f3f1ec': 'memory', 'white': 'white', '#fff': 'white'}
def colour(c):
    if c in COLOUR: return COLOUR[c]
    c = c.lstrip('#'); c = c if len(c) == 6 else ''.join(x * 2 for x in c)
    return f'black!{round(100 - int(c[:2], 16) / 2.55)}'

def tikz(svg):
    x0, y0, w, h = map(float, svg.get('viewbox' if svg.get('viewbox') else 'viewBox').split()); k = min(float(svg.get('width')[:-2]), 399) / w  # never wider than the text
    X, Y = lambda v: num((float(v) - x0) * k), lambda v: num((h - (float(v) - y0)) * k)
    P = lambda x, y: f'({X(x)},{Y(y)})'
    out = [r'\begin{tikzpicture}[x=1bp,y=1bp]', f'\\useasboundingbox (0,0) rectangle ({num(w * k)},{num(h * k)});']
    def style(e):
        o = []; f, st = e.get('fill'), e.get('stroke')
        if st and st != 'none': o += ['draw' if colour(st) == 'ink' else f'draw={colour(st)}', f'line width={num(float(e.get("stroke-width") or 1) * k)}bp']
        if f and f != 'none': o.append(f'fill={colour(f)}')
        if e.get('stroke-dasharray'):
            a, b = e.get('stroke-dasharray').split(); o.append(f'dash pattern=on {num(float(a) * k)}bp off {num(float(b) * k)}bp')
        return ','.join(o)
    for e in svg:
        if e.tag == 'rect':
            x, y, rw, rh = (float(e.get(a)) for a in ('x', 'y', 'width', 'height'))
            out.append(f'\\path[{style(e)}] {P(x, y)} rectangle {P(x + rw, y + rh)};')
        elif e.tag == 'circle': out.append(f'\\path[{style(e)}] {P(e.get("cx"), e.get("cy"))} circle[radius={num(float(e.get("r")) * k)}bp];')
        elif e.tag == 'path':
            tk = re.findall(r'[MLHVAQlz]|-?[\d.]+', e.get('d')); d = []; cx = cy = 0.; i = 0; cmd = ''
            while i < len(tk):
                if tk[i].isalpha(): cmd = tk[i]; i += 1
                if cmd == 'z': d.append('-- cycle'); continue
                n = {'M': 2, 'L': 2, 'l': 2, 'H': 1, 'V': 1, 'Q': 4, 'A': 7}[cmd]; v = [float(a) for a in tk[i:i + n]]; i += n
                if cmd == 'Q':
                    qx, qy, nx, ny = v; c1 = (cx + 2 / 3 * (qx - cx), cy + 2 / 3 * (qy - cy)); c2 = (nx + 2 / 3 * (qx - nx), ny + 2 / 3 * (qy - ny))
                    d.append(f'.. controls {P(*c1)} and {P(*c2)} .. {P(nx, ny)}'); cx, cy = nx, ny; continue
                if cmd == 'A': # only the half circle at the front of an AND gate, drawn from top to bottom
                    d.append(f'arc[start angle=90,end angle=-90,radius={num(v[0] * k)}bp]'); cx, cy = v[5], v[6]; continue
                cx, cy = {'M': lambda: tuple(v), 'L': lambda: tuple(v), 'l': lambda: (cx + v[0], cy + v[1]), 'H': lambda: (v[0], cy), 'V': lambda: (cx, v[0])}[cmd]()
                d.append(('' if cmd == 'M' else '-- ') + P(cx, cy))
                if cmd == 'M': cmd = 'L'
            out.append(f'\\path[{style(e)}] {" ".join(d)};')
        elif e.tag == 'text':
            size = float(e.get('font-size')) * k; mono = 'Code' in (e.get('font-family') or '')
            def run(t, m, z): return f'\\fontsize{{{num(z)}}}{{{num(z * 1.2)}}}\\selectfont' + (r'\ttfamily ' if m else r'\sffamily ') + (code(t) if m else tex(t))
            spans = list(e); wt = r'\bfseries' if e.get('font-weight') == '600' else ''
            body = ''.join('{' + run(t.text or '', 'Code' in t.get('font-family'), float(t.get('font-size')) * k * (1.13 if 'Code' in t.get('font-family') else 1)) + '}' for t in spans) if spans else '{' + run(e.text or '', mono, size * (1.13 if mono else 1)) + '}'
            anc = {'middle': 'lab', 'start': 'lab l', 'end': 'lab r'}[e.get('text-anchor') or 'start']; col = colour(e.get('fill')) if e.get('fill') else 'ink'
            out.append(f'\\node[{anc}{"" if col == "ink" else ",text=" + col}] at {P(e.get("x"), e.get("y"))} {{{wt}{body}}};')
        elif e.tag != 'defs': problems.append(f'svg <{e.tag}>')
    return '\n'.join(out) + '\n\\end{tikzpicture}%\n'

if __name__ == '__main__': Latex(volume(sys.argv[1])).write()
