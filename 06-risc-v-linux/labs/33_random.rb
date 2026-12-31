require_relative '32_random'
require_relative '33_long'

# The same, with short instructions in between. Here and there, everything
# is moved by two bytes, so that long ones lie across two words.
class Short < AtomicPages
  NOP = 0x0001

  # Two short nops. A handler that goes on 4 bytes further is right again.
  def quiet(times = 1) = times.times { @words << (NOP << 16 | NOP) }

  def one(name)
    super
    crossing if @words.length < 2047 - 8 && @words.length > 2030
    piece if @random.rand(12) == 0
  end

  # A long instruction that begins in one page and ends in the next
  def crossing
    quiet(4)
    quiet while @words.length < 2047
    halves([NOP, *cut(encode('addi', register, register, 77)), NOP])
  end

  def cut(word) = [word & 0xffff, word >> 16]
  def halves(list) = list.each_slice(2) { |low, high| @words << (high << 16 | low) }

  # A few instructions one after another, long and short, however they fall
  def piece
    quiet(4)                              # nobody jumps into the middle
    start = 4 * @words.length
    list = @random.rand(3..12).times.map { something }
    list << NOP until (list.sum { |i| size(i) }) % 4 == 0
    list = [NOP, *list, NOP] if @random.rand(2) == 0
    ends = list.reduce([0]) { |all, i| all << all.last + size(i) }
    code = list.each_with_index.flat_map do |i, n|
      i.is_a?(Proc) ? cut(i.call(ends[n], pick(ends[n + 1..]))) : (i < 65_536 ? [i] : cut(i))
    end
    raise 'odd' if code.length.odd? || start < 0

    halves(code)
  end

  def size(i) = i.is_a?(Proc) || i > 0xffff ? 4 : 2

  def something
    case @random.rand(6)
    when 0 then encode(pick(%w[add sub xor mul]), register, register, register)
    when 1 then encode(pick(%w[addi xori]), register, register, @random.rand(4096))
    when 2 then a = register; b = pick([register, 0]); ->(here, to) { encode(pick(%w[beq bne blt]), a, b, to - here) }
    when 3 then to_reg = register; ->(here, to) { encode('jal', to_reg, to - here) }
    else short
    end
  end

  # Any short one that neither jumps nor goes to the memory
  def short
    loop do
      half = @random.rand(65_536)
      next if half % 4 == 3 || (word = long(half)) == 0
      next unless [0x13, 0x33, 0x37].include?(word & 127) && word[7, 5] < 29

      return half
    end
  end
end
