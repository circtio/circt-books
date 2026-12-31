# Preface

In the first volume we built a machine that adds up a list of numbers. It does that job well and it can't do any other. In this volume we'll build a machine that can do almost any job, because it does what it's told by a list of instructions, and you can change the list.

A machine like that is called a processor. Most people who use processors never see inside one, and it's easy to come away with the idea that there's something mysterious in there. There isn't. You already have all the parts: an ALU, some registers, a memory, a state machine and a few multiplexers. In the first five chapters we'll put them together into a processor that obeys five kinds of instruction. It takes about eighty lines of circt.

After that the processor grows. Each chapter starts with a program that we'd like to write and can't, and adds whatever is missing. By the middle of the book it has more than twenty kinds of instruction. Then we connect it to other things: a screen, the list-adding machine from the first volume, and a memory that keeps it waiting. At the end it draws a picture on the screen, which takes nearly seven million clock cycles, and in checking how long that takes we'll find a mistake that nobody could have seen by looking at the picture.

## What you need to know

Everything in Volume 1, and nothing else. If you come across a word that you've forgotten, the index in the PDF of that book will tell you where it was explained. When we lean on something in particular, we'll say which chapter it's in.

As before, new words are printed in *italics* and explained when they first appear.

## Something to compare with

Circt comes with a finished processor called CPU8. You saw it at work in the last chapter of Volume 1. We won't use it as a part, and we won't copy it. But we'll make our processor obey the same instructions as CPU8 does. That means we can give the same program to both and compare them, one clock cycle at a time. If they ever differ, one of them is wrong, and we can find out which.

## The labs and the exercises

The labs for this volume are in the folder `02-cpu8/labs`. They use a few tools from Volume 1, in `01-digital-logic/labs`, so keep the two books' folders side by side. {@setup} says how to run them, and what else you need for Chapters 13, 20 and 21.

The exercises are arranged as before: some for a pencil, some for the computer, and some to design. Answers to most of them are in {@answers}.
