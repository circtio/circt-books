require_relative '../labs/08_asm'
require_relative '../labs/09_model'

# Add up 1000 bytes, with the sum in DE.
code = asm(<<~'END', names = {}, size: 65_536)
          .ORG $0200
          LD HL,$C000
          LD BC,1000
          LD DE,0
  NEXT:   LD A,(HL+)
          ADD A,E
          LD E,A
          JR NC,SAME
          INC D
  SAME:   DEC BC           ; says nothing in the flags
          LD A,B
          OR C
          JR NZ,NEXT
END
memory = code.dup
1000.times { |i| memory[0xc000 + i] = i * 7 % 60 }
should = memory[0xc000, 1000].sum
model = Model.new(memory, 0x200)
model.step until model.pc == names[:size]
sum = model.registers[4] * 256 + model.registers[5]
puts "#{sum}, should be #{should}, #{model.log.length} cycles"
