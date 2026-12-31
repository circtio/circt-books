require 'circt'

# Several devices want something, and there are two who could care: M and
# S. This circuit knows who wants to hear of what, and how urgent it is.
class Plic < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :we
  input :re
  input :at, width: 24
  input :din, width: 32
  output :dout, width: 32
  input :disk                    # rings once
  input :serial                  # calls until it's been looked after
  output :irq, width: 2          # for M, for S

  KEEPS = {
    urgent1: 3, urgent10: 3, busy1: 1, busy10: 1, rung: 1,
    wants0: 11, wants1: 11, limit0: 3, limit1: 3
  }
  wires = KEEPS.merge(best0: 4, best1: 4)
  wires.each { |name, width| wire name, width: width }

  behavior do
    zeros = ->(width) { lit(0, width: width) }
    waits1 = local(:waits1, rung & ~busy1, width: 1)
    waits10 = local(:waits10, serial & ~busy10, width: 1)
    [[wants0, limit0, best0], [wants1, limit1, best1]].each_with_index do |(wants, limit, best), i|
      a = local(:"a#{i}", waits1 & wants[1] & (urgent1 > limit), width: 1)
      b = local(:"b#{i}", waits10 & wants[10] & (urgent10 > limit), width: 1)
      best <= mux(a & (~b | (urgent1 >= urgent10)), lit(1, width: 4), mux(b, lit(10, width: 4), zeros.(4)))
    end
    irq <= cat(best1 != 0, best0 != 0)
    dout <= case_select(at, {
      0x4 => cat(zeros.(29), urgent1), 0x28 => cat(zeros.(29), urgent10),
      0x1000 => cat(zeros.(21), waits10, zeros.(8), waits1, zeros.(1)),
      0x2000 => cat(zeros.(21), wants0), 0x2080 => cat(zeros.(21), wants1),
      0x200000 => cat(zeros.(29), limit0), 0x201000 => cat(zeros.(29), limit1),
      0x200004 => cat(zeros.(28), best0), 0x201004 => cat(zeros.(28), best1)
    }, default: zeros.(32))
  end

  sequential clock: :clk, reset: :rst, reset_values: KEEPS.transform_values { 0 } do
    set = ->(where, bits, old) { mux(we & (at == where), din[bits - 1..0], old) }
    urgent1 <= set.(0x4, 3, urgent1)
    urgent10 <= set.(0x28, 3, urgent10)
    wants0 <= set.(0x2000, 11, wants0)
    wants1 <= set.(0x2080, 11, wants1)
    limit0 <= set.(0x200000, 3, limit0)
    limit1 <= set.(0x201000, 3, limit1)

    # Reading at the counter means "I'll take it", and writing "it's done".
    counter = (at == 0x200004) | (at == 0x201004)
    given = mux(at[12], best1, best0)
    taken = ->(n) { counter & re & (given == n) }
    done = ->(n) { counter & we & (din == n) }
    rung <= disk | (rung & ~taken.(1))
    busy1 <= taken.(1) | (busy1 & ~done.(1))
    busy10 <= taken.(10) | (busy10 & ~done.(10))
  end
end
