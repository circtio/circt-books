require_relative '21_stress'
require_relative '23_cpu'

u = PageSum.new('page')
clear_page_control(u)
rng = Random.new(17)
[[0xf8, 0x19, 0x19], [0xfd, 3, 0], [0xfd, 2, 0]].each do |bytes|
  h = run_cpu(bytes)
  page = Array.new(256, 0)
  page[10, 3] = bytes
  fill(u, 10, bytes)
  sum = scan_page(u, page, 10, 3, rng)
  raise 'paths differ' unless h.memory.read(13) == sum
  printf "CPU8 [000D] %02X Z=%d\n", sum, h.zero_flag ? 1 : 0
end
