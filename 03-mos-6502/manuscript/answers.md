# Answers to Selected Exercises

Try the exercise first. Every program and circuit here has been run, and the files are in `03-mos-6502/exercises`.

Two small tools in that folder are used all over. `on_model.rb` has a `def` that runs a program on the model until it jumps to itself, and gives back the model and the number of cycles. `change.rb`, as in Volume 2, takes one of the lab files, swaps a few pieces of text for others, and gives you the new component. In a listing that uses it you'll see pairs of texts: the old one, and the new one to put in its place.

## Chapter 1

**1.** `2B`. The first addition leaves C at 1, and the second one adds it. **2.** `A5 0E`, `65 0F`, `85 10`. **3.** `4C 34 12`. `4C 00 C0` jumps to `C000`. **4.** It's between `80` and `FF`. No: a zero has a 0 as its leftmost bit. (`BIT` can set both, as you'll see in Chapter 6.) **5.** 24 cycles, five more: a `CLC` and an `ADC`. **6.** Z is 1 and N is 0. **7.** One byte and two cycles for every addition that doesn't need the carry. The cost is another opcode, or rather eight of them, one for each addressing mode, and there was no room for them on the map.

## Chapter 2

**1.** `0035`, `0003`, `1324`, `0305`. **2.** `LDA ($40),Y` takes the pointer `0280` and adds 7, so it's `0287`. `LDA ($40,X)` takes the pointer from boxes `42` and `43`, which is `0300`.

**{@ex-branch}** The next instruction is at `0212`, and `F6` is −10. So it goes to `0208`. To jump to itself it has to go back two, and that's `FE`.

**4.** `61`, `65`, `69`, `6D`, `71`, `75`, `79`, `7D`. **5.** It would store A into the program, right after its own opcode. The code would have been `89`. **6.** `LDA $20,X` reads box `10`, since it goes round in page zero. `LDA $0320,X` reads `0410`, outside the boxes that were filled, and gets 0 after five cycles. `LDA ($20,X)` finds a pointer of `0000` in boxes `10` and `11`.

**{@ex-copy}** See Chapter 3, Exercise 4.

## Chapter 3

**1.** `R 0200 A5`, `R 0201 20`, `R 0020 07`. **2.** Page zero with Y. Only `LDX` and `STX` have it. **3.** It would compare before counting, so it would go round once more, and add whatever is in box `0301`.

**4.** Here's the one that begins with the last byte.

@exr 03_programs.rb 19-24

It takes 144 cycles, and the other one takes 164. Counting down to zero is quicker, because `DEX` sets the flags and there's no need for a `CPX`.

**{@ex-longest}** Seven cycles, for `BRK` and for the six that change a box with absolute addressing and X.

**{@ex-largest}** Keep the largest so far in A.

@exr 03_programs.rb 31-38

**7.** A keyboard that takes a key away as soon as you've read it. A useless read would swallow a letter.

## Chapter 4

**1.** `C8` + `FF` = `1C7`: write `C7`, C is 1. `12` + `00` + 1 = `13`, C is 0. The sum is `13C7`. **2.** `00` − `01` = `FF`, with C = 0. `04` − `00` − 1 = `03`, with C = 1. **3.** If C is 1, nothing is wrong. If it's 0, the answer is one too small. It depends on what the program did before, perhaps long before.

**{@ex-long}** The counting must leave C alone. `INX`, `DEX`, `INY` and `DEY` do, and `CPX` doesn't. So count one register up for the address and another one down to zero.

@exr 04_programs.rb 5-14

**{@ex-negate}** Take it away from zero.

@exr 04_programs.rb 31-37

## Chapter 5

**1.** `40`: N 0, Z 1, C 1. `3F`: N 1, Z 0, C 0. `41`: N 0, Z 0, C 1. `C0`: N 1, Z 0, C 1. **2.** From `80` up. And the same for the second: `CMP #$00` makes N the leftmost bit of A. **3.** `7F` − `FF` is 127 + 1 = 128, which doesn't fit, so V is 1. `80` − `80` is 0, and V is 0. `00` − `80` is 0 + 128 = 128, and V is 1.

