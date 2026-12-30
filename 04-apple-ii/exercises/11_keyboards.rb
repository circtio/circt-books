require_relative '../labs/11_keys'
require_relative '../labs/03_change'

# Send codes; the answer is what each of them leaves waiting.
def typed(type, codes)
  with_simulator(type) do |s|
    s.poke(:key_clk, 1).poke(:key_data, 1).poke(:taken, 0)
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
    codes.filter_map do |code|
      send_keys(s, frame(code), half: 40)
      key = s.peek(:key)
      s.poke(:taken, 1).step(:clk).poke(:taken, 0).evaluate
      key - 128 if key > 127
    end
  end
end

SHIFT_LINE = "    shift <= mux(fresh & is_shift, ~released, shift)\n"

# Control takes away 64, which is bit 6.
change('11_keyboard.rb', 'Keyboard', 'WithControl', {
  "  wire :shift\n" => "  wire :shift\n  wire :control\n",
  'shift: 0,' => 'shift: 0, control: 0,',
  SHIFT_LINE => SHIFT_LINE +
    "    control <= mux(fresh & (code == 0x14), ~released, control)\n",
  'mux(typed, found[6..0], letter)' =>
    'mux(typed, cat(found[6] & ~control, found[5..0]), letter)'
})
puts "control and C: #{typed(WithControl, [0x14, 0x21, 0xf0, 0x21, 0xf0, 0x14, 0x21])}"

# E0 74 is the arrow to the right. 74 alone is a key on the right-hand side.
change('11_keyboard.rb', 'Keyboard', 'WithArrow', {
  "  wire :shift\n" => "  wire :shift\n  wire :extra\n",
  'shift: 0,' => 'shift: 0, extra: 0,',
  SHIFT_LINE => SHIFT_LINE +
    "    extra <= mux(fresh, (code == 0xe0) | (extra & (code == 0xf0)), extra)\n" \
    "    arrow = extra & (code == 0x74)\n",
  '(found != 0)' => '((found != 0) | arrow)',
  'mux(typed, found[6..0], letter)' =>
    'mux(typed, mux(arrow, lit(21, width: 7), found[6..0]), letter)'
})
puts "arrow, let go, 74: #{typed(WithArrow, [0xe0, 0x74, 0xe0, 0xf0, 0x74, 0x74])}"

# One flip-flop for each shift key
change('11_keyboard.rb', 'Keyboard', 'TwoShifts', {
  "  wire :shift\n" => "  wire :left\n  wire :right\n  wire :shift\n",
  'shift: 0,' => 'left: 0, right: 0,',
  "    is_shift = (code == 0x12) | (code == 0x59)\n" => '',
  SHIFT_LINE => "    left <= mux(fresh & (code == 0x12), ~released, left)\n" \
                "    right <= mux(fresh & (code == 0x59), ~released, right)\n",
  "    place <= cat(shift, code)\n" =>
    "    shift <= left | right\n    place <= cat(shift, code)\n"
})
both = [0x12, 0x59, 0xf0, 0x12, 0x16]
puts "both shifts, one let go, 1: #{typed(Keyboard, both).map(&:chr)} " \
     "#{typed(TwoShifts, both).map(&:chr)}"
