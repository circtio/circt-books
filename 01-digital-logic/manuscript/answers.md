# Answers to Selected Exercises

Try the exercise before you look here. If your answer is different, don't assume that yours is wrong until you've found out where the two part company.

Every circuit in this appendix has been run, along with its test. The files are in `01-digital-logic/exercises`. There's usually more than one good way to design a circuit, so if yours passes the same test it's as good as ours.

## Chapter 1

**1.** The new totals are 248, 17, 42, 49 and 179. **2.** 94. The true sum is 350, and the total wraps once. **3.** 1,024, so ten switches are enough for a thousand. **4.** Still 42 after the swap. If a 25 becomes 26, it's 43. **5.** There are many. For example, 42, 0, 0 and 20, 11, 11. **6.** Twice for three bytes, since 765 − 2 × 256 = 253. Ten bytes can come to 2,550, which wraps nine times.

**7.** Most people's steps add one number before finding out that there was nothing to add. Asking "are any left?" *before* reading a box puts it right.

## Chapter 2

**1.** 100 is 01100100, or `64`. 200 is 11001000, or `C8`. 255 is 11111111, or `FF`. **2.** `3C` is 00111100, or 60. `80` is 10000000, or 128. `7F` is 01111111, or 127. **3.** Bit 0 changes every time and bit 1 every second time. **4.** 10000001. In decimal, 91 + 38 = 129. **5.** 276 in nine bits and 20 in eight. They differ by 256. **6.** It doubles the number. Rubbing out the right-hand digit halves it and throws away any remainder. **7.** Ten bits, and nine bits. (256 is one more than eight bits can hold.) **8.** It's even if bit 0 is 0. It can be divided by 4 if bits 1 and 0 are both 0. **9.** 1,023.

## Chapter 3

**1.** Bytes are taken at moments 1, 3 and 5. At 2 the helper is waiting for you, and at 4 you're waiting for the helper. **2.** Eight settings, and only one gives a 1. Use one gate for two of the inputs, and a second gate for its output and the third input. **3.** A circuit whose output is always 0. **4.** 0 and 0. In this simulator, an input that nobody has set is 0. (In a real chip you couldn't rely on that.) **5.** 0 and 0, with no complaint about the spelling.

## Chapter 4

**1.** They're the same: 1, 0, 0, 0. It's another of De Morgan's laws. **2.** `(a & b & ~c) | (a & ~b & c) | (~a & b & c)`. **3.** XOR. For a third switch, XOR it with the output of the first gate. **5.** Sixteen, since each of the four rows can be 0 or 1. Two that we haven't named are "always 1" and "a copy of `a`". **6.** All four would, because the output `different` is now the wrong way round everywhere. The test stops at the first. **7.** The program stops with `key not found: :raedy`. **8.** The third row, where `valid` is 1 and `ready` is 0.

**{@ex-wait}**

@exr 04_waiting.rb 10-14

**{@ex-priority}** The second helper is served only if the first isn't asking.

@exr 04_priority.rb 10-13

## Chapter 5

**1.** 1100, 0101, 1 and 0001. **2.** `E2`. It moves every bit one place to the right, and the one that falls off comes back at the left. The other does the same in the opposite direction and gives `8B`. **3.** `24`, `BD` and `99`. **4.** `42` in all three cases: AND to keep, OR to set, XOR to change. **5.** Nine wires. With eight, 366 would arrive as 110. **6.** It passes for the 16 bytes whose lowest five bits are all the same. The first to fail is 1.

**{@ex-eq}** Invert the XOR of the two bytes, which gives a 1 wherever they agree, and AND all eight.

@exr 05_equal.rb 8-11

**{@ex-gray}** The codes, in decimal, begin 0, 1, 3, 2, 6, 7.

@exr 05_gray.rb 7-9

## Chapter 6

**2.** Seven for eight inputs, fifteen for sixteen. **3.** With `a` at 0 it's `sel & b`, an AND gate. With `b` at 1 it's `sel | a`, an OR gate. **4.** Connect the lowest two bits of the address to both. The top bit enables one decoder directly and the other through the NOT gate. **5.** `01` when `sel` is 0, and `00` when it's 1. **6.** The check on the byte, when `index` is 1. It expects 25 and gets 165.

