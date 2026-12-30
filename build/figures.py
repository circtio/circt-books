"""Small drawing helpers for the books: block diagrams, timing diagrams, gates."""
import html, re, shlex

INK, GREY, FILL, ACC = '#1b1b1b', '#777', '#f3f1ec', '#dfe6f2'
SANS = "font-family='Source Sans 3'"
MONO = "font-family='Source Code Pro'"

def esc(s): return html.escape(s, quote=False)

def rich(label, x, y, size, weight='', anchor='middle', color=INK):
    """Text with `code` spans rendered in the mono face."""
    out = []
    for i, part in enumerate(label.split('`')):
        if part:
            fam = MONO if i % 2 else SANS
            sz = size * .92 if i % 2 else size
            out.append(f"<tspan {fam} font-size='{sz:.2f}'>{esc(part)}</tspan>")
    w = f"font-weight='{weight}'" if weight else ''
    return (f"<text x='{x:.1f}' y='{y:.1f}' text-anchor='{anchor}' {w} fill='{color}' "
            f"{SANS} font-size='{size}' xml:space='preserve'>{''.join(out)}</text>")

ARROW = (f"<defs><marker id='ah' markerWidth='7' markerHeight='6' refX='6' refY='3' orient='auto' "
         f"markerUnits='userSpaceOnUse'><path d='M0,0 L7,3 L0,6 z' fill='{INK}'/></marker></defs>")

def arrow_head(x0, y0, x1, y1):
    import math
    a = math.atan2(y1 - y0, x1 - x0); s = 6; w = .42
    p = [(x1, y1), (x1 - s * math.cos(a - w), y1 - s * math.sin(a - w)),
         (x1 - s * math.cos(a + w), y1 - s * math.sin(a + w))]
    return "<path d='M%s z' fill='%s'/>" % (' L'.join(f'{x:.1f},{y:.1f}' for x, y in p), INK)

def text_w(s, size): return len(s.replace('`', '')) * size * .5

