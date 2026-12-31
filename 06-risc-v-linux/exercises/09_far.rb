require_relative '../labs/09_random'
require_relative '../labs/07_table'
require_relative '../labs/08_cpu'
require_relative '../labs/09_change'

# Three branches over more than 2K: forward, back and forward again
def far(random)
  assemble(<<~END).first
          li   a0, #{random.rand(100)}
          beq  a0, a0, FIRST
  BACK:   addi a0, a0, 1
          bne  a0, zero, LAST
          .space #{4 * random.rand(520..900)}
  FIRST:  addi a0, a0, 2
          bge  a0, zero, BACK
  LAST:   addi a0, a0, 4
  DONE:   j    DONE
  END
end

change('08_decoder.rb', 'Decoder', 'Decoder9', {'cat(sign.replicate(20), inst[7]' => 'cat(sign.replicate(20), sign'})
change('08_cpu.rb', 'Cpu', 'Cpu9', {':decoder, Decoder,' => ':decoder, Decoder9,'})
[Cpu, Cpu9].each do |type|
  20.times do |seed|
    bytes = far(Random.new(seed))
    side_by_side(Bench.new(type, bytes), Model.new(Memory.new(bytes)))
  end
  puts "#{type}: no difference"
rescue RuntimeError => e
  puts "#{type}: #{e.message}"
end
