require_relative '03_chart'

class Model
  attr_accessor :a, :x, :y, :s, :pc, :n, :v, :d, :i, :z, :c
  attr_reader :memory, :log, :last

  STORES = %w[STA STX STY]
  CHANGES = %w[ASL LSR ROL ROR INC DEC]

  def initialize(memory, start)
    @memory = memory
    @log = []
    @a = @x = @y = 0
    @n = @v = @d = @z = @c = 0
    @i = 1
    @s = 0xfd
    @pc = start
  end

  # ---- The memory. Each of these takes one cycle.

  def look(address)
    byte = @memory[address]
    @log << ['R', address, byte]
    byte
  end

  def put(address, byte)
    @memory[address] = byte
    @log << ['W', address, byte]
  end

  def next_byte
    byte = look(@pc)
    @pc = (@pc + 1) % 65_536
    byte
  end

  def next_address
    low = next_byte
    next_byte * 256 + low
  end

  # ---- Where is the number?

  def place(way, sure)
    case way
    when :imm
      @pc = (@pc + 1) % 65_536
      (@pc - 1) % 65_536
    when :zp then next_byte
    when :zpx then in_page_zero(@x)
    when :zpy then in_page_zero(@y)
    when :abs then next_address
    when :absx then indexed(next_address, @x, sure)
    when :absy then indexed(next_address, @y, sure)
    when :indx then follow(in_page_zero(@x))
    when :indy then indexed(follow(next_byte), @y, sure)
    end
  end

  def in_page_zero(index)
    base = next_byte
    look(base)
    (base + index) % 256
  end

  def indexed(base, index, sure)
    address = (base + index) % 65_536
    guess = base / 256 * 256 + address % 256
    look(guess) if sure || guess != address
    address
  end

  def follow(box)
    low = look(box)
    look((box + 1) % 256) * 256 + low
  end

  # ---- One instruction.

  def step
    code = next_byte
    @last = code
    name, way = MEANING.fetch(code, ['NOP', :imp])
    if way == :imp then alone(name)
    elsif way == :rel then branch(name)
    elsif way == :acc
      look(@pc)
      @a = change(name, @a)
    elsif name == 'JMP' then jump(way)
    elsif name == 'JSR' then call
    elsif STORES.include?(name)
      put(place(way, true), {'STA' => @a, 'STX' => @x, 'STY' => @y}[name])
    elsif CHANGES.include?(name)
      address = place(way, true)
      byte = look(address)
      put(address, byte)
      put(address, change(name, byte))
    else use(name, look(place(way, false)))
    end
  end

  # Instructions that take a number and leave the memory alone
  def use(name, byte)
    case name
    when 'LDA' then @a = seen(byte)
    when 'LDX' then @x = seen(byte)
    when 'LDY' then @y = seen(byte)
    when 'AND' then @a = seen(@a & byte)
    when 'ORA' then @a = seen(@a | byte)
    when 'EOR' then @a = seen(@a ^ byte)
    when 'ADC' then @d == 1 ? add_in_tens(byte) : add(byte)
    when 'SBC' then @d == 1 ? subtract_in_tens(byte) : add(255 - byte)
    when 'CMP' then compare(@a, byte)
    when 'CPX' then compare(@x, byte)
    when 'CPY' then compare(@y, byte)
    when 'BIT'
      @n = byte / 128
      @v = byte / 64 % 2
      @z = (@a & byte) == 0 ? 1 : 0
    end
  end

  # Set N and Z to suit a number
  def seen(byte)
    @n = byte / 128
    @z = byte == 0 ? 1 : 0
    byte
  end

  def signed(byte)
    byte > 127 ? byte - 256 : byte
  end

  def add(byte)
    total = @a + byte + @c
    signed_total = signed(@a) + signed(byte) + @c
    @v = signed_total.between?(-128, 127) ? 0 : 1
    @c = total / 256
    @a = seen(total % 256)
  end

  def compare(register, byte)
    @c = register >= byte ? 1 : 0
    seen((register - byte) % 256)
  end

  def add_in_tens(byte)
    seen((@a + byte + @c) % 256)
    units = @a % 16 + byte % 16 + @c
    units = (units + 6) % 16 + 16 if units > 9
    tens = @a / 16 + byte / 16 + units / 16
    @n = tens / 8 % 2
    part = signed(@a / 16 * 16) + signed(byte / 16 * 16) + units / 16 * 16
    @v = part.between?(-128, 127) ? 0 : 1
    @c = tens > 9 ? 1 : 0
    tens += 6 if tens > 9
    @a = tens % 16 * 16 + units % 16
  end

  def subtract_in_tens(byte)
    units = @a % 16 - byte % 16 - (1 - @c)
    tens = @a / 16 - byte / 16
    add(255 - byte)
    if units < 0
      units -= 6
      tens -= 1
    end
    tens -= 6 if tens < 0
    @a = tens % 16 * 16 + units % 16
  end

  def change(name, byte)
    case name
    when 'INC' then return seen((byte + 1) % 256)
    when 'DEC' then return seen((byte - 1) % 256)
    when 'ASL' then bits = byte * 2
    when 'ROL' then bits = byte * 2 + @c
    when 'LSR' then bits = byte / 2
    when 'ROR' then bits = byte / 2 + @c * 128
    end
    @c = %w[ASL ROL].include?(name) ? byte / 128 : byte % 2
    seen(bits % 256)
  end

  # ---- Branches and jumps

  def branch(name)
    away = next_byte
    flag, wanted = {'BPL' => [@n, 0], 'BMI' => [@n, 1],
                    'BVC' => [@v, 0], 'BVS' => [@v, 1],
                    'BCC' => [@c, 0], 'BCS' => [@c, 1],
                    'BNE' => [@z, 0], 'BEQ' => [@z, 1]}[name]
    return if flag != wanted

    look(@pc)
    target = (@pc + signed(away)) % 65_536
    guess = @pc / 256 * 256 + target % 256
    look(guess) if guess != target
    @pc = target
  end

  def jump(way)
    address = next_address
    if way == :ind
      low = look(address)
      address = look(address / 256 * 256 + (address + 1) % 256) * 256 + low
    end
    @pc = address
  end

  # ---- The stack

  def push(byte)
    put(0x0100 + @s, byte)
    @s = (@s - 1) % 256
  end

  def pop
    @s = (@s + 1) % 256
    look(0x0100 + @s)
  end

  def status(b)
    @n * 128 + @v * 64 + 32 + b * 16 + @d * 8 + @i * 4 + @z * 2 + @c
  end

  def status=(byte)
    @n, @v, _, _, @d, @i, @z, @c = 7.downto(0).map { |k| byte >> k & 1 }
  end

  def call
    low = next_byte
    look(0x0100 + @s)
    push(@pc / 256)
    push(@pc % 256)
    @pc = look(@pc) * 256 + low
  end

  def back
    low = pop
    @pc = pop * 256 + low
  end

  # Used by BRK and by both kinds of interrupt
  def save_and_go(b, vector)
    push(@pc / 256)
    push(@pc % 256)
    push(status(b))
    @i = 1
    low = look(vector)
    @pc = look(vector + 1) * 256 + low
  end

  def interrupt(vector)
    look(@pc)
    look(@pc)
    save_and_go(0, vector)
  end

  # ---- Instructions of one byte

  def alone(name)
    look(@pc)
    case name
    when 'TAX' then @x = seen(@a)
    when 'TAY' then @y = seen(@a)
    when 'TXA' then @a = seen(@x)
    when 'TYA' then @a = seen(@y)
    when 'TSX' then @x = seen(@s)
    when 'TXS' then @s = @x
    when 'INX' then @x = seen((@x + 1) % 256)
    when 'INY' then @y = seen((@y + 1) % 256)
    when 'DEX' then @x = seen((@x - 1) % 256)
    when 'DEY' then @y = seen((@y - 1) % 256)
    when 'CLC' then @c = 0
    when 'SEC' then @c = 1
    when 'CLI' then @i = 0
    when 'SEI' then @i = 1
    when 'CLD' then @d = 0
    when 'SED' then @d = 1
    when 'CLV' then @v = 0
    when 'PHA' then push(@a)
    when 'PHP' then push(status(1))
    when 'PLA'
      look(0x0100 + @s)
      @a = seen(pop)
    when 'PLP'
      look(0x0100 + @s)
      self.status = pop
    when 'RTS'
      look(0x0100 + @s)
      back
      look(@pc)
      @pc = (@pc + 1) % 65_536
    when 'RTI'
      look(0x0100 + @s)
      self.status = pop
      back
    when 'BRK'
      @pc = (@pc + 1) % 65_536
      save_and_go(1, 0xfffe)
    end
  end
end
