require_relative '16_cpu'

class SlowStore < CIRCT::Component
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 16
  input :din, width: 8
  output :dout, width: 8
  memory :bytes, depth: 65_536, width: 8
  sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
  sync_read :dout, from: :bytes, clock: :clk, addr: :addr

  def install(image)
    image.each_with_index { |byte, i| mem_write(:bytes, i, byte, 8) }
  end

  def box(address)
    mem_read(:bytes, address)
  end
end

# One cycle after a read is asked for, the answer is there.
class Waiter < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :reading
  output :ready
  wire :asked

  behavior do
    ready <= ~reading | asked
  end

  sequential clock: :clk, reset: :rst, reset_values: {asked: 0} do
    asked <= reading & ~asked
  end
end

def slow_run(cpu, image, waiter: nil)
  store = SlowStore.new
  store.install(image)
  edge(cpu, rst: 1, mem_data_in: 0)
  edge(waiter, rst: 1, reading: 0) if waiter
  drive(cpu, clk: 0)
  drive(cpu, rst: 0)
  log = []
  60.times do
    break if cpu.get_output(:halted) == 1

    address, reading, writing, byte =
      read(cpu, :mem_addr, :mem_read_en, :mem_write_en, :mem_data_out)
    drive(store, clk: 0, addr: address, we: writing, din: byte)
    drive(cpu, mem_data_in: store.get_output(:dout))
    if waiter
      drive(waiter, clk: 0, rst: 0, reading: reading)
      drive(cpu, mem_ready: waiter.get_output(:ready))
    end
    arriving = store.get_output(:dout)
    log << [cpu.get_output(:state_out), reading == 1 ? 'R' : '-',
            address, arriving, *read(cpu, :acc_out, :zero_flag_out)]
    drive(store, clk: 1)
    drive(waiter, clk: 1) if waiter
    drive(cpu, clk: 1)
    drive(cpu, clk: 0)
  end
  [log, store.box(13)]
end

if $PROGRAM_NAME == __FILE__
  image = fill(0 => [0x1a, 0x3b, 0x3c, 0x2d, 0xf0], 10 => [0xf8, 0x19, 0x19])
          .first(256)
  log, answer = slow_run(CPU.new, image)
  show(log.first(9))
  puts "after #{log.length} cycles it still hasn't stopped", ''
  raise 'a surprise' unless log.length == 60

  log, answer = slow_run(PatientCPU.new, image, waiter: Waiter.new)
  show(log.first(9))
  puts "after #{log.length} cycles, box 13 holds #{answer}"
  raise 'wrong sum' unless answer == 42
end
