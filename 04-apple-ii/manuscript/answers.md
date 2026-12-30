# Answers to Selected Exercises

Try the exercise first. Every program and circuit here has been run, and the files are in `04-apple-ii/exercises`. They have more in them than we can print. Those that change one of the lab circuits do it with `change`, from Chapter 7: in the listings you'll see pairs of texts, the old one and what's put in its place.

## Chapter 1

**1.** 1920 boxes, and two bytes in each cycle. **2.** 40 cycles, which is 39 microseconds. **3.** 1024, and it needs 960 of them.

**{@ex-budget}** 373 million bytes in a second, and nearly nine dots in each of our ticks.

**5.** A flip chart remembers by itself. The bulbs don't, but the register does, and it's wired to every bulb, so nobody has to do anything. Most calculators light their digits one after the other, very quickly, and need a circuit that never stops, just like a television. **6.** There'd be no quarrel about who may use the memory. But a program that wants to know what's on the screen, or to move it up, would have to keep a copy of its own.

## Chapter 2

**1.** 1000 ÷ 14 is 71, and 6 are left over. So it's tick 6 of column 6 in line 1. **2.** Columns 53 to 64, so 12 × 14 = 168. **3.** 64.1 µs, or 65.5 columns. You can take 65 or 66.

**{@ex-europe}** Two numbers change: `line` goes to 311, and the long pulse moves to lines 248 to 251.

@exr 02_europe.rb 5-8

There are 50.43 pictures in a second. **5.** Column 48 of lines 0, 1, 2, 3 and 4.

**{@ex-onecount}** The column would be the count divided by 14 and then what's left of that after dividing by 65, and for the line you'd divide by 910. None of these is a round number in binary, so each needs a real division, in every tick. Three small counters do the same with nothing but comparisons.

## Chapter 3

**1.** The long pulse ends with line 227. Lines 228 to 261 are 34 lines, so it's 34 × 910 = 30,940 ticks. **2.** `x` could never count, since sync is 0 during the whole picture. **3.** 14, since a column is seven dots of two ticks.

**{@ex-shifted}** With the pulse at column 73, which is 25 columns late, there are 15 columns of the picture left. With 74, the next line begins to show on the right. So there's always something in the window. Without the long pulse, the bottom of the frame was in row 157 when we tried it.

**{@ex-triangle}** 40 columns to 192 lines is 5 to 24. So a spot is light if 24 times the column isn't more than 5 times the line. Both products take one adder.

@exr 03_triangle.rb 6-11

**{@ex-ramp}** Give each spot in a small pattern a number from 0 to 7, in such a way that neighbors get very different numbers. A bar with brightness 3 lights the spots 0, 1 and 2.

@exr 03_ramp.rb 10-15

**7.** That's still far below 1024, so it would work as it is.

## Chapter 4

**1.** `3E 02 02 1E 02 02 3E`. **2.** `35` is 53, and 53 × 8 + 3 = 427. **3.** `61` without the two highest bits is `21`, which is `!`. And 13 is the drawing of `M`.

**{@ex-glyph}, {@ex-mirror}** `04_signs.rb` shows both. With the bits in the opposite order, each letter is turned round, but the letters are still in the right order, because the shift register only ever holds one of them.

**{@ex-big}** Every dot is four ticks wide, so the register has 28 bits and is loaded in every second column. Each row is shown twice if you use bits 3 to 1 of the line in place of 2 to 0.

@exr 04_signs.rb 28-35

**7.** The two memories, one after the other, and the way from the counter must fit into one tick. A register between the letter and the font would help. Then the dots come from the letter of the tick before, but since the column has been the same for 14 ticks, nothing else has to change.

## Chapter 5

**1.** `07F7` and `063C`. **2.** `0633` is line 12, column 11. `067B` is one of the holes. **3.** 896, 80 and 1015. **4.** Five: `C8 C5 CC CC CF`.

**{@ex-straight}** 40 × *r* is 32 × *r* + 8 × *r*, which is one adder, and the column is another. The original gets by with one. A page in the Apple's order looks like this on such a screen:

```out
THIS IS LINE 0
THIS IS LINE 8
THIS IS LINE 16
        THIS IS LINE 1
        THIS IS LINE 9
        THIS IS LINE 17
```

The lines go to the right by 8 places after every third one. Those are the holes.

