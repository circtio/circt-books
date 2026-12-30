# The series

Six volumes, read in order, that teach digital logic design from nothing, with circt as the language throughout.
Each volume starts where the last one stopped and may use only what has been taught before it.
`python3 build/continuity.py 0N` checks volumes 1 to N together.

| Volume | The machine | What the reader needs from before | What it newly teaches |
| --- | --- | --- | --- |
| 1 Building Digital Logic | A checksum scanner | Adding up | Bits, gates, adders, signed numbers, ALU, clock, registers, state machines, memory, testing |
| 2 To an 8-bit CPU | CPU8 | Vol. 1 ch. 11, 13, 16, 17, 19, 23 | Instruction sets, decoding, sequencing, assembly language, branches, calls, memory-mapped output, programs as tests |
| 3 To the MOS 6502 | A 6502 | Vol. 2 | Addressing modes, decimal arithmetic, status flags in full, two-byte addresses, interrupts, exact cycle counts |
| 4 To an Apple II | A computer around the 6502 | Vols. 2-3 | Buses with several users, address maps, clock phases, keyboard, video from memory, sound, disk encoding |
| 5 To a Game Boy | A console | Vols. 2-4 | Several clock rates, bank switching, tiles and sprites, pipelines and queues, DMA, timers, audio |
| 6 To Linux on RISC-V | A 32/64-bit computer | All | Wide words, pipelined processors, hazards, caches, privilege, virtual memory, device interrupts, booting an operating system |

The right-hand column for volumes 2 to 6 is a plan. It gets refined from the original manuscripts as each volume is written.

## Handed on from volume 1

- A program is a list of instructions in memory; CPU8's codes 1, 2, 3, 4 and F; fetch, decode, read, execute, write (ch. 16, 23).
- The unanswered question that opens volume 2: "jump, but only if Z is 1" (ch. 23).
- Ideas used all through the series: what is and what's next (ch. 13), taking turns with a memory (ch. 20), invariants and reference models (ch. 19, 21), the first difference (ch. 21).
- Promised for later: a memory whose reads wait for the clock (ch. 15), a serial link without a shared clock (ch. 14), the 6502 (ch. 18).
- The testing tools `drive`, `read`, `check` and `edge` (ch. 4, 12).
