require_relative '../labs/08_asm'

# From bytes back to text
def read_program(bytes, from, to)
  place = from
  while place < to
    code = bytes[place]
    name = code == 0xcb ? CB_NAMES[bytes[place + 1]] : (NAMES[code] || '?')
    length = code == 0xcb ? 2 : 1
    text = name.sub(/\bnn\b|\bn\b|\be\b/) do |kind|
      low, high = bytes[place + 1, 2]
      length = kind == 'nn' ? 3 : 2
      case kind
      when 'n' then format('$%02X', low)
      when 'nn' then format('$%04X', high * 256 + low)
      when 'e' then format('$%04X', place + 2 + (low > 127 ? low - 256 : low))
      end
    end
    puts format('%04X  %-9s %s', place, bytes[place, length].map { |b| format('%02X', b) }.join(' '), text)
    place += length
  end
end

names = {}
code = asm(<<~'END', names)
          LD HL,$C000
          LD B,100
          XOR A
  NEXT:   ADD A,(HL)
          INC HL
          DEC B
          JR NZ,NEXT
          SWAP A
          LDH ($80),A
END
read_program(code, 0, names[:size])
