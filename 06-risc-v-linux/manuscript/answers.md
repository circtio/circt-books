# Answers to Selected Exercises

Try the exercise first. Every program and circuit here has been run, and the files are in `06-risc-v-linux/exercises`. They have more in them than we can print. Those that change one of our circuits do it with `change` from Chapter 9.

## Chapter 1

**1.** 2 to the power of 32, and 262,144 banks. **2.** A turn is 500,000 instructions. The other nine have their turns in between, so it waits for nine hundredths of a second. **3.** Each runs four times. Without the fetching, `LD A,(DE)`, `ADC A,(HL)` and `LD (HL+),A` visit the memory once each, and the other three not at all.

**4.** In the memory, or nowhere. If it always begins at the same place and has finished its work when it gives the processor away, there's nothing to keep.

## Chapter 2

**1.** `addi a0, zero, 0`, `addi a0, zero, -1`, `xori a0, a0, -1` and `sltiu a0, a1, 1`.

**{@ex-carry2}** After `add a2, a0, a1` you do `sltu t0, a2, a1`. If there was a carry, the sum is smaller than what was added.

@exr 02_carry.rb 5-8 #ans-carry2 | A sum of 64 bits in four instructions.

**3.** `lui a0, 0x12345` and `addi a0, a0, 0x678`. With `fff` at the end, `addi` would add −1. So the upper part has to be one larger: `lui a0, 0x12346` and `addi a0, a0, -1`.

**4.** A store writes the lowest bits and throws the others away. There's nothing to fill up, so the sign doesn't matter. **5.** A load, an addition and a store, and maybe a `lui` for the address. It's a loss if you count once. In a loop the number stays in a register, and each round needs only one instruction.

## Chapter 3

**1.** `407302b3` and `ff010113`. **2.** `lw a0, 0(a0)`.

**{@ex-zero3}** Neither is an instruction. A memory in which nothing has been written is often full of zeros or full of ones. If a program gets lost and ends up there, it stops at once.

**{@ex-dis3}** The model's `explain` does most of the work. Of 20,000 random instructions, all come back as the same word.

@exr 03_text.rb 7-16 #ans-dis3 | What's written behind the name depends on the shape.

**5.** A `lui` puts the upper part of the address into a register, and a `jalr` jumps to it with the lower twelve bits as the distance. With `auipc` instead of `lui` it's relative to the PC.

## Chapter 4

**1.** −1 and 2047. **2.** `d` is 12, `a` is 10, `b` is 11 and `n` is 0. Afterwards there's a 12 in `a2`.

**{@ex-fib4}** The last of them is 4181.

@exr 04_fibonacci.rb 8-14 #ans-fib4 | Two registers hold the last two numbers.

**5.** No. Both would make the same mistake. The chart has to be checked against the document, and the programs from the compiler in Chapter 10 are a test, because the compiler has its own chart.

## Chapter 5

**1.** `borrow` is 0, since `a` is larger if you ignore the sign. The signs differ, so `smaller` is 1. `less` is 1 and `below` is 0. **2.** `free` is `0fffffff`, `right` begins as `0f000000`, `ones & ~free` is `f0000000`, and together they're `ff000000`.

**{@ex-shifter5}** Each round either moves or doesn't.

@exr 05_shifter.rb 14-18 #ans-shifter5 | Moving by a fixed distance is only a matter of wires.

**5.** Yes. A subtraction is an addition with all bits of `b` turned over and a carry of 1 at the beginning. It takes an exclusive or for each bit of `b`, and saves an adder.

## Chapter 6

**1.** For `sub`: `writes` and `other` are 1, `which` is 0, and the rest is 0. For `lui`: `writes`, `from_zero` and `use_imm` are 1, and `imm` is `000f4000`. **2.** `lui` can only make multiples of 4096, and 999,424 is 244 of them. The `addi` behind it adds the 576 that are missing.