**{@ex-inside}** Subtract `30`. The digits are now 0 to 9. Everything that was below `30` has gone round and is large, so a single comparison will do.

@exr 05_programs.rb 5-12

**{@ex-signedmax}** The signed comparison from the chapter, in a loop. All of it is in `05_programs.rb`.

**{@ex-greater}** It should go if C is 1 and Z is 0. That's one inverter and one AND gate.

## Chapter 6

**1.** `ASL`: `02`, C = 1. `LSR`: `40`, C = 1. `ROL`: `03`, C = 1. `ROR`: `C0`, C = 1. **2.** `CMP #$80`.

**{@ex-ten}** Twice the number, plus eight times the number.

@exr 06_programs.rb 5-10

**{@ex-dividing}** The byte that's being divided is emptied from the left, and the answer is put in from the right.

@exr 06_programs.rb 23-32

Between 150 and 192 cycles. It works for divisors up to 127. For larger ones the byte in A can need nine bits, and you'd have to look at C after the `ROL` as well.

**{@ex-ones}** Shift right, and count when C is 1. Stop when nothing is left.

@exr 06_programs.rb 47-54

10 cycles for `00` and 96 for `FF`.

**7.** `ROR` can be put together from a `LSR` that comes after you've looked at C. If it's 1, add `80` afterwards. Or turn the whole program round, and shift the total to the left, beginning with the leftmost bit of the number.

## Chapter 7

**1.** 8 + 7 = 15, so 5 and carry 1. 5 + 6 + 1 = 12, so 2 and carry 1. `25`, C = 1. **2.** 2 − 7 needs a borrow: 12 − 7 = 5. 4 − 1 − 1 = 2. `25`, C = 1. **3.** 65,535 and 9,999. **4.** `16`.

**{@ex-lives}** `DEC` always counts in binary, whatever D says. `SBC #1` with D set does what you want, and each round needs its own `SEC`.

**{@ex-convert}** The new bit comes in through the carry.

@exr 07_programs.rb 28-36

240 cycles for each byte, whatever is in it.

**{@ex-tensub}** Taking away a digit is the same as adding nine minus the digit, and one more. That one is the carry.

@exr 07_tens.rb 12-16

The rest is as it was. All 40,000 cases are right.

## Chapter 8

