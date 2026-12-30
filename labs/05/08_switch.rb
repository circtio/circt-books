require_relative '08_board'

# Jump to the last four boot bytes. Unmap by writing zero.
boot, cart = Diagnostic.images([0xc3, 0, 0], start: [0xc3, 0xfc, 0])
boot[0xfd] = 0
cart[0, 3] = [0x3e, 0x5a, 0x76]
board = board_for(boot, cart)
68.times { board_step(board, boot, cart) }
pins = read(board, :debug_pc, :debug_acc, :debug_halt_n)
raise 'overlay' unless pins == [3, 0x5a, 0]

# Write C123, read E123. Copy that byte into high RAM and read it back.
code = [
  0x3e, 0xa7, 0xea, 0x23, 0xc1,
  0xfa, 0x23, 0xe1, 0xe0, 0x80,
  0xaf, 0xf0, 0x80, 0x76
]
boot, cart = Diagnostic.images(start: code)
board = board_for(boot, cart)
72.times { board_step(board, boot, cart) }
pins = read(board, :debug_pc, :debug_acc, :debug_halt_n)
raise "memory #{pins.inspect}" unless pins == [14, 0xa7, 0]
puts 'Page zero changed owner. C123, E123 and FF80 passed.'
