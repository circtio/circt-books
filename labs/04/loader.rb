require_relative 'page'

code = page_program
raise 'one-byte length' unless (1..255).cover?(code.length)
loader = [
  0x2c, 0xe9, 0xc0,       # C600 BIT $C0E9
  0xad, 0xec, 0xc0,       # C603 LDA $C0EC
  0xc9, 0xd5,             # C606 CMP #$D5
  0xd0, 0xf9,             # C608 BNE $C603
  0xa2, 0,                # C60A LDX #0
  0xad, 0xec, 0xc0,       # C60C LDA $C0EC
  0x10, 0xfb,             # C60F BPL $C60C
  0x29, 0x0f,             # C611 AND #$0F
  0x0a, 0x0a, 0x0a, 0x0a, # C613 ASL four times
  0x85, 0x00,             # C617 STA $00
  0xad, 0xec, 0xc0,       # C619 LDA $C0EC
  0x10, 0xfb,             # C61C BPL $C619
  0x29, 0x0f,             # C61E AND #$0F
  0x05, 0x00,             # C620 ORA $00
  0x9d, 0, 0x0c,          # C622 STA $0C00,X
  0xe8,                   # C625 INX
  0xe0, code.length,      # C626 CPX #length
  0xd0, 0xe2,             # C628 BNE $C60C
  0x2c, 0xe8, 0xc0,       # C62A BIT $C0E8
  0x4c, 0, 0x0c           # C62D JMP $0C00
]
stream = [0xff] * 6 + [0xd5]
code.each { |b| stream.concat([0x80 | (b >> 4), 0x80 | (b & 15)]) }
native_board(0xc600) do |machine|
  sim = machine.sim
  sim.write_memory('disk__rom__rom', loader)
  sim.write_memory('disk__track_memory', stream, offset: 17 * 6656)
  before = sim.runner_read_memory(ORIGIN, code.size)
  raise 'already loaded' unless before.size == code.size && before.all?(&:zero?)
  machine.reset
  [10, 100, 1000, 5000, 10_000, 12_000, 14_000, 20_000, 32_000].each do |stop|
    machine.run_steps(stop - machine.cycle_count)
    cpu = machine.cpu_state
    block = sim.runner_read_memory(ORIGIN, code.length)
    prefix = code.zip(block).take_while { |a, b| a == b }.size
    puts format("%5d PC %04X X %02X prefix %3d", stop, cpu[:pc], cpu[:x], prefix)
  end
  loaded = sim.runner_read_memory(ORIGIN, code.size)
  mismatch = code.each_index.find { |i| loaded[i] != code[i] }
  raise "transfer offset #{mismatch}" if mismatch
  puts "Loaded #{code.size} bytes from #{stream.size} encoded bytes"
  verify_page(machine, code)
end

native_board(0xc600) do |machine|
  bad = stream.dup
  bad[9] ^= 1  # Wrong high nibble of the second byte
  sim = machine.sim
  sim.write_memory('disk__rom__rom', loader)
  sim.write_memory('disk__track_memory', bad, offset: 17 * 6656)
  machine.reset
  machine.run_steps(1000)
  first = sim.runner_read_memory(ORIGIN, 3)
  puts first.map { |byte| '%02X' % byte }.join(' ')
  raise 'corruption' unless first == [0x2c, 0x41, 0xc0]
end
