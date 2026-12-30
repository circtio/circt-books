input :clk
input :we       # Write enable
input :addr, width: 8
input :din, width: 8
output :dout, width: 8

# Define memory array (256 x 8-bit)
memory :mem, depth: 256, width: 8

# Synchronous write
sync_write :mem, clock: :clk, enable: :we, addr: :addr, data: :din

# Asynchronous read
async_read :dout, from: :mem, addr: :addr
