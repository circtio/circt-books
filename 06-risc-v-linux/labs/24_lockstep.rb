# Two that go step by step: a board and a model. Something is compared
# after every instruction, and after every trap.
class Lockstep
  attr_reader :count, :traps

  def initialize(desk, model)
    @desk = desk
    @model = model
    @count = 0
    @traps = Hash.new(0)
  end

  # Go on until an instruction is done or somebody is called away
  def event
    @desk.tick until @desk.look(:done) == 1 || @desk.look(:trapped) == 1
    trapped = @desk.look(:trapped) == 1
    row = [trapped, *%i[done_pc done_rd done_value].map { |pin| @desk.look(pin) }]
    @desk.tick
    row
  end

  # A jump to itself is the end.
  def over? = @over

  def step
    trapped, at, rd, value = event
    if trapped && latest_cause[31] == 1
      @traps["interrupt #{latest_cause & 31}"] += 1
      return @model.enter(latest_cause)
    end
    raise complaint(at, 'another place') if at != @model.pc

    @model.step
    @over = @model.pc == at
    if trapped
      if @model.trapped != latest_cause
        raise complaint(at, "cause #{latest_cause} and not #{@model.trapped.inspect}")
      end
      return @traps["cause #{latest_cause}"] += 1
    end
    raise complaint(at, 'only one is called') if @model.trapped

    # What a device or a clock says, the model can't know. It believes it.
    @model.x[rd] = value if @model.outside && rd != 0
    @desk.x[rd] = value if rd != 0
    if (wrong = (0..31).find { |i| @desk.x[i] != @model.x[i] })
      raise complaint(at, format('x%d is %x and should be %x', wrong, @desk.x[wrong], @model.x[wrong]))
    end

    @count += 1
  end

  def latest_cause
    mode = @desk.has?(:csr__mode) ? @desk.inside(:csr__mode) : 3
    @desk.inside(mode == 1 ? :csr__scause : :csr__mcause)
  end

  def complaint(at, what)
    format('%s: %s at %x, after %d instructions', what, @model.last, at, @count)
  end
end

# Run several programs that make no sense, and count what happens.
def lockstep(board, seeds)
  total = ticks = 0
  traps = Hash.new(0)
  seeds.each do |seed|
    bytes = yield(Random.new(seed))
    computer = Computer.new(board, {0x8000_0000 => bytes})
    pair = Lockstep.new(computer, Model.new(Memory.new(bytes), 0x8000_0000))
    pair.step until pair.over?
    total += pair.count
    ticks += computer.ticks
    traps.merge!(pair.traps) { |_, a, b| a + b }
  rescue RuntimeError => e
    raise "program #{seed}: #{e.message}"
  end
  puts "#{total} instructions, no difference, #{(ticks / total.to_f).round(2)} ticks for each"
  traps.sort_by { |name, _| [name[0], name[/\d+/].to_i] }
       .each { |name, count| puts format('%-12s %5d times', name, count) }
end
