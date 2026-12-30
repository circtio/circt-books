# What the 256 codes mean, and the 256 more behind CB. Nearly all of it
# follows from cutting a code into three numbers: two bits, three, three.
REGS = %w[B C D E H L (HL) A]
PAIRS = %w[BC DE HL SP]
STACKED = %w[BC DE HL AF]
CONDITIONS = %w[NZ Z NC C]
SUMS = ['ADD A,', 'ADC A,', 'SUB ', 'SBC A,', 'AND ', 'XOR ', 'OR ', 'CP ']
SHIFTS = %w[RLC RRC RL RR SLA SRA SWAP SRL]
ON_A = %w[RLCA RRCA RLA RRA DAA CPL SCF CCF]

def first_quarter(y, z)
  pair = PAIRS[y / 2]
  even = y.even?
  case z
  when 0
    ['NOP', 'LD (nn),SP', 'STOP', 'JR e'][y] || "JR #{CONDITIONS[y - 4]},e"
  when 1 then even ? "LD #{pair},nn" : "ADD HL,#{pair}"
  when 2
    box = ['(BC)', '(DE)', '(HL+)', '(HL-)'][y / 2]
    even ? "LD #{box},A" : "LD A,#{box}"
  when 3 then even ? "INC #{pair}" : "DEC #{pair}"
  when 4 then "INC #{REGS[y]}"
  when 5 then "DEC #{REGS[y]}"
  when 6 then "LD #{REGS[y]},n"
  when 7 then ON_A[y]
  end
end

def last_quarter(y, z)
  pair = STACKED[y / 2]
  even = y.even?
  condition = CONDITIONS[y] if y < 4
  case z
  when 0
    condition ? "RET #{condition}" :
      ['LDH (n),A', 'ADD SP,e', 'LDH A,(n)', 'LD HL,SP+e'][y - 4]
  when 1
    even ? "POP #{pair}" : ['RET', 'RETI', 'JP HL', 'LD SP,HL'][y / 2]
  when 2
    condition ? "JP #{condition},nn" :
      ['LDH (C),A', 'LD (nn),A', 'LDH A,(C)', 'LD A,(nn)'][y - 4]
  when 3 then {0 => 'JP nn', 1 => 'CB', 6 => 'DI', 7 => 'EI'}[y]
  when 4 then condition && "CALL #{condition},nn"
  when 5 then even ? "PUSH #{pair}" : (y == 1 ? 'CALL nn' : nil)
  when 6 then "#{SUMS[y]}n"
  when 7 then format('RST $%02X', y * 8)
  end
end

def meaning(code)
  x, y, z = code / 64, code / 8 % 8, code % 8
  case x
  when 0 then first_quarter(y, z)
  when 1 then code == 0x76 ? 'HALT' : "LD #{REGS[y]},#{REGS[z]}"
  when 2 then "#{SUMS[y]}#{REGS[z]}"
  when 3 then last_quarter(y, z)
  end
end

def meaning_behind_cb(code)
  x, y, z = code / 64, code / 8 % 8, code % 8
  return "#{SHIFTS[y]} #{REGS[z]}" if x == 0

  "#{%w[BIT RES SET][x - 1]} #{y},#{REGS[z]}"
end

NAMES = (0..255).map { |code| meaning(code) }
CB_NAMES = (0..255).map { |code| meaning_behind_cb(code) }

if $PROGRAM_NAME == __FILE__
  puts "#{NAMES.compact.length - 1} and #{CB_NAMES.length} instructions"
  puts "not used: #{(0..255).reject { |c| NAMES[c] }.map { |c| format('%02X', c) }.join(' ')}"
  puts
  [0, 1, 2, 3].each do |x|
    8.times do |y|
      row = 8.times.map { |z| NAMES[x * 64 + y * 8 + z] || '-' }
      puts format('%02X  ', x * 64 + y * 8) + row.map { |text| text.ljust(11) }.join
    end
    puts
  end
end
