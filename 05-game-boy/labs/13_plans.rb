require_relative '12_plans'

4.times do |p|
  # LD pair,nn   INC pair   DEC pair   ADD HL,pair
  PLANS[p * 16 + 0x01] = [operand(:z), operand(:w), finish(whole: :pair)]
  PLANS[p * 16 + 0x03] = [{where: :pair, move: :up, save: :pair}, finish]
  PLANS[p * 16 + 0x0b] = [{where: :pair, move: :down, save: :pair}, finish]
  sum = {flags: NHC}
  PLANS[p * 16 + 0x09] = [
    {left: :l, right: :pair_lo, op: ADD, to: :l}.merge(sum),
    finish({left: :h, right: :pair_hi, op: ADC, to: :h}.merge(sum))
  ]
end

to_a = {right: :z, op: PASS, to: :a}
# A and the box that a pair points at. With HL it can go on or back.
{0x02 => {where: :pair}, 0x12 => {where: :pair},
 0x22 => {where: :hl, move: :up, save: :hl},
 0x32 => {where: :hl, move: :down, save: :hl}}.each do |code, where|
  PLANS[code] = [put(:hl, :a, where), finish]
  PLANS[code + 8] = [get(:hl, where), finish(to_a)]
end

# A and a box with an address in the program
PLANS[0xea] = [operand(:z), operand(:w), put(:wz, :a), finish]
PLANS[0xfa] = [operand(:z), operand(:w), get(:wz), finish(to_a)]
PLANS[0xe0] = [operand(:z), put(:page_n, :a), finish]
PLANS[0xf0] = [operand(:z), get(:page_n), finish(to_a)]
PLANS[0xe2] = [put(:page_c, :a), finish]
PLANS[0xf2] = [get(:page_c), finish(to_a)]
