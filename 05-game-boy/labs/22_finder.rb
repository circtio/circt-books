require_relative '22_slot'

# In the first 80 ticks of a line: which of the 40 objects are on it?
class Finder < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :tick, width: 9
  input :line, width: 8
  input :tall
  input :y, width: 8
  input :x, width: 8
  input :position, width: 8
  input :done
  output :looking
  output :hit
  output :number, width: 6
  output :row, width: 4
  wire :count, width: 4
  wire :keep
  wire :begins
  wire :here, width: 6
  wire :down, width: 4

  10.times do |i|
    instance :"slot#{i}", Slot
    {hit: 1, number: 6, row: 4}.each do |name, width|
      wire :"#{name}#{i}", width: width
      port [:"slot#{i}", name] => :"#{name}#{i}"
    end
    wire :"keep#{i}"
    wire :"done#{i}"
    port :"keep#{i}" => [:"slot#{i}", :keep]
    port :"done#{i}" => [:"slot#{i}", :done]
  end
  slots = (0..9).map { |i| :"slot#{i}" }
  {clk: :clk, rst: :rst, begins: :clear, here: :new_number, x: :new_x,
   down: :new_row, position: :position}.each do |from, to|
    port from => slots.map { |slot| [slot, to] }
  end

  behavior do
    looking <= (tick < 80)
    begins <= (tick == 0)
    here <= tick[6..1]
    from_top = local(:from_top, (line + 16 - y)[7..0], width: 8)
    height = mux(tall, lit(16, width: 8), lit(8, width: 8))
    keep <= looking & tick[0] & (from_top < height) & (count < 10)
    down <= from_top[3..0]

    hits = [hit0, hit1, hit2, hit3, hit4, hit5, hit6, hit7, hit8, hit9]
    keeps = [keep0, keep1, keep2, keep3, keep4, keep5, keep6, keep7, keep8, keep9]
    dones = [done0, done1, done2, done3, done4, done5, done6, done7, done8, done9]
    numbers = [number0, number1, number2, number3, number4, number5, number6,
               number7, number8, number9]
    rows = [row0, row1, row2, row3, row4, row5, row6, row7, row8, row9]
    keeps.each_with_index { |wire, i| wire <= keep & (count == i) }
    hit <= hits.reduce { |a, b| a | b }
    # The first of the ten that has a hit goes first.
    before = lit(0, width: 1)
    dones.each_with_index do |wire, i|
      wire <= done & hits[i] & ~before
      before |= hits[i]
    end
    choice = lambda do |values|
      9.downto(1).reduce(values[9]) { |rest, i| mux(hits[i - 1], values[i - 1], rest) }
    end
    number <= choice.(numbers)
    row <= choice.(rows)
  end

  sequential clock: :clk, reset: :rst, reset_values: {count: 0} do
    count <= mux(tick == 0, lit(0, width: 4), count + keep)
  end
end
