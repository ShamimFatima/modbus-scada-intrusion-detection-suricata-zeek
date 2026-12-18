#!/usr/bin/env bash
set -u
cd "$(dirname "$0")"

PASS=0
FAIL=0

check() {
  name="$1"
  shift
  if "$@"; then
    echo "[PASS] $name"
    PASS=$((PASS+1))
  else
    echo "[FAIL] $name"
    FAIL=$((FAIL+1))
  fi
}

check "PLC container running" bash -c 'sudo docker inspect -f "{{.State.Running}}" plc | grep -qx true'
check "PLC Modbus read" bash -c '.venv/bin/python scripts/plc_read.py 172.30.0.10 >/tmp/plc-validation.txt 2>&1'
check "HMI polling evidence" test -s hmi.log
check "Nmap reconnaissance evidence" test -s evidence/recon.txt
check "Attack script exists" test -s scripts/attack_write.py
check "Attack PCAP exists" test -s pcaps/attack.pcap
check "PCAP FC5 coil write" bash -c 'tshark -r pcaps/attack.pcap -d tcp.port==5020,mbtcp -Y "modbus.func_code == 5" -T fields -e modbus.func_code 2>/dev/null | grep -qx 5'
check "PCAP FC6 register write" bash -c 'tshark -r pcaps/attack.pcap -d tcp.port==5020,mbtcp -Y "modbus.func_code == 6" -T fields -e modbus.func_code 2>/dev/null | grep -qx 6'
check "Suricata FC5 alert" jq -e -s '([.[] | select(.event_type=="alert") | .alert.signature_id] | index(1000001)) != null' suricata/output/eve.json >/dev/null
check "Suricata FC6 alert" jq -e -s '([.[] | select(.event_type=="alert") | .alert.signature_id] | index(1000002)) != null' suricata/output/eve.json >/dev/null
check "Zeek Modbus log" test -s zeek-logs/modbus.log
check "Zeek register write" grep -q WRITE_SINGLE_REGISTER evidence/zeek-write-detections.txt
check "Zeek coil write" grep -q WRITE_SINGLE_COIL evidence/zeek-write-detections.txt
check "Conpot container running" bash -c 'sudo docker inspect -f "{{.State.Running}}" conpot | grep -qx true'
check "Conpot Modbus port reachable" bash -c 'sudo nmap -Pn -p 5020 172.30.0.20 2>/dev/null | grep -q "5020/tcp open"'

echo
echo "===== FINAL VALIDATION SUMMARY ====="
echo "PASSED: $PASS"
echo "FAILED: $FAIL"

if [ "$FAIL" -ne 0 ]; then
  exit 1
fi

echo "ALL VALIDATION CHECKS PASSED"
