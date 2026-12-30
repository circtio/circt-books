require_relative '27_square'
require_relative '28_wave'
require_relative '28_noise'

# Four voices, their beats, and two loudspeakers: FF10 to FF3F
class Sound < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  # A bit of the timer's long counter that falls 512 times in a second
  input :slow
  output :left, width: 9
  output :right, width: 9

  wire :slow_before
  wire :beat, width: 3
  wire :beat_length
  wire :beat_sweep
  wire :beat_volume
  wire :loud, width: 8
  wire :who, width: 8
  wire :power
  wire :reg, width: 3
  wire :quiet

  {one: Square, two: Square, three: Wave, four: Noise}.each do |name, type|
    instance name, type
    {level: 4, on: 1, says: 8}.each do |out, width|
      wire :"#{name}_#{out}", width: width
      port [name, out] => :"#{name}_#{out}"
    end
    wire :"#{name}_we"
    port :"#{name}_we" => [name, :we]
    port :clk => [name, :clk]
    port :quiet => [name, :rst]
    port :reg => [name, :reg]
    port :din => [name, :din]
    port :beat_length => [name, :beat_length]
  end
  port :beat_sweep => [:one, :beat_sweep]
  wire :never
  port :never => [:two, :beat_sweep]
  port :beat_volume => [[:one, :beat_volume], [:two, :beat_volume],
                        [:four, :beat_volume]]
  wire :table_we
  wire :table_box, width: 4
  wire :table_says, width: 8
  port :table_we => [:three, :table_we]
  port :table_box => [:three, :table_box]
  port [:three, :table_says] => :table_says

  behavior do
    # Every voice has five registers: 10 to 14, 15 to 19, 1A to 1E, 1F to 23
    from = (addr - 0x10)[7..0]
    who_is = local(:who_is, case_select(from[7..0], {
      **(0..4).to_h { |i| [i, 1] }, **(5..9).to_h { |i| [i, 2] },
      **(10..14).to_h { |i| [i, 4] }, **(15..19).to_h { |i| [i, 8] }
    }, default: lit(0, width: 4)), width: 4)
    reg <= case_select(who_is, {
      1 => from[2..0], 2 => (from - 5)[2..0], 4 => (from - 10)[2..0]
    }, default: (from - 15)[2..0])
    ours = we & power
    one_we <= ours & who_is[0]
    two_we <= ours & who_is[1]
    three_we <= ours & who_is[2]
    four_we <= ours & who_is[3]
    in_table = local(:in_table, addr[7..4] == 3, width: 1)
    table_we <= we & in_table
    table_box <= addr[3..0]
    never <= 0
    quiet <= rst | ~power

    # The beats
    falls = local(:falls, slow_before & ~slow, width: 1)
    beat_length <= falls & ~beat[0]
    beat_sweep <= falls & (beat[1..0] == 2)
    beat_volume <= falls & (beat == 7)

    # Adding up
    side = lambda do |wires, volume|
      levels = [one_level, two_level, three_level, four_level]
      parts = levels.each_with_index.map do |level, i|
        cat(lit(0, width: 2), level & wires[i].replicate(4))
      end
      sum = parts.reduce { |a, b| (a + b)[5..0] }
      (sum * (cat(lit(0, width: 1), volume) + 1)[3..0])[8..0]
    end
    left <= side.(who[7..4], loud[6..4])
    right <= side.(who[3..0], loud[2..0])

    says = case_select(who_is, {1 => one_says, 2 => two_says, 4 => three_says,
                                8 => four_says}, default: lit(0xff, width: 8))
    state = cat(power, lit(7, width: 3), four_on, three_on, two_on, one_on)
    dout <= mux(in_table, table_says,
            case_select(addr, {0x24 => loud, 0x25 => who, 0x26 => state},
                        default: says))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    slow_before: 0, beat: 0, loud: 0, who: 0, power: 0
  } do
    slow_before <= slow
    beat <= mux(~power, lit(0, width: 3), beat + (slow_before & ~slow))
    power <= mux(we & (addr == 0x26), din[7], power)
    loud <= mux(~power, lit(0, width: 8),
            mux(we & (addr == 0x24), din, loud))
    who <= mux(~power, lit(0, width: 8), mux(we & (addr == 0x25), din, who))
  end
end
