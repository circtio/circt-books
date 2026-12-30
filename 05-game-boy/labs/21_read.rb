# Read all eight buttons into B, with a 1 for each that's down.
READ_KEYS = <<~'END'
  KEYS:   LD A,$20         ; the row of the arrows
          LDH ($00),A
          LDH A,($00)
          LDH A,($00)      ; a second time, for the wires to settle
          CPL
          AND $0F
          SWAP A
          LD B,A
          LD A,$10         ; the row of the others
          LDH ($00),A
          LDH A,($00)
          LDH A,($00)
          CPL
          AND $0F
          OR B
          LD B,A
          LD A,$30         ; neither
          LDH ($00),A
          RET
END
