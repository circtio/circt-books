require_relative '../labs/27_listen'
require_relative '../labs/29_notes'

# The second square voice plays the melody too, but quieter and one note
# later.
ECHO = <<~'END'
  QUIET:  LD A,(STEP)
          DEC A
          DEC A
          AND 15
          ADD A,A
          LD C,A
          LD B,0
          LD HL,MELODY
          ADD HL,BC
          LD A,(HL+)
          LD H,(HL)
          LD L,A
          OR H
          JR Z,LOW
          LD A,$80
          LDH ($16),A
          LD A,$42
          LDH ($17),A
          LD A,L
          LDH ($18),A
          LD A,H
          OR $80
          LDH ($19),A
  LOW:    LD HL,BASS
END
text = TUNE.sub("QUIET:  LD HL,BASS\n", ECHO).sub('$BD', '$BF')
raise 'nothing changed' if text == TUNE
desk = console(text, pins: {keys: 0})
samples = []
notes = 16.times.map do
  samples += desk.listen(1000 * 12 / 64.0)
  %i[one two].map { |voice| desk.look(:"boy__sound__#{voice}__period") }
end
puts "first voice:  #{notes.first(8).map(&:first).join(' ')}"
puts "second voice: #{notes.first(8).map(&:last).join(' ')}"
write_wav('pictures/ex29_echo.wav', samples)
