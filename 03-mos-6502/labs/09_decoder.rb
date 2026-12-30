require_relative '08_alu'
require_relative '03_chart'

# The nine ways of finding the number
IMPLIED, IMMEDIATE, ZERO, ZERO_I, ABSOLUTE, ABSOLUTE_I,
  POINT_X, POINT_Y, RELATIVE = (0..8).to_a

class Decoder65 < CIRCT::Component
  input :code, width: 8
  output :way, width: 4
  output :by_y
  output :stores
  output :changes
  output :to_a
  output :to_x
  output :to_y
  output :to_s
  output :sets_nz
  output :sets_c
  output :sets_v
  output :op, width: 4
  output :left, width: 2
  output :right, width: 3

  behavior do
    aaa = code[7..5]
    bbb = code[4..2]
    main = local(:main, code[1..0] == 1, width: 1)
    second = local(:second, code[1..0] == 2, width: 1)
    rest = local(:rest, code[1..0] == 0, width: 1)

    # Where is the number?
    how = local(:how, case_select(bbb, {
      0 => mux(main, POINT_X, IMMEDIATE),
      1 => ZERO,
      2 => mux(main, IMMEDIATE, IMPLIED),
      3 => ABSOLUTE,
      4 => mux(main, POINT_Y, mux(rest, RELATIVE, IMPLIED)),
      5 => ZERO_I,
      6 => mux(main, ABSOLUTE_I, IMPLIED),
      7 => ABSOLUTE_I
    }, default: IMPLIED), width: 4)
    way <= mux(code[1..0] == 3, IMPLIED, how)
    by_y <= (main & ((bbb == 4) | (bbb == 6))) | (second & (code[7..6] == 2))

    # Instructions that use the memory
    boxed = local(:boxed, code[2] | (main & (bbb != 2)), width: 1)
    stores <= boxed & (aaa == 4)
    changes <= boxed & second & (code[7..6] != 2)

    # Instructions of one byte that work on registers
    tax = code == 0xaa
    tay = code == 0xa8
    txa = local(:txa, code == 0x8a, width: 1)
    tya = local(:tya, code == 0x98, width: 1)
    tsx = local(:tsx, code == 0xba, width: 1)
    dex = local(:dex, code == 0xca, width: 1)
    dey = local(:dey, code == 0x88, width: 1)
    inx = local(:inx, code == 0xe8, width: 1)
    iny = local(:iny, code == 0xc8, width: 1)
    pla = local(:pla, code == 0x68, width: 1)
    shifts_a = local(:shifts_a, second & (bbb == 2) & ~code[7], width: 1)

    loads = local(:loads, (aaa == 5) & (bbb != 4) & (bbb != 6), width: 1)
    loads_x = local(:loads_x, second & loads, width: 1)
    loads_y = local(:loads_y, rest & loads, width: 1)
    plain = local(:plain, (bbb == 1) | (bbb == 3), width: 1)
    matches = local(:matches,
                    rest & (code[7..6] == 3) & (plain | (bbb == 0)), width: 1)
    cpx = local(:cpx, matches & code[5], width: 1)
    cpy = local(:cpy, matches & ~code[5], width: 1)
    bit = local(:bit, rest & (aaa == 1) & plain, width: 1)

    # Where does the answer go?
    to_a <= (main & (aaa != 4) & (aaa != 6)) | shifts_a | txa | tya | pla
    to_x <= loads_x | dex | inx | tsx
    to_y <= loads_y | dey | iny
    to_s <= (code == 0x9a)
    compares = local(:compares, (main & (aaa == 6)) | cpx | cpy, width: 1)
    sets_nz <= to_a | to_x | to_y | compares | bit | changes
    adds = main & (code[6..5] == 3)
    sets_c <= adds | compares | shifts_a | (changes & ~code[7])
    sets_v <= adds | bit

    # What does the ALU do, and with what?
    op <= mux(matches, 6, mux(bit, 4,
          mux(dex | dey, 14, mux(inx | iny, 15,
          mux(txa | tya | tsx | loads_y | pla, 5, cat(second, aaa))))))
    left <= cat(cpy, cpx)
    right <= mux(shifts_a | tax | tay, 1, mux(txa | dex | inx, 2,
             mux(tya | dey | iny, 3, mux(tsx, 4, 0))))
  end
end
