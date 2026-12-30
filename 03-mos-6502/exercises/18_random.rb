require_relative '../labs/22_second'

# The program that fills the registers is in one_instruction.
random = Random.new(6)
with_simulator(CPU6502) do |s|
  3.times do
    memory = one_instruction(0xea, random)
    rows, = ours(s, memory, 34)
    puts rows[FIRST + 1][3, 5].map { |r| format('%02X', r) }.join(' ')
  end
end
