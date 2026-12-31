require_relative '02_chart'

REGISTERS = NAMES.each_with_index.to_h
32.times { |i| REGISTERS["x#{i}"] = i }
REGISTERS['fp'] = 8

# Put pieces of a number next to each other: [value, how many bits]
def pack(*pieces)
  pieces.reduce(0) do |sum, (value, bits)|
    (sum << bits) | (value & ((1 << bits) - 1))
  end
end

# The ways to put an instruction into 32 bits. a, b and c are what's
# written behind the name, f3 and f7 come from the chart.
SHAPES = {
  r: ->(op, f3, f7, a, b, c) { pack([f7, 7], [c, 5], [b, 5], [f3, 3], [a, 5], [op, 7]) },
  i: ->(op, f3, _, a, b, c) { pack([c, 12], [b, 5], [f3, 3], [a, 5], [op, 7]) },
  s: lambda do |op, f3, _, a, b, c|
    pack([c >> 5, 7], [a, 5], [b, 5], [f3, 3], [c, 5], [op, 7])
  end,
  b: lambda do |op, f3, _, a, b, c|
    pack([c >> 12, 1], [c >> 5, 6], [b, 5], [a, 5], [f3, 3], [c >> 1, 4], [c >> 11, 1], [op, 7])
  end,
  u: ->(op, _, _, a, b, _) { pack([b, 20], [a, 5], [op, 7]) },
  j: lambda do |op, _, _, a, b, _|
    pack([b >> 20, 1], [b >> 1, 10], [b >> 11, 1], [b >> 12, 8], [a, 5], [op, 7])
  end
}
SHAPES[:shift] = SHAPES[:r]

def encode(name, a = 0, b = 0, c = 0)
  shape, op, f3, f7 = CHART.fetch(name) { raise "there's no instruction #{name}" }
  SHAPES[shape].call(op, f3, f7, a, b, c)
end

# Short words for things that one or two real instructions can do
SHORTCUTS = {
  'nop'  => ->(*)     { [['addi', 'x0', 'x0', '0']] },
  'mv'   => ->(d, a)  { [['addi', d, a, '0']] },
  'not'  => ->(d, a)  { [['xori', d, a, '-1']] },
  'neg'  => ->(d, a)  { [['sub', d, 'x0', a]] },
  'seqz' => ->(d, a)  { [['sltiu', d, a, '1']] },
  'snez' => ->(d, a)  { [['sltu', d, 'x0', a]] },
  'j'    => ->(to)    { [['jal', 'x0', to]] },
  'call' => ->(to)    { [['jal', 'ra', to]] },
  'jr'   => ->(a)     { [['jalr', 'x0', a, '0']] },
  'ret'  => ->(*)     { [['jalr', 'x0', 'ra', '0']] },
  'beqz' => ->(a, to) { [['beq', a, 'x0', to]] },
  'bnez' => ->(a, to) { [['bne', a, 'x0', to]] },
  'bltz' => ->(a, to) { [['blt', a, 'x0', to]] },
  'bgez' => ->(a, to) { [['bge', a, 'x0', to]] },
  'bgt'  => ->(a, b, to) { [['blt', b, a, to]] },
  'ble'  => ->(a, b, to) { [['bge', b, a, to]] },
  'la'   => ->(d, to) { [['lui', d, "%hi(#{to})"], ['addi', d, d, "%lo(#{to})"]] },
  'li'   => lambda do |d, n|
    n = Integer(n)
    next [['addi', d, 'x0', n.to_s]] if n.between?(-2048, 2047)

    [['lui', d, "%hi(#{n})"], ['addi', d, d, "%lo(#{n})"]]
  end
}

# Work out a number such as  12  or  0x1f  or  'A'  or  LIST+4
def value(text, labels, here = 0)
  case text
  when /^%hi\((.+)\)$/ then ((value($1, labels) + 0x800) >> 12) & 0xfffff
  when /^%lo\((.+)\)$/ then value($1, labels) & 0xfff
  when /^'(.)'$/ then $1.ord
  when /^-?\d/ then Integer(text)
  when /^(\w+)([+-]\d+)$/ then labels.fetch($1) { raise "where is #{$1}?" } + $2.to_i
  else labels.fetch(text) { raise "where is #{text}?" }
  end
end

# Cut a line into its label, its word and what comes after it
def pieces(line)
  label, rest = line.sub(/#.*/, '') =~ /^(\w+):(.*)$/ ? [$1, $2] : [nil, line.sub(/#.*/, '')]
  word, things = rest.strip.split(/\s+/, 2)
  [label, word, things]
end

# How many bytes does it take, and what are they?
def directive(word, things, at)
  case word
  when '.word'  then things.split(/,\s*/).map { |t| [t, 4] }
  when '.half'  then things.split(/,\s*/).map { |t| [t, 2] }
  when '.byte'  then things.split(/,\s*/).map { |t| [t, 1] }
  when '.text'  then things[/"(.*)"/, 1].gsub('\n', "\n").bytes.map { |b| [b.to_s, 1] }
  when '.space' then [['0', 1]] * Integer(things)
  when '.align' then [['0', 1]] * (-at % Integer(things))
  else raise "what's #{word}?"
  end
end

# Text in, bytes out. The labels are given back as well.
def assemble(text, at: 0)
  labels = {}
  parts = []
  here = at
  text.each_line do |line|
    label, word, things = pieces(line)
    labels[label] = here if label
    next unless word

    if word.start_with?('.')
      list = directive(word, things, here)
      parts << [here, :bytes, list]
      here += list.sum(&:last)
    else
      # 8(sp) is written for the two things sp and 8.
      list = (things || '').gsub(/([\w%()-]*)\((\w+)\)$/) { $1.empty? ? $2 : "#{$2}, #{$1}" }
      list = list.split(/,\s*/)
      orders = SHORTCUTS.key?(word) ? SHORTCUTS[word].call(*list) : [[word, *list]]
      orders.each { |order| parts << [here, :order, order]; here += 4 }
    end
  end
  bytes = parts.flat_map do |where, kind, list|
    if kind == :bytes
      list.flat_map { |t, size| bytes_of(value(t, labels), size) }
    else
      bytes_of(translate(list, labels, where), 4)
    end
  end
  [bytes, labels]
end

# The lowest byte comes first.
def bytes_of(number, size) = size.times.map { |i| (number >> (8 * i)) & 0xff }

# ['addi', 'a0', 'a0', '1'] becomes a number.
def translate(order, labels, where)
  name, *things = order
  shape = CHART.fetch(name) { raise "there's no instruction #{name}" }[0]
  jumps = %i[b j].include?(shape)
  numbers = things.each_with_index.map do |thing, i|
    next REGISTERS[thing] if REGISTERS.key?(thing)

    n = value(thing, labels)
    jumps && i == things.length - 1 && thing !~ /^-?\d/ ? n - where : n
  end
  encode(name, *numbers)
end