**{@ex-big}** `first <= mux(swap, b, a)` and `second <= mux(swap, a, b)`.

**{@ex-regsel}**

@exr 06_devices.rb 10-14

## Chapter 7

**2.** `cout` is 1 when two or more of the inputs are 1. `sum` is 1 when an odd number of them are. **3.** Three from `a` (XOR, AND, OR), and two from `cin` (AND, OR). **4.** Yes. XOR and OR differ only when both inputs are 1, and that never happens here. **5.** 011 and 101, where the carry is made by the second half adder. **6.** None. *a* + *b* is the same as *b* + *a*.

**{@ex-fullsub}** The digit is the same as for adding.

@exr 07_take_away.rb 10-13

**{@ex-count}** Give six of the inputs to two full adders. Each has an output worth 1 (`sum`) and one worth 2 (`cout`). A third full adder adds the two outputs worth 1 and the seventh input. A fourth adds up the three carries, which are all worth 2. Its `sum` is worth 2 and its `cout` is worth 4.

## Chapter 8

**1.** Columns 0 and 1 make a carry, and all the others pass it on, so every carry is 1. The sum is `02` with a carry out. **2.** Any two bytes that are each other's inverse, such as `F0` and `0F`. The sum is `FF` with `cin` at 0, and `00` with a carry if it's 1. **3.** 16 and 128 units. **4.** Ten bits, since 4 × 255 = 1,020. **5.** The first and third are still right, because in both of them the carries `c4` and `c5` are the same. `11` + `19` comes out as `0A`. The test catches it. **6.** 0.

**{@ex-add3}** The first sum needs nine bits and the second ten.

@exr 08_add_three.rb 9-12

**{@ex-cla}** With gates that can have as many inputs as you like, a signal goes through three to reach `c4`: one to make `m` or `p`, an AND and an OR.

@exr 08_lookahead.rb 10-22

## Chapter 9

**1.** −100, 100, −128, −64. **2.** `FE`, `CE`, `9C`. **3.** `11`, which is 17, and `DF`, which is −33. **5.** `009C` and `FF9C`. **6.** `007F` and `FF80`. **7.** 128, the first byte whose sign bit is 1. **8.** 128, which are all the pairs where one sign bit is 1 and the other is 0.

**{@ex-abs}** For −128 it gives `80`, which is 128 if you read it as unsigned.

@exr 09_size.rb 8-13

## Chapter 10

**1.** `19` + `F7` + 1 is `11` with a carry, and `11` is 17. **2.** `80` − `01` = `7F`, with V only. `7F` + `7F` = `FE`, with V and N. `C0` + `40` = `00`, with C and Z. `05` − `05` = `00`, with Z. **3.** Z means that they were equal. C means that *a* was less. If neither is 1, *a* was greater. **4.** Z and N can't. Z and V can: try `80` + `80`. **5.** 40, because the extra 1 is missing. Adding is unharmed, and gives 43. **6.** Yes. Every one of the 49 subtractions has the wrong `cout`.

**{@ex-sat}** If the numbers overflow, they had the same sign, so the sign of either tells you which limit to use.

@exr 10_stick.rb 8-15

**{@ex-wide}** Connect the `bout` of the low part to the `bin` of the high part, as with carries. C and V come from the high part. The answer is zero only if *both* parts are, so AND the two.

## Chapter 11

**1.** `C4`, `C2`, `01`, `C3`, `C2`, `3C`, `86`, `61`, `E1`, `87`, `E1`. C is 1 for all the shifts and rotates, and 0 for the others. V is always 0. **2.** AND it with `20` and look at Z. For equality, subtract one from the other, or XOR them, and look at Z. **3.** Add the number shifted by 3 to the number shifted by 1. **4.** −4. Half of −7 is −3½, and this kind of shift always rounds *down*. **5.** Six.

**{@ex-barrel}** Each bit of the distance controls one multiplexer.

@exr 11_barrel.rb 8-12

## Chapter 12

