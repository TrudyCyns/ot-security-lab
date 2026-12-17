from pymodbus.client import ModbusTcpClient

client = ModbusTcpClient(
    "10.149.245.204",
    port=502,
    source_address=("10.149.245.250", 0),
)
client.connect()

print("Scanning coils 0-9:")
for addr in range(10):
    r = client.read_coils(addr, count=1)
    print(addr, "error" if r.isError() else r.bits[0])

print("Scanning holding registers 0-9:")
for addr in range(10):
    r = client.read_holding_registers(addr, count=1)
    print(addr, "error" if r.isError() else r.registers[0])

client.close()