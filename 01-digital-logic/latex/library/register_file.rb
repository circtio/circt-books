input :clk
input :we
input :waddr, width: 3
input :raddr1, width: 3
input :raddr2, width: 3
input :wdata, width: 8
output :rdata1, width: 8
output :rdata2, width: 8

# Define register array (8 x 8-bit registers)
memory :registers, depth: 8, width: 8

# Synchronous write
sync_write :registers, clock: :clk, enable: :we, addr: :waddr, data: :wdata

# Asynchronous reads from both ports
async_read :rdata1, from: :registers, addr: :raddr1
async_read :rdata2, from: :registers, addr: :raddr2
