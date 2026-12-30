require_relative '04_control'
require 'circt/examples/cpu8'

CPU8 = CIRCT::Examples::CPU8::CPU
NAMES = {0 => 'start', 1 => 'fetch', 2 => 'decode', 3 => 'operand1',
         4 => 'operand2', 5 => 'read', 6 => 'execute', 7 => 'write',
         8 => 'push', 9 => 'pop', 10 => 'point_hi', 11 => 'point_lo',
         12 => 'write_far', 13 => 'read_far'}

def fill(parts)
  memory = Array.new(65_536, 0)
  parts.each { |start, bytes| memory[start, bytes.length] = bytes }
  memory
end

def run(cpu, memory, limit: 500)
  # The next line only makes the simulator quicker.
  cpu.cache_combinational_behavior!(static_expressions: true)
  edge(cpu, rst: 1, mem_data_in: 0)
  drive(cpu, clk: 0)
  drive(cpu, rst: 0)
  log = []
  limit.times do
    return log if cpu.get_output(:halted) == 1

    address, reading, writing, byte =
      read(cpu, :mem_addr, :mem_read_en, :mem_write_en, :mem_data_out)
    row = [cpu.get_output(:state_out), '-', 0, 0]
    if reading == 1
      drive(cpu, mem_data_in: memory[address])
      row = [row[0], 'R', address, memory[address]]
    elsif writing == 1
      row = [row[0], 'W', address, byte]
    end
    log << row + read(cpu, :acc_out, :zero_flag_out)
    drive(cpu, clk: 1)
    memory[address] = byte if writing == 1
    drive(cpu, clk: 0)
  end
  raise "still running after #{limit} cycles"
end

def show(log)
  log.each_with_index do |row, i|
    state, what, address, byte, acc, z = row
    bus = what == '-' ? '-        ' : format('%s %04X %02X', what, address, byte)
    puts format('%3d %-9s %s  A=%02X Z=%d', i, NAMES[state], bus, acc, z)
  end
end

def match(cpu, memory, limit: 500)
  copy = memory.dup
  log = run(cpu, memory, limit: limit)
  reference = run(CPU8.new, copy, limit: limit)
  log.each_with_index do |row, i|
    raise "cycle #{i}: #{row}, CPU8 #{reference[i]}" if row != reference[i]
  end
  raise 'lengths differ' if log.length != reference.length
  raise 'memories differ' if memory != copy
  log
end
