require_relative '12_cpu'
require_relative '09_asm'

# Coming back when nobody went away
log = match(CPU.new, fill(0 => assemble('RET')))
puts "RET alone stops after #{log.length} cycles"

# A subroutine that calls itself for ever
memory = fill(0 => assemble("AT 0\nagain: CALL again\n"))
log = match(CPU.new, memory, limit: 3000)
calls = log.count { |row| row[0] == PUSH }
puts "#{calls} calls went on the stack, the last in box #{log.select { |row| row[0] == PUSH }.last[2]}"

# A call from page 1
code = assemble(<<~END)
           JMP far
           AT 0x40
  back:    RET
           AT 0x110
  far:     CALL back
           HLT
END
memory = fill(0 => code, 0x12 => [0xf0])
log = match(CPU.new, memory)
route = log.select { |row| row[0] == FETCH }.map { |row| row[2] }
puts route.map { |a| format('%04X', a) }.join(' ')
