require_relative '16_model'
require_relative '09_random'
require_relative '09_change'
require_relative '10_table'
require_relative '16_core'

MISTAKES = [
  ['x0 is handed on too', 'mux((rs != 0) & in_m, m_result', 'mux(in_m, m_result'],
  ['W is asked before M', 'mux((rs != 0) & in_m, m_result, mux((rs != 0) & in_w, w_value, old))',
   'mux((rs != 0) & in_w, w_value, mux((rs != 0) & in_m, m_result, old))'],
  ['D never waits for a load', 'waits <= d_valid &', 'waits <= lit(0, width: 1) &'],
  ['D waits for every instruction', 'x_writes & x_late &', 'x_writes &'],
  ['a store takes the old value', 'm_b: x_now_b', 'm_b: x_b'],
  ['only D is emptied after a jump', 'x_valid: d_valid & ~waits & ~x_turn', 'x_valid: d_valid & ~waits'],
  ['the table never learns', 'learn <= go &', 'learn <= lit(0, width: 1) &'],
  ['X goes on while M multiplies', 'move.(go, x_valid:', 'move.(lit(1, width: 1), x_valid:']
]

MISTAKES.each_with_index do |(what, right, wrong), number|
  type = change('16_core.rb', 'Core', "Core#{number}", {right => wrong})
  message = nil
  done = ticks = 0
  20.times do |seed|
    bytes = Nonsense.new(Random.new(seed)).bytes
    bench = Bench.new(type, bytes)
    done += side_by_side(bench, Model.new(Memory.new(bytes)))
    ticks += bench.ticks
  rescue RuntimeError => e
    message = "program #{seed + 1}: #{e.message}"
    break
  end
  message ||= format('not found, %.2f ticks for each', ticks / done.to_f)
  puts "#{what.ljust(33)}#{message}"
end
