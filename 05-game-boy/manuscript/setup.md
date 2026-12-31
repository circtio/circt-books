# Setup

If you've done Volume 4, everything is installed already. Otherwise follow "Setting Up", the first appendix of Volume 1.

## Running a lab

```sh
cd circt-books
export BOOK="$PWD/05-game-boy/labs"
cd ../circt-workspace
bundle exec ruby "$BOOK/04_map.rb"
```

The labs of this volume use a few files from Volumes 3 and 4, so the folders `03-mos-6502` and `04-apple-ii` have to be there too.

Pictures go into a folder called `pictures`, below the one that you're in. They're ordinary PNG files. The sounds go there as well, as WAV files. `32_strangers.rb` and `32_second.rb` need files that belong to circt, so you have to start them from the folder `circt-workspace`, as above.

## The console in stages

There are several files called `board` and several called `screen`. The number says after which chapter it looks like that. They all call the machine `GameBoy` and the screen `Screen`, so you can use only one of each in a program.

@table #tab-boardsA | Which board has what.
| File | What's new |
| --- | --- |
| `17_board.rb` | processor, background and window, 32K of ROM |
| `18_board.rb` | the cartridge with banks and RAM |
| `21_board.rb` | interrupts, modes, buttons |
| `24_board.rb` | objects and their copier |
| `29_board.rb` | timer, cable and sound: the complete Game Boy |
| `33_board.rb` | colors |
| `34_board.rb` | two speeds and the carrier |

If you write a program of your own, use `29_board.rb`. The shortest way is this:

```out
require_relative '29_board'
require_relative '17_console'

desk = console(<<~'END', pins: {keys: 0})
          .ORG $100
          ...
END
desk.pictures(10)
desk.save('mine')
```

For a board with colors, put `33_panel.rb` before it, and take `ColorPocket` as in `33_scene.rb`.

## How long things take

The simulator needs about a fifth of a second for one picture, so an emulated second takes twelve. At the beginning of each lab the machine is compiled, and that takes a few seconds. Most of the labs finish in less than half a minute. `30_player.rb` takes about two minutes. `32_strangers.rb` takes less than a minute for two parts of the test, and a quarter of an hour for all eleven.

## What you should see

The folder `05-game-boy/results` has what each lab printed when we ran it, and its pictures.
