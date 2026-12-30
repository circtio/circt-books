require_relative 'on_model'
require_relative '../labs/24_program'

# No SEI and no CLI round the two loads
TORN = CLOCK.sub(/ +SEI .*\n/, '').sub(/(LDX SECONDS\n) +CLI\n/) { $1 }

# To try many periods quickly, use the model, and call its interrupt.
def first_wrong(program, period)
  model = Model.new(fill(assemble(program)), 0xe000)
  page = ''
  due = period
  seen = 0
  while page.length < 36
    if due <= model.log.length && model.i == 0
      model.interrupt(0xfffe)
      due += period
    end
    model.step
    model.log.drop(seen).each { |what, address, byte| page << byte.chr if what == 'W' && address == 0xd000 }
    seen = model.log.length
  end
  page
end

# Is every time that's printed one second or more after the last?
def goes_back?(page)
  times = page.split.select { |time| time.length == 5 }.map { |time| time.delete(':').to_i }
  times.each_cons(2).any? { |one, other| other < one }
end

periods = (100..400).to_a
torn = periods.select { |period| goes_back?(first_wrong(TORN, period)) }
puts "without SEI: wrong for #{torn.length} of #{periods.length} periods"
puts "for example #{torn.first}: #{first_wrong(TORN, torn.first)}" if torn.any?
safe = periods.select { |period| goes_back?(first_wrong(CLOCK, period)) }
puts "with SEI: wrong for #{safe.length}"
