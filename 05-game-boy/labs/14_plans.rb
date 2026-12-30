require_relative '13_plans'

# Jumps. A step with a test is the last one if the condition is false;
# then only the plain fetch is left to do.
hop = [{whole: :hop}, finish(where: :wz)]
PLANS[0x18] = [operand(:z), *hop]
there = [{whole: :pc}, finish]
PLANS[0xc3] = [operand(:z), operand(:w), *there]
PLANS[0xe9] = [finish(where: :hl)]

# The stack
def push(right, more = {})
  put(:sp, right, more)
end
down = {move: :down, save: :sp}
up = {move: :up, save: :sp}
make_room = {where: :sp}.merge(down)
4.times do |p|
  PLANS[0xc5 + p * 16] =
    [make_room, push(:pair_hi, down), push(:pair_lo), finish]
  PLANS[0xc1 + p * 16] =
    [get(:sp, up), get(:sp, up.merge(into: :w)), finish(whole: :pair)]
end

save_pc = lambda do |whole|
  [make_room, push(:pc_hi, down), push(:pc_lo, whole: whole), finish]
end
back = [get(:sp, up), get(:sp, up.merge(into: :w))]
PLANS[0xcd] = [operand(:z), operand(:w), *save_pc.(:pc)]
PLANS[0xc9] = [*back, *there]
PLANS[0xd9] = [*back, {whole: :pc, extra: :enable_now}, finish]
8.times { |y| PLANS[0xc7 + y * 8] = save_pc.(:fixed) }

4.times do |i|
  PLANS[0x20 + i * 8] = [operand(:z, test: 1), *hop]
  PLANS[0xc2 + i * 8] = [operand(:z), operand(:w, test: 1), *there]
  PLANS[0xc4 + i * 8] = [operand(:z), operand(:w, test: 1), *save_pc.(:pc)]
  PLANS[0xc0 + i * 8] = [{test: 1}, *back, *there]
end

# The rest that has to do with SP
PLANS[0x08] = [operand(:z), operand(:w),
               put(:wz, :sp_lo, move: :up, save: :wz), put(:wz, :sp_hi), finish]
PLANS[0xf9] = [{where: :hl, save: :sp}, finish]
beside = {left: :sp_lo, right: :z, op: ADD, flags: ZNHC, z_is_0: 1,
          whole: :hop_sp}
PLANS[0xf8] = [operand(:z), beside, finish(whole: :hl)]
PLANS[0xe8] = [operand(:z), beside, {whole: :sp}, finish]
