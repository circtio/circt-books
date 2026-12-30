require_relative '07_cpu'

# 5 x 6 with its numbers inside the program, and its boxes out of the way.
program = [
  0xa0, 0x05,  #  0  load 5 itself
  0x21, 0x40,  #  2  store it in box 40, the times left
  0xa0, 0x01,  #  4  load 1
  0x2d,        #  6  store it in box D
  0xa0, 0x06,  #  7  load 6
  0x2c,        #  9  store it in box C
  0xf0         #  A  stop
]
memory = fill(0 => program)
log = match(CPU.new, memory)
show(log.first(11))
p [memory[0x40], memory[0x0c], memory[0x0d], log.length]
raise 'wrong' unless [memory[0x40], memory[0x0c], memory[0x0d]] == [5, 6, 1]
