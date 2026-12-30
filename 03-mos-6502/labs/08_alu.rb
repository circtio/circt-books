require_relative '../../01-digital-logic/labs/12_clock'

class Alu65 < CIRCT::Component
  input :a, width: 8
  input :m, width: 8
  input :c
  input :d
  input :op, width: 4
  output :result, width: 8
  output :n
  output :v
  output :z
  output :carry

  behavior do
    wide = proc { |number| cat(lit(0, width: 1), number) }

    adds = local(:adds, op == 3, width: 1)
    subtracts = local(:subtracts, op == 7, width: 1)
    compares = local(:compares, op == 6, width: 1)
    down = local(:down, op == 14, width: 1)
    up = local(:up, op == 15, width: 1)
    tests = local(:tests, op == 4, width: 1)

    # One adder does five jobs.
    left = local(:left, mux(up, lit(0, width: 8),
                            mux(down, lit(0xff, width: 8), a)), width: 8)
    right = local(:right, mux(subtracts | compares, ~m, m), width: 8)
    first = local(:first, mux(adds | subtracts, c, compares | up), width: 1)
    sum = local(:sum, wide.(left) + wide.(right) + first, width: 9)

    # Adding in tens
    units = local(:units, wide.(a[3..0]) + wide.(m[3..0]) + c, width: 5)
    over = local(:over, units > 9, width: 1)
    tens = local(:tens, wide.(a[7..4]) + wide.(m[7..4]) + over, width: 5)
    above = local(:above, tens > 9, width: 1)
    low = local(:low, mux(over, units + 6, units), width: 4)
    high = local(:high, mux(above, tens + 6, tens), width: 4)

    # Subtracting in tens
    less = local(:less, wide.(a[3..0]) + wide.(right[3..0]) + c, width: 5)
    lend = local(:lend, ~less[4], width: 1)
    less_low = local(:less_low, mux(lend, less[3..0] - 6, less[3..0]), width: 4)
    less_high = local(:less_high, mux(sum[8], sum[7..4], sum[7..4] - 6), width: 4)

    answer = local(:answer, case_select(op, {
      0 => a | m, 1 => a & m, 2 => a ^ m, 3 => sum[7..0],
      4 => a & m, 5 => m, 6 => sum[7..0], 7 => sum[7..0],
      8 => cat(m[6..0], lit(0, width: 1)), 9 => cat(m[6..0], c),
      10 => cat(lit(0, width: 1), m[7..1]), 11 => cat(c, m[7..1]),
      12 => m, 13 => m, 14 => sum[7..0], 15 => sum[7..0]
    }, default: m), width: 8)

    result <= mux(d & adds, cat(high, low),
              mux(d & subtracts, cat(less_high, less_low), answer))
    z <= (answer == 0)
    top = local(:top, mux(d & adds, tens[3], answer[7]), width: 1)
    n <= mux(tests, m[7], top)
    v <= mux(tests, m[6], (left[7] ^ top) & (right[7] ^ top))
    carry <= case_select(op, {
      3 => mux(d, above, sum[8]), 6 => sum[8], 7 => sum[8],
      8 => m[7], 9 => m[7], 10 => m[0], 11 => m[0]
    }, default: c)
  end
end

if $PROGRAM_NAME == __FILE__
  alu = Alu65.new
  puts ' op  a  m c d   =  N V Z C'
  rows = [
    [3, 0x7f, 0x01, 0, 0], [3, 0x49, 0x50, 1, 1], [7, 0x12, 0x37, 1, 1],
    [6, 0x05, 0x08, 0, 0], [9, 0x00, 0x80, 1, 0], [11, 0x00, 0x02, 1, 0],
    [14, 0x55, 0x00, 1, 0], [15, 0x55, 0xff, 0, 0], [4, 0x0f, 0xc0, 0, 0]
  ]
  rows.each do |op, a, m, c, d|
    drive(alu, op: op, a: a, m: m, c: c, d: d)
    out = read(alu, :result, :n, :v, :z, :carry)
    puts format(' %2d %02X %02X %d %d  %02X  %d %d %d %d', op, a, m, c, d, *out)
  end
end