**{@ex-abs6}** `80000000` gives `80000000`. It's −2,147,483,648, and the largest positive number with 32 bits is one less than what we'd need.

**5.** From the PC through the instruction memory, the decoder, the registers and the ALU to the registers again. The clock can't be faster than that, not even for instructions that need only half of it.

## Chapter 7

**1.** The lane is 2. For `sb`, the mask is 0100 and `d_out` is `c3c3c3c3`. For `sh` it's 1100 and `00c300c3`. **2.** `ffffff80`, `00000080`, `ffffff80`, `0000ff80` and `7f01ff80`.

**{@ex-copy7}** 1800 ticks byte by byte, 525 word by word. If the addresses aren't aligned, it's 1803.

@exr 07_copy.rb 7-12 #ans-copy7 | Words, as long as both addresses are aligned and four bytes are left.

**4.** Such a word lies in two rows, so it takes two visits and some multiplexers. Those who read data that somebody else has arranged are glad about it. Everybody pays, because the path from the memory gets longer for every load. **5.** For a load: `andi` for the row, `lw`, `slli` for the distance, `srl`, `andi` with 255. A store has to read the word, clear the old byte, move the new one to its place, put them together and write.

## Chapter 8

**1.** `below` is 1, because −1 is the largest number if you ignore the sign. So `truth` is 1, and `f3[0]` is 1 as well. It doesn't jump. **2.** 4 at the beginning, 1 for the first number, 5 for each of six rounds, 2 more for each of the two times that a larger one is found, 3 for the last round and 2 at the end.

**{@ex-hanoi8}** 800 bytes, 8 for each call. It takes 1106 ticks for 5050.

**{@ex-sort8}** 177 ticks for seven numbers. Two next to each other are swapped if they're in the wrong order, again and again.

**5.** A subroutine that's called by another one can come back through `t0`, and `ra` doesn't have to be saved. Compilers use it for small pieces at the beginning and the end of functions.

## Chapter 9

**{@ex-far9}** The mistake is in bit 11 of the distance, so it only shows if you jump over more than 2K.

@exr 09_far.rb 9-16 #ans-far9 | Forward, back and forward again.

**{@ex-more9}** Our three were found in the first or the third program. This one wasn't found at all: an address that loses its uppermost bit. All the boxes of our programs are near `00010000`, so nobody noticed. The C programs from Chapter 10 on live at `80000000`.

**4.** Look it up in the document. If we've misunderstood that, both are wrong in the same way. `mulhsu` in Chapter 16 is a good candidate. **5.** `jalr` jumps to a distance from a register, and that register has to hold the beginning of the program.

## Chapter 10

**1.** 6. **2.** `int length(const char *text) { int n = 0; while (text[n] != 0) n++; return n; }` **3.** The lower four bits of `30` are 0, and a digit has only four bits. So there's never a carry, and an or does the same as an addition.

**{@ex-size10}** 6171 takes 261 steps. Our processor needs 4.9 million ticks to find that out.

**6.** Something else is there, perhaps the return address of the function. You'll see it when the function returns, and that may be long after, or never.

## Chapter 11

**1.** `makes` and `passes` are 00000001 and 01111110, then 00000011 and 01111100, then 00001111 and 01110000, then 01111111 and 00000000. The sum is 10000000, or 128. **2.** There are two memories on the way, one for the instructions and one for the numbers, and each was counted as 32 gates. The other 54 gates take 5.4 ns, and with 6 ns for the memories that's 11.4. The memories are the largest part.

**{@ex-slow11}** 169 gates instead of 118. More than half of the difference to a fast adder is the carry of a single subtraction.

**5.** The one that walks. It's a third of the size, and the clock is slow enough. **6.** The clock would have to know which instruction it is before the tick begins. It's simpler to let long instructions take two ticks.

## Chapter 12

**1.** 104 and 1,000,004. For each it's 1.04 and 1.000004. **2.** Three. In the second program only `a0` is waited for, so it's three in total, and eight instructions instead of five.

