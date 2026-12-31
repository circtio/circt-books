require_relative '10_table'
require_relative '10_c'
require_relative '09_change'
require_relative '15_core'

change('14_core.rb', 'Core', 'Core14', {})
{"always straight on" => Core14, 'with the table' => Core}.each do |how, type|
  puts how
  %w[primes sort].each do |name|
    bench = Bench.new(type, program(name), start: 0x8000_0000).run
    printf "  %-7s %6d instructions  %.2f ticks for each\n", name, bench.look(:count), bench.ticks_each
  end
end
