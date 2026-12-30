require_relative '11_cpu'
require_relative '09_asm'

ADD_UP = <<~END
  one   = 2
  total = 3
  left  = 4
  byte  = 5
  page  = 14
  slot  = 15

          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0
          STA total
  again:  LDA left
          JZ done
          LDA (page, slot)
          STA byte
          LDA total
          ADD byte
          STA total
          LDA slot         ; move the pointer on
          ADD one
          STA slot
          JNZ same
          LDA page         ; it wrapped, so turn the page
          ADD one
          STA page
  same:   LDA left
          SUB one
          STA left
          JMP again
  done:   HLT
END

def add_up(bytes, start)
  memory = fill(0 => assemble(ADD_UP), start => bytes)
  memory[4] = bytes.length
  memory[14] = start / 256
  memory[15] = start % 256
  log = match(CPU.new, memory, limit: 3000)
  answer = memory[3]
  puts "#{bytes.length} bytes from #{start.to_s(16).upcase.rjust(4, '0')}: " \
       "#{answer.to_s(16).upcase.rjust(2, '0')} in #{log.length} cycles"
  raise 'wrong sum' unless answer == bytes.sum % 256
end

if $PROGRAM_NAME == __FILE__
  add_up([0xf8, 0x19, 0x19], 0x0300)
  add_up([0xf8, 0x19, 0x19], 0x04fe)
  add_up([], 0x0300)
  add_up([7] * 10, 0x0300)
end
