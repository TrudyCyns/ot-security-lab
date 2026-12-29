#!/usr/bin/env python3
import sys
from pymodbus.client import ModbusTcpClient
c = ModbusTcpClient("10.10.0.20", port=502, timeout=3)
if not c.connect():
    print("CONNECT FAILED")
    sys.exit(1)
r = c.write_coil(0, True)
print("write error?", r.isError())
c.close()