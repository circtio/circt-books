# Answers to Selected Exercises

As before, try the exercise first. Every program and circuit here has been run, and the files are in `02-cpu8/exercises`.

Many of the exercises ask you to change a processor. The answers do that with a small tool called `change.rb`, in the same folder. It takes one of the lab files, swaps a few pieces of text for others, and gives you the new processor. So the listings below often show pairs of lines: the old text, and the new text to put in its place.

## Chapter 1

**1.** 10, after 19 instructions. **2.** With 0 in box 10, line 1 sends you straight to the end, after three instructions, and box 11 still holds 0. With 0 in box 12 you go round as often as box 10 says, adding 0 each time. **3.** 8*n* + 3. That's 27 for 3 and 803 for 100. **4.** It works, and does one more instruction in every round. But it's safer, since line 0 always puts the right number in your total before the question is asked. **5.** 400 − 256 = 144. **6.** `1A 89 1B 3C 2B 1A 4D 2A B1 F0`.

**{@ex-same}** Subtract one from the other, and jump if it's zero. Box 13 holds a 1 and box 14 a 0, for want of a better way to get them.

@exr 06_same.rb 3-4

In words: load 10, subtract 11, go to 5 if zero, load the 0, go to 6, load the 1, store in 12, stop.

**{@ex-divide}** Take away 7, add 1 to box 12, and go back until nothing is left.

@exr 06_same.rb 11-12

**9.** 20 goes 13, 6, and then below zero to 255, without ever having been 0. It does stop, by chance: it comes to 0 after 76 subtractions, and says that 20 ÷ 7 is 76. If box 11 held 8, it would never stop.

## Chapter 2

**1.** `sum` is `00`, `result` is `00`, and afterwards `acc` is `00` and `z` is 1. **2.** Only the last. In every other row that writes, `sum` and `result` are both zero or both not zero. That's why the row is there. **3.** Load 0, or subtract the number that `acc` holds already. **4.** The last, for the reason in Exercise 2. **5.** The third, which expects `11` and gets `2A`.

**{@ex-second}** You need a second register, a write signal for each, and a multiplexer in front of the ALU's `a` to choose which one to use. One `z` is enough if it always describes the last result. If you want a jump to be able to ask about either, you need two, and the jump has to say which.

## Chapter 3

**1.** `12` sets `loads` and `reads`, with box 2. `2F` sets `stores`, with box 15. `F1` sets nothing yet. `35` sets `reads`, with box 5. **2.** 191. **3.** `loads | (~c3 & ~c2 & c1 & c0) | (~c3 & c2 & ~c1 & ~c0)`, calling the bits of `code` `c3` to `c0`. **4.** `1A` looks right, but the count of loads is 128. The four bits of `code` have been connected to one wire, which takes the lowest of them. So every odd opcode is a load. **5.** It prints a 0 for `job` in the line for `4C`, but there's no complaint. The lab never checks `job`. It ought to.

**{@ex-onehot}** Not quite. The decoder has five outputs and the opcode has only four bits. But one gate is enough. Give each of `reads`, `stores` and `job` a bit of its own, and use the fourth for `loads`. When `reads` is 0 it doesn't matter what `loads` is, so a byte with that bit set and `reads` clear can mean stop: `stops` is `loads & ~reads`.

**{@ex-illegal}** *For:* a program that has gone astray stops near the place where it went wrong. *Against:* if you later give those bytes a meaning, old processors will stop at them. Some designers want exactly that, and others don't.

## Chapter 4

**1.** 10, 22 and 12. **2.** It's read in fetch and read, and written in write. In start, decode, execute and halt it's left alone. **3.** An instruction that does nothing takes two cycles, and so does a store. A stop takes one. **4.** No. The decoder never sets `reads` and `stores` together, so the order of the questions makes no difference. **5.** The machine never gets out of start, since that's one of the states that relied on the default.

**{@ex-single}** Add a state called *pause*, and go to it wherever you'd have gone to fetch, if `step_mode` is 1. Leave pause for fetch when `press` is 1 and *was 0 in the cycle before*. For that you need a flip-flop that holds the last value of `press`.

## Chapter 5

