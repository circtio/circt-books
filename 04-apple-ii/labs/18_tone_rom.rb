# TONE moves the loudspeaker every 20 + 21 * PITCH cycles, for a time
# that doesn't depend on the pitch.
TONE_ROM = <<~'END'
  PITCH = $18
  TIME = $19
          .ORG $F980
  TONE:   LDA $C030        ; move the loudspeaker
          LDY PITCH
  HOLD:   LDX #3
  HOLD2:  DEX
          BNE HOLD2
          DEY
          BNE HOLD
          LDA TIME         ; take PITCH away from the time
          SEC
          SBC PITCH
          STA TIME
          BCS TONE
          DEC TIME+1
          BNE TONE
          RTS
END