**{@ex-nops12}** 1.42 ticks for each instruction that isn't a `nop`, although the programs are random. A real program uses its last result more often.

**4.** 65, 171, 132 and 71 bits, so 439. **5.** `auipc`, branches and `jal` need it to calculate, and `jal` for the way back. Later it's needed to say *where* something went wrong.

## Chapter 13

**1.** `addi a1`: `a0` from M. `add a2`: `a1` from M, `a0` from W. `sw`: `a2` from M. `addi a4`: `a3` from W, after a bubble. `add a5`: `a4` from M, and `a3` was read in D. **2.** Do the second `lw` before the `addi`. Then nobody has to wait, and it saves two ticks.

**{@ex-wait13}** `primes` takes 67,600 ticks instead of 48,200, and `sort` 114,700 instead of 86,400.

@exr 13_wait.rb 9-12 #ans-wait13 | D looks for its registers in X and in M.

**5.** Yes, with one more way for a value, from W to M. And D would have to know that it's the number that's missing and not the address.

## Chapter 14

**1.** 1000 instructions, two ticks for each of 99 jumps, and 4 at the beginning: 1202. **2.** No. A branch that jumps has thrown everything away behind it when it was in X.

**{@ex-early14}** Not much. `primes` goes from 48,200 to 48,000 ticks and `sort` from 86,400 to 84,100. Most jumps are branches, and those have to wait for X.

@exr 14_early.rb 10-14 #ans-early14 | D may turn, unless X turns in the same tick. X belongs to an older instruction.

**5.** One of the two lost ticks can be used. But then the program knows how long the pipeline is. With seven stages more is lost, and the old programs still expect exactly one instruction behind each branch.

## Chapter 15

**1.** The counter is wrong once in each round, and once more at the very beginning: 6. A single bit is wrong twice in each round, 10 in total. **2.** They have the same place in the table. Each of them throws the other one out if it jumps, and neither is ever known.

**{@ex-one15}** `primes` takes 1.115 ticks for each instruction instead of 1.089, and `sort` 1.115 instead of 1.101.

**{@ex-sizes15}** With 16 places it's 1.092 and 1.135, with 4 places 1.114 and 1.163, and with one 1.138 and 1.187. Even a single place is better than none, because most of the time is spent in one small loop.

**5.** It could look at the instruction, which has just come from the memory. `jal` and `jalr` that write `ra` are calls, and a `jalr` that jumps to `ra` is a return. Or the table remembers what kind it was.

## Chapter 16

**1.** `high` and `low` after each tick: 0011 0101, 0100 1010, 0010 0101, 0100 0010. That's 66. **2.** −3 and −1. In Ruby it's −4 and 1.

**{@ex-early16}** `matrix` takes 42,100 ticks instead of 152,400. Its numbers are small.

**{@ex-tree16}** Eight rows, and three rounds of adders. For 32 bits it would be 32 rows and five rounds.

@exr 16_tree.rb 19-24 #ans-tree16 | Two by two, until only one is left.

## Chapter 17

**1.** 5.5 ns are 182 million ticks in a second. In `primes`, an instruction leaves X in 91 of 100 ticks, so it's about 166 million instructions. **2.** An addition would take two ticks, so every instruction that needs the result of the one before would have to wait. The clock gets a fifth faster. But in most programs every second or third instruction would wait, and that costs more than it gains.

**{@ex-lost17}** Without the table, `primes` spends 29.0 percent of its time on wrong paths instead of 2.3, and `sort` 20.8 instead of 8.8. `matrix` hardly notices, because it multiplies most of the time.

**5.** Two of which the second needs the result of the first, two loads or stores, and two branches. You need the decoder and the ALU twice, and registers with four outputs and two inputs.

## Chapter 18

**1.** 112, and 22. **2.** 240 ticks, and as many instructions or more.

