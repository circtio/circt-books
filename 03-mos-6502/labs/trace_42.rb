require_relative '10_bench'
require_relative '23_cpu'

# One store, cycle by cycle, as a table or as a file for a wave viewer.
PINS = {sync: 1, addr: 16, rw: 1, data_in: 8, data_out: 8,
        a_out: 8, pc_out: 16, state_out: 5}

rows = []
memory = fill(assemble(<<~'END'))
          .ORG $0200
          LDA #42
          STA $0D
          NOP
          .ORG $FFFC
          .WORD $0200
END
with_simulator(CPU6502) do |s|
  bench = Bench.new(s, memory, irq_n: 1, nmi_n: 1, enable: 1, ready: 1)
  bench.cycle until bench.sync?
  7.times do
    s.poke(:data_in, memory[s.peek(:addr)]).evaluate
    rows << PINS.keys.map { |pin| s.peek(pin) }
    bench.cycle
  end
end
raise 'wrong answer' if memory[0x0d] != 42

if ENV['VCD'] == '1'
  ids = ('a'..'z').first(PINS.length)
  puts '$timescale 1 ns $end', '$scope module bench $end'
  PINS.values.zip(PINS.keys, ids) { |bits, pin, id| puts "$var wire #{bits} #{id} #{pin} $end" }
  puts '$upscope $end', '$enddefinitions $end'
  rows.each_with_index do |row, i|
    puts "##{i}"
    row.zip(PINS.values, ids) { |v, bits, id| puts(bits == 1 ? "#{v}#{id}" : "b#{v.to_s(2)} #{id}") }
  end
  puts "##{rows.length}"
else
  puts "cycle #{PINS.keys.join(' ')}"
  rows.each_with_index { |row, i| puts "#{i} " + row.map { |v| format('%02X', v) }.join(' ') }
end
