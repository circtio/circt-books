require_relative '10_table'

BOARDS = Hash.new do |list, type|
  list[type] = SIMULATORS.sim_json(type.to_circt_design, backend: :jit)
end

# Somebody who sits in front of a board, as Bench does with the table
class Desk < Bench
  def initialize(type, bytes, start: 0)
    @s = SIMULATORS::Simulator.new(BOARDS[type], backend: :jit)
    fours = bytes.each_slice(4)
    4.times { |i| @s.write_memory("lane#{i}__cells", fours.map { |four| four[i] || 0 }) }
    switch_on(start)
  end
end
