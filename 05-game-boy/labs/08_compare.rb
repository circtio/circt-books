require_relative '08_asm'
require_relative '09_model'

# Add up 100 bytes from C000 on. The same for the 6502 is in 08_old.rb.
SUM = <<~'END'
          .ORG $0200
          LD HL,$C000
          LD B,100
          XOR A
  NEXT:   ADD A,(HL)
          INC HL
          DEC B
          JR NZ,NEXT
END

code = asm(SUM, names = {}, size: 65_536)
stop = names[:size]
memory = code.dup
100.times { |i| memory[0xc000 + i] = i }
model = Model.new(memory, 0x200)
model.step until model.pc == stop
puts "SM83: #{stop - 0x200} bytes, #{model.log.length} cycles, sum #{model.registers[0]}"
raise 'wrong sum' unless model.registers[0] == (0..99).sum % 256