**1.** 1 + 4 + 4 + 3 + 2 = 14 cycles. **2.** `pc` is 2, `ir` is `3B` and `data` is `19`. **3.** In execute the address is the PC, which is 2, so a real memory would show the next instruction, `3C`, and the ALU would add that. Our testbench *doesn't* notice, because it leaves the last byte on the wires until the next read. A testbench should put rubbish there when nobody is reading. **4.** It doesn't notice, and shouldn't. The addresses are the same in every cycle that reads or writes. **5.** The stop does nothing and the processor runs on, until the testbench gives up at 500 cycles.

**{@ex-swap2}** You need a third box to hold one of them. With box 12 it's `1A 2C 1B 2A 1C 2B F0`.

**{@ex-three}** The three pieces and the wires between them:

@exr 05_three.rb 28-49

**{@ex-counter}** Decode, because every instruction goes through it exactly once. Fetch would do too. Execute wouldn't, since a store and a stop never get there.

## Chapter 6

**1.** 0, 1 and 9. It stops without multiplying anything, unless box 10 holds 0. **2.** In the second cycle after the fetch, which is execute. Until then it held the address of the next line. **3.** `1B 3C 2B 1A 4D 2A 90 F0`. A round takes 25 cycles, and 3 × 7 takes 78. With 0 in box 10, it takes 1 away before asking and gets 255, so it goes round 256 times. The answer is still 0, but only because 256 times anything leaves 0 in a byte. **4.** 10 + 7 × 28 = 206. The program could put the smaller number in box 10, if it had a way of finding out which that is. **6.** Nothing fails. The PC is now loaded in decode as well as in execute, with the same address. In fetch, moving on by 1 takes priority over loading. It's harmless, but it's luck, and with longer instructions it won't be.

**{@ex-sumto}** The total goes in box 11 and box 13 holds a 1. It's the multiplying program with box 10 added in place of box 12: `1A 89 3B 2B 1A 4D 2A B1 00 F0`.

**{@ex-early}** The jump is taken in decode, and goes straight to fetch.

@exr 06_early.rb 4-8

3 × 7 now takes 90 cycles, and with longer loops you save one cycle a round. Test it by comparing the *memories* at the end with those of the old processor.

## Chapter 7

**1.** `A0 F0`, `21 11`, `11 21`, `2B`, `F0`. They take 1 + 4 + 4 + 5 + 3 + 2 = 19 cycles. **2.** It obeys `05`, which does nothing, and carries on with the next byte. By luck, all it loses is the load. **3.** Subtract a box that holds the same number, or load from a box that holds 0. Each is one byte long, but all three ways take four cycles, and only the immediate load works without knowing what's in a box. **4.** 1 both times. A store doesn't change it. **6.** `07_five.rb`, as soon as it has done an immediate load.

**{@ex-addimm}** Three lines. The trick is to let the data register take the second byte as well. Then the ALU has it.

@exr 07_addimm.rb 4-8

Taking 1 from the count could then be "add `FF`", which needs no box.

**{@ex-code}** Look at programs that people have written, and count. Count the instructions that are *carried out*, not the ones that are written down, since those in loops matter most. Then give the short forms to the commonest.

## Chapter 8

**1.** `FA 0A 00`. **2.** 0. The jump is taken, to the `F0` at address 9, so the store never happens. **3.** `F9 00 26`. **4.** From address 0, since the PC wraps round. **5.** It loads `F9`, the opcode of the jump that got it there. **6.** With `2323` you wouldn't have.

**{@ex-relative}** Count from the address after the jump, because that's what the PC holds in execute.

@exr 08_relative.rb 4-9

`F5 F8` goes back 8 from the end of the jump.

**{@ex-saver}** In decode, if it's a long jump that won't be taken, add 2 to the PC and go to fetch. Each one takes 2 cycles in place of 5. The multiplying program with long jumps goes from 139 cycles to 130: three jumps out of the loop that aren't taken, 3 cycles each.

## Chapter 9

**1.** `A0 09`, `4D`, `FA 00 22`, `F0`. If box 13 holds 1, nine times. **2.** `11 01`, `12`, `21 40` and `A0 41`. **3.** Whether a load is one byte or two depends on the number of the box. So the length has to be known in the first pass. A jump is three bytes whatever the label is. **4.** A label spelled wrongly stops the assembler with a complaint from Ruby about a number it can't read. If the same label is there twice, the last one wins, without a word.

