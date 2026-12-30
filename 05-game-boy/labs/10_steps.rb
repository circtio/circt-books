require_relative '15_plans'
require_relative '09_chart'

# Print what the plans say about some instructions.
def show_plan(code)
  name = code < 256 ? NAMES[code] : CB_NAMES[code - 256]
  puts format('%02X  %s', code % 256, name)
  PLANS[code].each_with_index do |step, i|
    words = step.map do |column, word|
      word = (%w[ADD ADC SUB SBC AND XOR OR CP RLC RRC RL RR SLA SRA SWAP SRL INC DEC PASS DAA CPL SCF CCF BIT RES SET][word]) if column == :op
      "#{column}: #{word}"
    end
    puts "    #{i + 1}  #{words.join(', ')}"
  end
end

if $PROGRAM_NAME == __FILE__
  [0x7e, 0x36, 0xc5].each { |code| show_plan(code) }
  used = PLANS.compact
  steps = used.sum(&:length)
  puts "#{used.length} plans, #{steps} steps, #{used.flatten.uniq.length} different ones"
  puts "a step has #{WIDTHS.values.sum} bits"
end
