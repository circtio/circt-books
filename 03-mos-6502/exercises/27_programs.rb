require_relative 'change'
require_relative '../labs/27_forth'
require_relative '15_mended'

text, = talk(forth, <<~'END')
  : SQUARES 11 1 DO I DUP * . LOOP ;
  SQUARES
  : SUM 0 11 1 DO I DUP * + LOOP . ;
  SUM
END
puts text

wrong, right = MENDED.first
better = change('23_cpu.rb', 'CPU6502', 'Better', [[wrong, right]])
Object.send(:remove_const, :PLAN)
PLAN = SIMULATORS.compiled_plan(better.to_circt_design, backend: :jit)
puts 'The first version, on the mended processor:'
puts talk(forth(patched: false), "2 3 + .\n")[0]
