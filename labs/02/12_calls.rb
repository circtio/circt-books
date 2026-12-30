require_relative '12_cpu'
require_relative '09_asm'

code = assemble(<<~END, show: true)
          CALL outer
          HLT
  outer:  CALL inner
          RET
  inner:  LDI 0x77
          RET
END
memory = fill(0 => code)
log = match(CPU.new, memory)
show(log)
p memory[0xfe, 2]
