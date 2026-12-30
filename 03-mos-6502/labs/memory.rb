require_relative 'pins'

store = MOS::Memory.new('store')
store.write(0x7fff, 0x11)
store.write(0x8000, 0x22)
drive(store, addr: 0x7fff, data_in: 0x99, cs: 1, rw: 0, clk: 0)
raise unless store.get_output(:data_out) == 0x11
drive(store, clk: 1)
raise unless store.read(0x7fff) == 0x99
drive(store, data_in: 0x44)
raise unless store.read(0x7fff) == 0x99
edge(store, addr: 0x8000)
raise unless store.read(0x8000) == 0x22
edge(store, cs: 0, addr: 0x7fff)
raise unless store.get_output(:data_out) == 0 && store.read(0x7fff) == 0x99
store.set_reset_vector(0x8123)
drive(store, rw: 1, addr: 0xfffc, cs: 1)
lo = store.get_output(:data_out)
drive(store, addr: 0xfffd)
hi = store.get_output(:data_out)
raise unless (hi << 8 | lo) == 0x8123
puts format('RAM %02X ROM %02X vector %02X %02X',
            store.read(0x7fff), store.read(0x8000), lo, hi)
