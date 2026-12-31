require_relative '28_chart'

# Read, change and write in one go. Two bits of f7 are only of interest
# if there are several processors.
SHAPES[:amo] = lambda do |op, f3, f5, a, b, c|
  b, c = 0, b if f5 == 2              # lr.w has only one register to read
  pack([f5, 5], [0, 2], [b, 5], [c, 5], [f3, 3], [a, 5], [op, 7])
end
{'lr.w' => 2, 'sc.w' => 3, 'amoswap.w' => 1, 'amoadd.w' => 0, 'amoxor.w' => 4,
 'amoand.w' => 12, 'amoor.w' => 8, 'amomin.w' => 16, 'amomax.w' => 20,
 'amominu.w' => 24, 'amomaxu.w' => 28}.each { |name, f5| CHART[name] = [:amo, 0x2f, 2, f5] }
