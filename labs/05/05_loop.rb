require_relative '04_fetch'

boot, = Diagnostic.images
cpu = processor
writes = []
branch = []
408.times do |n|
  t_step(cpu, boot) do |address|
    if cpu.get_output(:wr_n).zero?
      raise 'missing request' unless cpu.get_output(:mreq_n).zero?
      writes << [n, address, cpu.get_output(:data_out)]
    end
    if n == 38
      cpu.propagate # Settle the ALU debug outputs while clock stays low.
      row = read(cpu, :debug_b, :debug_bus_a, :debug_bus_b,
                 :debug_alu_op, :debug_alu_result, :debug_alu_flags)
      raise 'DEC data path' unless row == [16, 16, 1, 2, 15, 0x60]
    end
  end
  if cpu.get_output(:debug_ir) == 0x20 &&
     read(cpu, :debug_m_cycle, :debug_t_state) == [1, 1]
    branch << [n + 1, cpu.get_output(:debug_pc)]
  end
end

expected = 16.times.flat_map do |i|
  [33, 34].map { |t| [t + 24 * i, 0x8000 + i, 0x55] }
end
raise 'stores' unless writes == expected
raise 'branches' unless branch == Array.new(15) { |i| [52 + 24 * i, 7] } +
                                  [[408, 11]]
raise 'loop exit' unless read(cpu, :debug_b, :debug_h, :debug_l,
                              :debug_f) == [0, 128, 16, 0xc0]
puts '16 stores, 15 taken branches, PC=000B at 408'

# LD A,$00 / SCF / ADC A,$FF / CP $01 / DEC B
cpu = processor
bytes = [0x3e, 0, 0x37, 0xce, 0xff, 0xfe, 1, 0x05]
cases = [[20, 0, 0xb0], [28, 0, 0x70], [32, 0xff, 0x70]]
cases.each_with_index do |(time, b, flags), i|
  [20, 8, 4][i].times { t_step(cpu, bytes) }
  raise "flags at #{time}" unless read(cpu, :debug_acc, :debug_b,
                                       :debug_f) == [0, b, flags]
end
puts 'Carry-in, compare and preserved carry verified'
