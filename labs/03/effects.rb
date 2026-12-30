require_relative 'native_bus'

# All memory and immediate operands deliver 40. Prefix ends with P = E1.
prefix = [0xa2, 2, 0xa0, 3, 0xa9, 0x61, 0x48, 0x28, 0xa9, 0x81]
ea = {zp: 0x40, zpx: 0x42, zpy: 0x43, abs: 0x4040,
      absx: 0x4042, absy: 0x4043, indx: 0x4040, indy: 0x4043}
width = {imp: 1, acc: 1, imm: 2, rel: 2, ind: 3, zp: 2, zpx: 2, zpy: 2,
         abs: 3, absx: 3, absy: 3, indx: 2, indy: 2}
# Changes to the tuple [A, X, Y, SP, P, PC]. Nil means unchanged.
effects = {
  'ADC'=>[0xc2,nil,nil,nil,0xa0], 'SBC'=>[0x41,nil,nil,nil,0x61],
  'AND'=>[0,nil,nil,nil,0x63], 'ORA'=>[0xc1], 'EOR'=>[0xc1],
  'LDA'=>[0x40,nil,nil,nil,0x61], 'LDX'=>[nil,0x40,nil,nil,0x61],
  'LDY'=>[nil,nil,0x40,nil,0x61], 'INX'=>[nil,3,nil,nil,0x61],
  'INY'=>[nil,nil,4,nil,0x61], 'DEX'=>[nil,1,nil,nil,0x61],
  'DEY'=>[nil,nil,2,nil,0x61], 'TAX'=>[nil,0x81], 'TAY'=>[nil,nil,0x81],
  'TXA'=>[2,nil,nil,nil,0x61], 'TYA'=>[3,nil,nil,nil,0x61],
  'TSX'=>[nil,0xfd], 'TXS'=>[nil,nil,nil,2],
  'PLA'=>[0x34,nil,nil,0xfe,0x61], 'PLP'=>[nil,nil,nil,0xfe,0x24],
  'PHA'=>[nil,nil,nil,0xfc], 'PHP'=>[nil,nil,nil,0xfc],
  'JSR'=>[nil,nil,nil,0xfb,nil,0x4040],
  'RTS'=>[nil,nil,nil,0xff,nil,0x8135],
  'RTI'=>[nil,nil,nil,0xff,nil,0x8135],
  'BRK'=>[nil,nil,nil,0xfa,nil,0x3434]
}
{'BIT'=>0x63, 'CMP'=>0x61, 'CPX'=>0xe0, 'CPY'=>0xe0, 'CLC'=>0xe0,
 'CLV'=>0xa1, 'SEI'=>0xe5, 'SED'=>0xe9}.each do |name, p|
  effects[name] = [nil,nil,nil,nil,p]
end
%w[NOP SEC CLI CLD].each { |name| effects[name] = [] }
%w[BPL BVC BCC BEQ].each { |name| effects[name] = [] }
%w[BMI BVS BCS BNE].each { |n| effects[n] = [nil,nil,nil,nil,nil,0x804c] }
acc = {'ASL'=>[2,0x61], 'ROL'=>[3,0x61], 'LSR'=>[0x40,0x61],
       'ROR'=>[0xc0,0xe1]}
change = {'ASL'=>[0x80,0xe0], 'ROL'=>[0x81,0xe0], 'LSR'=>[0x20,0x60],
          'ROR'=>[0xa0,0xe0], 'INC'=>[0x41,0x61], 'DEC'=>[0x3f,0x61],
          'STA'=>[0x81,0xe1], 'STX'=>[2,0xe1], 'STY'=>[3,0xe1]}

compiled(MOS::CPU) do |sim|
  b = CompiledBus.new(sim)
  cases = MOS::Disassembler::MNEMONICS
  raise unless cases.size == 151
  cases.each do |op, (name, mode)|
    b.start(prefix + [op, 0x40, 0x40]) do |m|
      m[0x40, 4] = [0x40] * 4
      m[0x4040, 4] = [0x40, 0x42, 0x40, 0x40]
      m[0x1fe, 2] = [0x34, 0x81]
      m[0xfffe, 2] = [0x34, 0x81]
    end
    pins = %i[reg_a reg_x reg_y reg_sp reg_p reg_pc]
    initial = [0x81, 2, 3, 0xfd, 0xe1, 0x800a]
    30.times do
      break if sample(b, :sync, :reg_pc) == [1, 0x800a]
      b.tick
    end
    raise 'prefix' unless sample(b, *pins) == initial && b.get_output(:sync) == 1
    expected = initial.dup
    expected[5] += width.fetch(mode)
    writes = {'PHA'=>[[509,129]], 'PHP'=>[[509,241]],
              'JSR'=>[[509,128],[508,12]],
              'BRK'=>[[509,128],[508,10],[507,241]]}.fetch(name, [])
    if mode == :acc
      expected[0], expected[4] = acc.fetch(name)
    elsif change.key?(name)
      value, expected[4] = change.fetch(name)
      writes = [[ea.fetch(mode), value]]
    elsif name == 'JMP'
      expected[5] = mode == :ind ? 0x4240 : 0x4040
    else
      effects.fetch(name).each_with_index { |v, i| expected[i] = v if v }
    end
    seen = []
    8.times do
      seen << sample(b, :addr, :data_out) if b.get_output(:rw) == 0
      b.tick
      break if b.get_output(:sync) == 1 || b.get_output(:halted) == 1
    end
    stop = name == 'BRK' ? [0, 1] : [1, 0]
    raise name unless sample(b, :sync, :halted) == stop
    got = sample(b, *pins)
    unless got == expected && seen == writes
      raise [op, name, mode, expected, got, writes, seen].inspect
    end
  end
  puts '151 register, status, PC and write checks'
end
