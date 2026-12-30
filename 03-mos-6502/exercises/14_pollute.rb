require_relative 'change'

type = change('20_cpu.rb', 'CPU6502', 'ReadsTwice', [
  ['writing <= (state == WRITE) | (state == CHANGE) | (state == BACK)',
   'writing <= (state == WRITE) | (state == BACK)'],
  ['data <= mux(fetching | writing, data, data_in)',
   'data <= mux(fetching | writing | (state == CHANGE), data, data_in)']
])
puts "still a 6502? #{same?(type, {irq_n: 1, nmi_n: 1})}"
