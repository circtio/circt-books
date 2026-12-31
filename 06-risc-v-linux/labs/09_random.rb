# Later chapters bring a model that can do more.
require_relative '04_model' unless defined?(Model)

AWKWARD = [0, 1, 2, 31, 32, 0x7fff_ffff, 0x8000_0000, 0xffff_fffe, 0xffff_ffff]
SMALL = {'lb' => 1, 'lbu' => 1, 'lh' => 2, 'lhu' => 2, 'lw' => 4, 'sb' => 1, 'sh' => 2, 'sw' => 4}
BOXES = 0x10000                             # what x31 points at

# A program that makes no sense, but can't get lost. x30 is where the
# program begins, x31 points at a few boxes, and x29 counts the rounds.
# With spread, x31 moves about between so many pages of 4K.
class Nonsense
  def initialize(random, length: 300, names: CHART.keys, rounds: 2, spread: 1, base: 0)
    @random = random
    @length = length
    @rounds = rounds
    @spread = spread
    @base = base
    @names = names.select { |name| %i[r i shift u s b j].include?(CHART[name][0]) }
    @words = []
  end

  def pick(list) = list.sample(random: @random)
  def register = @random.rand(29)
  def add(name, *numbers) = @words << encode(name, *numbers)

  # Put any number into a register
  def fill(register, number)
    add('lui', register, ((number + 0x800) >> 12) & 0xfffff)
    add('addi', register, register, number & 0xfff)
  end

  # tidy: write back what's in the cache at the end (from Chapter 20 on)
  def bytes(tidy: false)
    (1..28).each { |r| fill(r, @random.rand(2) == 0 ? pick(AWKWARD) : @random.rand(1 << 32)) }
    fill(29, @rounds)
    fill(30, @base)
    fill(31, @base + BOXES)
    body = @words.length
    @last = body + @length
    while @words.length < @last
      one(pick(@names))
      add('lui', 31, (@base + BOXES) / 4096 + @random.rand(@spread)) if @spread > 1 && @random.rand(8) == 0
    end
    4.times { add('addi', 0, 0, 0) }        # nobody can jump further than this
    add('addi', 29, 29, -1)
    add('beq', 29, 0, 8)
    add('jal', 0, 4 * (body - @words.length))
    add('fence.i') if tidy
    add('jal', 0, 0)                        # stay here
    @words.flat_map { |word| bytes_of(word, 4) }
  end

  def one(name)
    ahead = 4 * @random.rand(1..4)
    if SMALL.key?(name)
      size = SMALL[name]
      add(name, register, 31, size * @random.rand(-32 / size...32 / size))
    elsif name == 'jalr'
      to = 4 * @words.length + ahead + @random.rand(2)
      add(name, register, 30, to) if to < 2048
    else
      case CHART[name][0]
      when :r then add(name, register, register, register)
      when :shift then add(name, register, register, @random.rand(32))
      when :i then add(name, register, register, pick([@random.rand(4096), 0, 1, 4095]))
      when :u then add(name, register, @random.rand(1 << 20))
      when :b then add(name, register, pick([register, 0]), ahead)
      when :j then add(name, register, ahead)
      end
    end
  end
end

# Let the processor and the model run the same program, and compare all
# the registers after each instruction. A jump to itself is the end.
def side_by_side(bench, model, limit: 5000)
  limit.times do |count|
    at = model.pc
    model.step
    here, = bench.step
    unless here == at && bench.x == model.x
      raise format('%s at %x, instruction %d', model.last, at, count)
    end
    return count + 1 if model.pc == at
  end
  raise 'it never ends'
end

def same_boxes(bench, model, spread: 1)
  spread.times do |page|
    middle = BOXES + 4096 * page
    (middle - 32...middle + 32).step(4) do |at|
      raise format('box %x', at) if bench.word(at) != model.memory.read(at, 4)
    end
  end
end
