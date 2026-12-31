# Answers to Selected Exercises

Try the exercise first. Every program and circuit here has been run, and the files are in `05-game-boy/exercises`. They have more in them than we can print. Those that change one of our circuits do it with `change` from Volume 4: you'll see pairs of texts, the old one and what's put in its place.

## Chapter 1

**1.** Five bits for each dot, so 14,400 bytes. **2.** 1024 bytes, and 256 by 256 dots. **3.** 360 × 16 = 5760, exactly as many. With the map it's even a little more. Tiles are only worth it if they're used again. **4.** 70,224 ticks, and three for each dot that you can see.

**5.** A photograph, or a game in which lines are drawn at any angle, such as a flight over mountains. **6.** The shapes couldn't be changed, there were only two shades, and it could move only by a whole letter.

## Chapter 2

**1.** In tick 180, since we begin at 80. **2.** 108.7 millionths of a second, and ten lines are 1.09 thousandths. **3.** 00 01 10 11 is `1B`. The other one is `F0`. **4.** Nothing. The panel writes only while `count` is less than 160.

**{@ex-checks}** In a square of 16 dots, bit 4 of the column is always the same, and it's different in the next one. The same is true for the line.

@exr 02_checks.rb 6-7 #ans-checks | What's put in place of the frame and the stripes.

**6.** If it began counting at the wrong moment just once, the picture would be shifted for ever. And a program may switch the picture off in the middle. **7.** Power. The dots have to be charged again each time.

## Chapter 3

**1.** 3 2 1 0 0 1 2 3. The low bits are 1010 0101, or `A5`, and the high bits 1100 0011, or `C3`. **2.** `o o o # # o o o`. **3.** 6144. **4.** `FC`: 11 11 11 00. **5.** It has only the colors 0 and 3.

**{@ex-turned}** For the one to the right, turn every byte around. For the one that's upside down, take the pairs of bytes in the opposite order. No dot has to be drawn again, and in Chapter 23 the circuit does it by itself.

@exr 03_turned.rb 15-18 #ans-turned | Both ways of turning.

**7.** One shift register with 16 bits that moves by two places at a time. It isn't worse. But two planes can also be used separately, for example for letters with only one.

## Chapter 4

**1.** Row 17, column 19: 1800 + 32 × 17 + 19 (decimal 563, `233`), so it's `1A33`. **2.** Tile `1A` begins at `01A0`, and row 3 is in `01A6` and `01A7`. **3.** 21 tiles with three reads in 144 lines are 9072. If the numbers were remembered, it would be 21 × 18 numbers and 21 × 2 × 144 bytes, together 6426.

**{@ex-water}** 16 bytes were written, and 192 dots changed. That's twelve for every byte, and with more water it would be more still.

@pic ex04_night.png 50 #fig-anight | Night, with the palette `1B`.

**5.** The last one. It's fetched while the 20th is being shown, and then the line is over. It takes no time, since the fetcher would have nothing else to do. **6.** Nearly everything. All parts look at `tick`, and with a picture that's moved by three dots, tiles don't begin at multiples of eight any more.

## Chapter 5

**1.** 95: number, 7. 96 and 97: low, 6 and 5. 98 and 99: high, 4 and 3. 100 and 101: waits, 2 and 1. 102: number, 8. A dot is sent in each of them. **2.** With eight ticks there's never a gap, only the beginning takes longer: 168. With ten, a new tile comes every ten ticks, and the last one after 200. With its 8 dots that's 208. **3.** There'd be a gap of one tick after each tile, so 19 more, or 185.

**{@ex-slowfetch}** The picture is the same, and a line takes 228 ticks. You might have expected 20 × 12 + 8 = 248. But `ready` is 1 as soon as stage 5 begins, so the second tick of this stage isn't needed. It's 20 × 11 + 8.

**5.** Between the cook and the waiter there's a counter with plates. If it's too short, the cook has to stop even though there's work, or the waiter stands there although the next plate is nearly done.

**6.** The eight new dots have to go behind those that are still there, and that's a different place each time, depending on `left`. So it needs a shifter that can put a byte in any of nine places.

## Chapter 6

