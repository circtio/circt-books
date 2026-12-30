require_relative '02_pins'
require_relative '03_program'

def processor
  cpu = wire_up(GB::SM83, reset_n: 0, clken: 1, wait_n: 1, int_n: 1,
                nmi_n: 1, busrq_n: 1, is_gbc: 0, data_in: 0)
  edge(cpu)
  drive(cpu, reset_n: 1)
  cpu
end

# The caller decides which writes to accept.
def t_step(cpu, bytes)
  address = cpu.get_output(:addr_bus)
  edge(cpu, data_in: bytes.fetch(address, 0)) do
    yield address if block_given?
  end
end

if $PROGRAM_NAME == __FILE__
  boot, = Diagnostic.images
  cpu = processor
  edge(cpu, clken: 0)
  raise 'hold' unless read(cpu, :debug_pc, :debug_t_state) == [0, 1]
  drive(cpu, clken: 1)
  visits = []
  12.times do |n|
    t_step(cpu, boot) do |addr|
      m, t, rd, req = read(cpu, :debug_m_cycle, :debug_t_state,
                          :rd_n, :mreq_n)
      raise 'counters' unless [m, t] == [n / 4 + 1, n % 4 + 1]
      raise 'strobes' unless [rd, req] == [t == 1 ? 1 : 0] * 2
      visits << [addr, cpu.get_output(:debug_ir)] if t == 3
    end
  end
  raise 'opcode' unless visits == [[0, 0x21], [1, 0x21], [2, 0x21]]
  raise 'result' unless read(cpu, :debug_pc, :debug_h, :debug_l) == [3, 128, 0]
  puts 'Three reads, PC=0003, HL=8000'

  boot[1], boot[2] = boot[2], boot[1]
  cpu = processor
  12.times { t_step(cpu, boot) }
  raise 'swapped' unless read(cpu, :debug_h, :debug_l) == [0, 128]
  puts 'Swapped operands produce HL=0080'
end
