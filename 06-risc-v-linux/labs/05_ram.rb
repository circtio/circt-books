require 'circt'

# Make a component that's a memory and nothing else. A quick one answers
# in the same tick. The others look at the address when the clock rises.
# With two readers there's a second address and a second answer.
def ram(name, words, width, quick: true, readers: 1)
  address = (words - 1).bit_length
  type = Class.new(CIRCT::Component) do
    include CIRCT::DSL::Memory
    input :clk
    input :we
    input :to, width: address
    input :din, width: width
    memory :cells, depth: words, width: width
    sync_write :cells, clock: :clk, enable: :we, addr: :to, data: :din
    {from: :dout, from2: :dout2, from3: :dout3}.first(readers).each do |from, out|
      input from, width: address
      output out, width: width
      if quick
        async_read out, from: :cells, addr: from
      else
        sync_read out, from: :cells, clock: :clk, addr: from
      end
    end
  end
  Object.const_set(name, type)
end
