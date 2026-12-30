require_relative '../../labs/01/12_clock'

class Relative < CIRCT::Component
  input :clk
  input :rst
  input :advance
  input :back
  input :by, width: 8
  output :pc, width: 16
  wire :here, width: 16
  wire :there, width: 16
  wire :far, width: 16
  wire :one, width: 16

  instance :cursor, H::ProgramCounter, width: 16
  instance :widen, H::SignExtend, in_width: 8, out_width: 16
  port :clk => [:cursor, :clk]
  port :rst => [:cursor, :rst]
  port :advance => [:cursor, :en]
  port :back => [:cursor, :load]
  port :there => [:cursor, :d]
  port :one => [:cursor, :inc]
  port [:cursor, :q] => :here
  port :by => [:widen, :a]
  port [:widen, :y] => :far

  behavior do
    one <= lit(1, width: 16)
    there <= local(:target, here + far, width: 16)
    pc <= here
  end
end

unit = Relative.new
edge(unit, rst: 1, advance: 0, back: 0, by: 0)
drive(unit, rst: 0)
40.times { edge(unit, advance: 1) }
check(unit, pc: 40)
edge(unit, back: 1, by: 0xf8)
check(unit, pc: 32)
edge(unit, by: 5)
check(unit, pc: 37)
puts 'ok'
