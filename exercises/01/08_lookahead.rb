require_relative '../../labs/01/04_pins'

class Lookahead4 < CIRCT::Component
  input :a, width: 4
  input :b, width: 4
  input :cin
  output :sum, width: 4
  output :cout

  behavior do
    m = local(:m, a & b, width: 4)
    p = local(:p, a ^ b, width: 4)
    c1 = m[0] | (p[0] & cin)
    c2 = m[1] | (p[1] & m[0]) | (p[1] & p[0] & cin)
    c3 = m[2] | (p[2] & m[1]) | (p[2] & p[1] & m[0]) |
         (p[2] & p[1] & p[0] & cin)
    c4 = m[3] | (p[3] & m[2]) | (p[3] & p[2] & m[1]) |
         (p[3] & p[2] & p[1] & m[0]) | (p[3] & p[2] & p[1] & p[0] & cin)
    sum <= p ^ cat(c3, c2, c1, cin)
    cout <= c4
  end
end

if $PROGRAM_NAME == __FILE__
  unit = Lookahead4.new
  16.times do |a|
    16.times do |b|
      2.times do |c|
        drive(unit, a: a, b: b, cin: c)
        check(unit, sum: (a + b + c) % 16, cout: (a + b + c) / 16)
      end
    end
  end
  puts '512 sums checked'
end