**{@ex-assembled}** Here's the division. The others are in the same file.

@exr 09_three.rb 26-38

**{@ex-twice}** In the first pass, look whether the name is there already.

@exr 09_twice.rb 7-9

**{@ex-disasm}** Work out the length of the instruction from its first byte, as the processor's decoder does, and then find its name.

@exr 09_disasm.rb 11-16

It has no way of telling numbers from instructions. It'll turn a table into nonsense, and if the table ends in the middle of what looks like a long instruction, it'll go on getting the instructions after it wrong as well.

## Chapter 10

**1.** `34`, `BE` and `8A`. **2.** `FB`, which is −5. **3.** With `F0` in box 14: `AND 14`, `JZ small`. Or with 16 in it: `DIV 14`, `JZ small`. **4.** No, you only know whether they were the same. You'd need the carry of the subtraction. **7.** The first CMP line. A should still be 37, and it's 0.

**{@ex-remainder}** 200 over 7 leaves 4. It takes 30 cycles for any pair of numbers.

@exr 10_remainder.rb 7-14

**{@ex-parity}** `odd` is turned over by an XOR each time there's a 1.

@exr 10_parity.rb 16-25

**{@ex-carry}** It should change only for ADD and SUB. For SUB, the library's ALU gives a carry of 1 when it had to borrow.

@exr 10_carry.rb 11-13

For the test, think of pairs of numbers on both sides of the edge, such as 255 + 1 and 7 − 7, and let Ruby say what the carry should be. And run all the old tests, to make sure that nothing else has changed.

## Chapter 11

**1.** `12FF`, and `FF12`. **3.** `left` can't hold 300. It would hold 44, and the program would add up the first 44 bytes, in 31 + 63 × 44 = 2,803 cycles and perhaps a page turn. **4.** No. A store doesn't change `z`. **7.** It notices, because the byte at `2803` is 0. With `2828` it wouldn't.

**{@ex-largest}** After loading the byte, jump over the counting if it isn't 0.

@exr 11_zeros.rb 15-21

**{@ex-copy}** Each byte takes 72 cycles.

@exr 11_copy.rb 14-20

**{@ex-pointreg}** The load from the pointer would take four cycles (fetch, decode, read, execute), and so would the instruction that adds 1 to it (or three). With the total and the count still in boxes, a round of the loop comes to about 45 cycles where it was 63.

## Chapter 12

**1.** `FE` and `FD` after the calls, `FE` and `FF` after the returns. **2.** 1. **3.** Three, one for each call that hasn't returned yet. **4.** 5 + 4 = 9 cycles. **6.** They could agree on which boxes a subroutine may change. Or each subroutine could write down in a remark which ones it uses, as you'd want to know anyway.

**{@ex-remsub}** The number goes in through A and the remainder comes back in A.

@exr 12_remainders.rb 9-28

**{@ex-twobyte}** Two more states, one to push the high half and one to pop it. The call becomes three bytes long, like the long jumps. The stack is now full when `sp` gets to 1, since there must be room for two. The file is `12_twobyte.rb`.

**{@ex-pushpop}** `PSH` uses the push state, and writes A where a call would write the PC. `PUL` uses the pop state, and then loads A from the data register. Neither changes the PC. Make sure they're refused, like calls and returns, when the stack is full or empty.

@exr 12_pushpop.rb 4-12

## Chapter 13

**1.** `25` stores A in box 5, and 0 does nothing. **2.** Fill the memory with numbers that depend on the address, for example the low byte of the address plus *b*. **3.** 17: `F0`, and the sixteen that begin with D, because a return with an empty stack is refused. That's about 1 in 15, so an average program obeys about fifteen instructions, or some sixty cycles. **4.** Only if somebody has written a program that relies on it. That happens more often than you'd think. **7.** If a test finds something, you have to be able to run exactly the same test again, to look into it and to see whether you've mended it.

**{@ex-mutant}** Refuse a call when `sp` is 1, one call too early. All three tests miss it. None of them runs for long enough to get there.

