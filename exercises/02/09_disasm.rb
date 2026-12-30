require_relative 'change'

LENGTHS = {0x10 => 3, 0x20 => 3, 0x11 => 2, 0x21 => 2, 0xc0 => 2,
           0xf1 => 2, 0xf3 => 2, 0xf8 => 3, 0xf9 => 3, 0xfa => 3}
FIRST_DIGIT = {1 => 'LDA', 2 => 'STA', 3 => 'ADD', 4 => 'SUB', 5 => 'AND',
               6 => 'OR', 7 => 'XOR', 0xa => 'LDI', 0xe => 'DIV'}

def disassemble(bytes)
  at = 0
  lines = []
  while at < bytes.length
    instruction = bytes[at]
    length = LENGTHS[instruction] || (instruction / 16 == 0xa ? 2 : 1)
    code = bytes[at, length]
    lines << format('%04X  %s', at, words_for(code))
    at += length
  end
  lines
end

def words_for(code)
  instruction, first, second = code
  whole = WITH_BYTE.merge(WITH_ADDRESS).merge(ALONE).key(instruction)
  return whole if whole && code.length == 1
  return "#{whole} #{first}" if whole && code.length == 2
  return "#{whole} #{first * 256 + second}" if whole

  name = FIRST_DIGIT[instruction / 16]
  return "?? #{instruction}" unless name
  return "#{name} (#{first}, #{second})" if code.length == 3
  return "#{name} #{first}" if code.length == 2

  "#{name} #{instruction % 16}"
end

program = "LDI 5\nSTA 0x40\nADD 12\nLDA (14, 15)\nJZ 0x0123\nHLT\n"
bytes = assemble(program)
lines = disassemble(bytes)
puts lines
raise 'different' unless assemble(lines.map { |line| line[6..] }.join("\n")) == bytes
puts 'ok'
