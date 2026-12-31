# Hardware Systems with circt-rb

Six books that teach digital logic design from nothing, with [circt](https://github.com/circtio/circt-workspace) as the language.
They're meant to be read in order. Each uses only what the earlier ones have taught.

| Volume | The reader builds |
| --- | --- |
| [1 Building Digital Logic](01-digital-logic) | a machine that adds up a list |
| [2 From Digital Logic to an 8-bit CPU](02-cpu8) | a processor that draws a picture |
| [3 From an 8-bit CPU to the MOS 6502](03-mos-6502) | a 6502 |
| [4 From the 6502 to an Apple II](04-apple-ii) | the computer around it |
| [5 From the Apple II to a Game Boy](05-game-boy) | a console |
| [6 From the Game Boy to Linux on RISC-V](06-risc-v-linux) | a computer that runs xv6, and at the end Linux |

## What's in a book's folder

- `CIRCT-….pdf`, the book.
- `latex/`, its LaTeX source.
- `manuscript/`, the text that the LaTeX is written from.
- `labs/`, the programs printed in the book, and `results/`, what they print when they're run.
- `web/`, the book as web pages, for [circt.io](https://circt.io/books/).
- `exercises/`, the programs in the answers.
- `trace_42.vcd`, a waveform from `labs/trace_42.rb` (not in volumes 4 to 6).
- `original/`, the PDF of the first edition.

There is no LaTeX for the original editions, which were made with another program.
The labs of volume 6 also need `clang` and `lld`, because it has programs in C.

## Making the PDFs

You need Python 3.11 with `markdown-it-py` and `lxml`, a TeX Live with XeLaTeX, `latexmk` and the Source fonts, and a checkout of
`circt-workspace`, because a few listings are quoted from it.

```sh
export CIRCT_WORKSPACE=../circt-workspace
build/make.sh 02
```

That checks that nothing is used before it's taught, writes `02-cpu8/latex` from `02-cpu8/manuscript`, and compiles it.
To change a book, change the manuscript: `latex/` is written afresh each time. To compile the LaTeX as it stands, run `latexmk` in that folder.

## The web version

`build/web.py` writes the same manuscript as HTML. `web/book.json` has the title, the parts and a list of the pages in order, and there's one
file for each page, without a header or styles: those belong to the site that shows it. Drawings are SVG, and code is plain text with its language named.
It needs neither TeX nor fonts, and takes a second or two for all six.
The contents page of the site shows one line about each chapter. It comes from `[summaries]` in `manuscript/book.toml`, and should name what the chapter teaches in plain words.

```sh
python3 build/web.py            # all of them, or name a volume: 02
python3 build/web.py --check    # fails if web/ is older than the manuscript
```

`web/` is committed, so after changing a manuscript run it and commit both. The site, `circt-io`, shows the revision named in its `site/books.rev`.

## Running the labs

The appendix "Setting Up" in Volume 1 explains it from the beginning. In short, from the root of `circt-workspace`:

```sh
ruby ../circt-books/run.rb 02 --list
ruby ../circt-books/run.rb 02 05_cpu.rb
```

`STYLE.md` says how the books are written, and `SERIES.md` what each volume hands to the next.
Code quoted from circt is under the MIT license in `LICENSES/circt-MIT.txt`. A few lines of xv6 are quoted in volume 6, under its MIT license in `LICENSES/xv6-MIT.txt`.
