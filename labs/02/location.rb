require_relative 'pins'

class NextAddress < HD::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :advance
  input :redirect
  input :length, width: 2
  input :target, width: 16
  output :pc, width: 16
  output :following, width: 16
  output :link, width: 8
  wire :write
  wire :chosen, width: 16
  instance :pc_reg, HD::ProgramCounter, width: 16
  port :clk => [:pc_reg, :clk]
  port :rst => [:pc_reg, :rst]
  port :write => [:pc_reg, :load]
  port :chosen => [:pc_reg, :d]
  port [:pc_reg, :q] => :pc

  behavior do
    following <= pc + length
    link <= (pc + length)[7..0]
    write <= advance | redirect
    chosen <= mux(advance, following, target)
  end
end

if $PROGRAM_NAME == __FILE__
  n = NextAddress.new('next')
  edge(n, rst: 1)
  edge(n, rst: 0, redirect: 1, target: 0xfffe, length: 3)
  p read(n, :pc, :following, :link)
  edge(n, advance: 1, redirect: 0)
  raise 'wrap' unless read(n, :pc) == [1]
  edge(n, advance: 0, length: 2)
  raise 'hold' unless read(n, :pc) == [1]
  edge(n, redirect: 1, target: 0x2134)
  raise 'link' unless read(n, :following, :link) == [0x2136, 0x36]

  sp = HD::StackPointer.new('sp', width: 8, initial_rhdl: 255)
  edge(sp, rst: 1)
  [[1, 0], [1, 0], [0, 1], [0, 1]].each do |push, pop|
    edge(sp, rst: 0, push: push, pop: pop)
    p read(sp, :q, :empty, :full)
  end
  raise 'stack' unless read(sp, :q, :empty, :full) == [255, 1, 0]
  255.times { edge(sp, push: 1, pop: 0) }
  raise 'capacity' unless read(sp, :q, :full) == [0, 1]
  edge(sp)
  raise 'unguarded wrap' unless read(sp, :q, :empty) == [255, 1]
end
