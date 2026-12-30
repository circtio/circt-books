# Setting Up

If you've run the labs of Volume 1, you have nearly everything already. If you haven't, follow the instructions in the appendix of that volume first.

The files for the whole series come together in `circt-books`, with a folder for each volume. Keep the folders side by side, as they came, because the labs in this volume borrow tools from the first.

In a terminal, go to the `circt-workspace` folder and say where the labs are:

```sh
export BOOK="../circt-books/02-cpu8/labs"
bundle exec ruby "$BOOK/02_path.rb"
```

It should print seven lines, the first of which is `F8 0 1 1 -> F8 0`. (If `circt-books` isn't next to `circt-workspace`, put its place where we've written `../circt-books`.)

## For Chapters 13, 20 and 21

These use the second simulator, the one from Chapter 22 of Volume 1. It needs the programs that you installed for that chapter. If you skipped it then, do it now. The last line takes several minutes.

```sh
bundle exec rake deps:circt
export PATH="$HOME/.local/bin:$PATH"
export LD_LIBRARY_PATH="$HOME/.local/lib:${LD_LIBRARY_PATH:-}"
bundle exec rake native:build native:check
```

You have to type the two `export` lines again in every new terminal.

You can read the rest of the book without it. All the other chapters use the ordinary simulator.

## How long things take

Most of the labs finish in a second or two. `13_mistakes.rb` takes about twenty seconds, because it builds seven faulty processors. `20_machine.rb` and `21_fixed.rb` take a few seconds for their seven million cycles.

## What you should see

The folder `02-cpu8/results` has what each lab printed when we ran it.
