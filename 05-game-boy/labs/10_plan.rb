require_relative '11_alu'

# The columns of a plan: a name, and the words that may stand there.
# The first word of a list is what you get if nothing is said.
COLUMNS = {
  where: %i[pc hl pair sp wz page_n page_c],
  bus: %i[idle read write],
  move: %i[stay up down],
  save: %i[nowhere pc hl pair sp wz],
  into: %i[nowhere z w code],
  left: %i[a l h sp_lo],
  right: %i[z reg_z reg_y a pair_lo pair_hi pc_lo pc_hi sp_lo sp_hi],
  op: (0..25).to_a,
  to: %i[nowhere a reg_y reg_z l h z],
  flags: (0..15).to_a,
  z_is_0: [0, 1],
  whole: %i[nothing pc pair sp hl hop hop_sp fixed],
  test: [0, 1],
  extra: %i[nothing enable disable enable_now prefix sleep stop]
}
WIDTHS = COLUMNS.transform_values { |words| (words.length - 1).bit_length }

# Every column gives each of its words a number: number(:where, :hl) is 1.
def number(column, word) = COLUMNS[column].index(word)

# The flags that a step may change
ZNHC, ZNH, ZHC, NHC, NH = 15, 14, 11, 7, 6

# The step with which every instruction ends: get the next one
NEXT = {where: :pc, bus: :read, move: :up, save: :pc, into: :code}
def finish(more = {}) = NEXT.merge(more)

# The next byte of the program, into Z or W
def operand(place, more = {})
  {where: :pc, bus: :read, move: :up, save: :pc, into: place}.merge(more)
end
def get(box, more = {}) = {where: box, bus: :read, into: :z}.merge(more)
def put(box, right, more = {})
  {where: box, bus: :write, op: PASS, right: right}.merge(more)
end

# plans[code] is a list of up to seven steps. Codes behind CB have
# numbers from 256.
def empty_plans = Array.new(512) { nil }
