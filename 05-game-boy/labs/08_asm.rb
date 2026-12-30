require_relative '09_chart'
require_relative '../../03-mos-6502/labs/03_asm'

# Every name in the chart, cut into the first word and the rest, with
# its bytes. In the rest, n, nn and e stand for numbers.
SHAPES = Hash.new { |hash, key| hash[key] = [] }
NAMES.each_with_index do |name, code|
  word, rest = name.to_s.split(' ', 2)
  SHAPES[word] << [rest.to_s, [code]] if word && word != 'CB'
end
CB_NAMES.each_with_index do |name, code|
  word, rest = name.split(' ', 2)
  SHAPES[word] << [rest, [0xcb, code]]
end

# Find the shape that an operand has. The number in it, if there's one,
# is what stands in the place of n, nn or e.
def shape_of(word, rest)
  shapes = SHAPES.fetch(word) { raise "there's no instruction #{word}" }
  exact = shapes.find { |text, _| text == rest }
  return [exact[1], nil, nil] if exact

  shapes.sort_by { |text, _| -text.length }.each do |text, code|
    next unless text =~ /\bnn?\b|\be\b/

    before, kind, after = $`, $&, $'
    next unless rest.start_with?(before) && rest.end_with?(after)

    number = rest[before.length...rest.length - after.length]
    next if number.empty? || (before + after).empty? && number.start_with?('(')
    next if REGS.include?(number) || number.start_with?('(')

    return [code, kind, number]
  end
  raise "#{word} can't be used with #{rest}"
end

def code_for(kind, code, number, here)
  case kind
  when nil then code
  when 'n' then code + [number % 256]
  when 'nn' then code + [number % 256, number / 256 % 256]
  when 'e'
    jump = code != [0xe8] && code != [0xf8]
    number -= here + 2 if jump
    raise "#{number} is too far" unless (-128..127).cover?(number)

    code + [number % 256]
  end
end

# Turn a program into the bytes of a ROM. BANK 3 goes on in the third
# 16K of it, and there the addresses begin at 4000.
def asm(text, names = {}, size: 32_768)
  bytes = []
  2.times do |pass|
    here = place = 0
    text.lines.each_with_index do |line, i|
      code = line[/\A(?:"[^"]*"|'.'|[^;"'])*/].rstrip
      if code =~ /^\s*(\w+)\s*=\s*(.+)$/
        names[$1] = value($2, names, here)
        next
      end
      if code =~ /^\s*(\w+):/
        names[$1] = here
        code = $'
      end
      word, rest = code.strip.split(/\s+/, 2)
      next unless word

      rest = rest.to_s
      number = ->(t) { value(t, names, here) || (pass == 0 ? here : raise("line #{i + 1}: what is #{t}?")) }
      new = case word
            when '.ORG'
              place += number.(rest) - here
              here = number.(rest)
              next
            when '.BANK'
              place = number.(rest) * 0x4000
              here = 0x4000
              next
            when '.BYTE'
              list_of(rest).flat_map do |item|
                item.start_with?('"') ? item[1..-2].bytes : [number.(item) % 256]
              end
            when '.WORD'
              list_of(rest).flat_map { |t| [number.(t) % 256, number.(t) / 256] }
            else
              rest = rest.gsub(/('.')|\s/) { $1 }
              found, kind, what = shape_of(word, rest)
              code_for(kind, found, kind && number.(what), here)
            end
      new.each { |byte| bytes[place] = byte; place += 1 }
      here += new.length
    end
  end
  names[:size] = bytes.length
  bytes.map { |byte| byte || 0 } + [0] * [size - bytes.length, 0].max
end
