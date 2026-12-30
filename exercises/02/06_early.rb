require_relative 'change'

change('06_cpu.rb', 'Early', [
  ['DECODE => mux(stops, HALT, mux(stores, WRITE, mux(reads, READ, EXECUTE)))',
   'DECODE => mux(stops, HALT, mux(jumps, FETCH, ' \
   'mux(stores, WRITE, mux(reads, READ, EXECUTE))))'],
  ['load_pc <= (state == EXECUTE) & jumps',
   'load_pc <= (state == DECODE) & jumps']
])
times = [0x1a, 0x89, 0x1b, 0x3c, 0x2b, 0x1a, 0x4d, 0x2a, 0xb1, 0xf0]
[[0, 7], [3, 7], [9, 5]].each do |a, b|
  slow = fill(0 => times, 10 => [a, 0, b, 1])
  fast = slow.dup
  before = run(CPU.new, slow).length
  after = run(Early.new, fast).length
  raise 'different answers' unless slow == fast
  puts "#{a} x #{b}: #{before} cycles before, #{after} after"
end
puts 'ok'
