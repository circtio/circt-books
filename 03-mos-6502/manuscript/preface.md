# Preface

The processor in the second volume was our own. We chose its instructions, partly by copying CPU8 and partly by adding whatever we happened to need, and if something was awkward we could change it. In this volume we'll build one that we aren't allowed to change.

It's called the 6502. A small company named MOS Technology began to sell it in 1975, for 25 dollars, when other processors cost ten times as much. It went into the Apple II, and close relatives of it went into the Commodore 64, the Atari home computers and the first Nintendo console. People wrote thousands of programs for it. Those programs exist, they expect certain things to happen, and our processor will be right if they can't tell that it isn't the original.

That changes the work. When we're designing something of our own, a question such as "what should happen if the address runs off the end of the page?" has whatever answer we like. Here it has one answer, which somebody settled in 1975, sometimes on purpose and sometimes not, and we have to find out what it is.

It also makes a better processor. At the end of the last volume we made a list of five things that hurt: only one register, no way to keep a carry, no easy way through a list, subroutines that worked in one page only, and no way for a device to ask for attention. The 6502 has an answer to each of them, and each answer gets a few chapters here.

## How the book goes

The first part is done on paper and in Ruby. You'll learn to read and write programs for the 6502, and we'll make a small model of it that carries them out. Part II is about arithmetic: carries, comparisons, multiplying, and sums in tens. By the end of it we have the 6502's ALU. In Part III we build the processor around that, one group of instructions at a time, and check each stage against the model on every wire in every clock cycle. Part IV adds the stack and interrupts. Part V asks whether what we've made is a 6502, and looks for ways to show that it isn't. In Part VI it goes to work on a board with a memory, a timer and a screen, and at the end it runs a large program that was written in the late 1970s by people who'd never heard of us.

## What you need to know

The first two volumes, and nothing else. Whenever we lean on something in particular, we'll say which chapter it's in.

New words are printed in *italics* and explained when they first appear, as before. The labs are in `03-mos-6502/labs`, and {@setup} says how to run them. Most of the chapters from 8 onwards use the second simulator, from Chapter 22 of Volume 1, because a processor has to be tried for a great many cycles.

Answers to most of the exercises are in {@answers}.
