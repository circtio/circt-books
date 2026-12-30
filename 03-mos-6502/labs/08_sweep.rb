require_relative '08_alu'
require_relative '08_fast'
require_relative '03_model'

NUMBERS = {'ORA' => 0, 'AND' => 1, 'EOR' => 2, 'ADC' => 3, 'BIT' => 4,
           'LDA' => 5, 'CMP' => 6, 'SBC' => 7, 'ASL' => 8, 'ROL' => 9,
           'LSR' => 10, 'ROR' => 11, 'DEC' => 14, 'INC' => 15}

def expected(model, name, a, m, c, d)
  model.a, model.c, model.d, model.v = a, c, d, 0
  if Model::CHANGES.include?(name)
    result = model.change(name, m)
  else
    model.use(name, m)
    result = %w[CMP BIT].include?(name) ? nil : model.a
  end
  [result, model.n, model.v, model.z, model.c]
end

# Which numbers are worth trying?
def cases(name)
  all = (0..255).to_a
  carries = %w[ORA AND EOR LDA BIT CMP].include?(name) ? [0] : [0, 1]
  first = NUMBERS[name] == 5 || NUMBERS[name] > 7 ? [0x55] : all
  carries.product(first, all)
end

def sweep(s, model, name, d)
  s.poke(:op, NUMBERS[name]).poke(:d, d)
  list = cases(name)
  list.each do |c, a, m|
    s.poke(:c, c).poke(:a, a).poke(:m, m).evaluate
    want = expected(model, name, a, m, c, d)
    got = [s.peek(:result), s.peek(:n), s.peek(:v), s.peek(:z), s.peek(:carry)]
    got[0] = nil if want[0].nil?
    got[2] = want[2] unless %w[ADC SBC BIT].include?(name)
    raise "#{name} #{[a, m, c, d]}: #{got}, not #{want}" if got != want
  end
  list.length
end

if $PROGRAM_NAME == __FILE__
  model = Model.new([], 0)
  jobs = NUMBERS.keys.map { |name| [name, 0] } + [['ADC', 1], ['SBC', 1]]
  with_simulator(Alu65) do |s|
    jobs.each do |name, d|
      tens = d == 1 ? ' in tens' : ''
      puts format('%s%s %6d cases', name, tens, sweep(s, model, name, d))
    end
  end
end
