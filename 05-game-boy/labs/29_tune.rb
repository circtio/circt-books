require_relative '27_listen'

# A small tune for two voices and a drum, played by a program that the
# timer wakes 64 times in a second.
C4, D4, E4, F4, G4, A4, B4, C5 =
  [261.63, 293.66, 329.63, 349.23, 392.0, 440.0, 493.88, 523.25].map do |f|
    (2048 - 131_072 / f).round
  end
REST = 0
MELODY = [C4, E4, G4, C5, B4, G4, E4, REST, A4, F4, D4, F4, E4, C4, C4, REST]
BASS = [C4, REST, G4, REST, E4, REST, G4, REST, F4, REST, A4, REST, G4, REST, C4, REST]

def words(notes) = notes.each_slice(8).map { |row| " .WORD #{row.join(',')}\n" }.join

TUNE = <<~END
          STEP = $C000     ; which note
          TIME = $C001     ; how many beats are left of it
          .ORG $50
          JP BEAT
          .ORG $100
          LD SP,$DFFF
          XOR A
          LD (STEP),A
          INC A
          LD (TIME),A
          LD A,$80
          LDH ($26),A      ; power
          LD A,$77
          LDH ($24),A      ; both sides loud
          LD A,$BD
          LDH ($25),A      ; melody left and right, bass right, drum left
          LD HL,SHAPE      ; the shape for the bass
          LD C,$30
  SHAPES: LD A,(HL+)
          LDH (C),A
          INC C
          LD A,C
          CP $40
          JR NZ,SHAPES
          LD A,$80
          LDH ($1A),A
          LD A,$20
          LDH ($1C),A
          XOR A
          LDH ($06),A      ; 16384 / 256 = 64 times in a second
          LD A,7
          LDH ($07),A
          LD A,4
          LDH ($FF),A
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP

  BEAT:   PUSH AF
          PUSH HL
          LD HL,TIME
          DEC (HL)
          JR NZ,LATER
          LD (HL),12       ; 12 beats for each note
          PUSH BC
          PUSH DE
          CALL NOTE
          POP DE
          POP BC
  LATER:  POP HL
          POP AF
          RETI

  NOTE:   LD HL,STEP
          LD A,(HL)
          INC A
          AND 15
          LD (HL),A
          DEC A
          AND 15
          ADD A,A          ; two bytes for each note
          LD E,A
          LD D,0
          LD HL,MELODY
          ADD HL,DE
          LD A,(HL+)
          LD H,(HL)
          LD L,A
          OR H
          JR Z,QUIET
          LD A,$80
          LDH ($11),A
          LD A,$A2         ; it dies away
          LDH ($12),A
          LD A,L
          LDH ($13),A
          LD A,H
          OR $80
          LDH ($14),A
  QUIET:  LD HL,BASS
          ADD HL,DE
          LD A,(HL+)
          LD H,(HL)
          LD L,A
          OR H
          JR Z,DRUM
          LD A,L
          LDH ($1D),A
          LD A,H
          OR $80
          LDH ($1E),A
  DRUM:   LD A,E
          AND 6
          RET NZ           ; on every fourth note
          LD A,$81
          LDH ($21),A
          LD A,$51
          LDH ($22),A
          LD A,$80
          LDH ($23),A
          RET

  MELODY:
  #{words(MELODY)}
  BASS:
  #{words(BASS)}
  SHAPE:  .BYTE $01,$23,$45,$67,$89,$AB,$CD,$EF
          .BYTE $FE,$DC,$BA,$98,$76,$54,$32,$10
END

if $PROGRAM_NAME == __FILE__
  desk = console(TUNE, pins: {keys: 0})
  samples = desk.listen((ARGV[0] || 3100).to_i)
  write_wav('pictures/29_tune.wav', samples)
  note = 12 * RATE / 64
  puts "left:  #{loudness(samples.map { |l, _| [l] }, 32)}"
  puts "right: #{loudness(samples.map { |_, r| [r] }, 32)}"
  puts "note 4: #{pitch(samples[3 * note + 900, 4000].map { |l, _| [l] })}, should be 523.3"
end
