require_relative '../labs/21_board'
require_relative '../labs/17_console'

# An interrupt in every line, and a table with a scroll position for it
WAVE = <<~END
          .ORG $48
          PUSH AF
          PUSH HL
          LDH A,($44)
          LD L,A
          LD H,>TABLE
          LD A,(HL)
          LDH ($43),A
          POP HL
          POP AF
          RETI
          .ORG $100
          LD SP,$DFFF
          LD A,$E4
          LDH ($47),A
          LD A,$08         ; the end of the drawing in each line
          LDH ($41),A
          XOR A
          LDH ($0F),A
          LD A,2
          LDH ($FF),A
          LD A,$91
          LDH ($40),A
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP
          .ORG $200
  TABLE:  .BYTE #{(0..255).map { |i| (6 * Math.sin(i / 8.0)).round % 256 }.join(',')}
END
desk = console(WAVE, picture: window_memory([]), pins: {keys: 0})
desk.pictures(3)
desk.save('ex20_wave')
