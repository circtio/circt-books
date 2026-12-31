require_relative '27_chart'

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

# Something has happened that the program in charge must look at.
class Trap < StandardError
  attr_reader :cause, :value

  def initialize(cause, value = 0)
    super("trap #{cause}")
    @cause = cause
    @value = value
  end
end

class Model
  attr_accessor :pc
  attr_reader :x, :memory, :last
  attr_reader :csr, :trapped, :outside
  attr_accessor :mode

  def initialize(memory, start = 0)
    @memory = memory
    @pc = start
    @x = [0] * 32
    @known = {}
    @csr = Hash.new(0)
    @mode = 3
  end

  # A number of 32 bits becomes a name, three registers and a number.
  def explain(word)
    @known[word] ||= begin
      op, f3, f7 = word & 127, word[12, 3], word >> 25
      name, (shape,) = CHART.find do |_, row|
        case row[0]
        when :u, :j then row[1] == op
        when :r, :shift then row[1..3] == [op, f3, f7]
        when :fixed then row[1] == word
        when :fence then row[1..3] == [op, f3, f7]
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
    when :csr then word >> 20
    else 0
    end
  end

  # Do one instruction, or be called away.
  def step
    @trapped = nil
    @outside = false                  # is there something only the hardware can know?
    @word = fetch
    @last, d, a, b, n = explain(@word)
    @next = @pc + 4
    result = @last ? run(@last, @x[a], @x[b], n) : not_allowed
    @x[d] = result & ALL if result && d != 0
    @pc = @next & ALL
  rescue Trap => e
    enter(e.cause, e.value)
  end

  def not_allowed = raise(Trap.new(2, @word))

  def fetch = load(@pc, 4, :run)

  # What comes back goes into the register d.
  def run(name, a, b, n)
    if SUMS.key?(name)
      SUMS[name].call(a, CHART[name][0] == :r ? b : n & ALL)
    elsif TESTS.key?(name)
      @next = @pc + n if TESTS[name].call(a, b)
      nil
    elsif LOADS.key?(name)
      size = LOADS[name]
      got = load((a + n) & ALL, size)
      name.end_with?('u') ? got : grow(got, size * 8)
    elsif STORES.key?(name)
      store((a + n) & ALL, b, STORES[name])
      nil
    elsif CHART[name][0] == :csr
      small = name.end_with?('i')
      change(name[4], n, small ? @word[15, 5] : a, @word[15, 5] != 0)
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
    when 'ecall' then raise Trap.new(8 + mode)
    when 'ebreak' then raise Trap.new(3, @pc)
    when 'mret' then leave
    when 'sret' then leave_s
    when 'wfi' then mode == 0 ? not_allowed : nil
    end
  end

  # ---- The memory. Not every address is allowed.

  def place?(at) = at >> 27 == 16 || at < 0x2000_0000

  def load(at, size, kind = :read)
    raise Trap.new(4, at) if at % size != 0
    raise Trap.new(kind == :run ? 1 : 5, at) unless place?(at)

    @outside = at[31] == 0
    @memory.read(at, size)
  end

  def store(at, number, size)
    raise Trap.new(6, at) if at % size != 0
    raise Trap.new(7, at) unless place?(at)

    # What a device does with it, the model doesn't know.
    @memory.write(at, number, size) if at[31] == 1
  end

  # ---- Being called, and going back

  # Who gets it: the supervisor (1) or the one behind it (3)?
  def enter(cause, value = 0)
    @trapped = cause
    list = cause[31] == 1 ? MIDELEG : MEDELEG
    was = @csr[MSTATUS]
    if mode < 3 && @csr[list][cause & 31] == 1
      @csr[SEPC], @csr[SCAUSE], @csr[STVAL] = @pc, cause, value
      set_status(1 => 0, 5 => was[1], 8 => mode)
      @pc = @csr[STVEC]
      @mode = 1
    else
      @csr[MEPC], @csr[MCAUSE], @csr[MTVAL] = @pc, cause, value
      set_status(3 => 0, 7 => was[3], 11 => mode[0], 12 => mode[1])
      @pc = @csr[MTVEC]
      @mode = 3
    end
  end

  def leave
    not_allowed if mode != 3
    was = @csr[MSTATUS]
    @mode = was[11, 2]
    set_status(3 => was[7], 7 => 1, 11 => 0, 12 => 0)
    set_status(17 => 0) if @mode != 3
    @next = @csr[MEPC]
    nil
  end

  def leave_s
    not_allowed if mode == 0
    was = @csr[MSTATUS]
    @mode = was[8]
    set_status(1 => was[5], 5 => 1, 8 => 0, 17 => 0)
    @next = @csr[SEPC]
    nil
  end

  # Change single bits of mstatus: {which => what}
  def set_status(bits)
    bits.each do |bit, new|
      @csr[MSTATUS] = (@csr[MSTATUS] & ~(1 << bit)) | (new << bit)
    end
  end

  # Read a control register, and maybe change it. how is w, s or c.
  def change(how, number, other, nonzero)
    writes = how == 'w' || nonzero
    not_allowed unless WRITABLE.key?(number) && mode >= number[8, 2]
    not_allowed if writes && number[10, 2] == 3
    @outside = OUTSIDE.include?(number)
    # Three registers of S are a view of those of M.
    real = {SSTATUS => MSTATUS, SIE => MIE, SIP => MIP}.fetch(number, number)
    view = {SSTATUS => STATUS_S, SIE => @csr[MIDELEG], SIP => @csr[MIDELEG]}.fetch(number, ALL)
    old = @csr[real] & view
    if writes
      new = {'w' => other, 's' => old | other, 'c' => old & ~other}[how]
      mask = WRITABLE[number] & view
      @csr[real] = (@csr[real] & ~mask) | (new & mask)
    end
    old
  end
end
