# Setting Up

If you've run the labs of the first two volumes, you have everything already. If you haven't, follow the instructions in the appendix of Volume 1 first.

The files for the whole series come together in `circt-books`, with a folder for each volume. Keep the folders side by side, as they came, because the labs in this volume borrow tools from the first.

In a terminal, go to the `circt-workspace` folder and say where the labs are:

```sh
export BOOK="../circt-books/03-mos-6502/labs"
bundle exec ruby "$BOOK/01_meet.rb"
```

It should print eight lines, and the last is `box 000D holds 42, after 19 cycles`. (If `circt-books` isn't next to `circt-workspace`, put its place where we've written `../circt-books`.)

## From Chapter 8 onwards

Nearly every lab after Chapter 7 uses the second simulator, the one from Chapter 22 of Volume 1. If you skipped it then, do it now. The last line takes several minutes.

```sh
bundle exec rake deps:circt
export PATH="$HOME/.local/bin:$PATH"
export LD_LIBRARY_PATH="$HOME/.local/lib:${LD_LIBRARY_PATH:-}"
bundle exec rake native:build native:check
```

You have to type the two `export` lines again in every new terminal.

## The processor in stages

There are twelve files with a processor in them, from `10_cpu.rb` to `23_cpu.rb`. The number says after which chapter it looks like that. They all call it `CPU6502`, so you can only use one of them at a time.

To compare one of them with the model, give the number of the chapter:

```sh
bundle exec ruby "$BOOK/10_random.rb" 15
```

## How long things take

Most of the labs finish in a few seconds. `08_sweep.rb` takes about a minute, and `21_mistakes.rb` and `21_everything.rb` take ten or twenty seconds each.

## What you should see

The folder `03-mos-6502/results` has what each lab printed when we ran it. `22_second.rb` compares our processor with one that comes with circt, so if that one is improved, you'll see fewer lines than we did.
