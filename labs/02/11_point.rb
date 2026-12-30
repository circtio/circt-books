require_relative '11_cpu'
require_relative '09_asm'

code = assemble(<<~END)
  page = 14
  slot = 15
  LDA (page, slot)
  HLT
END
memory = fill(0 => code, 14 => [0x03, 0x28], 0x0328 => [0x5a])
log = match(CPU.new, memory)
show(log)
raise 'wrong' unless log.last[4] == 0x5a
