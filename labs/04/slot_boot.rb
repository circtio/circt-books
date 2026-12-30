# Optional, slow. Uses only local, separately supplied fixture files.
require 'circt/examples/apple2'
require 'circt/sim/rust'
require File.expand_path('examples/apple2/utilities/runners/ir_runner')

root = 'examples/apple2/software'
firmware = File.binread("#{root}/roms/appleiigo.rom").bytes
slot = File.binread("#{root}/roms/disk2_boot.bin")
disk = "#{root}/disks/karateka.dsk"
reference = File.binread("#{root}/disks/karateka_mem.bin").bytes
raise 'firmware length' unless firmware.size == 12 * 1024 && slot.size == 256
raise 'image length' unless File.size(disk) == 143_360
raise 'reference length' unless reference.size == 48 * 1024
firmware[0x2ffc, 2] = [0x00, 0xc6]
machine = CIRCT::Examples::Apple2::IrRunner.new(
  backend: :compile, sub_cycles: 14
)
begin
  raise 'need native board' unless machine.native? && machine.sim.runner_mode?
  machine.load_rom(firmware, base_addr: 0xd000)
  machine.load_disk(disk, drive: 0)
  before = machine.sim.runner_read_memory(0x6000, 0x6000)
  raise "RAM preload" unless before.size == 0x6000 && before.all?(&:zero?)
  machine.reset
  target = reference[0xb82a, 16]
  raise 'blank reference' if target.all?(&:zero?)
  loaded = false
  60.times do
    machine.run_steps(250_000)
    pc = machine.cpu_state[:pc]
    loaded = machine.sim.runner_read_memory(0xb82a, 16) == target
    puts format('%9d steps  PC %04X  match %s', machine.cycle_count, pc, loaded)
    break if loaded && (0x6000..0xbfff).cover?(pc)
  end
  raise 'missing code' unless loaded
  raise 'outside upper RAM' unless (0x6000..0xbfff).cover?(machine.cpu_state[:pc])
  data = machine.sim.runner_read_memory(0x6000, 0x6000)
  same = data.zip(reference[0x6000, 0x6000]).count { |a, b| a == b && a != 0 }
  raise "small match" unless same >= 23_000
  puts "Equal nonzero bytes in $6000 through $BFFF = #{same}"
  window = machine.sim.runner_read_memory(0x2000, 256)
  raise 'empty display sample' unless window.any?(&:positive?)
  puts "Distinct bytes in first 256 graphics bytes = #{window.uniq.size}"
  puts "Nonzero bytes in first 256 graphics bytes = #{window.count(&:positive?)}"
ensure
  machine.sim.close
end
