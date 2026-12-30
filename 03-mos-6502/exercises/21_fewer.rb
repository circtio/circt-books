require_relative '../labs/10_random'
require_relative 'change'

text = File.read(File.join(__dir__, '../labs/21_mistakes.rb'))
eval(text[/^MISTAKES = \[.*?^\]\n/m])
MISTAKES.drop(1).each_with_index do |(name, right, wrong), number|
  type = change('20_cpu.rb', 'CPU6502', "Wrong#{number}", [[right, wrong]])
  with_simulator(type) do |s|
    found = (0...60).count do |seed|
      side_by_side(s, MEANING.keys, seed, 400, {irq_n: 1, nmi_n: 1})
      false
    rescue RuntimeError
      true
    end
    puts "#{name}: #{found} of 60"
  end
end
