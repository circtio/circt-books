parameter :contents, default: []

input :addr, width: 8
input :en
output :dout, width: 8

# Define memory array (256 x 8-bit)
memory :mem, depth: 256, width: 8

# Asynchronous read with enable
async_read :dout, from: :mem, addr: :addr, enable: :en