**{@ex-finding18}** With 1, `primes` takes 4.36 ticks for each instruction, with 20 it's 31.82.

**{@ex-fair18}** It stands still after 12 instructions. F always wants something. So when M asks, F is always first, and M never gets its turn. But F can't go on either until M is done.

**5.** M can't ask forever, because it needs new instructions, and they come from F. As soon as M has nothing left to do, F gets its turn.

## Chapter 19

**1.** `80000000`: tag `80000`, line 0, word 0. `80000ffc`: tag `80000`, line 63, word 15. `80001000`: tag `80001`, line 0, word 0. So it's the first and the third. **2.** The loop goes up to `800000d0`, which makes four lines and four misses, however often it runs. **3.** 64 times 512 + 20 + 1 bits are 34,112. 1344 of them aren't data.

**{@ex-line19}** 62,100 ticks if they're 4096 bytes apart, and 8200 if they're 4160 apart. In the first case each call throws the other function out.

**5.** Yes, and it's done. It's a guess, so it can be wrong. Then the memory was busy for nothing, and something useful may have been thrown out.

## Chapter 20

**1.** About 22 if it wasn't changed, and 44 if it was, and one or two to notice. **2.** With one way, nothing's ever there. With two, it's no better: the third list always throws out what's needed next. With four, everything's there after the first round.

**{@ex-through20}** 3857 stores, and not a single line was written back. The list of `sort` fits into the cache and stays there. Without write back, 3857 words would have gone to the large memory, each with seven ticks.

**5.** The device may read a word that has been changed in the cache only. Or it writes, and the cache still has the old one. A program could write everything back before, and forget it afterwards. In Chapter 34 our disk goes through the cache. **6.** One bit for two ways. With four there are 24 orders, so five bits.

## Chapter 21

**1.** 32M words, so 25. **2.** Nothing useful in both cases. At `10000100` there's no device, and the wires are 0. The other one looks like memory to the processor, but no chip is there.

**{@ex-leds21}** The hardware is one register and one comparison.

@exr 21_leds.rb 8-12 #ans-leds21 | The new device.

```out
   100  .......O
   700  ......O.
  1320  .....O..
  1940  ....O...
  2540  ...O....
```

**4.** In X it isn't certain yet that the instruction will really be done. A store can't be taken back.

## Chapter 22

**1.** 0, then 1 0 1 1 0 1 1 0, then 1. **2.** The middle of the stop bit is nine and a half bits after the beginning, so it's 0.285 bits too late. It goes wrong if it's half a bit, at 5.3 percent.

**{@ex-lost22}** 19 of 108 letters: `abcdefghijklmnopqoz`. The first 16 fit into the queue. After that, only now and then a letter finds a free place, whenever another one has gone out.

**{@ex-calc22}** It's a function that reads digits until something else comes, and the something else says what to do.

@exr 22_calculator.c 4-16 #ans-calc22 | Each digit makes the number ten times as large.

**5.** When the queue is empty, there's room for 16 letters. So `put` could ask once and then store 16 without asking.

## Chapter 23

**1.** With 32 bytes it's 3029 misses with 14 ticks, together 42,000. With 30 ticks for the first word: 176,000 for 64 bytes, 112,000 for 32, 88,000 for 16 and 160,000 for 4. **2.** 2.45 ticks, and 1.58. Three more hits out of a hundred, and it's a third faster.

**{@ex-turns23}** With 4096 bytes and two ways it's 6.10 percent instead of 5.65. With four ways it's 5.72 instead of 5.09. For that we save the bits that remember the order.

**5.** The list has 79 lines, and the cache has room for 64. With one way, 15 places are used by two lines each. These 30 miss each time, and the other 49 are hits. With four ways there are 16 rows, and in 15 of them five lines fight for four places. If you always throw out the one that hasn't been used for longest, it's the one that comes next, so 75 miss. It would be better to throw out any one of them.

