require_relative 'on_model'

model, = on_model(<<~'END', 0x20 => [0x01, 0x80, 0xc3])
          .ORG $0200
          LSR $22
          ROR $21
          ROR $20
  STOP:   JMP STOP
END
raise 'shift' if model.memory[0x20, 3] != [0x00, 0xc0, 0x61]
puts 'shifted'

SIDEWAYS = <<~'END'
          .ORG $0200
          LDX #7
  ROW:    LDY #0
  ONE:    LSR $20,X        ; bit 0 first
          TYA
          STX $40          ; keep X for a moment
          TAX
          ROL $30,X        ; into the box for that bit
          LDX $40
          INY
          CPY #8
          BNE ONE
          DEX
          BPL ROW
  STOP:   JMP STOP
END
random = Random.new(4)
rows = Array.new(8) { random.rand(256) }
model, cycles = on_model(SIDEWAYS, 0x20 => rows)
wanted = 8.times.map { |bit| 8.times.sum { |row| (rows[row] >> bit & 1) << row } }
raise 'sideways' if model.memory[0x30, 8] != wanted
puts "on its side in #{cycles} cycles"
