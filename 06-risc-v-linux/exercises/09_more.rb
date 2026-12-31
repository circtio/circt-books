require_relative '../labs/09_random'
require_relative '../labs/07_table'
require_relative '../labs/08_cpu'
require_relative '../labs/09_change'

MORE = [
  ['srl keeps the sign too', '05_alu.rb', 'Alu', ':alu, Alu,', '(other & a[31])', 'a[31]'],
  ['jal remembers its own address', nil, nil, nil, 'pc + 4', 'pc'],
  ['a store always goes to lane 0', nil, nil, nil, 'lit(1, width: 4) << lane', 'lit(1, width: 4)'],
  ['an address has only 31 bits', nil, nil, nil, 'd_addr <= result', 'd_addr <= (result & 0x7fffffff)']
].freeze

MORE.each_with_index do |(what, file, part, place, right, wrong), number|
  begin
    if part
      change(file, part, "#{part}M#{number}", {right => wrong})
      type = change('08_cpu.rb', 'Cpu', "CpuM#{number}", {place => place.sub(part, "#{part}M#{number}")})
    else
      type = change('08_cpu.rb', 'Cpu', "CpuM#{number}", {right => wrong})
    end
  end
  message = 'not found in 40 programs'
  40.times do |seed|
    bytes = Nonsense.new(Random.new(seed)).bytes
    bench = Bench.new(type, bytes)
    model = Model.new(Memory.new(bytes))
    begin
      side_by_side(bench, model)
      same_boxes(bench, model)
    rescue RuntimeError => e
      message = "program #{seed + 1}: #{e.message}"
      break
    end
  end
  puts "#{what.ljust(34)}#{message}"
end
