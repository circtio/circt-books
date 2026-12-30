require_relative '09_chart'

# The processor in ordinary Ruby. It works from the names in the chart
# and knows nothing about plans. The log says what each cycle does.
class Model
  attr_reader :log, :memory, :last
  attr_accessor :r, :sp, :pc, :ime

  def initialize(memory, pc = 0)
    @memory = memory
    @pc = pc
    @sp = 0
    @r = Hash.new(0)
    @z = @n = @h = @c = 0
    @ime = @soon = 0
    @log = []
  end

  def flags = @z * 128 + @n * 64 + @h * 32 + @c * 16
  def registers = [@r['A'], flags, *%w[B C D E H L].map { |name| @r[name] }, @sp]

  def read(box)
    @log << ['R', box, @memory[box]]
    @memory[box]
  end

  def write(box, byte)
    @log << ['W', box, byte]
    @memory[box] = byte
  end

  def idle = @log << ['-']

  def next_byte
    byte = read(@pc)
    @pc = (@pc + 1) % 65_536
    byte
  end

  def next_word = next_byte + 256 * next_byte
  def signed(byte) = byte < 128 ? byte : byte - 256

  def pair(name)
    case name
    when 'SP' then @sp
    when 'AF' then @r['A'] * 256 + flags
    else @r[name[0]] * 256 + @r[name[1]]
    end
  end

  def set_pair(name, value)
    value %= 65_536
    case name
    when 'SP' then @sp = value
    when 'AF'
      @r['A'] = value / 256
      @z, @n, @h, @c = value[7], value[6], value[5], value[4]
    else
      @r[name[0]], @r[name[1]] = value / 256, value % 256
    end
  end

  # Read or write what a name in the chart stands for
  def value(name)
    case name
    when 'n' then next_byte
    when '(HL)' then read(pair('HL'))
    else @r[name]
    end
  end

  def put(name, byte)
    name == '(HL)' ? write(pair('HL'), byte) : @r[name] = byte
  end

  def push(word)
    idle
    write(@sp = (@sp - 1) % 65_536, word / 256)
    write(@sp = (@sp - 1) % 65_536, word % 256)
  end

  def pop
    low = read(@sp)
    high = read((@sp + 1) % 65_536)
    @sp = (@sp + 2) % 65_536
    high * 256 + low
  end

  def true?(condition)
    {'NZ' => @z == 0, 'Z' => @z == 1, 'NC' => @c == 0, 'C' => @c == 1,
     nil => true}[condition]
  end

  def step
    @ime = 1 if @soon == 1
    @soon = 0
    code = next_byte
    @last = NAMES[code]
    if @last == 'CB'
      @last = CB_NAMES[next_byte]
      bits(*@last.split(/[ ,]/))
    else
      act(*@last.split(' ', 2))
    end
  end

  def act(name, rest = '')
    to, from = rest.split(',')
    case name
    when 'NOP', 'STOP' then nil
    when 'LD' then load(to, from)
    when 'LDH'
      box = 0xff00 + ([to, from].include?('(C)') ? @r['C'] : next_byte)
      to == 'A' ? @r['A'] = read(box) : write(box, @r['A'])
    when 'INC', 'DEC' then one_more_or_less(name, to)
    when 'ADD'
      to == 'A' ? sum(name, value(from)) : add_pair(to, from)
    when 'ADC', 'SBC' then sum(name, value(from))
    when 'SUB', 'AND', 'XOR', 'OR', 'CP' then sum(name, value(to))
    when 'JR', 'JP', 'CALL', 'RET', 'RETI', 'RST' then jump(name, to, from)
    when 'PUSH' then push(pair(to))
    when 'POP' then set_pair(to, pop)
    when 'RLCA', 'RRCA', 'RLA', 'RRA'
      @r['A'] = shift(name.chop, @r['A'])
      @z = 0
    when 'DAA' then daa
    when 'CPL' then @r['A'] ^= 0xff; @n = @h = 1
    when 'SCF' then @c = 1; @n = @h = 0
    when 'CCF' then @c ^= 1; @n = @h = 0
    when 'DI' then @ime = 0
    when 'EI' then @soon = 1
    end
  end

  def load(to, from)
    if from == 'nn' then set_pair(to, next_word)
    elsif from == 'SP+e'
      set_pair('HL', beside_sp)
      idle
    elsif [to, from] == %w[SP HL] then idle && @sp = pair('HL')
    elsif to == '(nn)' && from == 'SP'
      box = next_word
      write(box, @sp % 256)
      write((box + 1) % 65_536, @sp / 256)
    elsif to =~ /^\((nn|BC|DE|HL[+-])\)$/ then write(box_of($1), @r['A'])
    elsif from =~ /^\((nn|BC|DE|HL[+-])\)$/ then @r['A'] = read(box_of($1))
    else put(to, value(from))
    end
  end

  def box_of(name)
    return next_word if name == 'nn'

    box = pair(name[0, 2])
    set_pair('HL', box + (name[2] == '+' ? 1 : -1)) if name[2]
    box
  end

  def one_more_or_less(name, to)
    by = name == 'INC' ? 1 : -1
    if to.length == 2 && to != '(HL)'
      idle
      return set_pair(to, pair(to) + by)
    end
    old = value(to)
    put(to, (old + by) % 256)
    @z = (old + by) % 256 == 0 ? 1 : 0
    @n = by == 1 ? 0 : 1
    @h = (by == 1 ? old % 16 == 15 : old % 16 == 0) ? 1 : 0
  end

  def sum(name, m)
    a = @r['A']
    before = %w[ADC SBC].include?(name) ? @c : 0
    @n = @h = @c = 0
    case name
    when 'ADD', 'ADC'
      total = a + m + before
      @h = 1 if a % 16 + m % 16 + before > 15
    when 'SUB', 'SBC', 'CP'
      total = a - m - before
      @n = 1
      @h = 1 if a % 16 - m % 16 - before < 0
    when 'AND' then total = a & m; @h = 1
    when 'XOR' then total = a ^ m
    when 'OR' then total = a | m
    end
    @c = 1 unless (0..255).include?(total)
    @z = total % 256 == 0 ? 1 : 0
    @r['A'] = total % 256 unless name == 'CP'
  end

  def add_pair(to, from)
    return add_sp if to == 'SP'

    idle
    a, b = pair('HL'), pair(from)
    @n = 0
    @h = a % 4096 + b % 4096 > 4095 ? 1 : 0
    @c = a + b > 65_535 ? 1 : 0
    set_pair('HL', a + b)
  end

  def beside_sp
    e = next_byte
    @z = @n = 0
    @h = @sp % 16 + e % 16 > 15 ? 1 : 0
    @c = @sp % 256 + e > 255 ? 1 : 0
    @sp + signed(e)
  end

  def add_sp
    to = beside_sp
    2.times { idle }
    @sp = to % 65_536
  end

  def jump(name, to, from)
    condition = from ? to : (name == 'RET' ? to : nil)
    case name
    when 'JR'
      e = next_byte
      return unless true?(condition)

      idle
      @pc = (@pc + signed(e)) % 65_536
    when 'JP'
      return @pc = pair('HL') if to == 'HL'

      goal = next_word
      return unless true?(condition)

      idle
      @pc = goal
    when 'CALL'
      goal = next_word
      return unless true?(condition)

      push(@pc)
      @pc = goal
    when 'RST'
      push(@pc)
      @pc = to[1..].to_i(16)
    when 'RET', 'RETI'
      idle if condition
      return unless true?(condition)

      @pc = pop
      idle
      @ime = 1 if name == 'RETI'
    end
  end

  def shift(name, old)
    out = name =~ /^(RL|SLA)/ ? old[7] : old[0]
    fresh = case name
            when 'RLC' then old * 2 + old[7]
            when 'RRC' then old / 2 + old[0] * 128
            when 'RL' then old * 2 + @c
            when 'RR' then old / 2 + @c * 128
            when 'SLA' then old * 2
            when 'SRA' then old / 2 + old[7] * 128
            when 'SRL' then old / 2
            when 'SWAP' then old / 16 + old % 16 * 16
            end % 256
    @n = @h = 0
    @c = name == 'SWAP' ? 0 : out
    @z = fresh == 0 ? 1 : 0
    fresh
  end

  def bits(name, first, place = nil)
    return put(first, shift(name, value(first))) unless place

    old = value(place)
    bit = first.to_i
    case name
    when 'BIT' then @z = 1 - old[bit]; @n = 0; @h = 1
    when 'RES' then put(place, old & ~(1 << bit))
    when 'SET' then put(place, old | (1 << bit))
    end
  end

  def daa
    a = @r['A']
    by = 0
    by += 6 if @h == 1 || (@n == 0 && a % 16 > 9)
    if @c == 1 || (@n == 0 && a > 0x99)
      by += 0x60
      @c = 1
    end
    @r['A'] = (@n == 1 ? a - by : a + by) % 256
    @z = @r['A'] == 0 ? 1 : 0
    @h = 0
  end
end
