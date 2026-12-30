require_relative 'change'

change('05_cpu.rb', 'Counting', [
  ["  output :halted\n", "  output :halted\n  output :instructions, width: 16\n"],
  ["  wire :state, width: 8\n", "  wire :state, width: 8\n  wire :done, width: 16\n"],
  ["    halted <= (state == HALT)\n", "    halted <= (state == HALT)\n    instructions <= done\n"],
  ['reset_values: {state: 0,', 'reset_values: {done: 0, state: 0,'],
  ["    state <= next_state\n",
   "    state <= next_state\n    done <= mux(state == DECODE, done + 1, done)\n"]
])
cpu = Counting.new
run(cpu, fill(0 => [0x1a, 0x3b, 0x3c, 0x2d, 0xf0]))
raise 'wrong count' unless cpu.get_output(:instructions) == 5
puts 'ok'