**1.** Column 9, because 77 is 9 × 8 + 5, and row 16. Five dots are thrown away. **2.** After 256 dots, which is 4.3 seconds. **3.** The last dot on the glass is column 25 + 159 = 184 of the map, and that's the first one of tile 23.

**{@ex-wave}** Ruby changes `scx` after each line here. In Chapter 20 a program does the same.

@exr 06_wave.rb 8-11 #ans-wave | One line at a time.

**5.** 18 bytes for what you see, or 32 for the whole column. At one dot for each picture there are eight pictures of time, but it has to be written while nothing is drawn. **6.** The queue would have to take in fewer than eight dots, and at a different place. Now it only has to take one out.

## Chapter 7

**1.** `F1`: bits 7, 6, 5, 4 and 0. **2.** Tile `05` at `1050`, tile `85` at `0850`. **3.** Below the glass. You don't see it. That's one way to switch it off. **4.** One is hidden, so 17 rows are left.

**{@ex-edges}** 181 ticks for `wx` = 7, 87 and 166, and 174 beyond the edge or without a window. It doesn't matter where it begins.

**6.** You'd have to switch the window off again after a few lines, in the middle of the picture. In Chapter 20 there's a way to do that. **7.** Nobody needs these dots, and it might take up to six more ticks.

## Chapter 8

**1.** The first copies B to A. The second gets the box that BC points at. The third writes A into this box. **2.** `C100`. `INC L` makes it `C000`, because nothing is carried to H.

**3.** `LD HL,$C000`, `XOR A`, `LD B,0`, and then the loop `LD (HL+),A`, `DEC B`, `JR NZ`. It goes around 256 times, since B is 0 again after 256 steps. Each round takes 6 cycles. **4.** `CP 5`: Z is 1, C is 0. `CP 6`: Z is 0, C is 1. `CP 4`: both are 0.

**{@ex-sixteen}** To see if BC is 0, OR its two halves.

@exr 08_sixteen.rb 10-18 #ans-sixteen | 14 cycles for each byte.

**6.** You can load the next bytes between two `ADC` without losing the carry. **7.** Three bits in every instruction that uses one, and so 64 codes for copying alone.

## Chapter 9

**1.** `57` is `01 010 111`: `LD D,A`. `B1` is `10 110 001`: `OR C`. `3C` is `00 111 100`: `INC A`. `CB 87` is `10 000 111`: `RES 0,A`. **2.** `66`, and `CB 58`. **3.** Seven, one for each register that's copied to itself. **4.** `SUB A` (`97`) and `XOR A` (`AF`).

**{@ex-reader}** Look up the name, see which of `n`, `nn` and `e` is in it, and put in the bytes that follow.

@exr 09_reader.rb 13-17 #ans-reader | For a jump we work out where it goes.

**6.** With the 6502 we wrote equations for groups of instructions. Here three bits of the code can go straight to the multiplexer for the registers. **7.** Those that are used least. Shifting A is on the first page as well.

## Chapter 10

**1.** Cycle 1: address HL, write A, HL goes up. Cycle 2: address PC, read the next code. **2.** `get(:hl)`, then `put` with one more than Z, then `finish`. Three cycles. **3.** 7 bits are enough for a number up to 98. So 4096 × 7 bits, and 99 × 38 for the steps. Together that's about 4K instead of 19K.

**{@ex-lengths}** 354 instructions have one cycle in their plan, 68 have two, 43 three, 22 four, five have five, and five have six. (For those behind `CB`, one more for `CB` itself.) The longest are the calls. `extra` and `z_is_0` are hardly ever used, in 2 and 6 of 762 steps.

**5.** That one said what the processor should do for an instruction. This one says it for each cycle of an instruction. **6.** It can't jump freely, it can't count, and it has no variables. It goes from top to bottom, and the only decision that it can make is to skip the rest.

## Chapter 11

**1.** `00`, with Z, H and C at 1. And `0F`, with N and H at 1. **2.** `47` + `36` = `7D`, and since D is more than 9, 6 is added: `83`. **3.** `AB`. Both digits are too large, so `66` is added. The result is `11`, and C is 1: 111. **4.** Both put 0 into A and set Z. `SUB A` also sets N.

