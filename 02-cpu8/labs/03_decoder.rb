require_relative '../../01-digital-logic/labs/12_clock'

class Decoder < CIRCT::Component
  input :ir, width: 8
  output :box, width: 4
  output :job, width: 4
  output :loads
  output :stores
  output :stops
  output :reads

  behavior do
    code = ir[7..4]
    box <= ir[3..0]
    job <= case_select(code, {3 => 0, 4 => 1}, default: 0)
    loads <= (code == 1)
    stores <= (code == 2)
    stops <= (ir == 0xf0)
    reads <= case_select(code, {1 => 1, 3 => 1, 4 => 1}, default: 0)
  end
end

if $PROGRAM_NAME == __FILE__
  unit = Decoder.new
  puts 'ir box job loads stores stops reads'
  [0x1a, 0x2d, 0x3b, 0x4c, 0xf0, 0x00].each do |ir|
    drive(unit, ir: ir)
    row = read(unit, :box, :job, :loads, :stores, :stops, :reads)
    puts "#{ir.to_s(16).upcase.rjust(2, '0')} #{row.join(' ')}"
  end

  counts = [0, 0, 0, 0]
  256.times do |ir|
    drive(unit, ir: ir)
    row = read(unit, :loads, :stores, :stops, :reads)
    row.each_with_index { |bit, i| counts[i] += bit }
    raise "#{ir} asks for too much" if row[1] + row[2] + row[3] > 1
  end
  puts "loads #{counts[0]}, stores #{counts[1]}, " \
       "stops #{counts[2]}, reads #{counts[3]}"
end
