require_relative 'echo'
require_relative 'platform'

RESET = 0x8000_0000
VIRTUAL_IO = 0x1000
SUPERVISOR = RESET + 0x40
HANDLER = RESET + 0x100
ROOT_PAGE = 0x8010_0000
IO_PAGE = ROOT_PAGE + 4096

def pte(address, flags)
  raise unless (address & 4095).zero?
  ((address >> 12) << 10) | flags
end

def install_vm(board, cpu, io:, code: 0x4b, tail: [A.jal(0, 0)])
  cpu.write_data_word(ROOT_PAGE + 0x800, pte(RESET, code))
  cpu.write_data_word(ROOT_PAGE, pte(IO_PAGE, 1))
  cpu.write_data_word(IO_PAGE + 4, pte(UART, io))
  cpu.load_program([
    *A.li(1, HANDLER), A.csrrw(0, 0x305, 1),
    *A.li(1, 1 << 11), A.csrrw(0, 0x300, 1),
    *A.li(1, SUPERVISOR), A.csrrw(0, 0x341, 1),
    *A.li(1, (1 << 31) | (ROOT_PAGE >> 12)),
    A.csrrw(0, 0x180, 1), A.mret
  ], RESET)
  cpu.load_program(echo(VIRTUAL_IO), SUPERVISOR)
  cpu.load_program([
    A.csrrs(12, 0x342, 0), A.csrrs(13, 0x343, 0),
    A.csrrs(14, 0x341, 0), *tail
  ], HANDLER)
  board.set_pc(RESET)
  cpu.uart_receive_text('P')
end

if __FILE__ == $PROGRAM_NAME
  cases = [
    [0x4b, 0xc7, [0, 0, 0]],
    [0x43, 0xc7, [12, SUPERVISOR, SUPERVISOR]],
    [0x4b, 0x49, [13, VIRTUAL_IO + 5, SUPERVISOR + 4]],
    [0x4b, 0x43, [15, VIRTUAL_IO, SUPERVISOR + 32]]
  ]
  cases.each do |code, io, expected|
    with_board do |board, cpu|
      install_vm(board, cpu, io: io, code: code)
      cpu.run_cycles(64)
      result = [12, 13, 14].map { |i| cpu.read_reg(i) }
      printf "%2d %08x %08x %s\n", *result, cpu.uart_tx_bytes.inspect
      raise unless result == expected
      raise unless cpu.uart_tx_bytes == (expected.first.zero? ? [80] : [])
    end
  end
end
