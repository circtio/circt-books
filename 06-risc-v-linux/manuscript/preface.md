# Preface

At the end of the last volume we had a console that plays a game, and a list of what it can't do. It never sees more than 64K at once. A sum of two large numbers takes it a dozen instructions. It does one thing at a time, and if the one thing goes wrong, all you can do is switch it off.

Every computer you use in daily life has overcome all four. It has room for large programs and large numbers. It runs dozens of programs at the same time, written by people who don't know each other, and if one of them goes astray the others don't notice. There's no trick to it, or rather, there are about ten tricks, and each of them can be understood on its own. In this volume we'll build them, one after the other, until we have a machine that can run an operating system.

## How the book goes

In Part I we build a new processor from the beginning. It has wide registers and simple instructions, and it needs one tick for each of them. In Part II we make it faster by letting it work on five instructions at once, and find out what goes wrong when we do. Part III gives it a large, slow memory and shows how to make that look like a fast one. In Part IV the processor learns that some programs are in charge and others aren't. These are the circuits without which no operating system can work, and for each of them we write a small program that needs it.

Part V is what all of this has been for. We start [[xv6]], an operating system that was written at a university so that people can read it, and look over its shoulder. We'll see how it starts, how it divides the memory, how it switches between programs and how it writes a file. In the end we type a command, and follow it from the key to the answer through everything we've built.

Part VI is short. The same board starts Linux.

## What you need to know

The first five volumes. Most of all you'll need the processor of Volume 3 with its random tests, queues and pipelines from Volume 5, and interrupts. We say where something was when we lean on it.

You also need a little patience with the computer. Until now our labs finished in seconds. An operating system does tens of millions of things before it says hello, and our simulator has to work out each of them. {@setup} says how long each lab takes.

New words are printed in *italics* and explained when they first appear. The labs are in `06-risc-v-linux/labs`, and answers to most of the exercises are in {@answers}.

:::note | What isn't ours
xv6 was written by Frans Kaashoek, Robert Morris, Russ Cox and many others at MIT, and you may use and change it freely. We print a few lines of it. Linux belongs to the thousands of people who have worked on it. Neither is in this book's repository. Both come with circt, ready to run, and we only read them from there.
:::