**{@ex-daa}** 600 of 10,000 are wrong, and the first is 7 + 9, which gives 10. It's wrong whenever the two lower digits make 16, 17 or 18.

**6.** The counter of the loop can go down without disturbing the carry between the bytes. **7.** With a mode, the handler may find the adder in the wrong mode, and has to set it right first. With an instruction, all that matters is in the flags, and they're saved anyway.

## Chapter 12

**1.** `C0`: the result is 0, and it was a subtraction. **2.** Two cycles. Without the overlap it would be three: fetch, read, and add. **3.** The first of the three cases. It would read the box into Z, and then put it into register number 6, which doesn't exist. So it would do nothing in two cycles.

**{@ex-same12}** `XOR` gives 0 only if both are the same. Adding `FF` makes a carry unless A is 0, and `ADC` brings it back into A.

@exr 12_same.rb 11-16 #ans-same12 | No jump.

**5.** Buses need fewer wires but only one thing can be on each at a time, so instructions take more cycles. Multiplexers need more gates. **6.** Only the plans, if the code is in a row where the bits stand for BC: then `pair_hi` is B and `pair_lo` is C. It takes one step for each addition.

## Chapter 13

**1.** The low bytes: `FF` + `01` = `00` and a carry. The high bytes: `1F` + `00` + 1 = `20`, with a half carry. So HL is `2000`, H is 1 and C is 0. **2.** Four, and three. **3.** Get a byte into Z, get a byte into W, write A to the address WZ, fetch.

**{@ex-invent}** Three steps, one name, one line for the assembler.

@exr 13_invent.rb 5-5 #ans-invent | Neither the processor nor the ALU was changed.

**5.** Through A, one half after the other: `LD A,L`, `SUB E`, `LD L,A`, `LD A,H`, `SBC A,D`, `LD H,A`. **6.** Adding 1 is easier than adding anything. A bit changes only if all bits below it are 1, and that can be found out with a tree of ANDs, as in the exercise about the quick carry in Volume 1.

## Chapter 14

**1.** To `014C`: the address behind the instruction is `0152`, and `FA` is −6. **2.** `12` in `CFFF` and `34` in `CFFE`. **3.** 6 + 4 = 10 cycles. If the subroutine itself takes only two or three, it's better to write it out each time. **4.** It calls `0038`. If a processor reads where nothing is, it gets `FF`, so it ends up at `0038`, and a program can notice it there.

**{@ex-larger}** `CP C` sets the carry if A is smaller.

@exr 14_larger.rb 7-11 #ans-larger | The larger one of B and C.

**{@ex-copy14}** 13 cycles for each byte with a counter of 16 bits, and 10 with two counters of 8 bits, one inside of the other.

**7.** `12F0`. The lower half of F is always 0.

## Chapter 15

**1.** `SWAP A`; `BIT 0,(HL)`; `SET 7,A`. **2.** `8B` with `RLCA`, `8A` with `RLA`, `5C` with `SWAP A`. **3.** `ADD A,A`. It's one byte and one cycle. **4.** For a 1, the addition takes 2 cycles, but the jump isn't taken, which saves one. With 255 that's eight times one cycle.

**{@ex-divide}** It's division as on paper. Bring down the next digit, see if C fits in, and if it does, take it away and write a 1.

@exr 15_divide.rb 9-16 #ans-divide | 1000 ÷ 7 = 142, and 6 are left over, in 182 cycles.

**6.** On this page all three kinds of plans depend on whether the operand is `(HL)`. The code could be made into a shorter one before the ROM, or the plans for one row could be used for all eight.

## Chapter 16

**1.** Sooner or later it runs into a small loop, and then the same few instructions come again and again. **2.** About 5000. But the codes aren't equally likely. A certain one behind `CB` comes up in one of 1280 instructions, so it takes 13,000 to see it ten times on average, and chance makes some of them rarer.

**{@ex-mistakes}** The numbers are in the text. The test wouldn't find a mistake in the four instructions that are left out, and none that's also in the model.

**4.** Those where an instruction takes too long or too short, but reads and writes the right things. **5.** At `FF00`, for the instructions with `LDH`, and around the ends of pages, where a carry has to go into the high byte.

## Chapter 17

