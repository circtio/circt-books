require_relative '../labs/13_plans'

# An instruction of our own in one of the empty places:
# E3 n puts n into the box that HL points at, and goes on.
PLANS[0xe3] = [operand(:z), put(:hl, :z, move: :up, save: :hl), finish]
require_relative '../labs/12_bench'
require_relative '../labs/08_asm'
NAMES[0xe3] = 'LD (HL+),n'
SHAPES['LD'] << ['(HL+),n', [0xe3]]

show_run(<<~'END', 4, registers: 'H L') { |bench| p bench.memory[0xc000, 2] }
  LD HL,$C000
  LD (HL+),17
  LD (HL+),34
  NOP
END
