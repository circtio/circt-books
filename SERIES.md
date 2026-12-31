# The series

Six volumes, read in order, that teach digital logic design from nothing, with circt as the language throughout.
Each volume starts where the last one stopped and may use only what has been taught before it.
`python3 build/continuity.py 0N` checks volumes 1 to N together.

| Volume | The machine | What the reader needs from before | What it newly teaches |
| --- | --- | --- | --- |
| 1 Building Digital Logic | A checksum scanner | Adding up | Bits, gates, adders, signed numbers, ALU, clock, registers, state machines, memory, testing |
| 2 From Digital Logic to an 8-bit CPU | The reader's own processor, same orders as CPU8 | Vol. 1 ch. 4, 11, 13-20, 22, 23 | Datapath, decoder, controller, conditional jumps, assembly language, pointers, calls and a stack, memory-mapped screen, peripherals, waiting for memory, fixed point, predicting cycle counts |
| 3 To the MOS 6502 | A 6502, in stages, right in every cycle | Vols. 1-2 | Addressing modes, flags in full, shift-and-add multiplying, counting in tens, overlapping two instructions, guessing the page, a stack in memory, interrupts by level and by edge, synchronizers, random and constrained random testing, a second opinion, breakpoints, a small board with a timer, threaded code |
| 4 To an Apple II | A computer around the 6502 | Vols. 2-3 | Buses with several users, address maps, clock phases, keyboard, video from memory, sound, disk encoding |
| 5 To a Game Boy | A console | Vols. 2-4 | Tiles and scrolling, queues between circuits, microcode, a boot ROM that switches itself off, bank switching, sleeping processors, objects and associative memory, DMA, timers, serial exchange, sound circuits, color palettes, two speeds |
| 6 To Linux on RISC-V | A computer for operating systems | All, above all vols. 3 and 5 | 32-bit instructions, a little C, fast adders and the longest path, pipelines with forwarding and guesses, multiplying and dividing in hardware, slow memories, caches and write back, serial ports, traps, modes, pages and TLBs, an interrupt controller, atomic instructions, a disk with DMA, xv6 from the inside, measuring, firmware, starting Linux |

## Handed on from volume 1

- A program is a list of instructions in memory; CPU8's codes 1, 2, 3, 4 and F; fetch, decode, read, execute, write (ch. 16, 23).
- The unanswered question that opens volume 2: "jump, but only if Z is 1" (ch. 23).
- Ideas used all through the series: what is and what's next (ch. 13), taking turns with a memory (ch. 20), invariants and reference models (ch. 19, 21), the first difference (ch. 21).
- Promised for later: a memory whose reads wait for the clock (ch. 15), a serial link without a shared clock (ch. 14), the 6502 (ch. 18).
- The testing tools `drive`, `read`, `check` and `edge` (ch. 4, 12).

## Handed on from volume 2

- The finished processor (`labs/02/12_cpu.rb`): A, `z`, PC, `sp`, `ir`, `data`, `op1`, `op2`, `hi`, `lo`; state numbers as in CPU8; the version with `mem_ready` (ch. 16).
- Five complaints that open volume 3: one register, no carry flag, no index register, one-byte return addresses, no interrupts (ch. 22). The words *index register* and *interrupt* are introduced there, not yet built.
- High byte first in addresses; volume 3's processor does the opposite (ch. 8).
- Promised for later: starting the next order before this one is finished (ch. 16).
- The tools `fill`, `run`, `match`, `show` (ch. 5), the assembler (ch. 9), `quick` and `difference` for the second simulator (ch. 13), deliberate mistakes (ch. 13), prediction against measurement (ch. 20, 21).

## Handed on from volume 3

- The finished processor, `CPU6502` in `03-mos-6502/labs/23_cpu.rb`: all 151 instructions, with `irq_n`, `nmi_n`, `enable` and `ready`. Volume 4 uses this one. The one in the circt library differs from a real 6502 in five ways (ch. 22).
- The model in Ruby (`03_model.rb`), the assembler (`03_asm.rb`), `with_simulator` (`08_fast.rb`), `Bench` (`10_bench.rb`) and the random comparison (`10_random.rb`).
- Reads and writes that nobody wants but a device can see (ch. 11, 12, 14). The Apple II's speaker and disk depend on them.
- Every cycle uses the memory, so whoever else wants it has to find a time of its own. This opens volume 4 (ch. 11, 28).
- `enable` in one cycle out of fourteen, with a clock of 14 MHz (ch. 23).
- A timer that asks until it's answered, an address map, ROM with initial contents and a critical section (ch. 24).
- Promised for later: a circuit that multiplies by shifting and adding (ch. 6), cleverer guesses about branches (ch. 13), wider registers, more than one program and protecting them from each other (ch. 28).

## Handed on from volume 4

- The finished computer, `AppleII` in `04-apple-ii/labs/24_board.rb`, with `Desk` (`desk.pictures`, `desk.look`, `desk.save`), a television that writes down what's on the wire, and `change` (`03_change.rb`), which makes a copy of a component with a line replaced.
- A picture drawn from a memory line by line while the spot moves: counters, margins, sync, a font and a shift register (ch. 2-5). Volume 5 starts from here.
- One memory with two users who take turns inside a cycle (ch. 7), page flipping and tearing (ch. 14), and switches that are addresses (ch. 14).
- Sound made by the processor, and why that keeps it busy (ch. 18). Volume 5 has circuits for it.
- A receiver for somebody else's clock (ch. 10), and one that finds the clock in the bits (ch. 22).
- A boot ROM, a loader and a disk with sectors (ch. 23-25). Volume 6 comes back to booting.
- What this machine can't do: move small figures without redrawing, scroll cheaply, be interrupted by the picture (ch. 29). Those are the first questions of volume 5.

## Handed on from volume 5

- The finished console, `GameBoy` in `05-game-boy/labs/29_board.rb`, with `Pocket` (`02_desk.rb`) and `console` (`17_console.rb`). `34_board.rb` has colors, two speeds and a carrier too.
- Two circuits with a queue between them, each at its own pace, and a word for it: a pipeline (ch. 5). One side may stop the other (ch. 23). Volume 6's processor needs both.
- Plans for every cycle, read from a ROM (ch. 10). Volume 6 can compare: a processor with simple instructions needs none.
- An interrupt as an instruction that nobody has written, with `asked` and `allowed` (ch. 19), and a processor that sleeps until something happens.
- Banks: the clumsy way to have more memory than addresses (ch. 18). Page tables are the better one.
- DMA, and three ways to share a bus: taking turns (vol. 4 ch. 7), taking it away (ch. 24), stopping the processor (ch. 34). The word *arbiter* is introduced there, and a real one is promised.
- A boot ROM that hands over and disappears (ch. 17).
- A test from somebody else that found what ours couldn't, because of what we'd left out of our random numbers (ch. 32).
- What this machine can't do: more than 64K at once, wide sums, more than one program, protection (ch. 35). The words *operating system* and RISC-V are introduced there. Those are the first questions of volume 6.

## Where volume 6 ends

- The finished machine is `Board` in `06-risc-v-linux/labs/34_board.rb`, with `Computer` (`34_desk.rb`). It has 32 bits throughout: the 64-bit processor of the first edition was left out.
- Parts IV and V are about operating systems. First the reader's own small kernel, then xv6 (ch. 35-40). Linux has the last part (ch. 41-42).
- C is introduced in ch. 10 as far as it's needed to read short programs, and grows in ch. 24-32.
- The last chapter goes back to the sheet of paper in volume 1.
