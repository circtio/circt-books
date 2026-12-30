require_relative 'change'

source = File.read(File.join(__dir__, '../../labs/02/09_asm.rb'))
old = "        names[words.first.chomp(':')] = bytes.length\n"
raise 'the line has moved' unless source.include?(old)
eval(source.sub("require_relative '05_bench'\n", '').sub(old, <<~'END').gsub(/^([A-Z_]+ = )/, 'TWICE_\1').gsub(/\b(ALONE|WITH_\w+)\b(?! =)/, 'TWICE_\1'))
        label = words.first.chomp(':')
        raise "#{label} is there twice" if pass == 0 && names.key?(label)
        names[label] = bytes.length
END
assemble("a: NOP\nb: HLT\n")
begin
  assemble("a: NOP\na: HLT\n")
  raise 'it did not complain'
rescue RuntimeError => e
  raise unless e.message == 'a is there twice'
end
puts 'ok'
