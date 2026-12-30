require_relative 'transactions'

code = ECHO.dup
code[14] = 0x20  # BIT $C020
_, stores, acks, keys = transactions(code, scans(0x1c), 1300)
p stores, acks, keys
raise 'missing ack' unless stores.size >= 2 && acks.empty? && keys == [[375, 0xc1]]
raise 'same byte' unless stores.all? { |row| row[2] == 0xc1 }

code = ECHO.dup
code[11] = 0xf0  # STA $04F0,X
lab, stores, acks, = transactions(code, scans(0x1c), 680)
p stores, acks
raise 'page crossing' unless stores.size == 1 && stores[0][1] == 0x0517
raise 'carry lost' unless lab.memory.values_at(0x0417, 0x0517) == [0, 0xc1]
