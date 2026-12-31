# Setup

If you've done Volume 3, everything is installed already. Otherwise follow "Setting Up", the first appendix of Volume 1.

## Running a lab

```sh
cd circt-books
export BOOK="$PWD/04-apple-ii/labs"
cd ../circt-workspace
bundle exec ruby "$BOOK/05_page.rb"
```

The labs of this volume use a few files from Volume 3, among them the processor and the assembler, so the folder `03-mos-6502` has to be there too.

Pictures go into a folder called `pictures`, below the one that you're in. They're ordinary PNG files.

## The computer in stages

There are several files called `board` and several called `screen`, from `07_board.rb` to `24_board.rb` and from `05_screen.rb` to `17_screen.rb`. The number says after which chapter it looks like that. They all call the machine `AppleII` and the screen `Screen`, so you can use only one of each at a time. If you write a program of your own, use `24_board.rb`, which has everything.

## How long things take

The simulator needs about a third of a second for one picture. So an emulated second takes about twenty. Most of the labs finish in less than half a minute, and `24_read.rb`, `25_start.rb` and `28_forth.rb` take one or two minutes. At the beginning of each lab the machine is compiled, and that takes a few seconds.

## What you should see

The folder `04-apple-ii/results` has what each lab printed when we ran it, and its pictures.
