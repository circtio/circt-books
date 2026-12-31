# The simulator has a quick way of letting the clock run, and it brings
# a memory of 128 MB with it. It was made for circt's own RISC-V
# processor, so it's only there if a design has pins with the names that
# this processor has. We don't use most of them.
module FastPins
  IN = {irq_software: 1, irq_timer: 1, irq_external: 1, inst_data: 32,
        inst_ptw_pte1: 32, inst_ptw_pte0: 32, data_ptw_pte1: 32, data_ptw_pte0: 32,
        data_rdata: 32, debug_reg_addr: 5}
  OUT = {inst_addr: 32, inst_ptw_addr1: 32, inst_ptw_addr0: 32, data_ptw_addr1: 32,
         data_ptw_addr0: 32, data_addr: 32, data_wdata: 32, data_we: 1, data_re: 1,
         data_funct3: 3, debug_reg_data: 32, debug_pc: 32}

  # except names the pins that the design wants to drive by itself.
  def fast_pins(except: [])
    IN.each { |name, width| input name, width: width }
    OUT.each { |name, width| output name, width: width }
    idle = OUT.except(*except)
    behavior do
      idle.each { |name, width| send(name) <= lit(0, width: width) }
    end
  end
end