**2.** `q` changes at every rising edge, so it goes through a whole cycle in the time that the clock goes through two. **3.** 2 + 7 + 1 = 10 nanoseconds, or 100 megahertz. **5.** The second check, just after a 1 should have been stored.

**6.** `q <= q ^ t`, in a `sequential` block.

**{@ex-edge}** Remember what the button was doing at the last edge, and compare.

@exr 12_press.rb 13-19

## Chapter 13

**1.** The last four columns of each line are

```out
00 1 0 80
80 1 1 00
00 1 0 FF
FF 1 1 00
```

**3.** The sum, `take` and the multiplexer's output come from gates and may change at any time. The total changes only at an edge, or when `rst` goes to 1. **4.** The second line. Adding `F8` and `19` gives a carry, though nobody is taking the byte. **5.** Yes, it's caught by the last part of the test, where `clear` and a byte arrive together.

**{@ex-wraps}** It's the true sum, as long as it's less than 65,536. Enable the new register with `wrap | clear`.

@exr 13_long_total.rb 28-32

**{@ex-fletcher}** The first totals are both `2A`. The second totals are `33` and `54`.

@exr 13_two_totals.rb 14-18

## Chapter 14

**1.** The wire carries 1, 0, 1, 0, 0, 1, 0, 1. The receiver holds `80`, `40`, `A0`, `50`, `28`, `94`, `4A`, `A5`. **2.** 11. **4.** `7C` and `0C`. There's one shift too many, so each byte has been halved. **5.** It passes. The test never asks for a new byte while one is waiting. A test that did would find that the waiting byte gets lost.

**{@ex-parity}** The parity bit is the XOR of all eight bits. The receiver XORs all nine, and expects 0. If two bits change, the number of ones is even again and nobody notices.

**{@ex-lfsr}** It begins `01`, `80`, `40`, `20`, `10`, `88`. If it ever held 0, the XOR would be 0 and it would stay there for ever.

@exr 14_random_bits.rb 11-13

## Chapter 15

**1.** 12 bits, and 16 bits. **2.** Only the wire to box 2 is 1. `dout` shows the old contents of box 2 before the edge, and the new byte after it. **3.** 255. **5.** The one after the edge: it expects 248 and gets 0. **6.** No, since it uses only boxes 0 to 2. Write different bytes to boxes 0 and 128, and read both back.

**{@ex-ram1k}** A decoder, enabled by `we`, sends the write to one of the four memories, and a `Mux4` picks which one to read. Both use the top two address bits. Test it with addresses that differ in just one bit, such as 0, 1, 2, 4, 8 and so on up to 512. Then a wire that's missing or connected to the wrong place will always show.

**{@ex-dualram}** You see the old contents until the edge, and the new byte afterwards.

## Chapter 16

**1.** `1A 3B 2C 3D 2E F0`. Storing the accumulator doesn't change it. **2.** `1A 2C 1B 2A 1C 2B F0`. **3.** `11 40`, then `3B`, then `F0`. The PC is 0, 2 and 3. **4.** It would carry on into the bytes that follow, and treat them as instructions, including your numbers. **5.** Any address whose bits 9 and 8 are 0 but where a higher bit is 1, such as `0400`. The test doesn't find it.

**{@ex-relpc}** Extend the signed byte to sixteen bits, add it to the PC, and use the PC's `load`.

@exr 16_back.rb 28-32

## Chapter 17

**1.** R3 ← R1 + R1, then R3 ← R3 + R2, which makes 19. **2.** R4 ← R2 AND R2, then R2 ← R3 AND R3, then R3 ← R4 AND R4. (A number ANDed with itself is unchanged.) **3.** 0. It's a way to clear a register without needing a 0 from outside. **4.** 29. The three register numbers need five bits each. **5.** 48. **6.** The first one, which looks at `x` and `y`. The additions don't notice, because the order doesn't matter when you add.

**{@ex-r0}** It's enough to change what's *read*. Whatever has been written to register 0, nobody will ever see it.

@exr 17_zero_register.rb 21-25

**{@ex-fib}** Put 0 in R1 and 1 in R0. Then take turns: R1 ← R1 + R0, and R0 ← R0 + R1. The first number that doesn't fit is 377, which comes out as 121.

