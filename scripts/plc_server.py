import logging
from pymodbus.datastore import (
    ModbusSequentialDataBlock,
    ModbusSlaveContext,
    ModbusServerContext,
)
from pymodbus.server import StartTcpServer

logging.basicConfig(level=logging.INFO)

store = ModbusSlaveContext(
    di=ModbusSequentialDataBlock(0, [0] * 10),
    co=ModbusSequentialDataBlock(0, [1] + [0] * 9),
    hr=ModbusSequentialDataBlock(0, [42, 80] + [0] * 8),
    ir=ModbusSequentialDataBlock(0, [0] * 10),
    zero_mode=True
)

context = ModbusServerContext(slaves=store, single=True)

logging.info("PLC simulator starting on 0.0.0.0:5020")
StartTcpServer(context=context, address=("0.0.0.0", 5020))
