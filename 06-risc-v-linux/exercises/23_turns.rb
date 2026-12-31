require_relative '../labs/23_size'

# Like Lines, but the ways take turns
class Turns < Lines
  def initialize(*)
    super
    @rows = @rows.map { [[nil] * @ways, 0] }
  end

  def look(at)
    @asked += 1
    number = at / @line
    row, turn = @rows[number % @rows.length]
    return if row.include?(number)

    @missed += 1
    row[turn] = number
    @rows[number % @rows.length][1] = (turn + 1) % @ways
  end
end

numbers = addresses('words', 300_000).numbers
puts '  bytes  2 ways, oldest use  taking turns   4 ways, oldest use  taking turns'
[1024, 2048, 4096, 8192].each do |bytes|
  shares = [2, 4].flat_map do |ways|
    [Lines, Turns].map do |type|
      lines = type.new(bytes, ways, 64)
      numbers.each { |at| lines.look(at) }
      lines.share
    end
  end
  puts format('%7d %19s %13s %20s %13s', bytes, *shares)
end
