#!/usr/bin/env python3
"""Write the web version of the books: web.py [--check] [VOLUME ...]

Fills VOLUME/web from the same manuscript that latex.py typesets. The website circt.io shows what is in there:

  book.json   the title, the parts, and the pages in reading order with their sections and links
  *.html      one piece of HTML for each page, without a head or any styles
  images/     the pictures that the labs made

The pages hold plain elements with a few class names. The website colors the code and decides how all of it looks.
With --check nothing is written, and the answer is 1 if a web folder isn't what the manuscript would give."""
import json, os, re, shutil, sys, tempfile
import lxml.html
import build
from build import Book, HERE, ROOT, problems
from lxml.html import builder as E

SITE = 'https://github.com/circtio/circt-books/blob/main/'
LANG = {'.rb': 'ruby', '.c': 'c', '.h': 'c', '.ld': 'c', '.S': 'riscv'}
plain = lambda e: re.sub(r'\s+', ' ', e.text_content()).strip()
slugify = lambda t: re.sub(r'[^a-z0-9]+', '-', re.sub(r"[’'`]", '', t.lower())).strip('-')
folder = lambda vol: slugify(re.sub(r'^\d+-', '', vol))

def inner(e):
    """What's inside an element, as HTML."""
    h = build.esc(e.text or '') + ''.join(lxml.html.tostring(c, encoding='unicode') for c in e)
    return h.replace(' viewbox=', ' viewBox=').strip()

def swap(old, new):
    new.tail, old.tail = old.tail, None; old.getparent().replace(old, new); return new

