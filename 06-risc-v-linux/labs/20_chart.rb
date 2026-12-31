require_relative '16_chart'

# Two instructions about the order of things in the memory. The first
# does nothing in our processor. The second says: I've stored new
# instructions, so look at them again.
CHART['fence'] = [:i, 0x0f, 0]
CHART['fence.i'] = [:i, 0x0f, 1]
