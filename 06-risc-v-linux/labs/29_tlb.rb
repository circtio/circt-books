require_relative '05_ram'
require_relative '05_connect'
ram :PageCells, 64, 42

# The last 64 pages that were looked up. For each page there's one place.
class Tlb < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :page, width: 20
  output :known
  output :frame, width: 20
  output :rights, width: 8       # D A G U X W R V, as in the table
  input :learn
  input :new_page, width: 20
  input :new_frame, width: 20
  input :new_rights, width: 8
  input :forget
  wires place: 6, new_place: 6, entry: 42, new_entry: 42, valid: 64
  connect :cells, PageCells, clk: :clk, we: :learn, to: :new_place, din: :new_entry,
                             from: :place, dout: :entry
  behavior do
    place <= page[5..0]
    new_place <= new_page[5..0]
    new_entry <= cat(new_page[19..6], new_frame, new_rights)
    known <= (valid >> place)[0] & (entry[41..28] == page[19..6])
    frame <= entry[27..8]
    rights <= entry[7..0]
  end
  sequential clock: :clk, reset: :rst, reset_values: {valid: 0} do
    valid <= mux(forget, lit(0, width: 64),
             mux(learn, valid | (lit(1, width: 64) << new_place), valid))
  end
end
