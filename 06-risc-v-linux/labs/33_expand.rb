require 'circt'

# A short instruction of 16 bits becomes the long one that means the
# same. The rest of the processor only ever sees long ones.
class Expand < CIRCT::Component
  include CIRCT::DSL::Behavior
  input :short, width: 16
  output :long, width: 32

  behavior do
    h = short
    put = ->(number, width) { lit(number, width: width) }
    zeros = ->(width) { lit(0, width: width) }
    none = zeros.(32)
    minus = h[12]                  # in most of them, that's the sign
    rd = h[11..7]
    rs2 = h[6..2]
    a = cat(put.(1, 2), h[9..7])   # only x8 to x15
    b = cat(put.(1, 2), h[4..2])
    sp = put.(2, 5)

    # The six shapes, put together from their pieces
    i = ->(n, from, f3, to, op) { cat(n, from, put.(f3, 3), to, put.(op, 7)) }
    s = ->(n, what, from) { cat(n[11..5], what, from, put.(2, 3), n[4..0], put.(0x23, 7)) }
    r = lambda do |f7, right, left, f3, to|
      cat(put.(f7, 7), right, left, put.(f3, 3), to, put.(0x33, 7))
    end
    shift = ->(f7, x, f3) { cat(put.(f7, 7), rs2, x, put.(f3, 3), x, put.(0x13, 7)) }
    jal = lambda do |to|
      cat(minus, h[8], h[10..9], h[6], h[7], h[2], h[11], h[5..3], minus.replicate(9), to, put.(0x6f, 7))
    end
    branch = lambda do |f3|
      cat(minus.replicate(4), h[6..5], h[2], zeros.(5), a, put.(f3, 3), h[11..10], h[4..3], minus,
          put.(0x63, 7))
    end

    small = local(:small, cat(minus.replicate(7), rs2), width: 12)
    word_at = local(:word_at, cat(zeros.(5), h[5], h[12..10], h[6], zeros.(2)), width: 12)
    lower_sp = cat(minus.replicate(3), h[4..3], h[5], h[2], h[6], zeros.(4))
    lui = cat(minus.replicate(15), rs2, rd, put.(0x37, 7))
    two = case_select(h[6..5], {
      0 => r.(0x20, b, a, 0, a), 1 => r.(0, b, a, 4, a), 2 => r.(0, b, a, 6, a)
    }, default: r.(0, b, a, 7, a))
    sums = case_select(h[11..10], {
      0 => mux(minus, none, shift.(0, a, 5)), 1 => mux(minus, none, shift.(0x20, a, 5)),
      2 => i.(small, a, 7, a, 0x13)
    }, default: mux(minus, none, two))
    jalr = mux(rd == 0, none, i.(zeros.(12), rd, 0, cat(zeros.(4), minus), 0x67))
    ebreak = put.(0x0010_0073, 32)
    moves = mux(rs2 == 0, mux(minus & (rd == 0), ebreak, jalr),
                r.(0, rs2, mux(minus, rd, zeros.(5)), 0, rd))

    long <= case_select(cat(h[1..0], h[15..13]), {
      0b00_000 => mux(h[12..5] == 0, none,
                      i.(cat(zeros.(2), h[10..7], h[12..11], h[5], h[6], zeros.(2)), sp, 0, b, 0x13)),
      0b00_010 => i.(word_at, a, 2, b, 0x03),
      0b00_110 => s.(word_at, b, a),
      0b01_000 => i.(small, rd, 0, rd, 0x13),
      0b01_001 => jal.(put.(1, 5)),
      0b01_010 => i.(small, zeros.(5), 0, rd, 0x13),
      0b01_011 => mux(small == 0, none, mux(rd == 2, i.(lower_sp, sp, 0, sp, 0x13), lui)),
      0b01_100 => sums,
      0b01_101 => jal.(zeros.(5)),
      0b01_110 => branch.(0),
      0b01_111 => branch.(1),
      0b10_000 => mux(minus, none, shift.(0, rd, 1)),
      0b10_010 => mux(rd == 0, none,
                      i.(cat(zeros.(4), h[3..2], minus, h[6..4], zeros.(2)), sp, 2, rd, 0x03)),
      0b10_100 => moves,
      0b10_110 => s.(cat(zeros.(4), h[8..7], h[12..9], zeros.(2)), rs2, sp)
    }, default: none)
  end
end
