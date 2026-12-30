require_relative '../labs/08_sweep'

source = File.read(File.join(__dir__, '../labs/08_alu.rb'))
source = source[source.index('class Alu65')..].split('if $PROGRAM_NAME')[0]
[['over = local(:over, units > 9', 'over = local(:over, units > 10'],
 ['compares | up)', 'up)'], ['8 => m[7], 9 => m[7]', '8 => m[7], 9 => m[0]'],
 ['(right[7] ^ top)', '(m[7] ^ top)']].each_with_index do |(right, wrong), number|
  eval(source.sub(right, wrong).sub('Alu65', "Wrong#{number}"))
  model = Model.new([], 0)
  caught = 'missed'
  with_simulator(Object.const_get("Wrong#{number}")) do |s|
    jobs = NUMBERS.keys.map { |name| [name, 0] } + [['ADC', 1], ['SBC', 1]]
    jobs.each { |name, d| sweep(s, model, name, d) }
  rescue RuntimeError => error
    caught = error.message
  end
  puts caught
end