**{@ex-late5}** Everything is one place further to the right. In tick 0 the RAM still shows the byte for the last address.

**7.** No. `letters` looks at one dot out of two ticks and only at the 192 rows in the window. A picture in which the second half of every dot was missing would be read without a complaint.

**{@ex-cols}** A memory with 24 boxes of two bits, with `line[7..3]` as the address. One bit goes to the XOR in place of bit 7, or together with it, and the other to the AND with `showing`.

## Chapter 6

**1.** At the end of tick 13, and it's there from tick 1 of the next cycle on. **2.** Nothing at all. The address changes one tick later too, so everything has moved by a tick. **3.** 2 + 2 + 2 + 3 = 9 cycles, or 126 ticks, not counting the reset.

**{@ex-few6}** With 14, 7, 3 and 2 ticks, A is 42 in the end. With one it stays 0. The byte comes one tick after the address, so the processor needs that tick.

**{@ex-turbo}** `last` compares `tick` with 1 or with 13, and that's all.

@exr 06_turbo.rb 23-24

**6.** A flip-flop looks at `enable` only at the clock's edge. If it flickers before that, nobody sees it. A clock is looked at all the time.

## Chapter 7

**1.** The byte in tick 7 is the answer to the address in tick 6, and that was still the screen's. **2.** Two in each cycle, so about two million. The screen uses 460,800. **3.** One round has 25 cycles, so 6400. That's a bit more than a third of a picture.

**{@ex-bounds}** From 5 to 12. With 4, the screen gets a wrong byte. With 13, the processor does.

**{@ex-watch7}** `INC $0400` and `JMP` take 9 cycles, so the letter changes seven times in each line of the television. Each of the eight rows belongs to a different one.

```out
#######
###..##
###.###
#....##
###.###
#.#####
#.###.#
#######
```

**6.** It couldn't, since the RAM needed nearly the whole cycle for one byte. Here it's fourteen times as fast as the processor.

**{@ex-third}** The processor's address has to be there in tick 12 at the latest, and for a write in tick 13. So the third user could have, say, ticks 7 to 9 and take its byte at the end of tick 10.

## Chapter 8

**1.** RAM, nobody, ROM, nobody. **2.** 0. **3.** Bits 13 and 12 are both 1, so it's `2FFC`. **4.** 6400 cycles, or 6.3 ms.

**{@ex-centre}** Line 12 begins at `0628`, and column 12 is at `0634`. Put that in the `STA` behind the `ORA`.

**{@ex-memtest}** Page 0 has the pointer, and on a machine that uses its stack, page 1 has to be left alone too.

@exr 08_programs.rb 19-31

It prints `C0`: that's the first page that forgets. So there are 192 pages, or 48K.

**7.** In ours, the multiplexer takes one of them and nothing happens. If they share the wires, one may pull a wire up while the other pulls it down. The byte is rubbish, and the chips get warm.

## Chapter 9

**1.** Before: 39, 5 and `0680`. After: 0, 6 and `0700`. **2.** 48 bytes. The routine in the original has only 24, and hardly anybody understands it at first sight. **3.** Otherwise there'd be an `M` on the screen for every new line.

**{@ex-fastscroll}** 14 cycles for each letter in place of 16, so it's 12,666 cycles in all. The program has 242 bytes. The addresses are built in, so `LDA` and `STA` save a cycle each. To get further, you'd have to do without the loops: two instructions for each letter, 8,280 cycles, and more than five thousand bytes.

**{@ex-window}** One box, with the number of the first line that moves. `SCROLL` begins with that instead of 0. The Apple II has it at `22`.

**{@ex-hook}**

@exr 09_programs.rb 48-51

The address of `CHANGE` goes into `36` and `37`. **7.** For a moment two neighboring lines are the same. In which direction you copy matters even more: if you began at the bottom, each line would be copied over before it had been saved, and you'd end up with 24 times the last one.

## Chapter 10

**1.** `0 00001111 1 1` and `0 01011010 1 1`. (`5A` is the same from both sides.) **2.** Not if they're both among the nine bits. The number of ones stays odd. **3.** 1432 and 857. 4095 is nearly five short bits and nearly three long ones, so it's fine for both.

**{@ex-late10}** Not a single tick. Both wires go through two flip-flops, so the data must be there when the clock falls. That's why a keyboard changes it half a bit earlier.