def blocks(src):
    """grid DX DY | node ID COL ROW "Label|sub" [w=] [h=] [style=plain|reg|mem|ext|none]
       ID.side -> ID.side "label" [dash] [bend=F] [at=F] [lp=side]   side: l r t b, optional +N/-N offset"""
    dx, dy = 118, 74
    nodes, edges, texts, groups = {}, [], [], []
    W0, H0 = 84, 40
    for line in src.splitlines():
        line = line.strip()
        if not line or line.startswith('#'): continue
        t = shlex.split(line)
        opt = dict(a.split('=', 1) for a in t if re.match(r'^(w|h|style|bend|at|lp|off|around)=', a))
        t = [a for a in t if not re.match(r'^(w|h|style|bend|at|lp|off|around)=', a)]
        if t[0] == 'grid': dx, dy = float(t[1]), float(t[2])
        elif t[0] == 'size': W0, H0 = float(t[1]), float(t[2])
        elif t[0] == 'node':
            _, i, c, r, lab = t
            nodes[i] = (float(c) * dx, float(r) * dy, float(opt.get('w', W0)), float(opt.get('h', H0)), lab,
                        opt.get('style', 'plain'))
        elif t[0] == 'group': groups.append((t[1], t[2:]))
        elif t[0] == 'text': texts.append((float(t[1]) * dx, float(t[2]) * dy, t[3], opt.get('lp', 'middle')))
        else: edges.append((t, opt))
    out, xs, ys = [], [], []
    def pt(ref):
        m = re.match(r'^(\w+)\.([lrtb])([+-]\d+)?$', ref)
        if not m: raise ValueError(f'bad anchor {ref}')
        x, y, w, h, _, _ = nodes[m[1]]; o = float(m[3] or 0)
        return {'l': (x - w / 2, y + o), 'r': (x + w / 2, y + o), 't': (x + o, y - h / 2), 'b': (x + o, y + h / 2)}[m[2]], m[2]
    for lab, members in groups:
        bx = [nodes[m] for m in members]
        x0 = min(b[0] - b[2] / 2 for b in bx) - 14; x1 = max(b[0] + b[2] / 2 for b in bx) + 14
        y0 = min(b[1] - b[3] / 2 for b in bx) - 24; y1 = max(b[1] + b[3] / 2 for b in bx) + 12
        out.append(f"<rect x='{x0}' y='{y0}' width='{x1-x0}' height='{y1-y0}' fill='none' stroke='{GREY}' stroke-width='.8' stroke-dasharray='4 3'/>")
        out.append(rich(lab, x0 + 6, y0 + 12, 8.5, anchor='start', color='#444')); xs += [x0, x1]; ys += [y0, y1]
    lab_out = []
    for t, opt in edges:
        both = '<->' in t; noarrow = '--' in t
        k = next(i for i, a in enumerate(t) if a in ('->', '<->', '--'))
        a, b = t[k - 1], t[k + 1]; rest = t[k + 2:]
        dash = 'dash' in rest; rest = [r for r in rest if r != 'dash']
        label = rest[0] if rest else ''
        (x0, y0), s0 = pt(a); (x1, y1), s1 = pt(b)
        f = float(opt.get('bend', .5)); off = float(opt.get('off', 16))
        H = 'lr'
        if 'around' in opt:   # feedback: out of one side, over or under the box, into the other
            box = nodes[a.split('.')[0]]; gap = 14; up = opt['around'] == 't'
            ym = box[1] - box[3] / 2 - gap if up else box[1] + box[3] / 2 + gap
            xa = x0 + (gap if s0 == 'r' else -gap); xb = x1 + (gap if s1 == 'r' else -gap)
            p = [(x0, y0), (xa, y0), (xa, ym), (xb, ym), (xb, y1), (x1, y1)]
        elif s0 in H and s1 in H:
            if s0 == s1:
                xm = max(x0, x1) + off if s0 == 'r' else min(x0, x1) - off
                p = [(x0, y0), (xm, y0), (xm, y1), (x1, y1)]
            elif abs(y0 - y1) < .6 and ((s0 == 'r') == (x1 > x0)): p = [(x0, y0), (x1, y1)]
            else:
                xm = x0 + (x1 - x0) * f; p = [(x0, y0), (xm, y0), (xm, y1), (x1, y1)]
        elif s0 not in H and s1 not in H:
            if s0 == s1:
                ym = max(y0, y1) + off if s0 == 'b' else min(y0, y1) - off
                p = [(x0, y0), (x0, ym), (x1, ym), (x1, y1)]
            elif abs(x0 - x1) < .6: p = [(x0, y0), (x1, y1)]
            else:
                ym = y0 + (y1 - y0) * f; p = [(x0, y0), (x0, ym), (x1, ym), (x1, y1)]
        elif s0 in H: p = [(x0, y0), (x1, y0), (x1, y1)]
        else: p = [(x0, y0), (x0, y1), (x1, y1)]
        q = [p[0]] + [c for i, c in enumerate(p[1:], 1) if c != p[i - 1]]
        d = 'M' + ' L'.join(f'{x:.1f},{y:.1f}' for x, y in q)
        out.append(f"<path d='{d}' fill='none' stroke='{INK}' stroke-width='1'{' stroke-dasharray=\"3 2.4\"' if dash else ''}/>")
        if not noarrow: out.append(arrow_head(*q[-2], *q[-1]))
        if both: out.append(arrow_head(*q[1], *q[0]))
        xs += [c[0] for c in q]; ys += [c[1] for c in q]
        if label:
            segs = sorted(((abs(q[i+1][0]-q[i][0]) + abs(q[i+1][1]-q[i][1]), i) for i in range(len(q)-1)), reverse=True)
            i = int(opt['at']) if 'at' in opt else next((i for n, i in segs if abs(q[i][1]-q[i+1][1]) < .6 and n > text_w(label, 8.5) + 6), next((i for _, i in segs if abs(q[i][1]-q[i+1][1]) > .6), segs[0][1]))
            (ax, ay), (bx, by) = q[i], q[i + 1]; mx, my = (ax + bx) / 2, (ay + by) / 2
            tw = text_w(label, 8.5)
            if abs(ay - by) < .6:
                ly = my + 10 if opt.get('lp') == 'b' else my - 4
                lab_out.append(rich(label, mx, ly, 8.5, color='#222')); xs += [mx - tw/2, mx + tw/2]; ys += [ly - 8, ly + 3]
            else:
                left = opt.get('lp') == 'l'
                lx = mx - 4 if left else mx + 4
                lab_out.append(rich(label, lx, my + 3, 8.5, anchor='end' if left else 'start', color='#222'))
                xs += [lx - tw if left else lx + tw]
    for x, y, w, h, lab, style in nodes.values():
        if style != 'none':
            fill = {'plain': 'white', 'reg': ACC, 'mem': FILL, 'ext': 'white'}[style]
            dash = " stroke-dasharray='2 2'" if style == 'ext' else ''
            out.append(f"<rect x='{x-w/2:.1f}' y='{y-h/2:.1f}' width='{w}' height='{h}' fill='{fill}' stroke='{INK}' stroke-width='1'{dash}/>")
            if style == 'reg':
                out.append(f"<path d='M{x-w/2+5:.1f},{y+h/2:.1f} l5,-7 l5,7' fill='none' stroke='{INK}' stroke-width='.8'/>")
        ls = lab.split('|'); n = len(ls); sizes = [9.5] + [8] * (n - 1)
        tot = sum(s * 1.18 for s in sizes); yy = y - tot / 2
        for j, (l, s) in enumerate(zip(ls, sizes)):
            yy += s * 1.18
            out.append(rich(l, x, yy - s * .26, s, weight='600' if j == 0 and style != 'none' else '', color=INK if j == 0 else '#333'))
        xs += [x - w / 2, x + w / 2]; ys += [y - h / 2, y + h / 2]
    for x, y, s, anc in texts:
        out.append(rich(s, x, y, 8.5, anchor=anc)); tw = text_w(s, 8.5)
        xs += [x - tw/2, x + tw/2] if anc == 'middle' else [x, x + tw]; ys += [y - 9, y + 3]
    out += lab_out
    return wrap(out, min(xs) - 4, min(ys) - 4, max(xs) + 4, max(ys) + 4)

