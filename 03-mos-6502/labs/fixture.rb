require_relative 'native'
require File.expand_path('examples/mos6502/utilities/runners/ir_runner')

root = 'examples/mos6502/software'
rom = File.binread("#{root}/roms/appleiigo.rom").bytes
ram = File.binread("#{root}/disks/karateka_mem.bin").bytes
raise 'fixture length' unless [rom.size, ram.size] == [12_288, 49_152]
rom[0x2ffc, 2] = [0x2a, 0xb8]
runner = MOS::IrRunner.new(:compile)
begin
  runner.load_rom(rom, base_addr: 0xd000)
  runner.load_ram(ram, base_addr: 0)
  runner.set_reset_vector(0xb82a)
  runner.reset
  sim = runner.sim
  raise 'runner unavailable' unless sim.runner_kind == :mos6502
  raise unless runner.cpu_state[:pc] == 0xb82a
  raise 'initial RAM' unless sim.runner_read_memory(0, ram.size) == ram
  expected = [0xb81d, 0xb80b, 0xb827, 0xb80a]
  4.times do |i|
    runner.run_steps(2_000_000)
    state = runner.cpu_state
    raise unless state[:pc] == expected.fetch(i) && !state[:halted]
    data = sim.runner_read_memory(0, ram.size)
    total = data.zip(ram).count { |x, y| x != y }
    page = data[0x2000, 8192]
    changes = page.zip(ram[0x2000, 8192]).count { |x, y| x != y }
    raise unless [total, changes] == (i == 3 ? [459, 439] : [2, 0])
    puts format('%d %04X %d %d', runner.cycle_count, state[:pc], total, changes)
  end
  raise 'budget' unless runner.cycle_count == 8_000_000
ensure
  runner.sim&.close
end
