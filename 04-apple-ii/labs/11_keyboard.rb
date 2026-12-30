require 'circt'
require_relative '10_receiver'

# What the keys are called on the wire. The first letter is the one
# without the shift key, and the second the one with it.
SCAN_CODES = {
  '1!' => 0x16, '2"' => 0x1e, '3#' => 0x26, '4$' => 0x25, '5%' => 0x2e,
  '6&' => 0x36, "7'" => 0x3d, '8(' => 0x3e, '9)' => 0x46, '00' => 0x45,
  ':*' => 0x52, '-=' => 0x4e, 'QQ' => 0x15, 'WW' => 0x1d, 'EE' => 0x24,
  'RR' => 0x2d, 'TT' => 0x2c, 'YY' => 0x35, 'UU' => 0x3c, 'II' => 0x43,
  'OO' => 0x44, 'P@' => 0x4d, 'AA' => 0x1c, 'SS' => 0x1b, 'DD' => 0x23,
  'FF' => 0x2b, 'GG' => 0x34, 'HH' => 0x33, 'JJ' => 0x3b, 'KK' => 0x42,
  'LL' => 0x4b, ';+' => 0x4c, 'ZZ' => 0x1a, 'XX' => 0x22, 'CC' => 0x21,
  'VV' => 0x2a, 'BB' => 0x32, 'N^' => 0x31, 'MM' => 0x3a, ',<' => 0x41,
  '.>' => 0x49, '/?' => 0x4a, '  ' => 0x29, "\r\r" => 0x5a, "\b\b" => 0x66
}

# 512 boxes: the upper half is for when the shift key is down.
KEY_TABLE = Array.new(512, 0)
SCAN_CODES.each do |letters, code|
  KEY_TABLE[code] = letters[0].ord
  KEY_TABLE[256 + code] = letters[1].ord
end

class Keyboard < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :key_clk
  input :key_data
  input :taken
  output :key, width: 8
  wire :code, width: 8
  wire :fresh
  wire :released
  wire :shift
  wire :letter, width: 7
  wire :waiting
  wire :place, width: 9
  wire :found, width: 8
  instance :receiver, Receiver
  port :clk => [:receiver, :clk]
  port :rst => [:receiver, :rst]
  port :key_clk => [:receiver, :key_clk]
  port :key_data => [:receiver, :key_data]
  port [:receiver, :code] => :code
  port [:receiver, :fresh] => :fresh

  memory :table, depth: 512, width: 8, initial: KEY_TABLE
  async_read :found, from: :table, addr: :place

  behavior do
    place <= cat(shift, code)
    key <= cat(waiting, letter)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    released: 0, shift: 0, letter: 0, waiting: 0
  } do
    # F0 says that the key in the next byte has been let go.
    released <= mux(fresh, code == 0xf0, released)
    is_shift = (code == 0x12) | (code == 0x59)
    shift <= mux(fresh & is_shift, ~released, shift)
    typed = fresh & ~released & (found != 0)
    letter <= mux(typed, found[6..0], letter)
    waiting <= typed | (waiting & ~taken)
  end
end