## Chapter 24

**1.** It goes back to the `ecall`, and is there again at once, forever. **2.** The program doesn't use `t1`, and we've written both. In general the handler mustn't change anything. `mscratch` can hold the address of a place where the first register can go.

**{@ex-lazy24}** The handler puts all registers into a box, so that it can write the result to the place of any of them. Bits 7 to 11 of the instruction say which.

@exr 24_lazy.rb 33-42 #ans-lazy24 | Byte by byte, beginning with the highest. Then the result goes into the box.

**5.** It has to put `mepc` and `mcause` away before it does anything that could go wrong. **6.** The one in M is older. If X had taken its trap, the one in M would have been thrown away or would have had to be waited for.

## Chapter 25

**1.** Seven minutes. For 64 bits, 58,000 years. **2.** Read the upper half, then the lower, then the upper again. If the upper one has changed, do it once more.

**{@ex-late25}** Between 7 and 40 ticks, 23.6 on average. The longest are those in which the program is dividing. A division takes 33 ticks, and nobody interrupts it.

**5.** A pulse that comes while interrupts are switched off would be lost, unless somebody remembers it. **6.** The first, since it doesn't matter how late the handler comes. But if it's ever late by more than one `PAUSE`, the alarm is in the past, and it rings again and again until it has caught up.

## Chapter 26

**1.** `a0` holds the address of the box. As soon as it's overwritten, nothing more can be loaded. **2.** Each would write over the return addresses of the other.

**{@ex-three26}** The turns are in a list, and program 0 is in it twice.

```out
aaaaaaaaaaaa0123456789aaaaaaaaaaa************aaaaaaaaaaaa...
```

**5.** The queue has 16 places, and each of the two stores only one letter after it has found the queue empty. So there's always room, and it doesn't happen here. With 17 programs it could. **6.** It'll never run again.

## Chapter 27

**1.** `342` only in M, `180` in S and M. `c01` can be read by all three if those above allow it. **2.** `mepc`, `mcause`, `mtval` and `mstatus`. It goes on in M.

**{@ex-sleep27}** Each program has a number that says when it wants to wake up. If all are asleep, the kernel does a `wfi` and waits for the timer by itself. In our run, all 24 ticks of the kernel's clock went by like that.

@exr 27_sleep.c 34-38 #ans-sleep27 | There's work left, but not now.

**4.** The first instruction there uses `sscratch`, and in U that's a trap with cause 2. The program could read the kernel's instructions, but not do them. **5.** Every address of every load and store. That can only be done by the hardware, and it's what the next chapter is about.

## Chapter 28

**1.** 511 in the first table, 1022 in the second, and byte `ffc`. **2.** Three: the first table, and two second ones. **3.** Bits 6 and 7, A and D. The page was written.

**{@ex-list28}**

```out
00400000..00402fff -> 80020000  VR-XU
00403000..00403fff -> 80030000  VRW-U
00409000..00409fff -> 80025000  VRW-U
80000000..803fffff -> 80000000  VRWX-
```

**5.** The instructions, with R, X and U. The numbers that never change too, with R and U. **6.** The same frame in both tables, with W. They can work on something together without asking the kernel for each byte.

## Chapter 29

**1.** Three lines have to be fetched: one from each table, and the one with the word itself. **2.** 64 pages are 256K. If it takes one word from every page, it's only 64 words.

**{@ex-tlb29}** You hardly notice. `same` takes 139,600 ticks with 64 places, 141,200 with 8 and 143,100 with one. Our programs only use a handful of pages, and the tables are in the cache.

**5.** A number for each program. The TLB compares it together with the page. RISC-V has a place for it in `satp`. **6.** The cache can only answer one question in each tick. But when the walker's at work, M is waiting for it anyway.

## Chapter 30

