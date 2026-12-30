require_relative '../labs/17_word'
require_relative '../labs/19_cpu'

source = File.read(File.join(__dir__, '../labs/19_anytime.rb'))
text = source[/PROGRAM_WITH_HANDLER = SUM.*?^END\n/m]
eval(text)
# X isn't put back: the PLA and TAX before the last PLA are gone.
SPOILT = PROGRAM_WITH_HANDLER.sub(/TXA\s+PHA\s+LDX #7/, 'LDX #7').sub(/PLA\s+TAX\s+PLA\s+RTI/, "PLA\n  RTI")
raise 'nothing has changed' if SPOILT.length > PROGRAM_WITH_HANDLER.length - 20

with_simulator(CPU6502) do |s|
  bad = 0
  (0...53).each do |moment|
    bench = Bench.new(s, fill(assemble(SPOILT)), irq_n: 1)
    moment.times { bench.cycle }
    s.poke(:irq_n, 0)
    bench.cycle until bench.memory[0x50] == 1
    s.poke(:irq_n, 1)
    5000.times do
      here = bench.pc
      bench.step
      break if bench.pc == here
    end
    bad += 1 if bench.memory[0x40] != 42
  end
  puts "#{bad} of 53 moments give a wrong answer"
end
