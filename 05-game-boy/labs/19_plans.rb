require_relative '15_plans'

PLANS[0xf3] = [finish(extra: :disable)]
PLANS[0xfb] = [finish(extra: :enable)]
PLANS[0x76] = [{extra: :sleep}, finish]
PLANS[0x10] = [operand(:z), {extra: :stop}, finish]

# D3 isn't an instruction. We use its place for what the processor does
# when somebody interrupts it.
PLANS[0xd3] = [{}, {where: :sp, move: :down, save: :sp},
               put(:sp, :pc_hi, move: :down, save: :sp),
               put(:sp, :pc_lo, whole: :fixed), finish]
