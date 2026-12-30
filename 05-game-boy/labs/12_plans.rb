require_relative '10_plan'

PLANS = empty_plans
PLANS[0x00] = [finish]

# LD between two registers, or a register and a box. 76 is HALT.
(0x40..0x7f).each do |code|
  next if code == 0x76

  y, z = code / 8 % 8, code % 8
  PLANS[code] =
    if z == 6 then [get(:hl), finish(right: :z, op: PASS, to: :reg_y)]
    elsif y == 6 then [put(:hl, :reg_z), finish]
    else [finish(right: :reg_z, op: PASS, to: :reg_y)]
    end
end

# LD with a number from the program
8.times do |y|
  PLANS[y * 8 + 6] =
    if y == 6 then [operand(:z), put(:hl, :z), finish]
    else [operand(:z), finish(right: :z, op: PASS, to: :reg_y)]
    end
end

# The eight sums, with a register, a box or a number
8.times do |y|
  sum = {op: y, to: :a, flags: ZNHC}
  8.times { |z| PLANS[0x80 + y * 8 + z] = [finish(sum.merge(right: :reg_z))] }
  PLANS[0x86 + y * 8] = [get(:hl), finish(sum.merge(right: :z))]
  PLANS[0xc6 + y * 8] = [operand(:z), finish(sum.merge(right: :z))]
end

# INC and DEC of a byte
8.times do |y|
  [[4, INC], [5, DEC]].each do |z, op|
    one = {op: op, flags: ZNH}
    PLANS[y * 8 + z] =
      if y == 6 then [get(:hl), put(:hl, :z, one), finish]
      else [finish(one.merge(right: :reg_y, to: :reg_y))]
      end
  end
end
