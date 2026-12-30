require_relative 'trace'

b = boot([0x00, 0xea]) { |m| m.set_irq_vector(0x8134) }
log = []
7.times do
  log << sample(b, :state, :addr, :rw, :byte)
  edge(b)
end
p log.map { |s, a, _, _| format('%02X/%04X', s, a) }
p sample(b, :halted, :reg_pc, :reg_sp)
p log.select { |_, _, rw, _| rw == 0 }.map(&:last)

rti = boot([0x40]) do |m|
  m.write(0x1fe, 0x20)
  m.write(0x1ff, 0x34)
  m.write(0x100, 0x81)
end
4.times { edge(rti) }
p sample(rti, :sync, :reg_pc, :reg_sp, :reg_p)

def request_trace(assert_requests)
  c = MOS::CPU.new('raw').cache_combinational_behavior!(static_expressions: true)
  h = MOS::Harness.new(nil, cpu: c)
  h.load_program([0x58, 0x02, 0xa9, 0x55, 0xea], START)
  h.memory.set_irq_vector(0x9000)
  h.memory.set_nmi_vector(0x9100)
  13.times.map do |k|
    irq = assert_requests && k >= 3 ? 0 : 1
    nmi = assert_requests && k == 6 ? 0 : 1
    h.clock_cycle(irq: irq, nmi: nmi)
    snapshot(c)
  end
end

baseline = request_trace(false)
raise unless request_trace(true) == baseline
p baseline.last
puts baseline.filter_map { |s| s[:addr].to_s(16) if s[:sync] == 1 }.join(' ')
raise unless log.map(&:first) == [1, 2, 21, 22, 23, 24, 25]
raise unless log.last(2).map { |row| row[1] } == [0xfffe, 0xfffe]
raise unless log[2, 3].map(&:last) == [0x80, 0, 0x34]
raise unless sample(b, :halted, :reg_pc, :reg_sp) == [1, 0x3434, 0xfa]
raise unless sample(rti, :sync, :reg_pc, :reg_sp, :reg_p) == [1, 0x3421, 255, 36]
raise unless baseline.last.values_at(:reg_a, :reg_p, :reg_sp, :reg_pc) ==
             [0x55, 0x20, 0xfd, 0x8005]
