require_relative '../labs/17_word'
require_relative '../labs/20_cpu'

slowest = Hash.new(0)
with_simulator(CPU6502) do |s|
  (0..255).reject { |byte| MEANING.key?(byte) }.each do |byte|
    memory = fill(0x0200 => [byte, 0x10, 0x03], 0xfffc => [0, 2])
    bench = Bench.new(s, memory, irq_n: 1, nmi_n: 1)
    bench.cycle until bench.sync?
    before = bench.log.length
    bench.step
    slowest[bench.log.length - before] += 1
  end
end
puts "cycles: #{slowest.sort.to_h}"
