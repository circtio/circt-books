require_relative '14_plans'

# CB is an instruction of its own, and all it does is turn a page.
PLANS[0xcb] = [finish(extra: :prefix)]

256.times do |code|
  x, y, z = code / 64, code / 8 % 8, code % 8
  job = case x
        when 0 then {op: RLC + y, flags: ZNHC}
        when 1 then {op: BIT, flags: ZNH}
        when 2 then {op: RES}
        when 3 then {op: SET}
        end
  PLANS[256 + code] =
    if z != 6 then [finish(job.merge(right: :reg_z, to: x == 1 ? :nowhere : :reg_z))]
    elsif x == 1 then [get(:hl), finish(job.merge(right: :z))]
    else [get(:hl), put(:hl, :z, job), finish]
    end
end

# The short ones that turn A, and the four that are left over
4.times do |y|
  PLANS[y * 8 + 7] = [finish(op: RLC + y, right: :a, to: :a, flags: ZNHC,
                             z_is_0: 1)]
end
PLANS[0x27] = [finish(op: DAA, to: :a, flags: ZHC)]
PLANS[0x2f] = [finish(op: CPL, to: :a, flags: NH)]
PLANS[0x37] = [finish(op: SCF, flags: NHC)]
PLANS[0x3f] = [finish(op: CCF, flags: NHC)]