**1.** 101 calls with 272 bytes are 27,472, so 7 pages, and 32 for the big list. The tables take 11 pages: the first one, one for the program, eight for the 32 MB and one for the stack. `map` takes them without counting. **2.** There's only one. The walker finds no second table and reports the page fault, and `map` makes both.

**{@ex-swap30}** Our kernel goes through the frames in a circle and takes the first that hasn't been used since it came by the last time. The A in the table tells. 72 pages were given out, 52 taken away and 33 brought back.

@exr 30_swap.c 78-88 #ans-swap30 | Who hasn't been used? Its page goes to the "disk", and its entry is cleared.

**5.** It can take pages away, as in the last exercise. If the disk is full too, it can only stop a program. Linux does that.

## Chapter 31

**1.** The disk, because it's the lower number. Then the serial port. **2.** That device never rings again.

**{@ex-out31}** The answer depends on the wire.

@exr 31_out.c 36-39 #ans-out31 | If the queue is empty, there's room for sixteen letters.

```out
16 ticks for a bit
  waiting       210100 ticks, the other one counted to 19552
  with a list   349700 ticks, the other one counted to 32941
160 ticks for a bit
  waiting      1066900 ticks, the other one counted to 99294
  with a list   702500 ticks, the other one counted to 104951
```

On our board a letter is out after 160 ticks, and that's quicker than an interrupt. So it gets worse. If the wire is ten times as slow, which is still faster than a real one, the letters are out in two thirds of the time, and the other program has got further as well.

## Chapter 32

**1.** 2. One of the two adds last, and it has already added once before, so it can't find a 0 any more. **2.** `lr.w t0, (a0)`, `addi t0, t0, 1`, `sc.w t1, t0, (a0)`, and back to the beginning if `t1` isn't 0.

**{@ex-give32}** 505,700 ticks instead of 740,100. Without it, a program that finds the lock taken goes on asking for the whole of its turn, and nobody could give the lock back meanwhile.

**5.** Both wait forever. It can't happen if everybody takes the locks in the same order. **6.** It's enough if there's only one processor and it doesn't take long. A second processor doesn't care about the interrupts of the first.

## Chapter 33

**1.** `li a0, 0`. **2.** Two words and two lines, because `80000040` is where the next line begins.

**{@ex-count33}** 62.7 percent of 685,344 instructions are short. The kernel's instructions take 1838 KB, and without the short ones it would be 2677. The most common are `lw`, `sw`, `add`, `mv` and `li`.

**5.** F has become a good deal more complicated, and a page fault can now happen in the middle of an instruction. Everybody profits whose cache for instructions is too small.

## Chapter 34

**1.** It reads ten words to find out what it's supposed to do. Then it writes 128 with the data, one byte for the answer and three words into the table of what's done. **2.** 0, 7 and 0.

**{@ex-two34}** It does both, in the order in which they are in the table of orders. It goes on until its own count is the same as the program's.

@exr 34_two.c 52-56 #ans-two34 | Two orders, and one ring.

**5.** It has to look up the physical address, as the walker does. If the data goes over the end of a page, the next page may be somewhere else entirely. Then it takes two pieces, each with its own address.

## Chapter 35

**1.** About 130 times as long, so 480 million ticks, or ten seconds. **2.** 0.77. That's 1.3 ticks for each instruction, so nearly everything that was needed was in the caches.

**{@ex-first35}** The processor says in which mode it is, and the list of functions says where the handlers begin.

```out
S from tick 327, U from tick 5628675, $ at 24174000
traps from the kernel: 33, from programs: 31
```

M is needed for 327 ticks only. The first program has to wait for the 3.6 million ticks in which the memory is filled, and for the devices. The traps from the programs are system calls. The 33 from the kernel fit with what we'll see later: 29 blocks have come from the disk by then, and the timer rings every five million ticks, so four times.

**5.** Zero often looks like a good number: an empty list, a count that hasn't begun. A program with such a mistake may work for years. With ones it goes wrong at once.

## Chapter 36

