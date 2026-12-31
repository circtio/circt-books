require_relative '16_model'
require_relative '10_c'

# A cache that only knows which lines it has. That's enough to count.
class Lines
  attr_reader :asked, :missed

  # bytes in total, with so many ways, and with lines of so many bytes
  def initialize(bytes, ways, line)
    @line = line
    @ways = ways
    @rows = Array.new(bytes / ways / line) { [] }
    @asked = @missed = 0
  end

  def look(at)
    @asked += 1
    number = at / @line
    row = @rows[number % @rows.length]
    return row.push(row.delete(number)) if row.include?(number)

    @missed += 1
    row.shift if row.length == @ways      # the one that hasn't been used for longest
    row.push(number)
  end

  def share = format('%6.2f%%', 100.0 * missed / asked)
end

# A memory that writes down which addresses are asked for: first the one
# of the instruction, and then maybe one for a number
class Diary < Memory
  attr_accessor :code, :numbers, :now

  def initialize(bytes)
    super
    @code = []
    @numbers = []
  end

  def read(at, size)
    (at == now ? @code : @numbers) << at
    super
  end

  def write(at, number, size)
    @numbers << at if at >= 0x8000_0000
    super
  end
end

def addresses(name, limit)
  memory = Diary.new(program(name, march: 'rv32im'))
  model = Model.new(memory, 0x8000_0000)
  limit.times do
    break if memory.stopped

    memory.now = model.pc
    model.step
  end
  memory
end

def try(list, bytes, ways, line = 64)
  lines = Lines.new(bytes, ways, line)
  list.each { |at| lines.look(at) }
  lines.share
end

if $PROGRAM_NAME == __FILE__
  diary = addresses('words', 300_000)
  puts "#{diary.code.length} instructions, #{diary.numbers.length} numbers"
  puts '  bytes      1 way     2 ways     4 ways   (numbers)'
  [512, 1024, 2048, 4096, 8192, 16_384].each do |bytes|
    puts format('%7d %s', bytes, [1, 2, 4].map { |ways| try(diary.numbers, bytes, ways).rjust(10) }.join(' '))
  end
  puts '  bytes      1 way     2 ways     4 ways   (instructions)'
  [256, 512, 1024, 2048].each do |bytes|
    puts format('%7d %s', bytes, [1, 2, 4].map { |ways| try(diary.code, bytes, ways).rjust(10) }.join(' '))
  end
  puts '   line     missed   words to fetch   (numbers, 4096 bytes in 2 ways)'
  [4, 16, 32, 64, 128, 256].each do |line|
    lines = Lines.new(4096, 2, line)
    diary.numbers.each { |at| lines.look(at) }
    puts format('%7d %10s %10d', line, lines.share, lines.missed * line / 4)
  end
end
