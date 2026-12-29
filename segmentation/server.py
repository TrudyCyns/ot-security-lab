#!/usr/bin/env python3
# segmentation/server.py — software Modbus TCP server, stands in for the ESP32
import asyncio
from pymodbus.datastore import (
    ModbusSequentialDataBlock, ModbusDeviceContext, ModbusServerContext,
)
from pymodbus.server import StartAsyncTcpServer

store = ModbusDeviceContext(
    co=ModbusSequentialDataBlock(1, [0] * 16),   # coils
    hr=ModbusSequentialDataBlock(1, [0] * 16),   # holding registers
)
try:
    context = ModbusServerContext(devices=store, single=True)
except TypeError:
    context = ModbusServerContext(slaves=store, single=True)

async def main():
    print("Modbus server listening on 10.10.0.20:502")
    await StartAsyncTcpServer(context=context, address=("10.10.0.20", 502))

asyncio.run(main())