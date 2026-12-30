require_relative '13_monitor_rom'

# WAIT takes about 2.5 * A * A cycles. After a reset, look for a card
# in slot 6 that can start the computer.
WAIT_ROM = <<~'END'
          .ORG $FCA8
  WAIT:   SEC
  WAIT2:  PHA
  WAIT3:  SBC #1
          BNE WAIT3
          PLA
          SBC #1
          BNE WAIT2
          RTS

          .ORG $FF58
  BACK:   RTS
          .ORG $FF69
          JMP MON
END

START_ROM = RESET_ROM.sub('JMP MAIN', 'JMP START') + <<~'END'
          .ORG $FAA0
  START:  LDX #0
  GREET:  LDA NAME,X
          BEQ LOOK
          ORA #$80
          JSR COUT
          INX
          BNE GREET
  LOOK:   LDA $C601        ; is it 20, 00, 03?
          CMP #$20
          BNE NODISK
          LDA $C603
          BNE NODISK
          LDA $C605
          CMP #$03
          BNE NODISK
          JMP $C600
  NODISK: JMP MON
  NAME:   .BYTE "A COMPUTER FROM GATES", 13, 0
END

FULL_ROM = SCREEN_ROM + KEYS_ROM + MONITOR + WAIT_ROM + START_ROM
