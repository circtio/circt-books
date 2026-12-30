require_relative '08_board'

program = Diagnostic::POLL.first(6) +
          [0xf0, 0x0f, 0x10, 0, 0x3e, 0x5a, 0x76]
boot, cart = Diagnostic.images(start: program)
board = board_for(boot, cart)
def pins(board)
  read(board, :debug_pc, :debug_clken, :debug_acc)
end

observations = [[23, 0xff, nil],
                [9,  0xfe, [6, 1, 0xee]],
                [12, 0xff, [8, 1, 0xf0]],
                [8,  0xff, nil],
                [8,  0xef, [10, 0, 0xf0]],
                [8,  0xfe, [12, 1, 0x5a]]]
observations.each do |count, keys, expected|
  drive(board, joystick: keys)
  count.times { board_step(board, boot, cart) }
  next unless expected
  got = pins(board)
  printf "PC=%04X enable=%d A=%02X\n", *got
  raise got.inspect unless got == expected
end

# In color mode, prepare a switch, execute STOP and read KEY1.
code = [0x3e, 1, 0xe0, 0x4d, 0x10, 0, 0xf0, 0x4d, 0x18, 0xfe]
boot, cart = Diagnostic.images(start: code)
board = board_for(boot, cart, fast: 0, color: 1)
regions = [[28 * 8, 28, 29], [64, 8, 16]]
regions.each do |steps, dots, ticks|
  count = [0, 0]
  steps.times do
    board_step(board, boot, cart) do
      count[0] += board.get_output(:lcd_ce)
      count[1] += board.get_output(:debug_clken)
    end
  end
  printf "%d system clocks, %d dots, %d CPU ticks\n", steps, *count
  raise count.inspect unless count == [dots, ticks]
end
raise 'KEY1' unless board.get_output(:debug_acc) == 0xfe
