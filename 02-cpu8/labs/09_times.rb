require_relative '08_cpu'
require_relative '09_asm'

TIMES = <<~END
  times  = 10        ; how many are left to add
  total  = 11
  number = 12
  one    = 13

          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0
          STA total
  again:  LDA times
          JZ done
          LDA total
          ADD number
          STA total
          LDA times
          SUB one
          STA times
          JMP again
  done:   HLT
END

if $PROGRAM_NAME == __FILE__
  code = assemble(TIMES, show: true)
  memory = fill(0 => code)
  memory[10] = 3
  memory[12] = 7
  log = match(CPU.new, memory)
  puts "#{code.length - 32} bytes, #{log.length} cycles, answer #{memory[11]}"
  raise 'wrong' unless memory[11] == 21
end