**1.** The RAM in the cartridge; the working memory; the device for the picture; and the working memory again, box `D800`. **2.** 8192 × 7 = 57,344 cycles, or 3.3 pictures. **3.** Above the upper edge. They're in line 72 of the map, and the glass begins at line 100.

**{@ex-name}** `boot_rom` takes a word, and the text of the program can be changed. It's enough to use `FF43` instead of `FF42` and to count the other way.

**5.** When the first program of their own starts, it's already gone. **6.** The next instruction comes from the cartridge, from an address that nobody has prepared.

## Chapter 18

**1.** 5 × `4000` + `0321` = `14321`. And `1234`, because that's bank 0. **2.** 64 banks, so six bits. **3.** Bank 3. Bank 1, because 0 becomes 1. Nothing. The RAM is unlocked.

**{@ex-far}** The number of the old bank goes onto the stack. A variable says which bank there is now, because the chip can't be asked.

@exr 18_far.rb 16-26 #ans-far | `JP HL` does the call, since there's no `CALL HL`.

**5.** Between the processor and the RAM chips. **6.** Everything that changes: positions, points, the plan of the level as it is at the moment. Pictures, music and the levels as they are in the beginning can stay in the ROM.

## Chapter 19

**1.** Both have bit 2 set, so it's the timer, at `0050`. Afterwards `asked` is `02`. **2.** Five cycles if it was asleep. Otherwise the rest of the instruction comes before that, so up to 11. **3.** From the top: A and F, if the handler has saved them, then the address in the subroutine, then the address to which the subroutine will return.

**{@ex-lost}** Two pictures, and it goes wrong in both: after 3 comes 100, and after 244 comes 100. With `PUSH` and `POP` nothing is lost.

**5.** It's remembered in `asked`, and its turn comes after `RETI`. If it asks twice, one of them is lost, because there's only one bit. **6.** When you don't know in advance which devices there will be. **7.** Up to twice as long, if there were nothing but the processor. But the glass, the memories and the clock itself need power too.

## Chapter 20

**1.** 2, 0 and 1. **2.** It's 20 cycles, which is 80 ticks. That's just too late, and that's why our program asks for line 47, and the ground begins in line 48. **3.** `08`, and 144 interrupts.

**{@ex-everyline}** The table lies at an address that ends in `00`, so the number of the line can be put into L as it is.

@exr 20_wave.rb 8-13 #ans-everyline | The handler, in every line.

@pic ex20_wave.png 60 #fig-awave | All by itself.

**5.** Keep the status bar in the first rows of the map and set `scx` to 0 for them, then change it in the last line of the bar. **6.** A loop that asks for the line until it's right. The processor can't do anything else while it's waiting, and it can't sleep.

## Chapter 21

**1.** Row 5 is chosen, and bit 3 is 0: start. **2.** 16, and 11 (5 and 6). **3.** Whether any button in a column is down, but not which one. That's enough to find out if anybody is there.

**{@ex-walk}** Read the buttons once for each picture, right after its end.

**5.** At the fourth corner it sees a key that isn't pressed. The current goes the long way round, through the three others. It can happen here too, with right, left and A held down: B seems to be pressed as well. (Keyboards for typing have a small part at every key, a *diode*, that lets the current through in one direction only.) **6.** `KEYS` takes 42 cycles of 17,556, a quarter of a percent.

## Chapter 22

**1.** `98 A0 2A 20`. **2.** Lines 14 to 21. **3.** `FC`, which is 252. It's not on the line. **4.** With tall objects it's three next to each other in two rows, so six. Three are on each line. Three such figures use nine of the ten places.

**5.** You'd have to compare each new one with those that are already in the slots, and throw out the one furthest to the right. That's ten more comparisons and a second chain. **6.** For a name you open the book somewhere in the middle and go on from there, which works because it's sorted. For a number you'd have to read it all. An associative memory answers both at once.

**7.** 20 slots and a longer chain. All 40 are looked at anyway, so the 80 ticks are enough. But fetching 20 objects would take up to 220 ticks, and then a line would be too short.

## Chapter 23

**1.** The background with color 2. And again the background, since its color isn't 0 and the object is behind it. **2.** 181 + 110 = 291 ticks. After the first 80, that leaves 85 for the rest. **3.** Only where the background has color 0.