**1.** Six. It's the first table, and one second table each for `02000000`, `0c000000`, `10000000` and `80000000`, and one for the stacks and the last page together. **2.** Nine: six pages, the first table and two second ones. It shares only the trampoline.

**{@ex-free36}** The lab reads the list once. After that it counts who calls `kalloc`, which takes a page, and `kfree`, which gives one back, because while something is going on, a part of the list is only in the cache.

```out
the shell waits: 132 pages are free
cat has started: 23 taken, 15 given back, 124 are free
cat is finished: 0 taken, 6 given back, 130 are free
```

Two pages are missing in the end. We hadn't expected that and went to look. The function that gives back the tables goes through 512 entries in each of them, and ours have 1024. xv6 was first written for processors with 64 bits, where a table has 512, and in the version for 32 bits this place was overlooked. The second table with the trampoline belongs to entry 1023, so it's never found. One is lost when `exec` throws away the old memory, and one when `cat` ends. With only 1 MB, there would be no room left for a new program after some fifty commands.

**4.** No. When `satp` changes, the PC stays the same. The next instruction has to be at the same address in the new table. **5.** The parent does it, in `wait`. A process can't give back the stack that it's standing on.

## Chapter 37

**2.** They'd both do the same, and nobody would call `exec`.

**{@ex-most37}** `write` is the most frequent, once for each letter. But it's not the slowest.

```out
    1  wait    22272 thousand ticks
   20  open    11369 thousand ticks
   67  read     4890 thousand ticks
  480  write    1863 thousand ticks
   20  fstat     763 thousand ticks
   20  close     763 thousand ticks
```

`wait` is the shell, which waits for all the others. Half of the time goes into opening files. Chapter 40 explains why.

**5.** Give both the same frames without the right to write, and copy a page only when somebody writes. **6.** `wfi`. The processor stops until something happens.

## Chapter 38

**1.** 268 blocks, or 274,432 bytes. **2.** The new blocks are there, but the list is empty, so xv6 ignores them, and the disk is as it was before. If the power fails in step 4, the list is either cleared or not. If it isn't, everything is copied once more.

**{@ex-pull38}** We stopped after a certain number of blocks had been written, and asked for `cat new` on the new computer.

| Blocks written | What's there |
| --- | --- |
| 2, 3 | `cat: cannot open new` |
| 4, 7, 9 | the file, and nothing in it |
| 14 | `hello`, but without the new line |

The fourth block is the list of the first transaction, and with it the file exists, although nothing has been written to its place yet. The twelfth is the list of the second one, with the word. The new line would have been the third. There's never half a file, or a file that points at blocks of another.

@exr 38_plug.rb 22-28 #ans-pull38 | Counting the blocks. Each time something has been read or written, `count` goes up.

**{@ex-image38}** Each entry has 64 bytes: four short numbers, the length and 13 block numbers.

@exr 38_image.rb 12-16 #ans-image38 | A file's contents, from the numbers of its blocks.

**5.** That everything before must be on the disk before anything after it is written. Real disks have such an order, and operating systems use it.

## Chapter 39

**1.** For example like this. The numbers are rounded, and they come from the listings in this chapter and from the one in Chapter 37.

| | Thousand ticks |
| --- | --- |
| reading the line | 90 |
| `fork` | 290 |
| `sbrk`, a little memory for the copy | 235 |
| `exec` | 1900 |
| `echo` itself | 10 |
| cleaning up, until the dollar sign is there | 200 |

**2.** In the shift register of the serial port, in its queue, in a register of the processor, and in the kernel's buffer for the terminal. From there it goes to the shell's memory, and with `fork` into the memory of the copy. `exec` puts it on the stack of `echo`. `write` brings it back into the kernel, and then it's in the queue for sending and in the other shift register. On the way it's also been in the cache many times.

**{@ex-again39}**

