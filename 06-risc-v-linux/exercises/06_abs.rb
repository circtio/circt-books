require_relative '../labs/04_model'
require_relative '../labs/06_table'
require_relative '../labs/06_cpu'

[-7, 7, 0, 0x8000_0000].each do |number|
  bytes, = assemble(<<~END)
          li   a0, #{number}
          srai t0, a0, 31
          xor  a0, a0, t0
          sub  a0, a0, t0
          mv   a1, a0
  END
  bench = Bench.new(Cpu, bytes)
  (bytes.length / 4).times { bench.step }
  puts format('%11d -> %08x, %d', signed(number & ALL), bench.x[11], signed(bench.x[11]))
end
