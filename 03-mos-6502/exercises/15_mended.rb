require_relative 'change'

MENDED = [
  ['JUMP_LO => box, JUMP_HI => box', 'JUMP_LO => box, JUMP_HI => box + mux(lo == 0, 256, 0)']
]
if $PROGRAM_NAME == __FILE__
  type = change('20_cpu.rb', 'CPU6502', 'Mended', MENDED)
  with_simulator(type) do |s|
    memory = fill(0x0200 => [0x6c, 0xff, 0x12], 0x12ff => [0x23, 0x81], 0x1200 => [0x42],
                  0xfffc => [0, 2])
    bench = Bench.new(s, memory, irq_n: 1, nmi_n: 1)
    bench.cycle until bench.sync?
    bench.step
    puts format('goes to %04X', bench.pc)
  end
  puts "still a 6502? #{same?(type, {irq_n: 1, nmi_n: 1})}"
end
