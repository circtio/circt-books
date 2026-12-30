require_relative '03_chart'

LENGTHS = {imp: 1, acc: 1, abs: 3, absx: 3, absy: 3, ind: 3}
LENGTHS.default = 2

# Work out a number such as  $20  or  LIST+1  or  'A'  or  *-3
# <  and  >  in front mean the low half and the high half.
def value(text, names, here)
  return $1.ord if text =~ /^'(.)'?$/
  if text.start_with?('<', '>')
    whole = value(text[1..], names, here)
    return whole && (text[0] == '<' ? whole % 256 : whole / 256)
  end
  total = 0
  text.gsub(/([+\-])/, ' \1 ').sub(/^ - /, '0 - ').split(' + ').each do |sum|
    first, *rest = sum.split(' - ')
    parts = [first, *rest].map do |part|
      part.split(/(?<=\w) ?\*/).map { |word| one(word.strip, names, here) }
    end
    return nil if parts.flatten.include?(nil)

    parts = parts.map { |factors| factors.reduce(:*) }
    total += parts[0] - parts.drop(1).sum
  end
  total
end

def one(word, names, here)
  case word
  when '*' then here
  when /^\$(\h+)$/ then $1.to_i(16)
  when /^%([01]+)$/ then $1.to_i(2)
  when /^\d+$/ then word.to_i
  else names[word]
  end
end

# How was the operand written? Gives a way of finding the number,
# and the text of the number itself.
def shape(name, operand)
  ways = CHART.fetch(name) { raise "there's no instruction #{name}" }
  case operand
  when '' then [ways.key?(:acc) ? :acc : :imp, '0']
  when 'A' then [:acc, '0']
  when /^#(.+)$/ then [:imm, $1]
  when /^\((.+),X\)$/ then [:indx, $1]
  when /^\((.+)\),Y$/ then [:indy, $1]
  when /^\((.+)\)$/ then [:ind, $1]
  when /^(.+),X$/ then [:absx, $1]
  when /^(.+),Y$/ then [:absy, $1]
  else [ways.key?(:rel) ? :rel : :abs, operand]
  end
end

SHORT = {abs: :zp, absx: :zpx, absy: :zpy}

# In the first pass, use the short form if the address is known to be
# in page zero. In the second pass, keep to what was chosen.
def choose(name, way, number)
  short = SHORT[way]
  short && CHART[name].key?(short) && number && number < 256 ? short : way
end

def encode(name, way, number, here)
  code = CHART[name][way]
  raise "#{name} can't be used like that (#{way})" unless code

  number = number - (here + 2) if way == :rel
  limits = -128..255
  limits = -128..127 if way == :rel
  limits = 0..65_535 if LENGTHS[way] == 3
  raise "#{name}: #{number} is out of range" unless limits.include?(number)

  case LENGTHS[way]
  when 1 then [code]
  when 2 then [code, number % 256]
  else [code, number % 256, number / 256]
  end
end

def list_of(text)
  text.scan(/"[^"]*"|'.'?|[^,\s][^,]*/).map(&:strip)
end

def assemble(text, names = {}, show: false)
  chosen = {}
  parts = {}
  2.times do |pass|
    parts = {}
    here = start = 0
    text.lines.each_with_index do |line, i|
      code = line[/\A(?:"[^"]*"|'.'?|[^;"'])*/].rstrip
      if code =~ /^\s*(\w+)\s*=\s*(.+)$/
        names[$1] = value($2, names, here)
        next
      end
      if code =~ /^\s*(\w+):/
        names[$1] = here
        code = $'
      end
      name, operand = code.strip.split(/\s+/, 2)
      next if name.nil?
      break if name.upcase == '.END'

      operand = operand.to_s
      bytes = case name.upcase
              when '.ORG'
                here = start = value(operand, names, here)
                next
              when '.BYTE'
                list_of(operand).flat_map do |item|
                  next item[1..-2].bytes if item.start_with?('"')

                  [value(item, names, here).to_i % 256]
                end
              when '.WORD'
                list_of(operand).each_with_index.flat_map do |item, k|
                  number = value(item, names, here + 2 * k).to_i
                  [number % 256, number / 256]
                end
              else
                name = name.upcase
                way, number = shape(name, operand.gsub(/('.')|\s/) { $1 })
                number = value(number, names, here)
                raise "line #{i + 1}: what is #{operand}?" if pass == 1 && number.nil?

                way = chosen[i] ||= choose(name, way, number)
                number ||= way == :rel ? here : 0
                encode(name, way, number, here)
              end
      if show && pass == 1
        shown = bytes.first(3).map { |byte| format('%02X', byte) }.join(' ')
        puts format('%04X  %-8s  %s', here, shown, line.rstrip)
      end
      (parts[start] ||= []).concat(bytes)
      here += bytes.length
    end
  end
  parts
end
