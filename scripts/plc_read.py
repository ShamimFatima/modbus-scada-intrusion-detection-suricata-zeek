import sys
from pymodbus.client import ModbusTcpClient

host = sys.argv[1] if len(sys.argv) > 1 else "172.30.0.10"

client = ModbusTcpClient(host, port=5020)
assert client.connect(), "PLC connection failed"

coils = client.read_coils(0, 10, slave=1)
registers = client.read_holding_registers(0, 10, slave=1)

assert not coils.isError(), "Coil read failed"
assert not registers.isError(), "Register read failed"

print("COILS:", coils.bits[:10])
print("HOLDING REGISTERS:", registers.registers)

client.close()
