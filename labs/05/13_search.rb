require_relative '02_pins'

objects = wire_up(GB::Sprites, ce: 1, ce_cpu: 1, v_cnt: 1, sprite_en: 1,
                  lcd_on: 1, oam_eval_reset: 1)
11.times do |slot|
  [17, slot == 10 ? 8 : 0, 4, slot].each_with_index do |value, byte|
    edge(objects, oam_wr: 1, oam_addr_in: slot * 4 + byte, oam_di: value)
  end
end

[10, 11].each do |passes|
  if passes == 11
    # Remove the first entry from this line by changing only Y.
    edge(objects, oam_eval_reset: 1, oam_wr: 1, oam_addr_in: 0, oam_di: 40)
  end
  passes.times do
    raise 'early end' if objects.get_output(:oam_eval_end) == 1
    edge(objects, oam_eval_reset: 0, oam_wr: 0, oam_eval: 1, oam_fetch: 0)
  end
  raise 'missing end' if objects.get_output(:oam_eval_end) == 0
  drive(objects, oam_eval: 0, oam_fetch: 1, h_cnt: 8)
  if passes == 10
    raise 'overflow' if objects.get_output(:sprite_fetch) == 1
  else
    pins = read(objects, :sprite_fetch, :sprite_index, :sprite_attr)
    raise pins.inspect unless pins == [1, 9, 10]
    edge(objects, sprite_fetch_done: 1)
    raise 'duplicate' if objects.get_output(:sprite_fetch) == 1
  end
end
puts 'OAM entry 10 reached slot 9 only after the Y change.'
