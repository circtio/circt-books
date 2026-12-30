require_relative '../../labs/02/20_machine'

# The program stores A in `minus`, and then loads it from there again.
useless = /(STA minus\n)\s*LDA minus\n/
raise 'it has moved' unless PICTURE_PROGRAM.scan(useless).length == 1
shorter = PICTURE_PROGRAM.sub(useless) { $1 }

machine(assemble(shorter)) do |s|
  cycles = 6_890_000
  s.runner_run_cycles(cycles)
  until s.peek('halted') == 1
    s.runner_run_cycles(1)
    cycles += 1
  end
  raise 'picture' unless boxes(s, 0x0800, 1920).pack('C*') == picture.join
  puts "#{cycles} cycles, #{6_957_148 - cycles} fewer", 'ok'
end
