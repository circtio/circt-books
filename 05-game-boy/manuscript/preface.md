# Preface

The Apple II could draw a picture, but it couldn't do much with it. When we wrote a game for it in the last volume, the ball was small and the bat was a line, and there were good reasons for that. Whatever moves has to be drawn in the new place and wiped away in the old one, by the processor, byte by byte.

In 1989 a machine came out that you could put into your coat pocket. It ran on four batteries, its processor wasn't any quicker than the one in an Apple II, and it had no more memory for pictures. And on it, figures ran through landscapes that rolled by without a jerk, with music playing. This was the Game Boy, and over a hundred million of them were sold. How did it do that?

It did it with circuits that take the work away from the processor. There's one that puts together a picture from small pieces, sixty times in a second, and can begin anywhere on a map that's larger than the screen. Another one lays forty small figures on top of it. There are four that make sounds, and go on making them while the program does something else. And there's one that copies memory. The processor only tells them what to do, and then it goes to sleep, because every bit of work costs power. In this volume we'll build all of them, and the processor too.

## How the book goes

In Part I we make pictures out of small squares, slide them about and lay one over the other. In Part II we build a new processor. It's a relative of a family that we haven't met, and we'll build it in another way than the 6502. Part III puts the two together, with a boot ROM, a cartridge, interrupts and buttons. In Part IV the figures come in that move in front of everything else. Part V is about time and sound. In Part VI we write a game, let programs of other people judge our machine, and give it colors.

At the end you have a circuit that starts from nothing when the power comes on, reads a cartridge and plays. It's a little under two thousand lines, and you'll have seen every important one.

## What you need to know

The first four volumes. From Volume 3 we use the assembler and the idea of comparing a circuit with a model in Ruby, and from Volume 4 nearly everything about pictures. As before, we say where something was when we lean on it.

New words are printed in *italics* and explained when they first appear. The labs are in `05-game-boy/labs`, and {@setup} says how to run them. Most of them leave a picture in the folder `pictures`, and a few leave a sound.

Answers to most of the exercises are in {@answers}.

:::note | What isn't in here
The program in the original boot ROM and the games on the cartridges belong to the people who made them. There's none of that in this book. We've written our own boot program and our own game, and drawn our own figures. Other people have written programs that test such a machine in every detail, and in Chapter 32 we'll run one of them.
:::
