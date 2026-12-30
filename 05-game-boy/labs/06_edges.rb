require_relative '04_fetch'

def after_steps(bytes, count)
  cpu = processor
  count.times { t_step(cpu, bytes) }
  cpu
end

# BCD: $49 + $51 = $9A before decimal adjustment.
cpu = after_steps([0x3e, 0x49, 0xc6, 0x51, 0x27], 20)
raise 'DAA' unless read(cpu, :debug_acc, :debug_f) == [0, 0x90]

# LD SP,$FFF8 / LD HL,SP+8 / ADD SP,-8
code = [0x31, 0xf8, 0xff, 0xf8, 8, 0xe8, 0xf8]
cpu = after_steps(code, 24)
raise 'offset' unless read(cpu, :debug_h, :debug_l, :debug_f) == [0, 0, 0x30]
16.times { t_step(cpu, code) }
raise 'signed' unless read(cpu, :debug_sp, :debug_f) == [0xfff0, 0x30]

# Illegal D3 followed by an instruction which should never run.
cpu = after_steps([0xd3, 0x3e, 0x42], 24)
pins = read(cpu, :debug_pc, :debug_acc, :halt_n, :rd_n)
raise 'lock' unless pins == [1, 0, 1, 1]
edge(cpu, reset_n: 0)
raise 'restart' unless cpu.get_output(:debug_pc).zero?
puts 'BCD, signed stack offsets and reset after illegal opcode verified'
