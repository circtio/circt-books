require 'circt'

# which is the field f3 of the instruction. other turns an addition into
# a subtraction, and a shift to the right into one that keeps the sign.
class Alu < CIRCT::Component
  include CIRCT::DSL::Behavior
  input :a, width: 32
  input :b, width: 32
  input :which, width: 3
  input :other
  output :result, width: 32
  output :equal
  output :less               # a < b, if they're numbers with a sign
  output :below              # a < b, if they aren't

  behavior do
    # a - b, with one bit more. That bit is 1 if b was larger.
    difference = local(:difference, cat(lit(0, width: 1), a) - cat(lit(0, width: 1), b),
                       width: 33)
    borrow = difference[32]
    smaller = local(:smaller, mux(a[31] == b[31], borrow, a[31]), width: 1)

    places = b[4..0]
    ones = local(:ones, (other & a[31]).replicate(32), width: 32)
    free = lit(0xffffffff, width: 32) >> places
    right = (a >> places) | (ones & ~free)

    result <= case_select(which, {
      0 => mux(other, difference[31..0], (a + b)[31..0]),
      1 => a << places,
      2 => cat(lit(0, width: 31), smaller),
      3 => cat(lit(0, width: 31), borrow),
      4 => a ^ b,
      5 => right,
      6 => a | b
    }, default: a & b)
    equal <= (a == b)
    less <= smaller
    below <= borrow
  end
end
