require_relative '20_chart'

ALL = 0xffff_ffff

# A number of 32 bits, read as a number with a sign
def signed(number) = number[31] == 1 ? number - (1 << 32) : number

# The lowest bits of a number, with the highest of them as the sign
def grow(number, bits)
  number &= (1 << bits) - 1
  number[bits - 1] == 1 ? number - (1 << bits) : number
end

# A row of bytes. Two addresses are special: a letter that's stored at
# PAPER is written down, and a store at STOP ends the program.
class Memory
  PAPER = 0x1000_0000
  STOP = 0x0010_0000
  attr_reader :paper, :stopped

  def initialize(bytes, size: 1 << 18)
    @bytes = bytes.pack('C*').ljust(size, "\0")
    @size = size
    @paper = +''
  end

  def read(at, size)
    size.times.sum { |i| @bytes.getbyte((at + i) % @size) << (8 * i) }
  end

  def write(at, number, size)
    return @paper << (number & 255) if at == PAPER
    return @stopped = true if at == STOP

    size.times { |i| @bytes.setbyte((at + i) % @size, (number >> (8 * i)) & 255) }
  end
end

# What the ALU can do
SUMS = {
  'add' => ->(a, b) { a + b },          'sub'  => ->(a, b) { a - b },
  'and' => ->(a, b) { a & b },          'or'   => ->(a, b) { a | b },
  'xor' => ->(a, b) { a ^ b },          'sll'  => ->(a, b) { a << b % 32 },
  'srl' => ->(a, b) { a >> b % 32 },    'sra'  => ->(a, b) { signed(a) >> b % 32 },
  'slt' => ->(a, b) { signed(a) < signed(b) ? 1 : 0 },
  'sltu' => ->(a, b) { a < b ? 1 : 0 }
}
%w[add and or xor sll srl sra slt].each { |name| SUMS["#{name}i"] = SUMS[name] }
SUMS['sltiu'] = SUMS['sltu']
SUMS.merge!(PRODUCTS)

TESTS = {
  'beq' => ->(a, b) { a == b },  'bne' => ->(a, b) { a != b },
  'blt' => ->(a, b) { signed(a) < signed(b) }, 'bge' => ->(a, b) { signed(a) >= signed(b) },
  'bltu' => ->(a, b) { a < b },  'bgeu' => ->(a, b) { a >= b }
}
LOADS = {'lb' => 1, 'lbu' => 1, 'lh' => 2, 'lhu' => 2, 'lw' => 4}
STORES = {'sb' => 1, 'sh' => 2, 'sw' => 4}

class Model
  attr_accessor :pc
  attr_reader :x, :memory, :last

  def initialize(memory, start = 0)
    @memory = memory
    @pc = start
    @x = [0] * 32
    @known = {}
  end

  # A number of 32 bits becomes a name, three registers and a number.
  def explain(word)
    @known[word] ||= begin
      op, f3, f7 = word & 127, word[12, 3], word >> 25
      name, (shape,) = CHART.find do |_, row|
        case row[0]
        when :u, :j then row[1] == op
        when :r, :shift then row[1..3] == [op, f3, f7]
        else row[1..2] == [op, f3]
        end
      end
      [name, word[7, 5], word[15, 5], word[20, 5], number(shape, word)]
    end
  end

  def number(shape, word)
    case shape
    when :i then grow(word >> 20, 12)
    when :shift then word[20, 5]
    when :s then grow((word >> 25 << 5) | word[7, 5], 12)
    when :b
      grow((word[31] << 12) | (word[7] << 11) | (word[25, 6] << 5) | (word[8, 4] << 1), 13)
    when :u then word & 0xffff_f000
    when :j
      grow((word[31] << 20) | (word[12, 8] << 12) | (word[20] << 11) | (word[21, 10] << 1), 21)
    else 0
    end
  end

  # Do one instruction.
  def step
    @last, d, a, b, n = explain(@memory.read(@pc, 4))
    @next = @pc + 4
    result = run(@last, @x[a], @x[b], n)
    @x[d] = result & ALL if result && d != 0
    @pc = @next & ALL
  end

  # What comes back goes into the register d.
  def run(name, a, b, n)
    if SUMS.key?(name)
      SUMS[name].call(a, CHART[name][0] == :r ? b : n & ALL)
    elsif TESTS.key?(name)
      @next = @pc + n if TESTS[name].call(a, b)
      nil
    elsif LOADS.key?(name)
      size = LOADS[name]
      got = @memory.read((a + n) & ALL, size)
      name.end_with?('u') ? got : grow(got, size * 8)
    elsif STORES.key?(name)
      @memory.write((a + n) & ALL, b, STORES[name])
      nil
    else
      others(name, a, n)
    end
  end

  def others(name, a, n)
    case name
    when 'lui' then n
    when 'auipc' then @pc + n
    when 'jal'
      back = @next
      @next = @pc + n
      back
    when 'jalr'
      back = @next
      @next = (a + n) & ~1
      back
    when 'fence', 'fence.i' then nil
    else raise "unknown instruction at #{@pc.to_s(16)}"
    end
  end
end
