module Diagnostic
  START = [
    0x21, 0x00, 0x80,       # 0000  LD HL,$8000
    0x06, 0x10,             # 0003  LD B,16
    0x3e, 0x55,             # 0005  LD A,$55
    0x22,                   # 0007  LD (HL+),A
    0x05,                   # 0008  DEC B
    0x20, 0xfc,             # 0009  JR NZ,-4
    0x3e, 0xe6, 0xe0, 0x47, # 000B  BGP = $E6
    0x3e, 0x91, 0xe0, 0x40, # 000F  LCDC = $91
    0xc3, 0xfc, 0x00        # 0013  JP $00FC
  ].freeze
  EXIT = [0x3e, 1, 0xe0, 0x50].freeze

  POLL = [
    0x3e, 0x20, 0xe0, 0x00, # 0100  P1 = $20
    0xf0, 0x00,             # 0104  LDH A,($00)
    0xe6, 1,                # 0106  AND 1
    0x20, 0xfa,             # 0108  JR NZ,-6
    0x3e, 0xe4, 0xe0, 0x47, # 010A  BGP = $E4
    0x18, 0xfe              # 010E  JR -2
  ].freeze

  def self.images(code = POLL, start: START)
    raise 'image overflow' if start.size > 252 || code.size > 0x7f00
    boot = Array.new(256, 0)
    boot[0, start.size] = start
    boot[0xfc, 4] = EXIT
    cart = Array.new(0x8000, 0)
    cart[0x100, code.size] = code
    [boot, cart]
  end
end

if $PROGRAM_NAME == __FILE__
  boot, cart = Diagnostic.images
  raise 'tile loop' unless 0x000b + boot[10] - 256 == 7
  raise 'poll loop' unless 0x010a + cart[0x109] - 256 == 0x104
  raise 'spin' unless 0x0110 + cart[0x10f] - 256 == 0x10e
  raise 'handoff' unless boot.last(2) == [0xe0, 0x50] && cart[0x100] == 0x3e
  puts "boot #{boot.size} bytes, cartridge #{cart.size} bytes"
end
