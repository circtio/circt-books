require_relative 'change'

# 1 in box 12 if boxes 10 and 11 are the same. Box 13 holds 1, box 14 holds 0.
SAME = [0x1a, 0x4b, 0x85, 0x1e, 0xb6, 0x1d, 0x2c, 0xf0]
[[4, 4, 1], [4, 5, 0], [0, 0, 1], [255, 0, 0]].each do |a, b, want|
  memory = fill(0 => SAME, 10 => [a, b, 9, 1, 0])
  match(CPU.new, memory)
  raise "#{a} and #{b}" unless memory[12] == want
end

# How often box 11 goes into box 10. Box 13 holds 1, box 12 starts at 0.
DIVIDE = [0x1a, 0x89, 0x4b, 0x2a, 0x1c, 0x3d, 0x2c, 0xb0, 0x00, 0xf0]
[[21, 7, 3], [0, 7, 0], [200, 8, 25]].each do |a, b, want|
  memory = fill(0 => DIVIDE, 10 => [a, b, 0, 1])
  match(CPU.new, memory, limit: 2000)
  raise "#{a} / #{b}" unless memory[12] == want
end

# 20 / 7 does stop in the end, with a silly answer.
memory = fill(0 => DIVIDE, 10 => [20, 7, 0, 1])
match(CPU.new, memory, limit: 8000)
puts "20 / 7 = #{memory[12]}", 'ok'
