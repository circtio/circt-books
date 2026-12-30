require_relative '05_bench'

WITH_BOX = {'LDA' => 1, 'STA' => 2, 'ADD' => 3, 'SUB' => 4,
            'AND' => 5, 'OR' => 6, 'XOR' => 7, 'DIV' => 0xe}
WITH_BYTE = {'LDI' => 0xa0,
             'MUL' => 0xf1, 'CMP' => 0xf3, 'CALL' => 0xc0}
WITH_ADDRESS = {'JZ' => 0xf8, 'JMP' => 0xf9, 'JNZ' => 0xfa}
ALONE = {'NOP' => 0x00, 'HLT' => 0xf0,
         'NOT' => 0xf2, 'RET' => 0xd0}

def encode(name, numbers)
  first, second = numbers
  if ALONE.key?(name)
    [ALONE[name]]
  elsif WITH_BYTE.key?(name)
    [WITH_BYTE[name], first]
  elsif WITH_ADDRESS.key?(name)
    [WITH_ADDRESS[name], first / 256, first % 256]
  elsif second
    [WITH_BOX.fetch(name) * 16, first, second]
  elsif (name == 'LDA' || name == 'STA') && (first < 2 || first > 15)
    [WITH_BOX[name] * 16 + 1, first]
  else
    raise "#{name} can't reach box #{first}" if first > 15
    [WITH_BOX.fetch(name) * 16 + first]
  end
end

def number(word, names, pass)
  return word[1].ord if word.start_with?("'")
  return names[word] if names.key?(word)
  return Integer(word) if pass == 1

  Integer(word, exception: false) || 0xffff
end

def tidy(line)
  line.split(';').first.to_s.tr('(),', ' ').split
end

def assemble(text, show: false)
  names = {}
  bytes = []
  lengths = []
  2.times do |pass|
    bytes = []
    text.lines.each do |line|
      words = tidy(line)
      if words.any? && words.first.end_with?(':')
        names[words.first.chomp(':')] = bytes.length
        words = words.drop(1)
      end
      next if words.empty?

      if words[1] == '='
        names[words[0]] = number(words[2], names, pass)
        next
      end
      numbers = words.drop(1).map { |word| number(word, names, pass) }
      code = case words.first
             when 'AT' then [0] * (numbers[0] - bytes.length)
             when 'BYTES' then numbers
             else encode(words.first, numbers)
             end
      list(bytes.length, code, line) if show && pass == 1
      bytes.concat(code)
    end
    lengths << bytes.length
  end
  raise 'name the boxes before using them' if lengths[0] != lengths[1]
  bad = bytes.find { |byte| byte < 0 || byte > 255 }
  raise "#{bad} won't fit in a byte" if bad
  bytes
end

def list(address, code, line)
  return if line.include?(' AT ')

  shown = code.map { |byte| format('%02X', byte) }.join(' ')
  puts format('%04X  %-8s  %s', address, shown, line.strip)
end