**{@ex-deep}** Each call takes five cycles, and 255 calls are allowed. The two processors part company in cycle 1,279, when ours goes on to push a 256th.

**{@ex-biased}** Choose calls and returns more often than chance would. Choose jumps to addresses that are inside the program. Make stops rare, or most programs will be too short. And make loads and stores use a small number of boxes, so that a number that has been stored is likely to be loaded again.

## Chapter 14

**1.** `0F30`, and `0BBF`. **3.** `OR` (or `ADD`, or `XOR`) with a box that holds `20`. **4.** Every write would go to both, as well as many writes that were meant for the memory. A store to box `0010` would put a letter on the screen. **6.** The last one becomes `0F80 1 1920`, which is a place that isn't on the screen.

**{@ex-hello2}** 287 cycles where it was 505. The loop has only the letter to move and two numbers to count up.

@exr 14_hello2.rb 21-31

**{@ex-number}** The same thing happens three times, with 100, 10 and 1, so it's a subroutine.

@exr 14_number.rb 37-48

**{@ex-keyboard}** Reading the letter should put the first address back to 0, so that the program doesn't take the same key twice. If a second key comes too early, the keyboard can throw it away, or write over the first, or keep a queue (Volume 1, Chapter 18). Any of the three will do if it's written down. The queue is the most pleasant for the person typing.

## Chapter 15

**1.** One! With a list of a single number the scanner's program takes 72 cycles and the other takes 94. Only with an empty list is it better not to ask. **2.** 13 cycles, 8 for the load and 5 for the jump. The memory is free in 5 of them: decode, the read of `0F83` itself and execute in the load, and decode and execute in the jump. **3.** The scanner refuses to start, `busy` stays at 0, and the program picks up whatever total was there before. **4.** 136, if the rest of page 3 holds zeros. The scanner takes the numbers from 1 to 16, goes back to `0300`, and adds up 84 zeros.

**{@ex-idle}** Faster: 288 cycles, not 332. A `NOP` uses the memory in only one of its three cycles, so the scanner has more room.

**{@ex-two}** Make the asking into a subroutine that takes the page in A.

@exr 15_two.rb 9-30

**{@ex-hog}** The processor must be able to stand still in any state in which it uses the memory. It's a bad idea if the processor has something urgent to do, or if the scanner has a very long list.

**{@ex-copier}** Two pages, two starting places, a count, and an address to start it. It needs a register for the byte that it's carrying, and it uses the memory twice for each byte.

## Chapter 16

**1.** 14. There are eight cycles, and six of them read. **2.** 40, because a round reads the memory twelve times. **3.** It would miss one. The PC would go up by 2 in the first fetch, so the second instruction would be `3C`. **6.** It doesn't notice, because the program has no calls in it. In a return, `sp` goes up twice. The byte that arrives is still the right one, but `sp` ends at 0 and not `FF`. The next call finds a full stack and is refused. The program in `16_return.rb` calls the same subroutine twice.

**{@ex-always}** Set `mem_ready` to 1 at the beginning and leave it there. No difference in a hundred programs.

**{@ex-moody}** The answers are the same and the number of cycles is different every time, so there's nothing to compare cycle by cycle. Give the processor rubbish whenever the memory isn't ready. If it takes a byte too early, you'll see.

@exr 16_moody.rb 49-52

## Chapter 17

**1.** `0B`, `FE` and `E0`. **2.** 10 × 6 = 60, and 60 ÷ 4 = 15, which is 3.75. That's exact. **4.** 15. **6.** 24 of the 143.

**{@ex-sixteenths}** Everything that was 4 becomes 16, and the test becomes "more than 1,024", since the squares are now in units of 1/256. The fifth hop reaches 50 sixteenths, or 3.125. The true value is 3.1533.

**{@ex-half}** Add 2 before dividing by 4. For a negative number, do it after changing the sign. Make sure that the 2 doesn't make the number too large for a byte.

## Chapter 18

**1.** −8 and 4. Six columns have a *cx* of 0. **2.** If you change the sign of *cy*, every *y* changes its sign and every *x* stays the same. So the distance is the same. You could work out the upper half and copy it to the lower. **3.** 256 + 80 + 24 = 360. **4.** With a limit of 3 there are far more dots, 1,532, because many points haven't had time to get away. With 100 the picture is the same as with 12: in quarters, every point that's going to leave has left by then.

