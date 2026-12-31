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

  def step
    trapped, at, rd, value = event
    if trapped && (cause = latest_cause)[31] == 1
      @traps["interrupt #{cause & 31}"] += 1
      return @model.interrupt(cause & 31)
    end
    raise complaint(at, 'another place') if at != @model.pc

    @model.step
    if trapped
      raise complaint(at, 'only one is called') if @model.trapped != cause
      return @traps["cause #{cause}"] += 1
    end
    raise complaint(at, 'only one is called') if @model.trapped

    # What a device or a clock says, the model can't know. It believes it.
    @model.x[rd] = value if @model.outside && rd != 0
    @desk.x[rd] = value if rd != 0
    raise complaint(at, 'registers') if @desk.x != @model.x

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