def wrap(out, x0, y0, x1, y1, maxw=408):
    w, h = x1 - x0, y1 - y0; k = min(1, maxw / w)
    return (f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='{x0:.1f} {y0:.1f} {w:.1f} {h:.1f}' "
            f"width='{w*k:.1f}pt' height='{h*k:.1f}pt'>{''.join(out)}</svg>")

def wave(src):
    """NAME tok tok ...  tokens: 0 1 . (hold) p (clock period, high first) n (low first) x, else bus value.
       'unit N' sets column width; 'ticks a b c' labels columns; 'mark N' draws a dashed line at column N."""
    unit, rows, ticks, marks = 34, [], None, []
    for line in src.splitlines():
        t = shlex.split(line.strip())
        if not t or t[0] == '#': continue
        if t[0] == 'unit': unit = float(t[1])
        elif t[0] == 'ticks': ticks = t[1:]
        elif t[0] == 'mark': marks += [float(a) for a in t[1:]]
        else: rows.append((t[0].replace('~', ' '), t[1:]))
    n = max(len(r[1]) for r in rows)
    lw = max(len(r[0]) for r in rows) * 5.4 + 12; rh, hh = 21, 12
    y = 14 if ticks else 2; top = y; out = []
    unit = min(unit, (404 - lw) / n)
    if ticks:
        for i, s in enumerate(ticks):
            if s != '-': out.append(f"<text x='{lw+(i+.5)*unit:.1f}' y='8' text-anchor='middle' font-size='7.5' fill='#555' {SANS}>{esc(s)}</text>")
    bottom = y + rh * len(rows)
    for m in marks:
        out.append(f"<path d='M{lw+m*unit:.1f},{top-2} V{bottom}' stroke='#999' stroke-width='.7' stroke-dasharray='2 2'/>")
    for name, toks in rows:
        hi, lo = y + 4, y + 4 + hh; mid = (hi + lo) / 2
        out.append(f"<text x='{lw-7:.1f}' y='{mid+3:.1f}' text-anchor='end' font-size='8.5' {MONO}>{esc(name)}</text>")
        prev, i = None, 0; path = []
        while i < len(toks):
            tk = toks[i]; x = lw + i * unit; j = i + 1
            while j < len(toks) and toks[j] == '.': j += 1
            xe = lw + j * unit
            if tk in 'pn' and len(tk) == 1:
                a, b = (hi, lo) if tk == 'p' else (lo, hi)
                if prev is not None and prev != a: path.append(f'M{x:.1f},{prev} V{a}')
                xm = x + unit / 2; path.append(f'M{x:.1f},{a} H{xm:.1f} V{b} H{x+unit:.1f}'); prev = b
                j = i + 1
            elif tk in '01':
                lev = hi if tk == '1' else lo
                if prev is not None and prev != lev: path.append(f'M{x:.1f},{prev} V{lev}')
                path.append(f'M{x:.1f},{lev} H{xe:.1f}'); prev = lev
            else:
                s = 2.2; f = '#e4e4e4' if tk == 'x' else 'white'
                out.append(f"<path d='M{x:.1f},{mid} L{x+s:.1f},{hi} H{xe-s:.1f} L{xe:.1f},{mid} L{xe-s:.1f},{lo} H{x+s:.1f} z' fill='{f}' stroke='{INK}' stroke-width='.9'/>")
                if tk != 'x':
                    sz = min(8, (xe - x - 5) / (len(tk) * .6))
                    out.append(f"<text x='{(x+xe)/2:.1f}' y='{mid+2.8:.1f}' text-anchor='middle' font-size='{sz:.1f}' {MONO}>{esc(tk)}</text>")
                prev = None
            i = j
        if path: out.append(f"<path d='{' '.join(path)}' fill='none' stroke='{INK}' stroke-width='1.1'/>")
        y += rh
    return wrap(out, 0, 0, lw + n * unit + 3, bottom + 2)

