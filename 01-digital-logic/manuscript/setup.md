# Setting Up

You need this appendix before you run the first program in Chapter 3. If you've never typed a command into a computer before, find someone who has and ask them to sit with you for the first half hour. Nothing here is difficult, but it's fussy.

## What you need

The programs in this book run on Linux. If your computer runs Windows, you can install Linux inside it; look for "Windows Subsystem for Linux". You'll type commands into a *terminal*, a window that carries out one line at a time when you press Enter.

You need these pieces of software, which your Linux system can install for you:

* Git, which fetches the project's files;
* Ruby, version 3.3, and Bundler, which comes with it;
* Make, and a compiler for the languages C and C++, which are used to build some of the parts;
* the development files for Ruby and for a library called libffi.

The labs were tested with Ruby 3.3.6.

## Fetching the project

There are two projects to fetch: `circt-books`, which has the files that go with this book, and `circt-workspace`, which has circt itself. In a terminal, type these lines one at a time.

```sh
git clone https://github.com/circtio/circt-books.git
git clone https://github.com/circtio/circt-workspace.git
cd circt-workspace
git checkout --detach 2955f0cee99118559d8b091dca342403f3cd1bb8
git submodule update --init --recursive -- packages
bundle install
```

The first two lines make copies of the two projects, side by side, and the third goes into the folder of the second one. The long number in the fourth picks out the exact version that this book was written for. The last two fetch the other things it needs.

Now tell the terminal where the book's labs are:

```sh
export BOOK="../circt-books/01-digital-logic/labs"
```

From here on, wherever you type `$BOOK`, the terminal will put in that folder's name. You have to do this again each time you open a new terminal. Then try the first lab.

```sh
bundle exec ruby "$BOOK/03_first.rb"
```

It should print a 1 and then a 0.

Always run the labs from inside the `circt-workspace` folder, and keep all the lab files together, because later ones borrow from earlier ones. If you get a complaint about the version of Ruby, look for a file called `.ruby-version` in the project. It names a newer version, and you may have to tell your system to use 3.3.6 here.

## Changing a lab

Many exercises ask you to change a lab. Make a copy first, in the same folder, and change the copy. Any plain text editor will do.

## For Chapter 22

The labs in Chapter 22 need a few more programs, including a compiler for a language called Rust. Install Rust, and then type these lines in the `circt-workspace` folder. The last one takes several minutes.

```sh
bundle exec rake deps:circt
export PATH="$HOME/.local/bin:$PATH"
export LD_LIBRARY_PATH="$HOME/.local/lib:${LD_LIBRARY_PATH:-}"
bundle exec rake native:build native:check
```

If a lab from Chapter 22 won't start, check that you've typed the two `export` lines in this terminal before you suspect the circuit.

## What you should see

The folder `01-digital-logic/results` has what each lab printed when we ran it, so you can compare.