**{@ex-four}** `20`, `40` and `60` in the last byte, and `80` for the one behind the hill.

@pic ex23_four.png 55 #fig-afour | Four fish. A fifth one swims in front of the hill, and the sixth is behind it, so you can't see it at all.

**{@ex-planted}** `23_mistake.rb` has all six. It changes the text of `Screen` and then runs the scenes with it.

**6.** The background. The left object is fetched first and gets the place in the queue. It's behind the background, and nobody asks the right one any more. **7.** When there are more than ten in a line, the game puts others first in every picture. So each of them is seen some of the time. **8.** A memory for a whole line, 160 dots, that's filled while the line before is being shown. Most later machines did it like that.

## Chapter 24

**1.** 2 + 2 + 1 + 1 + 3 is 9 for each byte, so 1440, and one less for the last jump. **2.** 2 + 40 × 4 − 1 = 161. The copy takes 160. **3.** `DE`. Only the high byte can be given, so the list must begin at an address that ends in `00`.

**{@ex-flicker}** In one picture you see apples 0 to 9, in the next 10 to 19. On the real glass, which is slow, they look like twenty pale ones.

**5.** The program can work on it at any time, and the glass never shows a figure of which only one half has moved. **6.** `enable`. If it stays 0, the processor waits. Chapter 34 does just that.

## Chapter 25

**1.** Speed 0 has 4096 steps a second. Four of them are enough: `again` is 252, and `how` is 4. For 60 it would take 68.27 steps, and that can't be done. **2.** 256 steps of the slowest speed, a sixteenth of a second. Let the handler count 960 of them. **3.** After 6, and then after 56.

**{@ex-tens}** One round takes exactly 65,536 cycles.

@exr 25_tens.rb 22-26 #ans-tens | `INC` doesn't touch C, and `DAA` would see an old carry.

**5.** No, the counter goes on. A beat is lost only if the next one comes before the last one has been served. **6.** It works well if a player has done something just before, since nobody can press a button at exactly the right millionth of a second. It doesn't if the program always reads it after the same number of cycles.

## Chapter 26

**1.** `80` and `7F`. **2.** At 1024 bytes a second it's 0.156 seconds, more than nine pictures. **3.** With two leaders, each sends when it wants to and reads whatever happens to be on the wire. With none, both wait for ever.

**{@ex-word}** The leader lets a moment go by before each byte, so that the other one can put its byte in place.

@exr 26_word.rb 34-37 #ans-word | After each byte the next one is sent.

**5.** There has to be a sign for the beginning, a start bit, like the keyboard's in Volume 4. From there the receiver measures the time. With 5 percent, after ten bits it's half a bit off, and the last one is read wrong. **6.** It must not use the timer or anything else that's different on both sides for a random number. Usually one side makes a number at the beginning and sends it over.

## Chapter 27

**1.** 131,072 ÷ 262 = 500, so 1548. The lowest note has 131,072 ÷ 2048 = 64 waves a second. **2.** 48 beats, which is 0.19 seconds. **3.** `F4`. 15 steps in 64 beats would be one step in 4.3 beats, and 4 is the closest. **4.** At 32 steps before the end it's 4096, at 33 it's 3972. That's three percent, half the way to the next key on a piano.

**{@ex-scale}** The largest difference is about one wave in 550.

```out
1750   440.0 wanted,  439.8 heard
1783   493.9 wanted,  494.6 heard
1812   554.4 wanted,  555.4 heard
1825   587.3 wanted,  587.8 heard
```

**6.** Only four shapes, and only two levels at a time. The program is free to do everything else.

## Chapter 28

**1.** Eight times `FF` and eight times `00`. And `00 11 22`, up to `FF`. **2.** 111, 011, 001, 100, 010, 101, 110, and then 111 again. Seven of eight. **3.** The XOR of two zeros is 0. The register is filled with ones whenever a note begins.

**{@ex-sine}** The wave has 219.9 periods a second, like the stair. The short noise repeats after 127 steps, so with 8, 16, 32 and 64 ticks for each step it's 4128, 2064, 1032 and 516 times a second. That's four octaves of the same tone.