**{@ex-spike}** The receiver counts it as a bit, and the next byte is lost. The careful version keeps the last eight looks at the wire and changes its mind only if all of them agree.

@exr 10_wires.rb 38-40

It also forgives data that comes up to eight ticks late. **6.** A single wrong bit in the byte is noticed only by the parity. If two bits are lost and the wires happen to fit, only the last bit may tell.

**{@ex-send10}** See `10_sender.rb`. Eleven bits go into a shift register, a counter makes a bit 1192 ticks long, and the clock is 0 in the middle half of each. All 256 bytes come through.

## Chapter 11

**1.** `12 1C F0 12 F0 1C`. Shift goes on, an `A` is typed, shift goes off, and the last two do nothing. **2.** `14A`, or 330. **3.** That neither is down.

**{@ex-ctrl}** It doesn't need more boxes. 64 is bit 6, so it's enough to make that bit 0.

@exr 11_keyboards.rb 27-28

**{@ex-arrows}** One more flip-flop remembers the `E0`, and an `F0` in between mustn't make it forget.

**{@ex-twokeys}** One flip-flop for each of the two keys, and an OR.

**{@ex-buffer}** The memory has eight places. The counters for writing and reading get one bit more than they need, so that you can tell a full queue from an empty one. When it's full, `store` stays 0 and the new letter is dropped. That's better than losing the first ones, because you see at once what's missing.

@exr 11_buffer.rb 22-25

## Chapter 12

**1.** `C005` is the same as `C000`. `C01A` gives 0, and takes the letter. **2.** 0, because nothing answers a read there. **3.** `41`, and then `C1` again.

**{@ex-slowflash}** Use `fields[3]` for `flash`.

**{@ex-caps}**

@exr 12_programs.rb 6-12

**{@ex-lost}** It loses none, even if the bytes follow one another without a gap. One byte takes 8,800 ticks on the wire, or 630 cycles, and for an ordinary letter `GETLN` needs fewer. Only a scroll, with its 16,373 cycles, is longer. If you go on typing just after Return on the last line, up to 25 codes go by.

**7.** Three times, once for the read and twice for the write. It doesn't matter, since the flag is 0 after the first.

**{@ex-keyirq}** `irq_n` is `~waiting`. The handler loads `C000`, touches `C010`, puts the letter into the queue and moves the mark for its end. `KEYIN` then waits until the two marks differ. And everybody who changes both marks has to think of the critical sections in Volume 3.

## Chapter 13

**1.** `G` gives `77`, and adding `89` makes `00`. The space gives `10` and then `99`. Both are below `FA`. **2.** It shows box `2345`. If you only press Return, you get a new star. **3.** `FC58G`.

**{@ex-timestable}** `300:A9 C1 20 ED FD 18 69 01 C9 DB D0 F6 60`, and then `300G`.

@exr 13_programs.rb 12-21

**{@ex-ascii13}** Before `FIRST` moves on, look whether it's the last box in its row. If so, go through the eight boxes once more and print them as letters.

```out
0300- C8 C5 CC CC CF 00 00 00 HELLO...
```

**{@ex-moveblock}** `COPYTO` keeps the first number, and `COPYIT` does the work.

@exr 13_programs.rb 86-99

**7.** A key that pulls the reset pin, and that's what the Apple II has. The registers and what was on the screen are lost. The RAM isn't touched, so your program is still there.

## Chapter 14

**1.** `LDA` touches `C054`. `STA` with X at 5 reads `C055` first and then writes to it, so it touches it twice, which makes no difference to a switch. **2.** You want to see the messages of the ROM. The original has no reset for these switches, so its program has to touch them. **3.** `08A8`.

**{@ex-dark14}** One line in the board, and a loop before the switch is touched.

@exr 14_dark.rb 7-9

@exr 14_dark.rb 17-19

Now all 60 pictures are right.

**{@ex-split14}** Wait until bit 7 of `C019` goes from 1 to 0. Then the spot is at the top left. 96 lines later, or 6240 cycles, touch `C055`, and when it gets dark again, `C054`. The upper twelve lines come from page 1 and the lower ones from page 2.

**6.** With the RAM, writing the same byte fourteen times does no harm, except that in the screen's half it would go to the wrong box. Taking the letter fourteen times is harmless. **7.** `STA` would do the same, but on a device where it does make a difference, a needless write is worse than a needless read. `BIT` leaves A alone.

