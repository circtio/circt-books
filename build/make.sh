#!/bin/sh
# Check the teaching order, write the LaTeX and make the PDF of one volume: build/make.sh 02
set -e
cd "$(dirname "$0")/.."
python3 build/continuity.py "$1"
python3 build/latex.py "$1"
vol=$(echo "$1"-*)
cd "$vol/latex"
latexmk -interaction=nonstopmode -halt-on-error > latexmk.out 2>&1 || { grep -A5 '^!' ./*.log; exit 1; }
grep -E 'Missing character|undefined|multiply defined|^Overfull .hbox' ./CIRCT-*.log || true
cp CIRCT-*.pdf ..
latexmk -c > /dev/null 2>&1
rm -f latexmk.out CIRCT-*.pdf ./*.xdv
ls ../*.pdf
