# Read knob X. The answer is in Y.
KNOB_ROM = <<~'END'
          .ORG $FB1E
  PREAD:  LDA $C070        ; start the timers
          LDY #0
  COUNT:  LDA $C064,X      ; 4 cycles
          BPL ENOUGH       ; 2
          INY              ; 2
          BNE COUNT        ; 3, which makes 11
          DEY
  ENOUGH: RTS
END
