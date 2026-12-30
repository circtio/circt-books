require_relative 'entry'

def service(irq, nmi, expect)
  e = Entry.new('entry')
  m = MOS::Memory.new('stack')
  m.set_irq_vector(0x9123)
  m.set_nmi_vector(0xa456)
  reset(e, nmi_n: 1, irq_n: 1, pc: 0x80fe, sp: 0, p: 0xd1, sync: 1)
  edge(e, irq_n: irq, nmi_n: nmi)
  rows = []
  (1..5).each do |step|
    state, addr, rw, byte = sample(e, :state, :addr, :rw, :byte)
    raise 'phase' unless state == step
    drive(m, addr: addr, rw: rw, data_in: byte, cs: 1, clk: 0)
    answer = m.get_output(:data_out)
    rows << [rw, addr, rw == 0 ? byte : answer]
    edge(m)
    edge(e, sync: 0, reply: answer)
  end
  p rows
  raise unless rows.take(3) == [[0, 256, 128], [0, 511, 254], [0, 510, 225]]
  raise unless [m.read(256), m.read(511), m.read(510)] == [128, 254, 225]
  base = nmi.zero? ? 0xfffa : 0xfffe
  raise unless rows.drop(3).map { |r| r[1] } == [base, base + 1]
  raise unless sample(e, :done, :target, :next_sp, :next_p) ==
               [1, expect, 0xfd, 0xe5]
  edge(e, irq_n: 1, sync: 1)
  edge(e)
  raise 'level reentry' unless sample(e, :state, :pending) == [0, 0]
end
service(0, 1, 0x9123)
service(1, 0, 0xa456)
service(0, 0, 0xa456)
