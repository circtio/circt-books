require 'circt'

# The registers of the screen, from FF40 to FF4B, and its two interrupts
class VideoRegisters < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  input :line, width: 8
  input :tick, width: 9
  input :drawing
  output :mode, width: 2
  names = %i[control scy scx wy wx bgp obp0 obp1]
  names.each { |name| output name, width: 8 }
  output :picture_done
  output :line_event
  wire :compare, width: 8
  wire :choice, width: 4
  wire :same
  wire :any
  wire :any_before
  wire :over
  wire :over_before

  behavior do
    same <= (line == compare)
    # 2: looking for objects, 3: drawing, 0: the rest of the line,
    # 1: the ten lines below the picture
    mode <= mux(~control[7], lit(0, width: 2),
            mux(line >= 144, lit(1, width: 2),
            mux(tick < 80, lit(2, width: 2), drawing.replicate(2))))
    dout <= case_select(addr, {
      0x40 => control,
      0x41 => cat(lit(1, width: 1), choice, same, mode),
      0x42 => scy, 0x43 => scx, 0x44 => line, 0x45 => compare,
      0x47 => bgp, 0x48 => obp0, 0x49 => obp1, 0x4a => wy, 0x4b => wx
    }, default: lit(0xff, width: 8))
    over <= (mode == 1)
    any <= control[7] & ((choice[3] & same) | (choice[2] & (mode == 2)) |
                         (choice[1] & (mode == 1)) | (choice[0] & (mode == 0)))
    picture_done <= over & ~over_before
    line_event <= any & ~any_before
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    control: 0, scy: 0, scx: 0, wy: 0, wx: 0, bgp: 0, obp0: 0, obp1: 0,
    compare: 0, choice: 0, any_before: 0, over_before: 0
  } do
    set = ->(number, old) { mux(we & (addr == number), din, old) }
    control <= set.(0x40, control)
    choice <= mux(we & (addr == 0x41), din[6..3], choice)
    scy <= set.(0x42, scy)
    scx <= set.(0x43, scx)
    compare <= set.(0x45, compare)
    bgp <= set.(0x47, bgp)
    obp0 <= set.(0x48, obp0)
    obp1 <= set.(0x49, obp1)
    wy <= set.(0x4a, wy)
    wx <= set.(0x4b, wx)
    any_before <= any
    over_before <= over
  end
end
