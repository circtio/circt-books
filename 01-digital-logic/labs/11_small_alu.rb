require_relative '10_flags'
require_relative '10_reuse'

class SmallALU < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  input :op, width: 2
  output :result, width: 8
  output :zero
  output :negative
  wire :total, width: 8
  wire :minus

  instance :arith, SharedAdd
  port :a => [:arith, :a]
  port :b => [:arith, :b]
  port :minus => [:arith, :sub]
  port [:arith, :result] => :total

  behavior do
    minus <= op[0]
    logic = local(:logic, mux(op[0], a | b, a & b), width: 8)
    answer = local(:answer, mux(op[1], logic, total), width: 8)
    result <= answer
    zero <= (answer == lit(0, width: 8))
    negative <= answer[7]
  end
end

if $PROGRAM_NAME == __FILE__
  unit = SmallALU.new
  values = [0, 1, 0x02, 0x19, 0x7f, 0x80, 0x81, 0xf8, 0xff]
  values.each do |a|
    values.each do |b|
      answers = [(a + b) % 256, (a - b) % 256, a & b, a | b]
      4.times do |op|
        r = answers[op]
        drive(unit, a: a, b: b, op: op)
        check(unit, result: r, zero: r == 0 ? 1 : 0, negative: r / 128)
      end
    end
  end
  puts '324 operations checked'

  4.times do |op|
    drive(unit, a: 0x81, b: 0x02, op: op)
    printf "%d %02X\n", op, unit.get_output(:result)
  end
end
