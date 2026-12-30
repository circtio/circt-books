# Preface

This is a book about building hardware, starting from a single gate. By the end of it you will have a circuit that walks through a page of memory, adds up the bytes it finds there, copes with a memory that sometimes isn't ready, and tells its caller when it has finished. In the last chapter you will watch a small processor compute the same sum in software, one instruction at a time, and you will recognise every part of the processor that does it.

The running example is a checksum. It's a modest thing to compute, which is what makes it good for teaching. One byte at a time, add the new byte to a total, and throw away anything that doesn't fit in eight bits. A programmer writes this in one line. A hardware designer has to decide where the total lives, when it is allowed to change, who gets to talk to the memory, and how anybody finds out that the answer is ready. Those four decisions turn up again in every machine in this series, from an eight-bit CPU to a RISC-V system that boots Linux.

## Who this is for

You should be able to read a short program and be comfortable with a command line. The hardware is described in Ruby, but you need very little of the language: classes, method calls, arrays and the occasional loop. You needn't have seen a truth table, a flip-flop or a hexadecimal number. If you have, Chapters 2 to 4 will go quickly.

## How the book works

Each chapter builds something, and each something is used later. The adder from Chapter 7 is inside the checksum in Chapter 11, which is inside the scanner in Chapter 17, which is wired to a memory in Chapter 18. If you skip a chapter, skim its listings before going on.

The code in the listings is taken from complete files that come with the book, in the `labs/01` directory. The line numbers beside a listing are the line numbers in the file. Run each lab when you reach it. They nearly all finish in under a second, and changing one and watching it fail is a better teacher than anything written about it. {@setup} explains how to install the tools. You can read as far as Chapter 19 with nothing but Ruby; Chapter 20 needs the compiled simulator.

Every chapter ends with exercises in three groups. The first group can be done with a pencil. The second asks you to change a lab or predict what it will do. The third asks for a design of your own, and some of those will take an evening. Answers to about two thirds of them are in {@answers}, and where an answer is a circuit, the circuit is in `exercises/01` and has been run.

## Conventions

Signal names, file names and code are set in `this face`. Binary and hexadecimal values usually appear without a prefix when the context makes the base plain: a byte written `F8` is hexadecimal, and a bus written `11111000` is binary. Where there is room for doubt the text says which it is. A new term is in *italics* where it is defined, and the index points back to that page.

Bits are numbered from zero, starting at the least significant end. "High" and 1 mean the same thing, as do "low" and 0. When a table shows a value "before the edge" or "after the edge", it means the rising edge of the clock, which won't matter until Chapter 10 and will matter constantly after that.
