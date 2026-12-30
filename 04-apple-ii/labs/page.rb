require_relative 'raster'
require 'circt/sim/rust'
require File.expand_path('examples/apple2/utilities/runners/ir_runner')

ORIGIN = 0x0c00

def page_program
  code = [0x2c, 0x51, 0xc0]     # BIT $C051
  24.times do |row|
    base = cell_address(row, 0)
    code.concat([0xa2, 39, 0xa9, 0xc1 + row])  # LDX #39, LDA #letter
    code.concat([0x9d, base & 255, base >> 8,  # STA base,X
                 0xca, 0x10, 0xfa])            # DEX, BPL back six bytes
  end
  stop = ORIGIN + code.size
  code.concat([0x4c, stop & 255, stop >> 8])
end

def native_board(vector)
  firmware = Array.new(12 * 1024, 0)
  firmware[0x2ffc, 2] = [vector & 255, vector >> 8]
  machine = Apple::IrRunner.new(backend: :compile, sub_cycles: 14)
  begin
    raise 'native board' unless machine.native? && machine.sim.runner_mode?
    machine.load_rom(firmware, base_addr: 0xd000)
    machine.load_ram(Array.new(1024, 0x5a), base_addr: 0x0400)
    yield machine
  ensure
    machine.sim.close
  end
end

def verify_page(machine, code)
  stop = ORIGIN + code.size - 3
  pc = machine.cpu_state[:pc]
  puts format('%d bytes, stop %04X, PC %04X', code.size, stop, pc)
  raise 'loop' unless (stop..stop + 2).cover?(pc)
  lines = machine.read_screen
  raw = machine.read_screen_array
  24.times do |row|
    raise "line #{row}" unless lines[row] == (65 + row).chr * 40
    raise "attributes #{row}" unless raw[row] == [0xc1 + row] * 40
  end
  page = machine.sim.runner_read_memory(0x400, 1024)
  8.times do |band|
    raise 'hole' unless page[128 * band + 120, 8] == [0x5a] * 8
  end
  puts lines.first, lines.last
  puts '960 visible cells, 64 preserved bytes'
end

if __FILE__ == $PROGRAM_NAME
  native_board(ORIGIN) do |machine|
    code = page_program
    machine.load_ram(code, base_addr: ORIGIN)
    machine.reset
    machine.run_steps(12_000)
    verify_page(machine, code)
  end
end
