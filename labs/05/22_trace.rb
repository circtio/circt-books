require_relative '20_frames'
require_relative '21_cartridge'

[2, 1].each do |offset|
  boot, cart = Motion.images
  raise 'moved operand' unless cart[0x306, 3] == [0x21, 1, 0xc0]
  cart[0x307] = offset
  with_system(boot, cart) do |sys|
    advance_to(sys, 80_000)
    sys.inject_key(0)
    advance_to(sys, 146_200)
    writes, transfer = [], []
    180.times do
      d = sys.debug_state
      bus = d.values_at(:gb_core_cpu_mreq_n, :gb_core_cpu_wr_n,
                        :gb_core_cpu_tstate)
      if bus == [0, 0, 3]
        addr, byte = d.values_at(:gb_core_cpu_addr, :gb_core_cpu_do)
        writes << [addr, byte]
        printf "%d %04X <- %02X\n", sys.cycle_count, addr, byte
      end
      root = 'gb_core__video_unit__dma_'
      if sys.sim.peek(root + 'active') == 1
        count = sys.sim.peek(root + 'cnt')
        transfer << sys.sim.peek(root + 'data') if count % 4 == 3
      end
      sys.run_steps(1)
    end
    change = offset == 2 ? [0xc002, 2] : [0xc001, 17]
    expected = [[0xfffd, 1], [0xfffc, 0xce], change,
                [0xfffb, 3], [0xfffa, 0x0d], [0xff46, 0xc0]]
    raise writes.inspect unless writes == expected
    record = offset == 2 ? [40, 16, 2, 0] : [40, 17, 1, 0]
    raise transfer.inspect unless transfer.first(4) == record
    sys.release_key(0)
    advance_to(sys, 218_000)
    row = [2, 3] * 80
    row[9, 8] = [1] * 8 if offset == 1
    raise 'row 24' unless sys.read_framebuffer.fetch(24) == row
    puts "OAM #{record.inspect}, first object column #{row.index(1).inspect}"
  end
end
