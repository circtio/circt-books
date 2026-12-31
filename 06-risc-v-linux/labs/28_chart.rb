require_relative '27_chart'

# Where the table of pages is, and an instruction that says it has changed
SATP = REGISTERS['satp'] = 0x180
WRITABLE[SATP] = 0x800f_ffff
SHAPES[:fence] = ->(op, f3, f7, a, b, _) { pack([f7, 7], [b, 5], [a, 5], [f3, 3], [0, 5], [op, 7]) }
CHART['sfence.vma'] = [:fence, 0x73, 0, 0x09]
