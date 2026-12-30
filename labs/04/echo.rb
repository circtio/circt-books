require_relative 'board'
ECHO = [
  0x2c, 0x51, 0xc0, # 0200  BIT $C051
  0xa2, 39,         # 0203  LDX #39
  0xad, 0, 0xc0,    # 0205  LDA $C000
  0x10, 0xfb,       # 0208  BPL $0205
  0x9d, 0, 4,       # 020A  STA $0400,X
  0x2c, 0x10, 0xc0, # 020D  BIT $C010
  0xe8,             # 0210  INX
  0xe0, 40,         # 0211  CPX #40
  0xd0, 0xf0,       # 0213  BNE $0205
  0xa2, 0,          # 0215  LDX #0
  0x4c, 5, 2        # 0217  JMP $0205
].freeze

if __FILE__ == $PROGRAM_NAME
  lab = AppleBench.new(ECHO)
  polls, before = [], nil
  lab.run(518) do |t, b|
    addr, we, x = outs(b, :ram_addr, :ram_we, :x_debug)
    raise 'spurious write' unless we.zero?
    if addr == 0xc000 && before != addr
      raise 'initial cursor' unless x == 39
      polls << t
    end
    before = addr
  end
  puts "Polls at #{polls.join(', ')}"
  raise 'polls' unless polls == [171, 269, 367, 465]
end
