require_relative 'native'

def bcd(x)
  ((x / 10) << 4) | (x % 10)
end

def signed(x)
  x < 128 ? x : x - 256
end

compiled(MOS::ALU) do |alu|
  [false, true].each do |decimal|
    base = decimal ? 100 : 256
    enc = Array.new(base) { |n| decimal ? bcd(n) : n }
    alu.poke('d_flag', decimal ? 1 : 0)
    [Dec::OP_ADC, Dec::OP_SBC].each do |op|
      sub = op == Dec::OP_SBC
      alu.poke('op', op)
      count = 0
      base.times do |a|
        alu.poke('a', enc[a])
        base.times do |b|
          alu.poke('b', enc[b])
          2.times do |c|
            alu.poke('c_in', c)
            alu.evaluate
            exact = sub ? a - b + c - 1 : a + b + c
            byte = enc[exact % base]
            carry = sub ? exact >= 0 : exact >= base
            want = [byte, byte >> 7, byte.zero? ? 1 : 0, carry ? 1 : 0]
            got = [alu.peek('result'), alu.peek('n'),
                   alu.peek('z'), alu.peek('c')]
            unless decimal
              z = signed(a) + (sub ? -signed(b) - 1 : signed(b)) + c
              want << ((-128..127).cover?(z) ? 0 : 1)
              got << alu.peek('v')
            end
            raise [base, op, a, b, c, want, got].inspect unless want == got
            count += 1
          end
        end
      end
      puts "base #{base}, operation #{op}, #{count} cases"
    end
  end
end