class Web(Book):
    def __init__(s, vol):
        super().__init__(vol); s.name = vol; s.slug = folder(vol)

    def listing(s, m):
        f = os.path.join(s.labs if m['kind'] == 'lab' else s.ex, m['path']) if m['kind'] != 'src' else build.source(m['path'])
        h = super().listing(m)
        if not h: return h
        cap = re.search(r'</span>(<b>.*?)</div>', h); L = open(f, encoding='utf8').read().rstrip('\n').split('\n')
        a, b = map(int, m['rng'].split('-')) if m['rng'] else (1, len(L))
        body = L[a - 1:b]
        # inside a <<~END ... END the lines are a program for one of our processors
        inside = False
        for l in L[:a - 1]: inside = "<<~'END'" in l or (inside and not re.match(r'\s*END\b', l))
        lang = ('riscv' if s.name.startswith('06') else 'asm') if inside else LANG.get(os.path.splitext(f)[1], 'text')
        ind = min((len(l) - len(l.lstrip()) for l in body if l.strip()), default=0) if m['kind'] == 'src' else 0
        name = build.esc(m['path'])
        if m['kind'] != 'src':
            where = f'{s.name}/{"labs" if m["kind"] == "lab" else "exercises"}/{m["path"]}#L{a}' + (f'-L{b}' if b != a else '')
            name = f'<a class="file" href="{SITE}{where}">{name}</a>'
        else: name = f'<span class="file">{name}</span>'
        i = f' id="{m["label"]}"' if m['label'] else ''
        return (f'\n\n<figure class="listing"{i}><figcaption><span>{cap[1].replace("&ensp;", " ") if cap else ""}</span>{name}</figcaption>'
                f'<pre data-lang="{lang}" data-start="{a}"><code>' + build.esc('\n'.join(l[ind:] for l in body)) + '</code></pre></figure>\n\n')

    # ---- one page
    def headings(s, sec):
        out, known = [], {e.get('id') for e in sec.iter() if e.get('id')}
        for h in sec.iter('h2'):
            n = h.find('span[@class="n"]'); num = plain(n) if n is not None else ''
            title = (inner(h)[len(lxml.html.tostring(n, encoding='unicode', with_tail=False)):] if n is not None else inner(h)).strip()
            base = i = slugify(re.sub('<[^>]+>', '', title)) or 'section'; k = 2
            while i in known: i = f'{base}-{k}'; k += 1
            known.add(i); h.attrib.clear(); h.set('id', i)
            if n is not None: n.set('class', 'number'); n.tail = ' ' + (n.tail or '').lstrip()
            out.append({'id': i, 'number': num, 'title': title})
        return out

    def figure(s, f):
        svg, cap = f.find('svg'), f.find('figcaption'); b = cap.find('b')
        words = plain(cap)[len(plain(b)):].strip()
        if svg is None:
            img = f.find('img'); name = img.get('data-name'); s.images.add(name)
            wide = img.get('data-width'); img.attrib.clear()
            for k, v in (('src', f'../images/{name}'), ('alt', words), ('style', f'width:{wide}%'), ('loading', 'lazy')): img.set(k, v)
            return
        w, h = (float(svg.get(k)[:-2]) * 1.3 * 4 / 3 for k in ('width', 'height'))   # points on paper, pixels on a screen
        svg.set('width', f'{w:.0f}'); svg.set('height', f'{h:.0f}'); svg.set('role', 'img'); svg.set('aria-label', words)
        svg.attrib.pop('xmlns', None)
        for t in svg.iter('text', 'tspan'):
            if 'Code' in (t.attrib.pop('font-family', None) or ''): t.set('class', 'mono')
            t.attrib.pop('xml:space', None)

    def tidy(s, sec, page):
        for a in list(sec.iter('a')):   # places for the printed index
            if a.get('id', '').startswith('ix'): a.drop_tag()
        for f in sec.iter('figure'):
            if f.get('class') != 'listing': s.figure(f)
        for p in list(sec.iter('pre')):
            if p.get('data-lang'): continue
            c = p.find('code'); lang = (c.get('class') if c is not None else p.get('class') or '').replace('language-', '')
            text = p.text_content().rstrip('\n'); new = E.PRE(E.CODE(text)); new.set('data-lang', lang if lang in ('ruby', 'sh') else 'out')
            swap(p, new)
        for d in list(sec.iter('div')):
            c = d.get('class') or ''
            if c.startswith('tablewrap'):
                cap, tb = d.find('div'), d.find('table')
                if cap is not None:
                    d.remove(cap); cap.tag = 'caption'; cap.attrib.clear(); tb.insert(0, cap); cap.tail = None
                d.set('class', 'table-wrap')
            elif c == 'h': d.tag = 'p'; d.set('class', 'title')
            elif c == 'ex':
                n = next(x for x in d.iter('span') if x.get('class') == 'en')
                a = E.A(plain(n), href='#' + d.get('id')); a.set('class', 'exercise-number'); swap(n, a)
                if a.tail and not a.tail.startswith(' '): a.tail = ' ' + a.tail
                d.set('class', 'exercise')
        for p in sec.iter('p'):
            if p.get('class') == 'exlevel': p.tag = 'h3'; p.attrib.clear()
        for t in list(sec.iter('table')):
            if t.getparent().get('class') != 'table-wrap':
                w = E.DIV(); w.set('class', 'table-wrap'); swap(t, w); w.append(t)
            for r in t.iter('th'):
                r.set('scope', 'col')
                if not plain(r): r.tag = 'td'; r.attrib.clear()
        if page['slug'] == 'lab-files':
            for td in sec.iter('td'):
                c = td.find('code')
                if c is not None and os.path.isfile(os.path.join(s.labs, plain(c))):
                    a = E.A(href=f'{SITE}{s.name}/labs/{plain(c)}'); swap(c, a); a.append(c)

    def pages(s):
        """Take the whole book apart, one page for each chapter."""
        s.images = set(); doc = lxml.html.fromstring(s.compose()); s.parts, out, s.where = [], [], {}
        for sec in doc.iter('section'):
            c, i = sec.get('class'), sec.get('id')
            if i in ('toc', 'index'): continue
            h1 = next(sec.iter('h1'))
            if c == 'part':
                h1.drop_tree(); s.tidy(sec, {'slug': '', 'title': ''}); n = sec.find('div[@class="pn"]'); num = plain(n)[5:]; n.drop_tree()
                s.parts.append({'number': num, 'title': plain(h1), 'sec': sec}); continue
            head = sec.find('div[@class="head"]'); cn = head.find('div[@class="cn"]')
            page = {'slug': slugify(plain(h1)), 'kind': {'chapter': 'chapter', 'chapter back': 'appendix'}.get(c, 'front'),
                    'number': plain(cn).split()[-1] if cn is not None else '', 'title': inner(h1),
                    'part': len(s.parts) if c == 'chapter' else 0}
            head.drop_tree(); s.tidy(sec, page); page['sections'] = s.headings(sec); s.where[i] = page['slug']
            for e in sec.iter():
                if e is not sec and e.get('id'): s.where[e.get('id')] = (page['slug'], e.get('id'))
            page['sec'] = sec; out.append(page)
        slugs = [p['slug'] for p in out]
        for x in {x for x in slugs if slugs.count(x) > 1}: problems.append(f'{s.name}: two pages called {x}')
        return out

    # ---- links
    def link(s, sec, page, books):
        for a in sec.iter('a'):
            h = a.get('href') or ''
            if not h.startswith('#') or a.get('class') == 'exercise-number': continue
            to = s.where.get(h[1:])
            if to is None: problems.append(f'{s.name}: no place {h}'); continue
            slug, i = (to, '') if isinstance(to, str) else to
            a.set('href', '#' + i if slug == page and i else f'../{slug}/' + (f'#{i}' if i else ''))
        def address(m):
            g = m.groupdict(); g['n'] = g['n'] or g['c']; g['vol'] = g['vol'] or g['v']; vol = int(g['vol']) if g['vol'] else 0; b = books.get(vol) if vol else s
            if b is None or (vol and not g['n'] and b is s): return None
            up = '' if b is s else f'../../{b.slug}/'
            if not g['n']: return up
            p = next((p for p in b.list if p['number'] == g['n']), None)
            if p is None: problems.append(f'{s.name}: {m[0]} is mentioned and does not exist'); return None
            return (up or '../') + p['slug'] + '/' if not (b is s and p['slug'] == page) else None
        pattern = re.compile(r'Volume (?P<v>\d), Chapter (?P<c>\d+)|(?:Chapter|Appendix)[ \u00a0](?P<n>\d+|[A-D])\b(?: (?:of|in) Volume (?P<vol>\d))?|Volume (?P<only>\d)')
        for e in list(sec.iter()):
            if not isinstance(e.tag, str): continue
            for owner, kind in ((e, 'text'), (e, 'tail')):
                if kind == 'tail' and e is sec: continue
                t = getattr(owner, kind); home = owner if kind == 'text' else owner.getparent()
                if not t or ('Chapter' not in t and 'Volume' not in t and 'Appendix' not in t): continue
                if any(x.tag in ('a', 'code', 'pre', 'svg', 'h2') for x in [home, *home.iterancestors()]): continue
                at, last, new = 0, None, []
                for m in pattern.finditer(t):
                    if m['only']:
                        b = books.get(int(m['only'])); to = f'../../{b.slug}/' if b and b is not s else None
                    else: to = address(m)
                    if to is None: continue
                    before = t[at:m.start()]
                    if last is None: first = before
                    else: last.tail = before
                    last = E.A(m[0], href=to); new.append(last); at = m.end()
                if last is None: continue
                last.tail = t[at:]; setattr(owner, kind, first)
                if kind == 'text':
                    for k, a in enumerate(new): owner.insert(k, a)
                else:
                    p = owner.getparent(); k = p.index(owner)
                    for j, a in enumerate(new, 1):
                        tail = a.tail; p.insert(k + j, a); a.tail = tail

    def answers(s, sec):
        """Each number in the answers leads back to its exercise."""
        chapter = None
        for e in list(sec.iter('h2', 'strong')):
            if e.tag == 'h2': chapter = (re.search(r'Chapter (\d+)', plain(e)) or [None, None])[1]; continue
            n = re.fullmatch(r'(?:Exercise \d+\.)?(\d+)\.?', plain(e))
            if not n or not chapter: continue
            place = s.where.get(f'ex-{chapter}-{n[1]}')
            if place is None: problems.append(f'{s.name}: no exercise {chapter}.{n[1]} for its answer'); continue
            e.clear(keep_tail=True); a = E.A(f'{chapter}.{n[1]}', href=f'../{place[0]}/#{place[1]}'); a.set('class', 'exercise-ref'); e.append(a)

    def write(s, out, books):
        os.makedirs(out); summaries = dict(s.cfg['summaries'])
        for page in s.list:
            s.link(page['sec'], page['slug'], books)
            if page['slug'].startswith('answers'): s.answers(page['sec'])
            # What the contents page says about a chapter is in book.toml. The other pages give their opening,
            # as many whole sentences as fit in two lines.
            first = ' '.join(plain(p) for p in page['sec'].findall('p')[:3]) or next((plain(p) for p in page['sec'].iter('p')), ''); short = ''
            for x in re.split(r'(?<=[.?!:]) ', first):
                if short and len(short) + len(x) > (240 if len(short) < 70 else 158): break
                short = (short + ' ' + x).strip()
            if page['kind'] == 'chapter':
                page['summary'] = summaries.pop(f"ch{page['number']:0>2}", '').replace("'", '’')
                if not page['summary']: problems.append(f"{s.name}: book.toml has no summary for Chapter {page['number']}")
            else: page['summary'] = re.sub(r':$', '.', short) or 'Every program of this volume, with links to the files.'
            open(os.path.join(out, page['slug'] + '.html'), 'w').write(inner(page.pop('sec')) + '\n')
        for k in summaries: problems.append(f'{s.name}: book.toml has a summary for {k}, and there is no such chapter')
        for p in s.parts:
            sec = p.pop('sec'); s.link(sec, '', books); p['text'] = inner(sec).replace('href="../', 'href="')
        c = s.cfg; colophon = lxml.html.fromstring('<div>' + s.md.render(open(os.path.join(HERE, 'colophon.md')).read()) + '</div>')
        for e in list(colophon.iter('code')):
            if plain(e).startswith('LICENSES/'): a = E.A(href=SITE + plain(e)); swap(e, a); a.append(e)
        book = {'number': int(c['number']), 'slug': s.slug, 'title': c['title'], 'subtitle': c['subtitle'], 'pdf': c['file'],
                'source': s.name, 'edition': inner(colophon), 'parts': s.parts, 'pages': s.list}
        with open(os.path.join(out, 'book.json'), 'w') as f: json.dump(book, f, ensure_ascii=False, indent=1); f.write('\n')
        if s.images: os.makedirs(os.path.join(out, 'images'))
        for i in sorted(s.images): shutil.copyfile(os.path.join(s.vol, 'results', 'pictures', i), os.path.join(out, 'images', i))
        print(f'{s.name}/web: {len(s.list)} pages, {len(s.images)} pictures')

def content(d):
    return {os.path.relpath(os.path.join(p, f), d): open(os.path.join(p, f), 'rb').read() for p, _, fs in os.walk(d) for f in fs}

if __name__ == '__main__':
    check = '--check' in sys.argv; want = [a for a in sys.argv[1:] if a != '--check']
    books = {}
    for v in build.volumes():
        b = Web(v); b.list = b.pages(); books[int(b.cfg['number'])] = b
    stale = False
    with tempfile.TemporaryDirectory() as tmp:
        for b in books.values():
            if want and not any(b.name.startswith(w) for w in want): continue
            new, old = os.path.join(tmp, b.name), os.path.join(b.vol, 'web'); b.write(new, books)
            if check:
                if content(new) != content(old): stale = True; print(f'{b.name}/web is not up to date. Run build/web.py.')
            else: shutil.rmtree(old, ignore_errors=True); shutil.copytree(new, old)
    for p in problems: print('PROBLEM', p)
    sys.exit(1 if problems or stale else 0)
