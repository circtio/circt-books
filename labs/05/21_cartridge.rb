require_relative '03_program'

module Motion
  # Execute at FF80. This routine remains in high RAM during the transfer.
  COPY = [0x3e, 0xc0, 0xe0, 0x46,  # DMA = C0
          0x3e, 40, 0x3d, 0x20, 0xfd, 0xc9].freeze

  SERVICE = [
    0xf0, 0, 0xe6, 1, 0x20, 7,    # P1 & 1, skip 7 bytes if released
    0x21, 1, 0xc0, 0x34,          # INC (C001) through HL
    0xcd, 0x80, 0xff, 0xd9        # CALL FF80 then RETI
  ].freeze

  def self.io(*pairs)
    pairs.flat_map { |address, value| [0x3e, value, 0xe0, address] }
  end

  def self.main
    code = [
      0x31, 0xfe, 0xff,             # SP = FFFE
      0x21, 0, 2, 0x11, 0x80, 0xff, # HL = 0200, DE = FF80
      0x06, COPY.length,
      0x2a, 0x12, 0x13, 0x05, 0x20, 0xfa, # ROM to high RAM
      0x21, 0x10, 0x80, 0x06, 8,    # tile 1, eight rows
      0x3e, 0xff, 0x22, 0xaf, 0x22, 0x05, 0x20, 0xf8,
      0x21, 0, 0xc0, 0x06, 160, 0xaf,
      0x22, 0x05, 0x20, 0xfc,       # clear 160 descriptor bytes
      0x21, 0, 0xc0,
      0x36, 40, 0x23, 0x36, 16, 0x23, 0x36, 1 # Y, X, tile
    ]
    code += io([0, 0x20], [0x48, 0xe4]) # P1, OBP0
    code += io([0x26, 0x80], [0x24, 0x77], [0x25, 0x10], [0x12, 0xf0])
    code += io([6, 0xbc], [5, 0xff], [7, 5], [1, 0xa5], [2, 0x81])
    code += [
      0xf0, 2, 0xe6, 0x80, 0x20, 0xfa, # wait for SC.7 to clear
      0xf0, 1, 0x47,                   # B = SB
      0xf0, 0x0f, 0x4f,                # C = IF
      0xaf, 0xe0, 7, 0xe0, 0x0f,       # disable timer and clear IF
      0xcd, 0x80, 0xff                 # initial OAM transfer
    ]
    code + io([0x40, 0x93], [0xff, 1]) + [0xfb, 0, 0x76, 0x18, 0xfd]
  end

  def self.images
    # Keep the diagnostic tile loop and BGP write. Leave LCD off.
    start = Diagnostic::START.first(15) + [0xc3, 0xfc, 0]
    boot, cart = Diagnostic.images([0xc3, 0x50, 1], start: start)
    code = main
    raise 'overlap' if 0x150 + code.size > 0x200
    cart[0x40, 3] = [0xc3, 0, 3]
    cart[0x150, code.size] = code
    cart[0x200, COPY.size] = COPY
    cart[0x300, SERVICE.size] = SERVICE
    [boot, cart]
  end
end

if $PROGRAM_NAME == __FILE__
  boot, cart = Motion.images
  raise 'size' unless boot.size == 256 && cart.size == 32_768
  printf "main %d bytes, HALT at %04X\n", Motion.main.size,
         0x150 + Motion.main.size - 3
end
