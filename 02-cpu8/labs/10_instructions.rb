require_relative '10_cpu'
require_relative '09_asm'

# instruction, A before, the number in box 14, A after, Z after
TRIALS = [
  ['ADD 14', 254, 2, 0, 1],
  ['SUB 14', 3, 4, 255, 0],
  ['AND 14', 0xaa, 0x0f, 0x0a, 0],
  ['OR 14', 0xaa, 0x0f, 0xaf, 0],
  ['XOR 14', 0xaa, 0xff, 0x55, 0],
  ['NOT', 0xff, 0, 0, 1],
  ['MUL 14', 7, 6, 42, 0],
  ['MUL 14', 32, 8, 0, 1],
  ['DIV 14', 255, 8, 31, 0],
  ['DIV 14', 255, 0, 0, 1],
  ['CMP 14', 37, 37, 37, 1],
  ['CMP 14', 0, 37, 0, 0],
  ['NOP', 5, 0, 5, 0]
]

TRIALS.each do |instruction, before, box, after, z|
  code = assemble("LDI #{before}\n#{instruction}\nHLT\n")
  log = match(CPU.new, fill(0 => code, 14 => [box]))
  result = log.last.last(2)
  puts format('%-6s  %3d with %3d -> %3d  Z=%d  %d cycles',
              instruction, before, box, *result, log.length - 7)
  raise "wrong #{instruction}" unless result == [after, z]
end