## Chapter 15

**1.** Bit 0 of `3FD0`, and bit 6 of `2027`. **2.** 24 level lines, one in every eighth row. **3.** One dot in every seven, in those rows.

**{@ex-hline}** The first and the last byte need a mask, and the ones between are `7F`. For 240 dots it takes 1143 cycles, and `PLOT` takes 59,401.

@exr 15_dots.rb 32-41

**{@ex-shape}** At a given byte it's 16 rows with two `STA`s each. To put it at any dot, you have to shift every row by up to six places, and it can run into a third byte. Programs that had to be quick kept seven copies, already shifted.

**{@ex-table15}** 115 cycles for a dot, with the loop around it, instead of 247.

**7.** XOR needs no memory for the background and no second routine. Where two things cross, the dots go out, and that looks like a hole. For a pointer or a frame it's fine.

**{@ex-280}** In C, for instance. The original takes the column in X and Y together.

## Chapter 16

**1.** `0110` has red 17, green 59 and blue 91 percent: 43, 150, 232. `1001` has 83, 41 and 9: 212, 105, 23. **2.** 912 ticks for 65 cycles, so 1,020,484 in a second. **3.** `03 00`: two light dots side by side are a whole wave.

**{@ex-curve16}** Where the curve is steep, there are single dots, and they're violet or green. Draw each dot with its neighbor on the right. Then the middle is white, and only the edges have some color, which can't be avoided.

**{@ex-mix16}** Orange in one row and black in the next looks brown from a distance. Violet and white rows make a pink.

**6.** In the last half dot of the first byte, the dots of the late one haven't begun yet. Our circuit repeats the last dot, so there's a thin stripe of another color. In the original it depends on what was there too, and people who drew pictures for it learned to put the borders where it doesn't show. **7.** The colors came out wrong or not at all. They needed a card that made the European signal, and a different clock.

## Chapter 17

**1.** `F9`. **2.** The upper half is dark red, and the lower half green. **3.** 14 ticks wide and four rows high. A row is as high as two ticks are wide, so it's 14 to 8.

**{@ex-setblock}** That's `SET` in Chapter 26.

**{@ex-notlong}** Color 3 is violet in one line and green in the next, and so on. In the lab: `186 69 255`, then `69 186 0`. A real television would show the same with the dots of Chapter 16, because its clock goes on from line to line.

**7.** The table has sixteen boxes with `00`, `11`, `22` and so on. `TAX` and `LDA TABLE,X` take 6 cycles in place of 14. **8.** Violet is `1100` and green is `0011`. Depending on where the border is, you may get two or three light ticks in a row that belong to neither, and a blue or whitish stripe.

**{@ex-double17}** Two bytes in each cycle. With a second RAM next to the first, both get the same address and give one byte each. That's what Apple did.

## Chapter 18

**1.** 54 gives 1154 cycles and 442 waves, half a percent too high. **2.** It has to be halved. Half of `PITCH` isn't quite enough, because of the 20 cycles that don't depend on it. **3.** Three times in a row. The first two cancel each other, but for a small jerk, so you'd hear nearly the same.

**{@ex-siren}** Call `TONE` for a short time, change `PITCH` by one, and so on. It goes from 200 waves in a second up to 580.

**{@ex-pwm18}** The averages go back and forth between 0.26 and 0.74, about 200 times in a second, so you hear a note of that pitch.

@exr 18_sounds.rb 35-47

**7.** One cycle in 65 is longer, so a wave is longer or shorter by a tick or two. It's a very small error, and it comes 15,700 times in a second, close to the limit of what people hear. No.

**{@ex-noteunit}** A register for the number, a counter and a flip-flop. If the counter compares with *equal*, and the new number is smaller than where the count is, it'll go once all the way round. So reload it at the end of each half wave, and don't let the new number in before that.

## Chapter 19

**1.** Yes, it's running. Ours starts again, so the answer is right. In the original it would be too small. **2.** 6 or 7 steps of the knob for each column.

**{@ex-both19}** With the counter in it, one round has 32 cycles, no matter where the knobs are. The largest number is 88.

@exr 19_programs.rb 13-24

**{@ex-draw19}** Call `PREAD` for both knobs. The one for up and down has to be made smaller, because there are only 192 rows. Taking away a quarter does it.

