require_relative '05_ram'
require_relative '05_connect'
ram :LineWords, 1024, 32, quick: false
ram :LineNames, 64, 20

# 64 lines of 16 words. For each address there's only one line it can be in.
#   | which 4K (20 bits) | line (6) | word (4) | byte (2) |
class ReadCache < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :look, width: 32         # what will be wanted in the next tick
  input :addr, width: 32         # what's wanted now
  output :word, width: 32
  output :ok
  # To the large memory
  output :ask
  output :at, width: 30
  input :from_mem, width: 32
  input :beat
  input :over

  wires place: 10, looked: 10, fresh: 1            # where do we look?
  wires line: 6, page: 20, old_page: 20, found: 1  # is it here?
  wires valid: 64, filling: 1, count: 4, missing: 26
  wires fill_place: 10, fill_line: 6, fill_page: 20, ends: 1
  connect :words, LineWords, clk: :clk, we: :beat, to: :fill_place, din: :from_mem,
                             from: :place, dout: :word
  connect :names, LineNames, clk: :clk, we: :ends, to: :fill_line, din: :fill_page,
                             from: :line, dout: :old_page

  behavior do
    line <= addr[11..6]
    page <= addr[31..12]
    found <= (valid >> line)[0] & (old_page == page)
    ok <= found & ~filling & fresh & (looked == addr[11..2])
    # If we've looked at the wrong place, we have to look again.
    place <= mux(ok, look[11..2], addr[11..2])

    ask <= filling
    at <= cat(missing, lit(0, width: 4))
    fill_line <= missing[5..0]
    fill_page <= missing[25..6]
    fill_place <= cat(fill_line, count)
    ends <= beat & over
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    looked: 0, fresh: 0, valid: 0, filling: 0, count: 0, missing: 0
  } do
    looked <= place
    fresh <= ~filling            # what's being written can't be read yet
    filling <= mux(filling, ~ends, ~found)
    missing <= mux(filling, missing, addr[31..6])
    count <= mux(beat, count + 1, count)
    valid <= mux(ends, valid | (lit(1, width: 64) << fill_line), valid)
  end
end
