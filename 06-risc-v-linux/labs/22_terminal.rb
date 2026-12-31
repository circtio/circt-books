require_relative '22_serial'
ram :Notebook, 65_536, 8
ram :Keys, 4096, 8

# The other end of the wire: it writes down what comes, and sends what
# has been typed. After each letter it waits a little, as a person would.
class Terminal < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :from_board
  output :to_board
  input :typed, width: 12        # how many keys have been pressed?
  output :written, width: 16     # how many letters have come?
  input :read_at, width: 16
  output :letter, width: 8

  BIT = Serial::BIT
  KEEPS = {out: 10, out_left: 4, out_time: 4, into: 8, in_left: 4, in_time: 5, sent: 12, pause: 9}
  wires KEEPS
  wires arrives: 1, key: 8, never: 1
  connect :notebook, Notebook, clk: :clk, we: :arrives, to: :written, din: :into,
                               from: :read_at, dout: :letter
  connect :keys, Keys, clk: :clk, we: :never, to: :sent, din: :into, from: :sent, dout: :key
  behavior do
    never <= lit(0, width: 1)
    arrives <= (in_left == 1) & (in_time == 0)
    to_board <= mux(out_left == 0, lit(1, width: 1), out[0])
  end
  sequential clock: :clk, reset: :rst, reset_values: {**KEEPS.transform_values { 0 }, written: 0} do
    starts = (in_left == 0) & ~from_board
    looks = (in_left != 0) & (in_time == 0)
    in_left <= mux(starts, lit(9, width: 4), in_left - looks)
    in_time <= mux(starts, lit(BIT + BIT / 2 - 1, width: 5),
               mux(in_time == 0, lit(BIT - 1, width: 5), in_time - 1))
    into <= mux(looks & (in_left != 1), cat(from_board, into[7..1]), into)
    written <= written + arrives

    loads = (out_left == 0) & (typed != sent) & (pause == 0)
    step = (out_left != 0) & (out_time == BIT - 1)
    out <= mux(loads, cat(lit(1, width: 1), key, lit(0, width: 1)),
           mux(step, cat(lit(1, width: 1), out[9..1]), out))
    out_left <= mux(loads, lit(10, width: 4), out_left - step)
    out_time <= mux(loads | step, lit(0, width: 4), out_time + 1)
    sent <= sent + loads
    pause <= mux(loads, lit(511, width: 9), mux(pause == 0, pause, pause - 1))
  end
end