**{@ex-shades}**

@exr 18_shades.rb 3-4

**{@ex-once}** Keep a table of 143 letters, one for each pair, and look there first. Put 0 in it for "not worked out yet". It would save about nine tenths of the work.

## Chapter 19

**1.** `LDA x_table` (`11 41`), `STA page` (`2E`), `LDA column` (`11 44`), `STA slot` (`2F`), `LDA (page, slot)` (`10 0E 0F`), `STA cx` (`21 47`). **2.** It would work, and it would save instructions, because XOR treats each bit by itself. The published program does it the long way, and we wanted the same bytes. **3.** 28 cycles, and 11 if all three were close. **4.** It's there to set `z`. But the `LDA class` just before has done that already. You could leave it out.

**{@ex-tighten}** In {@lst-newx}, `STA minus` is followed by `LDA minus`. Taking out the load saves 5 cycles a hop, 60,740 in all.

**{@ex-page0}** The things that are used most: `look_up`, `size_of` and `combine`. Each use of a subroutine costs 9 cycles for the call and return, and more to hand over the numbers. The program would be much shorter and somewhat slower. And the calls have to be in page 0 too, so in effect the whole main loop would have to move there.

## Chapter 20

**1.** Two squares at 5 + 5 + 4 = 14 each, `combine` at 28, `look_up` at 28 and the test at 14 make 98. Two copies at 9, counting at 13 and a jump at 5 make 36. **2.** 796, for a letter that leaves after one hop. The dearest kind stays for all twelve, and costs up to 6,678. **3.** About 7 seconds, and about 0.14 seconds. **4.** Very little. There are three multiplications in a hop of about 500 cycles, and they take 15. The loads and stores take 70 per cent of the time. **5.** 12,040, by the rule. (The machine makes more. See the next chapter.)

**{@ex-profile}** Fetch and decode, with 28,656 cycles each out of 119,740. Every instruction goes through both.

**{@ex-faster}** An `ADD` and `SUB` that can reach any box. `combine` would come down from 28 cycles to 14, and it's used four times in each hop, so you'd save about a tenth of the whole.

## Chapter 21

**1.** 6 and 15, whose squares add up to 261. There are thirteen such pairs. **2.** From the hop that shouldn't have been made: 130 + 121 + 36. After it, 14 to ask about twelve and 77 to find that *x* is too large. That's 378. **3.** Yes. With sizes of 15 and 6, *xx* − *yy* is 189, and the program takes that for a negative number. With 11 and 13, twice the product is 286. **6.** The picture is right, because even 9 × 9 + 9 × 9 is only 162. The timetable is wrong for `largest: 8` and right for `largest: 9`.

**{@ex-otherlimit}** Limits of 4 and 5. With twelve hops there's no such point anywhere between −4 and 3.75.

**{@ex-total}** Follow each letter with sums that wrap, add up the cost of what the machine really does, and subtract what we predicted. The first is 378 cycles late, and all 108 together come to 46,146.

**{@ex-carryfix}** Put a jump-if-carry to `outside` after the sum has been stored. It ends at 6,972,656. That's 61,654 cycles more than our first prediction, and 161,006 more than the program with the mended table. The instruction is there for every hop, whether it's needed or not.

## Chapter 22

**1.** If both leftmost bits are 1, there's always a carry. If both are 0, there never is. If just one of them is 1, there's a carry exactly when the sum's leftmost bit is 0, since a carry must have come in from the right and turned 1 into 0. That's `(a AND b) OR ((a OR b) AND NOT sum)`. **2.** 21, if you count the indirect forms with `LDA` and `STA`.

**{@ex-widesub}** There's a borrow when the first number's leftmost bit is 0 and the second's is 1, or when they're the same and the difference has a 1 there.

@exr 22_widesub.rb 28-38

**{@ex-share}** 144 of the 220 instructions in the program are loads and stores (not counting `LDI`). While the first row is being drawn, 20,036 of the 28,656 that are carried out. It's 65 and 70 per cent.

**{@ex-index}** 39 cycles for each byte, down from 63. X can be cleared, counted and used without going through A.

@exr 22_index.rb 25-32
