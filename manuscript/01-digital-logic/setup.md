# Setting Up

You need a 64-bit Linux system, Git, Ruby 3.3 with Bundler, Make, a C and C++17 compiler, and the development headers for Ruby and libffi. {@ch20} also needs a stable Rust toolchain with Cargo. The labs were tested with Ruby 3.3.6.

## The source checkout

Unpack the book's files, open a shell in the directory that contains `labs`, and fetch the project at the revision the book was written against.

```sh
git clone https://github.com/circtio/circt-workspace.git
cd circt-workspace
git checkout --detach 2955f0cee99118559d8b091dca342403f3cd1bb8
git submodule update --init --recursive -- packages
bundle install
export BOOK="../labs/01"
bundle exec ruby "$BOOK/01_accept.rb"
```

The last command should print the four lines shown in Section 1.4. The checkout contains a `.ruby-version` file naming 4.0.1. If you use a version manager, tell it to use 3.3.6 in this directory instead.

Always start labs from the root of the checkout, and keep the lab files together in one directory, since later ones load earlier ones.

## The native tools

{@ch20} uses the compiled simulator. Run these from the same directory. The first build takes several minutes.

```sh
bundle exec rake deps:circt
export PATH="$HOME/.local/bin:$PATH"
export LD_LIBRARY_PATH="$HOME/.local/lib:${LD_LIBRARY_PATH:-}"
firtool --version
bundle exec rake native:build native:check
```

`firtool` should report version 1.143.0. If a native lab fails to start, check that version, the two paths and the Ruby version before you suspect the circuit.

## Running several labs

The script `run.rb` starts each lab in a fresh process.

```sh
ruby ../labs/run.rb 01 --list
ruby ../labs/run.rb 01 18_page.rb
ruby ../labs/run.rb 01 --core
```

The expected output of every lab is in `labs/results/01`.
