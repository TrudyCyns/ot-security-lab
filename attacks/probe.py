from pymodbus.client import ModbusTcpClient

client = ModbusTcpClient('10.149.245.204', port=502)
client.connect()

result  = client.write_coil(0, False) # turn the coil on/off
print('error?', result.isError())

client.close()