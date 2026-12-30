require 'circt'

# FF01 and FF02: swap a byte with the machine at the other end
class Link < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :enable
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  output :ready
  # The cable
  input :data_in
  output :data_out
  input :clock_in
  output :clock_out
  output :leads
  wire :byte, width: 8
  wire :busy
  wire :count, width: 3
  wire :pace, width: 9
  wire :out
  wire :far_1
  wire :far_2
  wire :level
  wire :before
  wire :rises
  wire :falls

  behavior do
    dout <= mux(addr == 1, byte,
            mux(addr == 2, cat(busy, lit(63, width: 6), leads),
                lit(0xff, width: 8)))
    data_out <= out
    clock_out <= ~(busy & leads & ~pace[8])
    level <= mux(leads, clock_out, far_2)
    rises <= level & ~before
    falls <= ~level & before
    ready <= busy & rises & (count == 7)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    byte: 0, busy: 0, leads: 0, count: 0, pace: 511, out: 1, before: 1,
    far_1: 1, far_2: 1
  } do
    starts = we & (addr == 2)
    leads <= mux(starts, din[0], leads)
    # The other machine has a clock of its own, so its wire goes through
    # two flip-flops.
    far_1 <= clock_in
    far_2 <= far_1
    pace <= mux(starts | ~busy, lit(511, width: 9), pace + 1)
    out <= mux(busy & falls, byte[7], out)
    before <= level
    count <= mux(starts, lit(0, width: 3), count + (busy & rises))
    busy <= mux(starts, din[7], busy & ~ready)
    byte <= mux(we & (addr == 1), din,
            mux(busy & rises, cat(byte[6..0], data_in), byte))
  end
end