**5.** In the original you have to wait until the timer has gone off before you start it again. **6.** Movement, since the mouse can be picked up and put down somewhere else.

**{@ex-adc}** The program makes the average of the signal larger and larger until the comparator changes its mind. Then the average is equal to the voltage. If you try the bits from the highest to the lowest, eight steps are enough for 256 values.

## Chapter 20

**1.** `C700` to `C7FF` and `C0F0` to `C0FF`. **2.** The keyboard and the switches are there. **3.** `LDA $C091` and `STA $C090`.

**{@ex-anyslot}** Here's the whole program. We tried it in slots 1 and 4.

@exr 20_slots.rb 8-31

**{@ex-clockcard}** Whoever reads box 0 gets the low half, and in the same moment the high half is put aside. Box 1 shows what was put aside.

@exr 20_clock.rb 28-28

**6.** See Chapter 8, Exercise 7. **{@ex-moreRom}** A card turns its 2K on when somebody uses its page `Cn`, and all cards turn theirs off when somebody touches `CFFF`. That's the original's rule, and it works as long as every program on a card touches `CFFF` before it begins.

## Chapter 21

**1.** 3, 0, 1, 2, and for track 4: 1, 0. **2.** 68 × 3 = 204 ms. **3.** On the inner ones.

**{@ex-steps21}** In our drive the arm stays where it is. A real one stops halfway between the two coils, on a quarter track. A few programs used that to make their disks hard to copy.

**{@ex-fast21}** 32,768 ticks, which is 2.3 ms. With 32,000 the arm falls further and further behind, and after 56 steps it's on half track 62 instead of 66.

**6.** It could write some tracks at the odd places. A program that copies the even ones finds nothing there.

**{@ex-write21}** A wire for the pulses and one that says "write now". In every tick 28, the bit under the head becomes what's on the wire. Since our surface is a memory with bytes, you'd have to read the byte, change one bit and write it back.

## Chapter 22

**1.** `D5` and `CB`. The zeros in between are skipped. **2.** The second zero is found 140 ticks after the last pulse, so three bits must take longer than that. A bit may be as short as 47 ticks. **3.** Nothing. An empty register stays empty.

**{@ex-starts22}** Four at most.

```out
5: E7 F9 FE FF FF FF
6: CF F3 FC FF FF FF
7: 9F E7 F9 FE FF FF
```

**{@ex-slowdisk}** `C3` has four zeros in a row, and the error grows with each. From `22_steps.rb`:

```out
FF 11111111  from 43 to 70 ticks a bit
96 10010110  from 47 to 65 ticks a bit
C3 11000011  from 51 to 61 ticks a bit
81 10000001  from 53 to 60 ticks a bit
```

**6.** One would do as well, but it takes twice as many bytes to get into step. **7.** Every 1 sets the count to 0, so all that matters is the speed over two or three bits. If we measured from the beginning, an error of one part in a thousand would be too much after 500 bits.

**{@ex-adjust22}** The state, the pulse, and whether the byte has been complete for a while. Out come the next state and what the shift register should do: nothing, clear, or push in a 0 or a 1.

## Chapter 23

**1.** `EE` and `EB`. `ROL` with C at 1 makes `DD` of the first, and `DD` AND `EB` is `C9`. **2.** Only `B7`. `C9` has two pairs of zeros, and `D5` no two ones side by side. **3.** 4096 of 6250 bytes, or 66 percent. The code takes up most of the rest. **4.** The pairs give 2, 1 and 3, with the two bits turned round. The six high bits are all 0.

**{@ex-old23}** 34, and 32 without `D5` and `AA`. A sector takes 411 codes, and 13 sectors fit on a track. That's what Apple's first disks had.

**{@ex-break23}** It finds every single wrong bit. If two codes next to each other are exchanged, it notices nothing, since XOR doesn't care about the order.

**7.** Read it again. The dust may be gone on the next turn. After a few times, move the head away and back, and if that doesn't help either, tell the person.

**{@ex-code10}** For instance: begins with a 1, never more than two zeros in a row, and doesn't end with two. That gives 230, so it's not quite enough. You'd have to allow some that begin with a 0, and then the card needs another way to find the beginning of a byte.

## Chapter 24

**1.** 27 cycles. **2.** It finds both. When a byte isn't the one it wants, it looks whether that byte might be a `D5`. **3.** If the disk is slow, the program goes round its waiting loops more often and nothing is lost. If it's fast, there are only two cycles to spare in `HIGHS`.