## Chapter 18

**1.** B, D, C, A. **2.** Push 3, push 4, add, push 2, push 5, add, multiply. The answer is 49, and the pile is never more than three high. **3.** To push, take 1 from SP and then write. To pop, read and then add 1. When the stack is empty, SP has to be one past the end, at 8, which needs a fourth bit. **4.** 7 − SP. **5.** The check on `put` for the eighth byte. The byte is written in box 0 and SP wraps to 7, so the stack looks empty and all seven bytes are lost.

**{@ex-stack8}** Keep a four-bit count of the free boxes, which goes from 8 to 0. See `18_eight.rb`.

**{@ex-fifo}** Equal pointers could mean either. One cure is to give each pointer an extra bit at the top, which tells you whether it has been round an odd or an even number of times. If the pointers are the same in every bit, the queue is empty. If they differ only in the extra bit, it's full.

@exr 18_queue.rb 18-25

## Chapter 19

**1.**

```out
01 1 0 80 1 0
02 1 1 10 0 1
```

**2.** 1 + *n* + *p*. **3.** It misses a bad count and a count of 0. **5.** None of them gets the chance. `drive` stops with `bad count=257`.

**{@ex-stuck}** If a byte were "taken" while the machine was idle, `remaining` would go from 0 round to 511. The controller's own test, `19_control.rb`, finds it. The scanner's doesn't, because in the scanner `take` is never 1 when the machine is idle. The guard isn't needed there. It's a good idea all the same, since the controller might be used in some other machine.

**{@ex-stride}** Connect it to `inc` on the program counter, with zeros in front. A stride of 0 acts as 1, as we saw in Chapter 16. **8.** Only the accumulator.

## Chapter 20

**2.** 2*n* + 1: *n* to fill, one to start and *n* to add. **3.** The byte that the scanner is reading. `busy` tells them. **4.** `10`. The first check to complain is the one that expects `write` to be 0. **5.** When the machine is idle and `ready` is 1, the caller's writes go to the *scanner's* address, so the list ends up in the wrong place. Both tests find it.

**{@ex-grant}** `grant` is `running & ~ready`. The multiplexer chooses the caller when `grant` is 1 or the machine is idle, and the write guard allows a write in the same cases. `ready` must then be steady well before each edge, because it now decides what address the memory sees.

**{@ex-store}** A list of 256 bytes fills the page. The checksum would be written over its first byte.

## Chapter 21

**1.** `51` and `67`. **2.** 1 + 256 + 266 = 523. **3.** The very first line would catch all three. **4.** Of the three, only the one from Exercise 20.5. It's a useful warning: the big test isn't better than the small ones at *everything*, so keep them all. **5.** A machine that ignores `ready` passes if there are never any pauses. With pauses it fails at once.

## Chapter 22

**1.** About seven minutes. For 32 bits, about 58,000 years. **2.** A gate if the clock is at 0, since nothing has just been stored. If it first shows when the clock goes to 1, a register. **4.** Nine: `PageSum`, `Scanner`, `ScanControl`, `Checksum`, `Accept` and the library's RAM, program counter, adder and register.

**{@ex-equiv}** Build an eight-bit adder from two of the four-bit ones and give it all 131,072 sums. It's in `22_same.rb`.

## Chapter 23

**1.**

```out
 9 01 0002 11 0002 10 11 0
10 02 0002 11 0002 00 11 0
11 05 0003 11 000C 10 11 0
12 06 0003 11 0003 00 2A 0
```

**2.** 4*n* + 6. **3.** An instruction has only four bits for the box number, so it can reach only sixteen boxes. **4.** The address of the next byte, how many are left, and the total so far. The total can stay in the accumulator. The other two would have to be kept in the memory, or in more registers if the processor had them. **5.** 21. A store takes three.

**{@ex-cpuneg}** Load a 0 from a spare box, and subtract the three bytes: `19 4A 4B 4C 2D F0`, with 0 in box 9. The answer is `D6`. Adding up all four boxes gives 0. So whoever receives the file can just add up *everything*, including the last byte, and check for zero.