```out
2721 thousand ticks, 4 blocks from the disk
1941 thousand ticks, 0 blocks from the disk
2014 thousand ticks, 0 blocks from the disk
```

The four blocks of `echo` are still among the thirty that the kernel keeps, so the disk isn't needed any more. And the kernel's own instructions and numbers are in the caches from the first time.

**5.** The copy of the shell's memory is thrown away in `exec` right after it's been made. If the kernel had a call that starts a new program directly, most of `fork` could go. The pages needn't be filled with ones when they're given back, either.

## Chapter 40

**1.** 15.5 of 100 parts are saved, so it's 1.18 times as fast. **2.** 1.33 times. And with a thousand times, not quite 2. **3.** 3900 ticks for each letter, and 8 percent of the whole.

**{@ex-boot40}** The locks come first here too, and `memset`, which fills the free pages one after another.

```out
24240 thousand ticks
  24.5%  mycpu
  22.0%  memset
  18.3%  push_off
  12.1%  pop_off
   7.7%  holding
   5.7%  acquire
   3.7%  release
   2.0%  wakeup
```

**{@ex-ret40}** We looked at 400,000 ticks in the middle of `ls`.

```out
300284 instructions in 400000 ticks, 14950 rets, 13566 guessed wrong
```

One instruction in twenty is a `ret`, and nine guesses out of ten are wrong. The small functions for the locks are called from a different place each time, so the last place is nearly always the wrong one. A wrong guess costs two ticks, so with a perfect one we'd save 27,000 ticks, or 7 percent.

**6.** Many answers are possible. `mycpu` takes the most time, and all it does is to work out an address from the number of the processor. If one of the registers held this address all the time, `mycpu` wouldn't be needed. That doesn't even take a new instruction, only an agreement.

## Chapter 41

**1.** Look at the numbers in pairs. Number 1 is the processor's own collector of interrupts, and there the timer rings with 7. The 3 is a second interrupt that a program can cause by itself. Linux expects it in the list, although we don't have it. **2.** While it's being changed in two steps, there would be a moment with the new lower half and the old upper one, and it might ring.

**{@ex-print41}** In front of the text there are the numbers 3, for a property, 9, for its length with the zero at the end, and `1b`, the place where the name `compatible` stands in the list of names.

**{@ex-nomul41}** 200 multiplications take 12,700 ticks with the circuit, 22,700 with a subroutine and 53,900 with a firmware that pretends. Being called away and coming back costs more than the multiplication.

@exr 41_multiply.c 28-32 #ans-nomul41 | The numbers come from the box, and the result goes back there.

## Chapter 42

**1.** 1.8 seconds.

**{@ex-commands42}** Two of the files say something about our board.

```out
/ # cat /proc/cpuinfo
processor       : 0
hart            : 0
isa             : rv32
mmu             : sv32
mvendorid       : 0x0
marchid         : 0x0
mimpid          : 0x0
hart isa        : rv32

/ # cat /proc/interrupts
           CPU0       
  1:         48 SiFive PLIC  10 Edge      ttyS0
  5:        477 RISC-V INTC   5 Edge      riscv-timer
```

`sv32` is the name of the tables with two levels. The three zeros are the maker, the kind and the version of the processor. Linux asks the firmware for them, and ours knows nothing about it. In the second file you see the serial port with its number 10 at the PLIC, and the timer. Its interrupt is number 5, the one for S, since the firmware passes it on. The counts depend on what you've typed before.

**{@ex-profile42}** It goes into many small things.

```out
   4.3%  blake2s_compress_generic
   3.9%  kernfs_name_hash
   3.8%  _parse_integer_limit
   3.6%  __pi_memset
   2.4%  __pi_memcpy
   1.6%  kernfs_root
```

The first one stirs the numbers from which Linux makes its random numbers. Those with `kernfs` belong to the files in `/sys`, where there's one for nearly everything the kernel knows. No function stands out as the locks did in xv6, so there's no single place where a change to the processor would help much.