**5.** Yes, and without ever being wrong. The last 15 bits are all that there is in the register. **6.** It can change the tone color while a note is playing, or play a recording, 32 numbers at a time.

## Chapter 29

**1.** `DE`: the upper half is for the left with voices 1, 3 and 4, the lower for the right with 2, 3 and 4. **2.** `FF1F` to `FF23`, and the first of them isn't used. `FF1E` is the last register of the wave: it starts the note. **3.** 16 × 12 beats at 64 in a second are three seconds. With 9 it's 2.25.

**{@ex-echo}** The number of the note is one behind, and the loudness begins at 4 instead of 10.

**5.** The shot is more important, and nobody will miss one beat of the drum. So the player keeps quiet with this voice for as long as the shot lasts. **6.** 64 bytes for the notes and 16 for the shape. Three seconds of sound would be nearly 100,000 numbers.

## Chapter 30

**1.** The speed becomes `$01A0` first, so it's 1.63 dots, and then 1.75. **2.** The speed goes from −`$0240` up by `$20` in each picture, so it's 0 after 18. Up to then it's risen by 19 dots. **3.** 9999. Then it begins again at 0000.

**{@ex-saved}** We let the game begin with 25 points and don't touch the button. If the best was 12, `4B 42 25 00` is written, and if it was 37, nothing is. (It's written twice in a row, because both wings touch the rock and each of them ends the game. It does no harm.)

**5.** 1140 cycles. You could note in which line it ends, by reading `FF44`, and keep the largest number. Or see the next chapter. **6.** It would play better. But if the bat weren't drawn at all, or in the wrong place, it wouldn't notice.

## Chapter 31

**1.** 10 cycles. 4096 × 10 are 40,960, and that's 39.06 milliseconds. **2.** About 1100 in this picture, so some 66,000 in a second, of a million.

**{@ex-late}** Usually 378 cycles after the end of the picture, and at most 556 in the pictures that we looked at. That's half of the time.

**4.** The work after a picture has to be done in 1140 cycles, whatever happens afterwards. With a tenth of the clock it would reach far into the next picture. **5.** Touching rock could be found by the screen: it knows when a dot of the bat and a dot of rock are in the same place. Some machines had this. For two comparisons in a picture it isn't worth it. **6.** The processor, the memories, the timer and the buttons. For the finder, somebody has to look at the picture. Or you measure how long a line takes, because objects make it longer.

## Chapter 32

**1.** 3451. That's how often you have to multiply 499/500 by itself to get below a thousandth. **2.** It needs very little space, and you can compare thousands of results with one look. But when it fails, you only know that something is wrong somewhere.

**{@ex-blind}** With the old list nothing is found in 59,024 instructions. With any byte it's found after 4833.

**4.** Anything that we've misread in the documents, for example which flags `DAA` changes. **5.** Make it do something that you can see from outside with as few instructions as possible, such as writing to one box in a loop. Then add one instruction at a time.

## Chapter 33

**1.** Red is 31, so `1F 00`. For gray take 16 of each: 16 + 512 + 16,384 = 16,912, which is `10 42`. **2.** 32 for the background and 24 for the objects, as long as the palettes stay the same. Four in a square. **3.** 128 bytes, and a thousand cycles.

**{@ex-evening}** 16 numbers were changed.

@pic ex33_evening.png 60 #fig-aevening | The same bytes in both picture memories.

**5.** A sky that goes from dark to light from line to line, with hundreds of colors in one picture. **6.** The lower four bits in the last byte of an object. An old program may have left anything there. So the real machine has a switch that makes it behave like the old model.

## Chapter 34

**1.** 2280. The copier for the objects still needs 160, but they're half as long. **2.** 144 × 32 ticks are 1152 cycles, 6.6 percent. **3.** At tick 371. There are 85 left, more than twice as many as a block needs.

**{@ex-bylines}** In eight lines, from tick 256 to 287 in each.

**5.** The memory is asked in one tick and answers in the next, so it takes at least two. For more you'd need a quicker clock, or a memory that's asked for the next byte before the last one has arrived. **6.** It's remembered in `asked` and comes when the processor goes on. If all 128 blocks are carried at once, that's up to 4096 ticks.
