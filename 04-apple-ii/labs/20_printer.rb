require 'circt'
require_relative '../../03-mos-6502/labs/03_sum'

# The program in the card's ROM. It belongs at C100, in slot 1.
PRINTER_ROM = <<~'END'
          .ORG $C100
          PHA
  BUSY:   LDA $C091        ; is it still printing the last one?
          BMI BUSY
          PLA
          STA $C090
          JMP $FDF0        ; show it on the screen too
END

class Printer < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :addr, width: 8
  input :device
  input :write
  input :data_in, width: 8
  input :printed
  output :dout, width: 8
  output :paper, width: 8
  output :printing
  wire :from_rom, width: 8

  memory :program, depth: 256, width: 8,
                   initial: fill(assemble(PRINTER_ROM))[0xc100, 256]
  sync_read :from_rom, from: :program, clock: :clk, addr: :addr

  behavior do
    dout <= mux(device, cat(printing, lit(0, width: 7)), from_rom)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    paper: 0, printing: 0
  } do
    accept = write & (addr[3..0] == 0)
    paper <= mux(accept, data_in, paper)
    printing <= accept | (printing & ~printed)
  end
end
