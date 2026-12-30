require_relative 'translation'

t = RV::Sv32Tlb.new('tlb')
edge(t, rst: 1)
edge(t, rst: 0, lookup_en: 1, lookup_vpn: 1, lookup_root_ppn: 8,
        fill_en: 1, fill_vpn: 1, fill_root_ppn: 8, fill_perm_r: 1, fill_ppn: 20)
raise unless sample(t, :hit, :ppn) == [1, 20]
drive(t, lookup_root_ppn: 9)
raise unless t.get_output(:hit).zero?
edge(t, lookup_root_ppn: 8, fill_vpn: 5, fill_ppn: 40)
raise unless t.get_output(:hit).zero?
drive(t, lookup_vpn: 5)
raise unless sample(t, :hit, :ppn) == [1, 40]
edge(t, flush: 1)
raise unless t.get_output(:hit).zero?

[false, true].each do |fence|
  with_board do |board, cpu|
    fix = [
      *A.li(20, IO_PAGE), *A.li(21, pte(UART, 0xc7)), A.sw(21, 20, 4),
      fence ? A.sfence_vma : A.nop, A.mret
    ]
    install_vm(board, cpu, io: 0x43, tail: fix)
    attempts = []
    64.times do
      if cpu.read_pc == SUPERVISOR + 32
        signals = %w[data_tlb_hit data_ptw_addr1 data_ptw_addr0 data_addr data_we]
        attempts << signals.map { |name| cpu.sim.peek(name) }
      end
      cpu.clock_cycle
    end
    p [fence, attempts.map { |a| [a.first, a.last] }]
    raise unless cpu.read_data_word(IO_PAGE + 4) == pte(UART, 0xc7)
    raise unless attempts.size >= 2
    raise unless attempts.all? { |a| a[1..3] == [ROOT_PAGE, IO_PAGE + 4, UART] }
    raise unless attempts.first.values_at(0, 4) == [1, 0]
    if fence
      raise unless attempts.size == 2 && attempts.last.values_at(0, 4) == [0, 1]
      raise unless cpu.uart_tx_bytes == [80]
    else
      raise unless attempts.uniq.size == 1 && cpu.uart_tx_bytes.empty?
    end
  end
end
