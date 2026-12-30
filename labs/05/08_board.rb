require_relative '02_pins'
require_relative '03_program'

def board_step(board, boot, cart)
  page = board.get_output(:boot_rom_addr)
  lo, hi = read(board, :ext_bus_addr, :ext_bus_a15)
  address = lo | (hi << 15)
  edge(board, :clk_sys, boot_rom_do: boot.fetch(page),
       cart_do: cart.fetch(address, 0xff)) do
    yield address if block_given?
  end
end

def board_for(boot, cart, keys: 0xff, color: 0, fast: 1)
  board = wire_up(GB::Gameboy, reset: 1, speedup: fast, joystick: keys,
                  is_gbc: color, is_sgb: 0)
  board_step(board, boot, cart)
  drive(board, reset: 0)
  board
end

if $PROGRAM_NAME == __FILE__
  boot, cart = Diagnostic.images
  board = board_for(boot, cart)
  checkpoints = {
    12 => [3, 0], 408 => [11, 0x55],
    448 => [19, 0x91], 464 => [0xfc, 0x91],
    484 => [0x100, 1], 504 => [0x104, 0x20], 516 => [0x106, 0xef]
  }
  (1..516).each do |n|
    board_step(board, boot, cart)
    next unless checkpoints.key?(n)
    pair = read(board, :debug_pc, :debug_acc)
    printf "%3d PC=%04X A=%02X\n", n, *pair
    raise "step #{n}" unless pair == checkpoints.fetch(n)
  end
end
