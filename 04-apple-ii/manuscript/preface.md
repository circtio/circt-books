# Preface

At the end of the last volume we had a 6502 that does what a real one does in every cycle, and it couldn't do anything for anybody. It had no keyboard and no screen. In this volume we'll build a computer around it: the Apple II, which went on sale in 1977 and which you could plug into your own television.

The Apple II is a good machine to learn from, because it was made with so little. Steve Wozniak, who designed nearly all of it, tried to make every part do two jobs. The circuit that reads the memory to draw the picture is the same one that keeps the memory from forgetting. The colors come out of a circuit that can only make black and white. The disk drive has hardly any electronics, because a program does most of the work, and that program has to be right to the cycle. Each of these tricks looks like magic until you've built it. We'll build all of them.

What we end up with isn't a drawing of an Apple II or a program that behaves like one. It's a circuit: about a thousand lines of circt, on top of the processor that you already have. You turn it on, it looks for a disk, moves the arm, finds the bits that go past the head, puts them together into bytes and starts the program that it finds there. At the end of the book that program is a game with a ball and a bat, and we'll have written all of it.

## How the book goes

In Part I we make a picture out of a memory, and we also build a television to see it with. In Part II the processor joins in and has to share that memory with the picture. Part III is about the keyboard, and ends with a small program in ROM with which you can look around inside the machine. In Part IV there are pictures made of dots, colors, a loudspeaker and knobs. Part V is about cards that you plug in, and above all about the disk drive. In Part VI we put it all to work, and we run programs that weren't written by us.

## What you need to know

The first three volumes. You should be able to read a short program for the 6502, because we'll write a lot of them. Whenever we lean on something in particular, we'll say where it was.

New words are printed in *italics* and explained when they first appear. The labs are in `04-apple-ii/labs`, and {@setup} says how to run them. Many of them make pictures, which you'll find in a folder called `pictures`. Look at them as you go. It's half the fun.

Answers to most of the exercises are in {@answers}.

:::note | What isn't in here
The programs that Apple put into its ROMs belong to somebody, and so do the games that people sold. There's none of that in this book. We've written our own ROM, with its routines at the addresses where the Apple II has them, and drawn our own letters. If you have the original programs, Chapter 28 shows how to try them on our machine.
:::
