require 'circt'

# What the ALU can do. The first 16 are in the order of the opcodes.
ADD, ADC, SUB, SBC, AND, XOR, OR, CP,
  RLC, RRC, RL, RR, SLA, SRA, SWAP, SRL,
  INC, DEC, PASS, DAA, CPL, SCF, CCF, BIT, RES, SET = (0..25).to_a

class Alu < CIRCT::Component
  input :left, width: 8
  input :right, width: 8
  input :op, width: 5
  input :which, width: 3
  input :z_in
  input :n_in
  input :h_in
  input :c_in
  output :result, width: 8
  output :z
  output :n
  output :h
  output :c

  behavior do
    # Adding and taking away, in two halves, because H is the carry
    # in the middle
    minus = local(:minus, (op == SUB) | (op == SBC) | (op == CP) | (op == DEC),
                  width: 1)
    ones = local(:ones, (op == INC) | (op == DEC), width: 1)
    a = local(:a, mux(ones, right, left), width: 8)
    b = local(:b, mux(ones, lit(1, width: 8), right) ^ minus.replicate(8),
              width: 8)
    with_c = local(:with_c, ((op == ADC) | (op == SBC)) & c_in, width: 1)
    low = local(:low, cat(lit(0, width: 1), a[3..0]) +
                      cat(lit(0, width: 1), b[3..0]) +
                      cat(lit(0, width: 4), with_c ^ minus), width: 5)
    high = local(:high, cat(lit(0, width: 1), a[7..4]) +
                        cat(lit(0, width: 1), b[7..4]) +
                        cat(lit(0, width: 4), low[4]), width: 5)
    sum = cat(high[3..0], low[3..0])

    # Moving the bits along
    leaves = local(:leaves, mux(op[0], right[0], right[7]), width: 1)
    enters = local(:enters, case_select(op, {
      RLC => leaves, RRC => leaves, RL => c_in, RR => c_in, SRA => right[7]
    }, default: lit(0, width: 1)), width: 1)
    moved = mux(op[0], cat(enters, right[7..1]), cat(right[6..0], enters))

    # Back to tens after an addition or a subtraction
    six = local(:six, h_in | (~n_in & (left[3..0] > 9)), width: 1)
    sixty = local(:sixty, c_in | (~n_in & (left > 0x99)), width: 1)
    fix = local(:fix, cat(lit(0, width: 1), sixty.replicate(2),
                          lit(0, width: 2), six.replicate(2),
                          lit(0, width: 1)), width: 8)
    tens = mux(n_in, (left - fix)[7..0], (left + fix)[7..0])

    # One bit out of eight
    one = local(:one, (lit(1, width: 8) << which)[7..0], width: 8)

    answer = local(:answer, case_select(op, {
      AND => left & right, XOR => left ^ right, OR => left | right,
      RLC => moved, RRC => moved, RL => moved, RR => moved,
      SLA => moved, SRA => moved, SRL => moved,
      SWAP => cat(right[3..0], right[7..4]),
      PASS => right, DAA => tens, CPL => ~left, SCF => left, CCF => left,
      BIT => right & one, RES => right & ~one, SET => right | one
    }, default: sum), width: 8)
    shifts = local(:shifts, (op[4..3] == 1) & (op != SWAP), width: 1)
    sums = local(:sums, (op[4..2] == 0) | (op == CP) | ones, width: 1)

    result <= mux(op == CP, left, answer)
    z <= (answer == 0)
    n <= minus | (op == CPL) | ((op == DAA) & n_in)
    h <= mux(sums, low[4] ^ minus, (op == AND) | (op == CPL) | (op == BIT))
    c <= mux(sums, high[4] ^ minus,
         mux(shifts, leaves,
         mux(op == DAA, sixty,
         mux(op == CCF, ~c_in, op == SCF))))
  end
end
