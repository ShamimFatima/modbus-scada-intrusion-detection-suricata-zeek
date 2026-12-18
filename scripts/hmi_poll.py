import time
import sys
from pymodbus.client import ModbusTcpClient

HOST = sys.argv[1] if len(sys.argv) > 1 else "172.30.0.10"

client = ModbusTcpClient(HOST, port=5020)

if not client.connect():
    sys.exit("HMI: cannot connect to PLC")

print(f"HMI polling {HOST}:5020")

try:
    while True:
        level = client.read_holding_registers(0, 1, slave=1)
        pump = client.read_coils(0, 1, slave=1)

        if level.isError() or pump.isError():
            raise RuntimeError("Modbus polling failed")

        print(f"tank_level={level.registers[0]} pump_on={pump.bits[0]}", flush=True)
        time.sleep(2)

except KeyboardInterrupt:
    pass
finally:
    client.close()
