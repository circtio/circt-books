require_relative '05_ram'
require_relative '05_connect'
ram :Letters, 16, 8

# 16 letters standing in line
class LetterQueue < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :put
  input :din, width: 8
  input :take
  output :dout, width: 8
  output :empty
  output :full
  wires first: 4, behind: 4, count: 5, puts_it: 1, takes_it: 1
  connect :letters, Letters, clk: :clk, we: :puts_it, to: :behind, din: :din, from: :first, dout: :dout
  behavior do
    empty <= (count == 0)
    full <= (count == 16)
    puts_it <= put & (count != 16)
    takes_it <= take & (count != 0)
  end
  sequential clock: :clk, reset: :rst, reset_values: {first: 0, behind: 0, count: 0} do
    first <= first + takes_it
    behind <= behind + puts_it
    count <= mux(puts_it, count + 1, count) - takes_it
  end
end

# A serial port. Its registers are those of a chip called 16550, because
# that's the one that every operating system knows.
class Serial < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  BIT = 16                       # ticks for one bit on the wire
  input :clk
  input :rst
  input :we
  input :re
  input :at, width: 3
  input :din, width: 8
  output :dout, width: 8
  output :tx
  input :rx
  output :irq

  KEEPS = {
    out: 10, out_left: 4, out_time: 4, into: 8, in_left: 4, in_time: 5, line: 2,
    allow: 4, format: 8, modem: 5, scratch: 8, divisor: 16, queues: 1, was_sent: 1, was_empty: 1, lost: 1
  }
  wires KEEPS
  wires puts_it: 1, loads: 1, next_out: 8, out_empty: 1, out_full: 1
  wires arrives: 1, takes_it: 1, letter: 8, in_empty: 1, in_full: 1
  connect :outgoing, LetterQueue, clk: :clk, rst: :rst, put: :puts_it, din: :din, take: :loads,
                                  dout: :next_out, empty: :out_empty, full: :out_full
  connect :incoming, LetterQueue, clk: :clk, rst: :rst, put: :arrives, din: :into, take: :takes_it,
                                  dout: :letter, empty: :in_empty, full: :in_full

  behavior do
    # Bit 7 of the format turns the first two registers into the divisor.
    data = (at == 0) & ~format[7]
    puts_it <= we & data
    takes_it <= re & data
    loads <= ~out_empty & (out_left == 0)
    arrives <= (in_left == 1) & (in_time == 0)
    tx <= mux(out_left == 0, lit(1, width: 1), out[0])

    # Two reasons to call: a letter has come, or the queue has run empty.
    came = local(:came, allow[0] & ~in_empty, width: 1)
    sent = local(:sent, allow[1] & was_sent, width: 1)
    irq <= came | sent
    reason = cat(came, ~came & sent, ~(came | sent))
    state = cat(lit(0, width: 1), out_empty & (out_left == 0), out_empty, lit(0, width: 3),
                lost, ~in_empty)
    dout <= case_select(at, {
      0 => mux(format[7], divisor[7..0], letter),
      1 => mux(format[7], divisor[15..8], cat(lit(0, width: 4), allow)),
      2 => cat(queues.replicate(2), lit(0, width: 3), reason),
      3 => format, 4 => cat(lit(0, width: 3), modem), 5 => state, 6 => lit(0xb0, width: 8)
    }, default: scratch)
  end

  sequential clock: :clk, reset: :rst, reset_values: {**KEEPS.transform_values { 0 }, line: 3} do
    set = ->(which) { we & (at == which) }
    no = lit(0, width: 1)
    yes = lit(1, width: 1)

    # Out: a start bit, eight bits, a stop bit
    step = (out_left != 0) & (out_time == BIT - 1)
    out <= mux(loads, cat(yes, next_out, no), mux(step, cat(yes, out[9..1]), out))
    out_left <= mux(loads, lit(10, width: 4), out_left - step)
    out_time <= mux(loads | step, lit(0, width: 4), out_time + 1)

    # In: wait for a start bit, then look in the middle of each bit
    line <= cat(line[0], rx)
    starts = (in_left == 0) & ~line[1]
    looks = (in_left != 0) & (in_time == 0)
    in_left <= mux(starts, lit(9, width: 4), in_left - looks)
    in_time <= mux(starts, lit(BIT + BIT / 2 - 2, width: 5),
               mux(in_time == 0, lit(BIT - 1, width: 5), in_time - 1))
    into <= mux(looks & (in_left != 1), cat(line[1], into[7..1]), into)
    lost <= (arrives & in_full) | (lost & ~(re & (at == 5)))

    # Call when the queue runs empty, or if the program allows calls while
    # it is empty. Reading the reason answers the call.
    allows = set.(1) & ~format[7]
    ran_empty = out_empty & (~was_empty | (allows & din[1]))
    answered = puts_it | (re & (at == 2) & ~(allow[0] & ~in_empty))
    was_sent <= ran_empty | (was_sent & ~answered)

    was_empty <= out_empty
    allow <= mux(allows, din[3..0], allow)
    queues <= mux(set.(2), din[0], queues)
    format <= mux(set.(3), din, format)
    modem <= mux(set.(4), din[4..0], modem)
    scratch <= mux(set.(7), din, scratch)
    # The divisor is only kept. Our wire always has the same speed.
    divisor <= cat(mux(set.(1) & format[7], din, divisor[15..8]),
                   mux(set.(0) & format[7], din, divisor[7..0]))
  end
end
