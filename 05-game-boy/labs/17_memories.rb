require 'circt'

# A memory of a given size that answers one tick after it's asked
def ram(name, size)
  bits = (size - 1).bit_length
  type = Class.new(CIRCT::Component) do
    include CIRCT::DSL::Memory
    input :clk
    input :we
    input :addr, width: bits
    input :din, width: 8
    output :dout, width: 8
    memory :bytes, depth: size, width: 8
    sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
    sync_read :dout, from: :bytes, clock: :clk, addr: :addr
  end
  Object.const_set(name, type)
end

ram(:WorkRam, 8192)
ram(:VideoRam, 8192)
ram(:HighRam, 128)
ram(:HalfOam, 80)
