require 'circt/examples/cpu8'

def run(program, boxes)
  h = CIRCT::Examples::CPU8::Harness.new(memory_contents: program)
  h.memory.load(boxes, 9)
  60.times { h.clock_cycle unless h.halted }
  raise 'still running' unless h.halted
  h
end

# Box 9 holds 0, boxes 10 to 12 the list, box 13 the answer.
negative = [0x19, 0x4a, 0x4b, 0x4c, 0x2d, 0xf0]
first = run(negative, [0, 0xf8, 0x19, 0x19, 0x55])
answer = first.memory.read(13)
add_all = [0x1a, 0x3b, 0x3c, 0x3d, 0x2e, 0xf0]
second = run(add_all, [0, 0xf8, 0x19, 0x19, answer, 0x55])
printf "negative %02X, all four %02X\n", answer, second.memory.read(14)
