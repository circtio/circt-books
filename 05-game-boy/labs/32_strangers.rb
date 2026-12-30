require_relative '29_board'
require_relative '17_console'

# A test that other people wrote for the real machine. It sends what it
# finds through the cable, letter by letter. The first number says how
# many of its eleven parts to wait for.
parts = (ARGV[0] || 2).to_i
rom = File.binread('examples/gameboy/software/roms/cpu_instrs.gb').bytes
desk = Pocket.new(Console, {boy__boot__bytes: quick_boot,
                            cart__rom: rom + [0] * (131_072 - rom.length)}, {keys: 0})
# We're the machine at the other end: take a bit whenever the clock rises.
text = +''
bits = [] # of one byte
before = 1
until text.scan(/:\d\d|:ok/).length == parts
  desk.run(128)
  clock = desk.look(:boy__link_clock_out)
  if clock == 1 && before == 0
    bits << desk.look(:boy__link_out)
    text << bits.join.to_i(2).chr if bits.length == 8
    bits = [] if bits.length == 8
  end
  before = clock
end
puts text