**1.** `13`, `10` + `FC` + 0 = `0C` (it's one less than `0D`, because C is 0), `0D`, `04` and `02`. **2.** `0010 0000` and N, Z and C: `A3`. `A9` is `1010 1001`: N, D and C are set. **3.** It should answer the same question whatever happened before. If it used C, 5 compared with 5 would sometimes not be equal.

**{@ex-break8}** The lab `08_break.rb` tries four. `units > 10` is found in the tens, after some 600,000 cases that have nothing to do with it, and there it takes only 11. The order of the tests decides how long you wait.

**{@ex-newflags}** In the ALU, take `z` and `top` from `result` when `d` is 1 and it's adding or subtracting. In the model, call `seen(@a)` at the end of both `def`s.

**{@ex-shared}** One way: add `66` to `a` first, then add `m` and the carry. Each digit that should carry now does. Afterwards, take 6 away from the digits that didn't. You need to see the carry out of the lower half, in the middle of the adder. It saves nothing in our circuit unless the chip is short of room, since the corrections need adders of their own.

**7.** Those where D is 1 and the ALU isn't adding or subtracting, those where C is 1 and the `op` doesn't use it, those with the two numbers for `op` that aren't used, and most values of A for shifts and loads. The circuit *shouldn't* look at those inputs. Whether it does is a question that the test leaves open.

## Chapter 9

**1.** `91`: `100 100 01`, `STA ( ),Y`. `C6`: `110 001 10`, `DEC` in page zero. `E0`: `111 000 00`, `CPX #`. `7D`: `011 111 01`, `ADC` absolute with X. **2.** `89`. `boxed` is 0 because `bbb` is 2 in family `01`, so nothing is stored. It would do nothing in two cycles. **3.** Bit 5 is the value that the flag must have. Bits 7 and 6 choose the flag: N, V, C, Z.

**{@ex-unused}** 18 in family `00`, 1 in `01`, 22 in `10` and all 64 in `11`. The one in the first family is `89`.

**{@ex-table9}** 256 rows of 7 bits, which is 1,792 bits. The file `09_table.rb` in the folder of exercises makes the table and compares it with the gates.

**{@ex-stz}** `64` is `011 001 00` and `74` is `011 101 00`, so they're in family `00` with `aaa` = 3, where there was nothing but `JMP` and `RTI`. But `9C` and `9E` are somewhere else, since those with `aaa` = 3 were taken by the jumps. It's no longer a pattern, so `stores` needs four comparisons with a constant.

## Chapter 10

**1.** `CLC` is fetched in cycle 0 and C changes at the end of cycle 2, while `ADC` is being fetched. The ALU uses it in cycle 4. **2.** The ALU is free in the second cycle, because the instruction before has finished with it. The branches could use it, or the sum for an index. **3.** The line for `onwards`: `single` is 1 for `TAX`, so the PC doesn't move.

**{@ex-first10}** It says `["LSR", :acc] at 0205`. The registers are compared one cycle after an instruction *begins*, and at that moment they show what the instruction before has done. So the culprit is the one before the one that's named, and that was an `INX`.

**5.** 0 is `BRK`, and its overlap does nothing in this version. Later it would do harm. A `NOP` has no overlap that matters, in any version.

**{@ex-one}** The critical path would go from the memory's output through the decoder and the ALU to A, all in one cycle. The clock would have to be about half as fast, and every instruction would pay for it.

## Chapter 11

**1.** Five. Chapter 14 explains the fifth. **2.** In cycle 7: `code` is `65`, `lo` is `0B`, `hi` is `00`, and `data` still has `0B`, which came in at the end of cycle 6. In cycle 8, `data` is `19`. **3.** `hi` would still hold the high half of the last absolute address. In this program that's the `03` of `0300`, and the store after it would go to `030D`.

**{@ex-swap}** 12 cycles.

@exr 11_swap.rb 5-8

**5.** `11_run.rb` notices, because of the store. So does the random test, at once.

**{@ex-guesspage}** It could, but only after reading the high half, and by then the cycle is over.

## Chapter 12

**1.** `12F0` + `0F` is `12FF`: four cycles, one read. `12F0` + `10` is `1300`: five, and it reads `1200` first. `LDX $FE,Y` takes four, and reads `FE` and then `02`. **2.** `0380` + 100 goes up to `03E3`, so none do. If it began at `03A0`, those with X from 96 up would. **3.** Never, since the low half is 0.

**{@ex-nocarry}** With `FETCH` the sum uses the byte from the wrong page, which is the program's own first opcode, `A2`. `80` + `A2` leaves `22`, where it should have been `2A`. With `READ` the answer is right, and every indexed load takes five cycles. The adding program would need 51.

**{@ex-clearing}** 2,566 cycles, or ten for each box: `STA` 5, `INX` 2 and `BNE` 3. With two stores in each round, 128 rounds are enough, and it takes 1,926.

@exr 12_guess.rb 38-41

**{@ex-guessup}** `03` only comes in at the end of the third cycle, and the address has to be on the pins in the fourth. To add 1 to it, the adder would have to work before the address goes out, in the same cycle. It could be done, at the price of a slower clock, and the PC does nearly the same.

## Chapter 13

**1.** The next instruction is at `0242`. `10`: `0252`, three cycles. `80` is −128: `01C2`, four. `BD` is −67: `01FF`, four. `BE` is −66: `0200`, three. **2.** `F0` + `20` has a carry and the byte is positive: wrong page. `10` + `E0` has no carry and the byte is negative: wrong page. `10` + `F8` has a carry and the byte is negative: the right one. **3.** 2 + 255 × 5 + 4 = 1,281. The first `DEY` makes 255 out of 0, so there are 256 rounds.

**{@ex-wait}** Let the inner loop count from *n* and the outer one from *m*. With a `NOP`, a round of the outer loop takes 5*n* + 8 cycles, and the whole takes 1 + *m* × (5*n* + 8). So you want two numbers that multiply to 99,999, and 123 × 813 does. *n* is 161.

@exr 13_wait.rb 5-11

**{@ex-longbranch}** Turn the question round, and branch over a jump: `BNE *+5`, `JMP $0800`.

**{@ex-hopalu}** The index is added in `THIRD`, `INDEX` or `POINT_HI`, and the branch in `HOP`, so those two never want the adder together. The PC counts in `FETCH`, `SECOND` and `THIRD`, and clashes with the index in `THIRD`. The real chip has a separate counter for the PC and uses the ALU for the other two.

## Chapter 14

**1.** `ASL $20,X` takes six: opcode, `20`, box `20`, box `20` + X, the old number, the new number. `ROR $0320` takes six. `LSR A` takes two. **2.** N is 0 and Z is 1. Then the box holds 0, and another `DEC` makes it `FF`: N is 1, Z is 0. **3.** The high half has to change if the low half was 0 *before*: `LDA $40`, `BNE LOW`, `DEC $41`, and then `LOW: DEC $40`.

**{@ex-shift24}** Begin with the high part: `LSR $22`, `ROR $21`, `ROR $20`.

**{@ex-bits}** `LSR` takes a bit out of a row and `ROL` puts it in a column.

@exr 14_programs.rb 15-27

It takes 1,908 cycles, or about 30 for each bit.

**{@ex-pollute}** Leave `CHANGE` out of `writing`. But then `data` would take in the byte that comes back, so it has to be told to stand still in `CHANGE`. The random test finds the difference at once, because there's an `R` in the log where the model has a `W`.

## Chapter 15

**1.** Six, always. And six. **2.** `FF`, `00`, and then the address that it found there. **3.** After cycle 2: `lo` = `20`, `hi` = `00`. After 3: `lo` = `21`, `data` = `FE`. After 4: `lo` = `00`, `hi` = `02`, `crossed` = 1. After 5: `hi` = `03`. After 6: `data` = `55`.

**{@ex-textcopy}** Copy whole pages first, and then what's left over.

@exr 15_copy.rb 8-24

1,000 bytes take 17,705 cycles.

**{@ex-fixjump}** One line: in `JUMP_HI`, add 256 to the address if `lo` has become 0.

@exr 15_mended.rb 4-4

`10_random.rb` still says that there's no difference, because in its memories there's practically never a `6C` with an `FF` after it. Chapter 21 deals with that.

**6.** It should. Good ones do.

## Chapter 16

**1.** `01F0` and `01EF`. S is `EE`. **2.** All six are 1. `PHP` writes `FF`. **3.** `PHA`, `TXA`, `PHA`, `TYA`, `PHA`, and then `PLA`, `TAY`, `PLA`, `TAX`, `PLA`. It has to be the opposite order.

**{@ex-exchange}** Push A, and then exchange X with the box on the top of the stack. `TSX` tells you where that is.

@exr 16_programs.rb 5-12

**{@ex-reverse16}** Two loops, one with `PHA` and one with `PLA`. They're in the same file.

**6.** Push it and pull it into A.

@exr 16_programs.rb 41-46

**{@ex-fastpull}** The third cycle would need an adder between S and the address pins, or a second register that always holds S + 1. The answer would come a cycle sooner. You wouldn't want it because it wouldn't be a 6502.

## Chapter 17

**1.** `13` in `01FF` and `00` in `01FE`. The last byte of the `JSR` is at `1300`. **2.** 128 calls fill the page exactly. The 129th writes over the first. **3.** Nine: 6 + 6 cycles for the `JSR` and its `RTS`, against 3 for the `JMP`.

**{@ex-inline}** The address on the stack is one less than the first letter's. So start with Y = 1. And at the end, the address of the 0 is one less than that of the next instruction, which is just what `RTS` wants.

@exr 17_programs.rb 12-31

**{@ex-recursion}** Yes.

@exr 17_programs.rb 45-55

It fits in a byte up to *n* = 22, which gives 253. Each call uses three bytes, two for the address and one for *n*, and with *n* = 22 the stack goes down to `01BF`.

**{@ex-jumptable}** The addresses in the table have to be one less than the real ones.

@exr 17_programs.rb 69-75

## Chapter 18

**1.** `00` and `C0`. **2.** `E000`. **3.** It would jump to `0000` and find a `00` there, which is `BRK`. That goes to the address in `FFFE`, which is `0000` again. It goes round for ever, pushing three bytes each time.

**4.** All the registers go to their reset values. The memory keeps everything. On the real chip, A, X and Y would keep theirs too.

**{@ex-random18}** With a short program: `LDX #`, `TXS`, `LDA #`, `PHA`, `PLP` sets S and the flags, and three loads set A, X and Y. The lab for Chapter 22 does it like that.

**{@ex-seven}** Begin in `FETCH` with `ask` set to 1. Then it goes by itself through `SECOND`, `PUSH_HI`, `PUSH_LO`, `PUSH_P` and the two vector states. S begins at 0. Only `writing` must be 0 while `booting` is 1.

## Chapter 19

**1.** The road that pushes the PC was there already, for `JSR`, and P was added at the end of it. What was pushed last has to be pulled first. **2.** The PC moves on by two, so `03`, `02` and P, which is `32`: Z, and the two bits that are always written as 1 here. `RTI` goes to `0302`. **3.** 47 of every 1,000 cycles, or 4.7%.

**{@ex-spoil}** Without the instructions that save X, 42 of the 53 moments give a wrong answer. At the other 11 the handler comes before X has been set, or when it isn't needed any more.

**{@ex-service}** `TSX`, and then the old P is at `0103,X` if two registers have been pushed, and the address is in the two boxes after it. The service number is in the box just in front of that address.

@exr 19_service.rb 17-35

**6.** It lets a more urgent device interrupt a handler that takes a long time. But the first device must have been told to let go before the `CLI`, or it will interrupt its own handler over and over. **7.** It has to ask each device in turn. If both rang, it serves one, and after the `RTI` the pin is still down and the handler is called again.

## Chapter 20

**1.** It goes to 1 at the edge after `falls` and stays there for about four cycles, until the edge at the end of `VECTOR_LO`. **2.** It would find rising edges. **3.** Yes. If it makes sure that the pin never goes up again, there won't be another falling edge. The device has to be told to let go before it can ring again.

**{@ex-both}** Two programs that add to the same number, at all 51 moments that were tried:

```out
should be 2: {2=>46, 1=>5}
```

At five of them, the NMI comes after the first handler has read the number and before it has written it back, and one of the two additions is lost. (`20_both.rb`)

**5.** No, if the processor isn't at the right point. It looks at `ask` only when it fetches, so a request of one cycle is seen only if it happens to come two cycles before a fetch. A device with a level has to hold it.

**{@ex-hijack}** The line for `by_nmi`. Let it also take `nmi_waiting` in the states `PUSH_HI`, `PUSH_LO` and `PUSH_P`.

**{@ex-bounce}** One press gives a dozen interrupts. Look at the button only every hundredth of a second, with a counter and a register. If it's down twice in a row, it's down.

## Chapter 21

**1.** The low half of the address is an opcode, and X can be anything, so on average it's about half of the time. It isn't rare at all. **2.** Two of the 151 opcodes change D directly, one each way, and `PLP` and `RTI` bring it from the stack. So it's set about half of the time.

**{@ex-fewer}** Out of 60 programs, this is how many caught each mistake.

```out
branch goes on from the wrong page: 41 of 60
index always assumed to stay in the page: 57 of 60
JMP ($xxFF) gets the right box: 0 of 60
PLA leaves Z alone: 1 of 60
PHP pushes B as 0: 48 of 60
RTS forgets the last step: 39 of 60
CPY changes the carry only: 26 of 60
(zp),Y goes round in page zero: 50 of 60
```

So for most of them one or two programs are enough. With 25 programs you'd catch the `PLA` about one time in three, and we were unlucky. A random test that has passed once hasn't proved much about rare things.

**{@ex-when}** An interrupt is let in at a fetch if the pin was 0 two cycles before the fetch began, and I was 0 one cycle before. Keep the pin's last few values in a list.

## Chapter 22

**1.** The one at `7C`, which is `77` + `05`. **2.** It has the whole address ready after one cycle, and has nothing to do in the other but wait.

**{@ex-trials}** With 200 trials each:

```out
BPL: 57 of 200
BMI: 34 of 200
BVC: 41 of 200
BVS: 37 of 200
BCC: 55 of 200
BCS: 46 of 200
BNE: 81 of 200
BEQ: 0 of 200
```

`BPL` and `BCC` were chance. But there's a reason for the last two. The instruction just before the branch loads a random number into Y, and that sets Z to 0 nearly always. So `BNE` is always taken and `BEQ` never. For the others the flag is 1 half of the time. If a branch isn't taken there's nothing to see. It's a gap in the test, and you'd have to fill it with a zero.

**{@ex-lost}** No. The decoder says `IMPLIED` for the whole family `11`. `22_lax.rb` changes four lines in the decoder. The new instructions count as members of the first family, and their answer goes to X as well.

**{@ex-harmless}** They all come back, after two to five cycles.

```out
cycles: {2=>87, 3=>3, 4=>13, 5=>2}
```

**6.** The smallest program that shows it, what you expected and why, what came out instead, and in which cycle.

## Chapter 23

**1.** `INC $40` has three reads and two writes, so 3 × 3 + 2 = 11. `NOP` takes 6. **2.** Three: an interrupt and `BRK`. Two: `JSR`, and all that change a box.

**{@ex-both23}** `23_programs.rb` has a bench that pulls `ready` down at random before a read. 20 programs of 1,500 cycles have the same log with it and without.

**{@ex-break23}** Count the fetches from that address.

@exr 23_programs.rb 25-32

**{@ex-range23}** The instructions at `0205`, `0214`, `0217` and `020C`. They're the four `JSR`s.

**{@ex-hardwatch}** `ready` doesn't work during a write, and it's a write that you want to stop. So `ready` comes too late, and the box is changed. You could use `enable`, which stops everything. Or you could let the watchpoint hold back the memory's write signal and pull `ready` down, and then the processor will stop at its next read.

**{@ex-singlestep}** Let `ready` be 0 while `sync` is 1, except for one cycle after the button has been pressed. You need an edge detector for the button, and the circuit from {@ex-bounce}.

## Chapter 24

**1.** RAM: `1234` and `7FFF`. The screen: `D000`. Nothing: `8000`, `D001` and `DFFF`. **2.** 46 with the seven for getting there, so 4.6%. **3.** The timer would go on asking, and the handler would be called again after every instruction of the main program, or nearly. The clock would run very fast.

**{@ex-tear}** With a period of a thousand it never happens, because the program always reads the two boxes shortly after the bell. Between 100 and 400 cycles, two periods go wrong. This is what 122 gives:

```out
00:58 00:00 01:02 01:03 01:05 01:07
```

(It misses some seconds, since printing takes longer than that.) `00:00` ought to be `01:00`. With `SEI` and `CLI`, all 301 periods are right. Note how rare it is. You could test the clock for a week and be sure that it's correct.

**{@ex-button}** The handler has to clear three boxes and set `CHANGED`. `SEI` doesn't shut out an NMI, so the critical section isn't safe from it. The main program could read the time twice, and start again if the two aren't the same.

**{@ex-hours}** `24_hours.rb` does this and the last one.

```out
00:59:58 00:59:59 01:00:00 01:00:01 01:00:02 00:00:00 00:00:01
```

**{@ex-keyboard24}** If reading clears it, a useless read can lose a key. Put it at an address that no list with an index will come near, or let the program clear the bit with a write, as we did with the timer. The Apple II uses a second address for it.

## Chapter 25

**1.** Round 1 swaps 8 and 7, and then 9 and 7: 7 9 8. Round 2 swaps 9 and 8. Round 3 swaps nothing. Three rounds, three swaps. **2.** 2 + 2 for `LDY` and `LDX`. Three pairs of 4 + 4 + 3 + 2 + 3 = 16, and a last one of 15. Then 2 + 2 for `TYA` and `BNE`, and 3 for the `JMP`: 4 + 48 + 15 + 4 + 3 = 74. **3.** The stores with an index would take five cycles. The loads and compares would still take four. Across the end of a page, those with X large enough would take five as well.

**{@ex-insertion}**

@exr 25_programs.rb 9-25

```out
bubble: 74 to 582, 371 on average
insertion: 152 to 308, 237 on average
shorter rounds: 103 to 494, 359 on average
```

The insertion sort is much better in the worst case and on average, and slower for a list that's in order already.

**{@ex-faster25}** The third line above. The `CPX` costs two cycles for each pair, so most of what you gain is lost again. The worst case is 15% better and the average hardly changes. Such things are easy to find out when you can count cycles, and hard to guess.

**7.** It would notice if the two disagreed on *time*, because the processor doesn't look at the prediction. If both the program and the prediction left out the test for equal numbers, they'd agree, and so would the sorting, until a list came with two equal numbers in it.

## Chapter 26

**1.** `3 4 5 PLUS TIMES` needs three. `1 2 PLUS 3 4 PLUS TIMES` needs three as well. **2.** The stack in page zero has 64, 6 and 6. The one in page one has two places: where to go on in `SUMSQ`, and where to go on in the main list. (While it's in `SQUARE`, `IP` itself says where it is in there.) **3.** 38.

**{@ex-swapword}** `OVER` can be made with a stack of places and more words, but it's simpler in instructions: `LDA 1,X`, `DEX`, `STA 0,X`.

@exr 26_words.rb 4-13

**{@ex-loopword}** `UNTIL` changes `IP`. If the number is 0, it reads the new `IP` out of the list, and otherwise it goes past it.

@exr 26_words.rb 15-29

**{@ex-hardnext}** It would read the address at `IP`, add 2 to `IP`, and jump through the address. That's four reads of two pointers and one of the opcode, so at least five or six cycles in place of 38, if `IP` were a real register of 16 bits. Processors have been built for FORTH that do it in one.

## Chapter 27

**1.** `6C FF 07`. It reads those three, and then boxes `07FF` and `0700`. **2.** Each has a chance of 255 in 256 of being safe. For 200 words that's about 46%. So it goes wrong more often than not.

**{@ex-forthwords}** Typed at the keyboard, and what FORTH says:

```out
: SQUARES 11 1 DO I DUP * . LOOP ; OK
SQUARES 1 4 9 16 25 36 49 64 81 100 OK
: SUM 0 11 1 DO I DUP * + LOOP . ; OK
SUM 385 OK
```

`DO` begins a loop. It takes the first number and the one *after* the last. `I` is the count.

**{@ex-fixedforth}** Yes. It says 5 at once. On a better processor, nobody would ever have found out that anything was wrong with the program.

**{@ex-profile}** In a loop that does some multiplying, 23% of the cycles are spent in `NEXT`.

## Chapter 28

**1.** Only one can use the memory at a time, and `ready` lets you hold the other. But it doesn't let go of the wires while it's waiting: its address is still on the pins. You need a multiplexer outside, as in Chapter 15 of Volume 2.

**{@ex-65c02}** The new pushes and pulls need `data_out` to choose between three registers, and `to_x` and `to_y` in the decoder. `BRA` is a branch whose `take` is always 1. `INC A` and `DEC A` need `right` to choose A. The state machine hardly changes, since all of these take ways that are there already.
