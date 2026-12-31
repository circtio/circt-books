require_relative '04_model'
require_relative '06_table'
require_relative '06_cpu'

bytes, = assemble(<<~END)
          li   a0, 1000000
          li   a1, 234567
          add  a2, a0, a1
          sub  a3, a1, a0
          srai a4, a3, 4
          xori a5, a4, -1
          sltu a6, a0, a1
          auipc a7, 1
END

bench = Bench.new(Cpu, bytes)
puts 'where     instruction  register     new value'
(bytes.length / 4).times do
  at, rd, value = bench.step
  word = bytes[at, 4].each_with_index.sum { |v, i| v << (8 * i) }
  printf "%08x  %08x     %-3s   %08x  %d\n", at, word, NAMES[rd], value, signed(value)
end
puts "#{bench.ticks} ticks"
