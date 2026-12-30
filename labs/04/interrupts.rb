require_relative 'pins'

def vector_test(line, clear)
  c = Apple::CPU6502.new('interrupt')
  drive(c, clk: 0, reset: 1, enable: 1, nmi_n: 1, irq_n: 1, so_n: 1, di: 0)
  pulse(c, :clk)
  c.set_input(:reset, 0)
  mem = Array.new(65_536, 0xea)  # NOP
  mem[0xfffa, 6] = [0, 3, 0, 2, 0, 4]
  mem[0x200] = 0x58 if clear    # CLI
  reads, writes = [], []
  25.times do |step|
    c.set_input(line, 0) if step == 8
    c.set_input(line, 1) if step == 11 && line == :nmi_n
    a, w, d = outs(c, :addr, :we, :do_out)
    reads << [step, a] if step > 1 && (a >= 0xfffa || [0x300, 0x400].include?(a))
    writes << [step, a, d] if w == 1
    mem[a] = d if w == 1
    c.set_input(:di, mem[a])
    pulse(c, :clk)
  end
  p [line, clear, reads, writes]
  [reads, writes]
end

raise 'masked' unless vector_test(:irq_n, false) == [[], []]
irq, pushes = vector_test(:irq_n, true)
raise 'IRQ' unless irq == [[15, 0xfffe], [16, 0xffff], [17, 0x0400]]
raise 'IRQ status' unless pushes.last == [14, 0x0204, 0x20]
nmi, pushes = vector_test(:nmi_n, false)
raise 'NMI' unless nmi == [[15, 0xfffa], [16, 0xfffb], [17, 0x0300]]
raise 'NMI status' unless pushes.last == [14, 0x0204, 0x24]
