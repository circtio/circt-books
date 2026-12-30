require_relative 'pins'

def route(u, info, flags = {})
  desc = info.slice(:addr_mode, :branch_cond, :is_read,
                    :is_write, :is_rmw, :writes_reg)
  desc[:instr_type] = info[:type]
  desc[:is_status_op] = info[:is_status]
  values = {rdy: 1, flag_n: 0, flag_z: 0, flag_c: 0, flag_v: 0}
  reset(u, values.merge(desc).merge(flags))
  6.times { edge(u) }
  history = []
  12.times do
    history << u.get_output(:state)
    edge(u)
    break if [CU::STATE_FETCH, CU::STATE_HALT].include?(u.get_output(:state))
  end
  raise 'timeout' if history.size == 12
  history
end

u = CU.new('ctl')
u.cache_combinational_behavior!(static_expressions: true)
table = Dec.build_decode_data
paths = table.transform_values { |desc| route(u, desc) }
raise unless paths[0x7d] == [1, 2, 3, 4, 7, 8]
raise unless paths[0x85] == [1, 2, 3, 9]
raise unless paths[0xe6] == [1, 2, 3, 7, 8, 9]
raise unless paths[0x40] == paths[0x60]
other = route(u, table.fetch(0x7d), page_cross: 1, mem_ready: 1)
raise unless other == paths[0x7d]
unseen = (0x01..0x19).to_a - paths.values.flatten
raise unless unseen == [0x12, 0x13, 0x14]
puts paths.values.map(&:size).tally.sort.to_h.inspect
puts paths.values.uniq.size
puts unseen.map { |s| format('%02X', s) }.join(' ')
