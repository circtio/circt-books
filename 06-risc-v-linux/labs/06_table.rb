require_relative '05_ram'
require_relative '05_connect'
require 'circt/sim/rust'
require 'rhdl/codegen'
require 'rhdl/sim/native/ir/simulator'

SIMULATORS = CIRCT::Sim::Native::IR

# 4096 words for the program, in four rows of bytes
ram :Lane, 4096, 8

# Put a processor on a table, together with a memory
def on_table(type)
  name = "#{type.name}OnTable"
  return Object.const_get(name) if Object.const_defined?(name)

  table = Class.new(CIRCT::Component) do
    include CIRCT::DSL::Behavior
    extend Connect
    input :clk
    input :rst
    input :start, width: 32
    looks = {done: 1, done_pc: 32, done_rd: 5, done_value: 32}
    looks.each { |pin, width| output pin, width: width }
    wires i_addr: 32, i_word: 32
    wires never: 1, nothing: 8, i_place: 12
    pins = [:clk, :rst, :start, :i_addr, :i_word, *looks.keys]
    connect :cpu, type, pins.to_h { |pin| [pin, pin] }
    4.times do |i|
      wires "i#{i}": 8
      connect :"lane#{i}", Lane, clk: :clk, we: :never, to: :i_place, din: :nothing,
                                 from: :i_place, dout: :"i#{i}"
    end
    behavior do
      never <= lit(0, width: 1)
      nothing <= lit(0, width: 8)
      i_place <= i_addr[13..2]
      i_word <= cat(i3, i2, i1, i0)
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

  # Go on until an instruction is done. Gives back where it stood, and
  # which register has which new value.
  def step
    tick until look(:done) == 1
    row = [look(:done_pc), look(:done_rd), look(:done_value)]
    @x[row[1]] = row[2] if row[1] != 0
    tick
    row
  end
end