**{@ex-two24}** All four fail. The round has exactly 32 cycles, and that looks right, but one cycle in 65 is two ticks longer. So the program falls behind by a tick for every byte, and after a hundred or so it's too late.

**{@ex-speed24}** With 55 ticks all is well. With 54, two of four failed when we tried it, and with 50 no sector can be read at all.

**{@ex-find24}**

```out
in order: 0123456789ABCDEF0123
every other one: 08192A3B4C5D6E7F0819
```

The second one is the order that we'll use in Chapter 25.

**7.** Bytes would go by during the handler. It has to say `SEI` first. **8.** 32 cycles for each byte, whenever it likes. It costs a register, a flag, and somebody who clears it.

## Chapter 25

**1.** `50`. **2.** It would miss the one after next too, so leave two sectors in between. Then a track takes three turns. **3.** 0, so it goes to `SAME`.

**{@ex-orders25}** For 48 pages, up to the click:

| Places later | Milliseconds |
| --- | --- |
| 2 | 2780 |
| 3 | 2580 |
| 4 | 3950 |
| 5 | 3950 |
| 7 | 4510 |

Three is a little better than two. With two, sector 0 of the next track comes right after sector 15, while the arm is still moving, and a whole turn is lost.

**{@ex-nodisk}** The program waits for `D5` for ever. The original does the same, and people knew that a drive that doesn't stop turning means that the disk is empty or upside down. It would be better to give up after two turns and start the monitor.

**{@ex-slot7}** A pointer with `C7` in its high half, and three looks through it.

@exr 25_slots.rb 9-24

**7.** It could, if the disk can be read at all, because every sector says which track it's on. With a new disk, or with one of the odd tracks, it can't.

## Chapter 26

**1.** 120. The ball goes on flying through an empty field. **2.** 255 gives 31 + 3 = 34, and 100 gives 12 + 1 = 13. **3.** `Y` goes up by one row and finds the brick. After the sound, `DY` is taken away again, so `Y` is what it was. Then `DY` is turned round from −1 to 1. `X` has moved on by one.

**{@ex-newwall}** Count the bricks in a box. When it gets to 0, take something away from `SPEED` and jump back to where the wall is built.

**{@ex-flicker26}** Remember where the ball was, draw the new one, and then wipe the old one, unless it's in the same place. As it was, the ball was missing in 7 of 160 pictures. Now it's 1.

**7.** Let it see the ball a few pictures late, and let it turn the knob only a little at a time.

## Chapter 27

**1.** 12.9 million ticks, 918,000 cycles, and 54 pictures. **2.** Nothing in the table needs the keyboard. Without RAM, we'd get to step 3, where the first `JSR` comes back to the wrong place.

**{@ex-stations}** From `27_stations.rb`:

```out
  13.4 ms  the program on the card begins
  89.3 ms  the head is on track 0
 529.9 ms  the table is ready, reading
 622.5 ms  the loader begins
 682.7 ms  the game begins
 682.7 ms  blocks instead of text
1842.8 ms  the motor stops
```

**{@ex-spoil27}** If the bit is in the data, the check fails, and the program reads the sector again and again and never gets on. In the sync bytes, nobody notices.

**5.** It starts again from the beginning. A program can leave a few bytes in the RAM that aren't likely to be there by accident, and look for them after a reset. Later models did that.

## Chapter 28

**1.** `H%,,/`. **2.** A byte and nine cycles, and two boxes on the stack.

**{@ex-lower}** The font gets another 32 drawings, and if bits 7, 6 and 5 are all 1, the screen takes those. `SCREEN` stores every code as it comes, so it needs no change. For the test we drew three letters, and the screen shows `Hello`.

@exr 28_lower.rb 26-27

**5.** The picture, dot by dot, and the sound, and how long a program takes. Not how the circuit does it. **6.** With a third opinion: a real machine, or its manual.

## Chapter 29

**1.** Any answer is good if you've thought of the programs that are there already. Most of them would never use it.

**{@ex-scroll29}** The register is added to the number of the line, and if that's 24 or more, 24 is taken away. `FIND` has to do the same sum, so that line 23 is still the bottom one.

@exr 29_scroll.rb 12-14

`SCROLL` only wipes one line and changes the register. That's 511 cycles, and before it was 16,373.
