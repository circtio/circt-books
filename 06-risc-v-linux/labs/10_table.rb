require_relative '05_ram'
require_relative '05_connect'
require_relative '10_fast'
require 'circt/sim/rust'
require 'rhdl/codegen'
require 'rhdl/sim/native/ir/simulator'

SIMULATORS = CIRCT::Sim::Native::IR

# 64K words, in four rows of bytes. Three can look at the same time: the
# processor for its instructions and for its numbers, and we.
ram :Lane, 65_536, 8, readers: 3
# A place where letters are written down
ram :Paper, 16_384, 8

# Put a processor on a table, together with a memory
def on_table(type)
  name = "#{type.name}OnTable"
  return Object.const_get(name) if Object.const_defined?(name)

  table = Class.new(CIRCT::SequentialComponent) do
    include CIRCT::DSL::Behavior
    include CIRCT::DSL::Sequential
    extend Connect
    input :clk
    input :rst
    input :start, width: 32
    looks = {done: 1, done_pc: 32, done_rd: 5, done_value: 32}
    looks.each { |pin, width| output pin, width: width }
    wires i_addr: 32, i_word: 32
    input :spy, width: 32
    output :spied, width: 32
    wires d_addr: 32, d_store: 1, d_mask: 4, d_out: 32, d_word: 32, i_place: 16, d_place: 16, spy_place: 16
    pins = [:clk, :rst, :start, :i_addr, :i_word, *looks.keys]
    pins += %i[d_addr d_store d_mask d_out d_word]
    connect :cpu, type, pins.to_h { |pin| [pin, pin] }
    4.times do |i|
      wires "we#{i}": 1, "in#{i}": 8, "i#{i}": 8, "d#{i}": 8, "s#{i}": 8
      connect :"lane#{i}", Lane, clk: :clk, we: :"we#{i}", to: :d_place, din: :"in#{i}",
                                 from: :i_place, dout: :"i#{i}", from2: :d_place, dout2: :"d#{i}",
                                 from3: :spy_place, dout3: :"s#{i}"
    end
    extend FastPins
    fast_pins
    input :read_at, width: 14
    output :letter, width: 8
    output :written, width: 14
    output :stopped
    output :count, width: 32       # how many instructions?
    wires types: 1
    connect :paper, Paper, clk: :clk, we: :types, to: :written, din: :in0, from: :read_at, dout: :letter
    behavior do
      i_place <= i_addr[17..2]
      d_place <= d_addr[17..2]
      spy_place <= spy[17..2]
      # Addresses from 80000000 on are the memory. Letters go to 10000000.
      memory = d_addr[31] | (d_addr[31..18] == 0)
      types <= d_store & (d_addr == 0x10000000)
      4.times do |i|
        send(:"we#{i}") <= d_store & d_mask[i] & memory
        send(:"in#{i}") <= d_out[i * 8 + 7..i * 8]
      end
      i_word <= cat(i3, i2, i1, i0)
      d_word <= cat(d3, d2, d1, d0)
      spied <= cat(s3, s2, s1, s0)
    end
    sequential clock: :clk, reset: :rst, reset_values: {written: 0, stopped: 0, count: 0} do
      count <= count + done
      written <= written + types
      stopped <= stopped | (d_store & (d_addr == 0x100000))
    end
  end
  Object.const_set(name, table)
end

# Translating a design takes a moment, so we do it once for each type.
PLANS = Hash.new do |list, type|
  list[type] = SIMULATORS.sim_json(on_table(type).to_circt_design, backend: :jit)
end

# Somebody who sits at the table, runs the program and writes down
# what's in the registers
class Bench
  attr_reader :ticks, :x, :s

  def initialize(type, bytes, start: 0)
    @s = SIMULATORS::Simulator.new(PLANS[type], backend: :jit)
    fours = bytes.each_slice(4)
    4.times { |i| @s.write_memory("lane#{i}__cells", fours.map { |four| four[i] || 0 }) }
    switch_on(start)
  end

  def switch_on(start)
    @x = [0] * 32
    @ticks = -2
    set(:start, start)
    set(:rst, 1)
    tick
    set(:rst, 0)
    tick
  end

  def set(pin, value) = @s.poke(pin.to_s, value)

  # Let the clock rise once
  def tick
    @s.poke('clk', 0)
    @s.evaluate
    @s.poke('clk', 1)
    @s.tick
    @s.poke('clk', 0)
    @s.evaluate
    @ticks += 1
  end

  def look(name) = @s.peek(name.to_s)
  def inside(name) = @s.peek("cpu__#{name}")

  # A word of the memory
  def word(at)
    set(:spy, at)
    @s.evaluate
    look(:spied)
  end

  # Go on until an instruction is done. Gives back where it stood, and
  # which register has which new value.
  def step
    tick until look(:done) == 1
    row = [look(:done_pc), look(:done_rd), look(:done_value)]
    @x[row[1]] = row[2] if row[1] != 0
    tick
    row
  end

  # Run without looking on, until the program says that it's over
  def run(limit = 10_000_000)
    until look(:stopped) == 1
      raise "not over after #{limit} ticks" if @ticks >= limit

      @s.runner_run_cycles(100)
      @ticks += 100
    end
    self
  end

  # How many ticks does an instruction need?
  def ticks_each = @ticks / look(:count).to_f

  def paper
    look(:written).times.map do |i|
      set(:read_at, i)
      @s.evaluate
      look(:letter).chr
    end.join
  end
end
