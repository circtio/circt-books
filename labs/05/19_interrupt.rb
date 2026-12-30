require_relative '08_board'

module InterruptImage
  MAIN = [
    0x31, 0xfe, 0xff,             # 0100 LD SP,$FFFE
    0x3e, 0x20, 0xe0, 0,          # 0103 select directions
    0x3e, 1, 0xe0, 0xff,          # 0107 IE = 1
    0xfb, 0,                      # 010B EI, NOP
    0x76, 0x18, 0xfd              # 010D HALT, JR -3
  ].freeze
  HANDLER = [
    0xf0, 0, 0xe6, 1,             # 0040 read P1, AND 1
    0x3e, 0xe6, 0x20, 2,          # 0044 load E6, JR NZ,+2
    0x3e, 0xe4,                   # 0048 load E4 if pressed
    0xe0, 0x47, 0xd9              # 004A write BGP, RETI
  ].freeze

  def self.images(force: false)
    start = force ? [0x3e, 1, 0xe0, 0x0f, 0xc3, 0xfc, 0] : Diagnostic::START
    boot, cart = Diagnostic.images(MAIN, start: start)
    cart[0x40, HANDLER.size] = HANDLER
    [boot, cart]
  end
end

if $PROGRAM_NAME == __FILE__
  boot, cart = InterruptImage.images(force: true)
  board = board_for(boot, cart, keys: 0xfe)
  check = { 115 => [0x10d, 0xfffe, 1], 135 => [0x40, 0xfffc, 1],
            151 => [0x43, 0xfffc, 0xee], 207 => [0x10d, 0xfffe, 0xe4],
            212 => [0x10e, 0xfffe, 0xe4] }
  (1..212).each do |n|
    board_step(board, boot, cart)
    next unless check.key?(n)
    pins = read(board, :debug_pc, :debug_sp, :debug_acc)
    printf "%3d PC=%04X SP=%04X A=%02X\n", n, *pins
    raise "edge #{n}" unless pins == check.fetch(n)
  end
  raise 'not halted' unless board.get_output(:debug_halt_n) == 0
end