def gate(kind, x, y, s=1.0):
    """Body of a gate with input pins at (x, y±7) and output at x+36 (x+42 if inverting). Returns svg, out x."""
    inv = kind in ('nand', 'nor', 'xnor', 'not'); g = {'nand': 'and', 'nor': 'or', 'xnor': 'xor'}.get(kind, kind)
    st = f"fill='white' stroke='{INK}' stroke-width='1.1'"
    if g == 'and': d = f"<path d='M{x+4},{y-13} H{x+18} A13,13 0 0 1 {x+18},{y+13} H{x+4} z' {st}/>"; end = x + 31
    elif g in ('or', 'xor'):
        d = f"<path d='M{x+4},{y-13} Q{x+22},{y-13} {x+33},{y} Q{x+22},{y+13} {x+4},{y+13} Q{x+12},{y} {x+4},{y-13} z' {st}/>"; end = x + 33
        if g == 'xor': d += f"<path d='M{x},{y-13} Q{x+8},{y} {x},{y+13}' fill='none' stroke='{INK}' stroke-width='1.1'/>"
    else: d = f"<path d='M{x+4},{y-10} L{x+24},{y} L{x+4},{y+10} z' {st}/>"; end = x + 24
    if inv: d += f"<circle cx='{end+2.6}' cy='{y}' r='2.6' {st}/>"; end += 5.2
    return d, end

def gates(src):
    """gate KIND ID X Y | in NAME X Y | out NAME X Y | wire X,Y X,Y ... | dot X,Y | label X Y TEXT"""
    out, wires, xs, ys = [], [], [], []
    def P(a): return tuple(float(v) for v in a.split(','))
    for line in src.splitlines():
        t = shlex.split(line.strip())
        if not t or t[0] == '#': continue
        if t[0] == 'gate':
            x, y = float(t[2]), float(t[3]); d, e = gate(t[1], x, y); out.append(d); xs += [x, e]; ys += [y - 14, y + 14]
        elif t[0] == 'wire':
            p = [P(a) for a in t[1:]]; xs += [a[0] for a in p]; ys += [a[1] for a in p]
            wires.append(f"<path d='M{' L'.join(f'{a},{b}' for a, b in p)}' fill='none' stroke='{INK}' stroke-width='1.1'/>")
        elif t[0] == 'dot':
            for a in t[1:]:
                x, y = P(a); wires.append(f"<circle cx='{x}' cy='{y}' r='2' fill='{INK}'/>")
        elif t[0] in ('in', 'out', 'label'):
            x, y = float(t[1]), float(t[2]); anc = {'in': 'end', 'out': 'start', 'label': 'middle'}[t[0]]
            o = {'in': -4, 'out': 4, 'label': 0}[t[0]]
            out.append(rich(t[3], x + o, y + 3, 9, anchor=anc)); tw = text_w(t[3], 9.5)
            xs += [x + o - (tw if anc == 'end' else tw / 2 if anc == 'middle' else 0), x + o + (tw if anc == 'start' else tw / 2 if anc == 'middle' else 0)]
            ys += [y - 8, y + 6]
    return wrap(wires + out, min(xs) - 3, min(ys) - 3, max(xs) + 3, max(ys) + 3)

RENDER = {'blocks': blocks, 'wave': wave, 'gates': gates}
