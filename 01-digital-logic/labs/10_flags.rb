require_relative '09_signed'

def overflow(x, bits)
  top = 1 << (bits - 1)
  (-top...top).cover?(x) ? 0 : 1
end

if $PROGRAM_NAME == __FILE__
  sub = H::Subtractor.new(width: 4)
  both = H::AddSub.new(width: 4)
  16.times do |a|
    16.times do |b|
      x = signed(a, 4)
      y = signed(b, 4)
      [0, 1].each do |borrow|
        drive(sub, a: a, b: b, bin: borrow)
        v = a - b - borrow
        check(sub, diff: v % 16, bout: v < 0 ? 1 : 0,
              overflow: overflow(x - y - borrow, 4))
      end
      [0, 1].each do |mode|
        drive(both, a: a, b: b, sub: mode)
        exact = mode == 0 ? x + y : x - y
        unsigned = mode == 0 ? a + b : a - b
        carry = (0..15).cover?(unsigned) ? 0 : 1
        r = unsigned % 16
        check(both, result: r, cout: carry, overflow: overflow(exact, 4),
              negative: r[3], zero: r.zero? ? 1 : 0)
      end
    end
  end
  puts '512 subtractor cases, 512 add/subtract cases'
end
