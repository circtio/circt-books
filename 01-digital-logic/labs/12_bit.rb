require_relative '04_pins'

class Bit < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :d
  output :q

  sequential clock: :clk do
    q <= d
  end
end

if $PROGRAM_NAME == __FILE__
  bit = Bit.new
  steps = [
    # clk d  q
    [0, 1, 0],
    [1, 1, 1],
    [1, 0, 1],
    [0, 0, 1],
    [0, 1, 1],
    [0, 0, 1],
    [1, 0, 0]
  ]
  steps.each do |clk, d, q|
    drive(bit, clk: clk, d: d)
    check(bit, q: q)
    puts "clk #{clk}  d #{d}  q #{bit.get_output(:q)}"
  end
end
