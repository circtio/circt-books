require 'circt'

# Four switches with two addresses each: the even one turns the switch
# off and the odd one turns it on.
class Switches < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :touched
  input :addr, width: 8
  output :text
  output :mixed
  output :page2
  output :hires
  output :speaker

  sequential clock: :clk, reset: :rst, reset_values: {
    text: 1, mixed: 0, page2: 0, hires: 0, speaker: 0
  } do
    ours = touched & (addr[7..3] == 0b01010)
    text <= mux(ours & (addr[2..1] == 0), addr[0], text)
    mixed <= mux(ours & (addr[2..1] == 1), addr[0], mixed)
    page2 <= mux(ours & (addr[2..1] == 2), addr[0], page2)
    hires <= mux(ours & (addr[2..1] == 3), addr[0], hires)

    # Any address from C030 to C03F moves the loudspeaker.
    speaker <= speaker ^ (touched & (addr[7..4] == 3))
  end
end
