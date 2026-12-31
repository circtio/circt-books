# Setup

If you've done Volume 5, nearly everything is installed already. Otherwise follow "Setting Up", the first appendix of Volume 1. From Chapter 10 on you also need the C compiler `clang` and the linker `lld`. On Debian or Ubuntu, this is enough:

```sh
sudo apt-get install clang lld
```

Any version that knows `--target=riscv32` will do. Another version may translate a little differently, and then the numbers of ticks aren't quite the same as ours.

## Running a lab

```sh
cd circt-books
export BOOK="$PWD/06-risc-v-linux/labs"
export CIRCT_WORKSPACE="$PWD/../circt-workspace"
cd ../circt-workspace
bundle exec ruby "$BOOK/12_run.rb"
```

The labs of this volume use a few files from Volumes 3 and 5, so the folders `03-mos-6502` and `05-game-boy` have to be there too. The C programs are in `labs/programs`, and `10_c.rb` translates them when they're needed.

The kernels aren't in our repository. They belong to circt, in the folder `examples/riscv/software/bin` of `circt-workspace`: the file with xv6, its disk, Linux and the files for it. The labs find them with `CIRCT_WORKSPACE`. xv6 is free software under the MIT license, and Linux is under the GPL.

## The machine in stages

There are many files called `core`, `decoder` or `board`. The number says after which chapter it looks like that. They all call the processor `Core` and the machine `Board`, so you can use only one of each in a program.

@table #tab-boardsA | Which file has what.
| File | What's new |
| --- | --- |
| `06_cpu.rb` to `08_cpu.rb` | one instruction in each tick |
| `12_core.rb` to `16_core.rb` | five stages: forwarding, jumps, guesses, multiplying |
| `18_board.rb` | the large memory |
| `19_board.rb`, `20_board.rb` | the caches |
| `21_board.rb`, `22_board.rb` | devices and the serial port |
| `24_board.rb`, `25_board.rb` | traps, the timer and interrupts |
| `27_board.rb` | three modes |
| `29_board.rb` | tables, TLB and walker |
| `31_board.rb` | the collector for interrupts |
| `32_board.rb`, `33_board.rb` | atomic and short instructions |
| `34_board.rb` | the disk: the complete machine |

If you write a program of your own, use `34_board.rb` with `34_desk.rb`. `34_run.rb` shows how. It's a short file.

## How long things take

At the beginning of each lab the machine is compiled, and that takes a few seconds. After that, the complete machine does somewhere between ten and a hundred thousand ticks in a second, depending on how closely the lab looks. So the labs up to Chapter 34 take less than two minutes each, and most of them much less.

xv6 needs one or two minutes until its shell waits for you. `35_run.rb` to `40_profile.rb` take between two and ten minutes. In `40_count.rb` each tick is looked at, so it takes longer than that. `42_run.rb` starts Linux, which takes about a quarter of an hour. `35_xv6.rb` fills all of the memory as xv6 was written to do, and that's the better part of an hour.

## What you should see

The folder `06-risc-v-linux/results` has what each lab printed when we ran it.
