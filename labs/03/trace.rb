require_relative 'board'

def snapshot(part)
  pins = %i[reg_pc state opcode reg_a reg_x reg_y reg_p reg_sp
            addr rw sync cycle_count halted]
  state = pins.zip(sample(part, *pins)).to_h
  key = part.is_a?(Board) ? :byte : :data_out
  state[:write] = part.get_output(key) if state[:rw].zero?
  state
end

if __FILE__ == $PROGRAM_NAME
  b = boot { |m| m.load_program(VALUES, DATA_BASE) }
  cpu = MOS::CPU.new('second')
  cpu.cache_combinational_behavior!(static_expressions: true)
  mem = MOS::Memory.new('second_mem')
  mem.load_program(IMAGE, START)
  mem.load_program(VALUES, DATA_BASE)
  mem.set_reset_vector(START)
  h = MOS::Harness.new(mem, cpu: cpu)
  expected_adc = {
    23 => [0x7f, 0, 0x24],
    44 => [0x80, 1, 0xe4],
    65 => [0x2a, 2, 0x65]
  }
  fetches = []
  writes = []
  101.times do |k|
    drive(cpu, clk: 0)
    s = snapshot(b)
    other = snapshot(cpu)
    raise [k, s, other].inspect unless s == other
    if expected_adc.key?(k)
      raise 'early result' unless s[:state] == 8 &&
        s.values_at(:reg_a, :reg_x, :reg_p) == expected_adc.fetch(k)
    end
    if s[:halted] == 1
      raise 'termination' unless [k, s[:cycle_count]] == [92, 98]
      break
    end
    addr = s[:addr]
    fetches << addr if s[:sync] == 1
    writes << [k, addr, s[:write]] if s.key?(:write)
    if s[:rw] == 1
      raise 'reply' unless b.get_output(:reply) == mem.read(addr)
    end
    if s[:sync] == 1 || s[:state] == 7 || s[:rw].zero?
      printf "%2d %02X %04X %02X %02X %02X %02X\n",
             k, s[:state], addr, s.fetch(:write) { mem.read(addr) },
             s[:reg_a], s[:reg_x], s[:reg_p]
    end
    edge(b)
    h.clock_cycle
  end
  loop_body = [10, 11, 14, 15, 17]
  offsets = [0, 6, 8] + loop_body * 3 + [19, 3, 5]
  raise unless fetches == offsets.map { |k| START + k }
  expected = [[4, 509, 128], [5, 508, 2], [84, 64, 42],
              [87, 509, 128], [88, 508, 5], [89, 507, 119]]
  raise unless writes == expected && h.halted? && h.clock_count == 99
  raise 'result' unless [mem.read(64), b.mem.read(64)] == [42, 42]
  puts '21 fetches, 6 writes, 92 execution clocks'
end
