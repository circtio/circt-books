require_relative '04_fetch'

ram = Array.new(65536, 0)
ram[0, 6] = [0x31, 0xfe, 0xff, 0xc3, 0x00, 0x01] # SP, JP $0100
ram[0x100, 5] = [0xcd, 0x10, 1, 0x7e, 0x76]      # CALL, LD A,(HL), HALT
routine = [
  0x21, 0x00, 0xc0,  # LD HL,$C000
  0x36, 0x80,        # LD (HL),$80
  0xaf,              # XOR A
  0xcb, 0x16,        # RL (HL)
  0xcb, 0x7e,        # BIT 7,(HL)
  0xcb, 0xc6,        # SET 0,(HL)
  0xc9               # RET
]
ram[0x110, routine.size] = routine

cpu = processor
writes = []
192.times do |n|
  t_step(cpu, ram) do |address|
    next unless read(cpu, :mreq_n, :wr_n, :debug_t_state) == [0, 0, 3]
    value = cpu.get_output(:data_out)
    ram[address] = value
    writes << [address, value]
    printf "%3d  %04X <- %02X\n", n, address, value
  end
  break if cpu.get_output(:halt_n).zero?
end

want = [[0xfffd, 1], [0xfffc, 3], [0xc000, 128], [0xc000, 0], [0xc000, 1]]
raise 'write order' unless writes == want
state = read(cpu, :debug_pc, :debug_sp, :debug_acc, :debug_f, :halt_n)
raise "return #{state.inspect}" unless state == [0x105, 0xfffe, 1, 0xb0, 0]
puts 'Returned, accumulator = 1, F = B0'
