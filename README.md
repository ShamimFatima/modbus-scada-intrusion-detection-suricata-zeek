# Modbus/SCADA Attack Simulation and Detection

A practical Industrial Control System (ICS) cybersecurity lab demonstrating Modbus/TCP attack simulation, packet capture, intrusion detection, protocol-aware threat hunting, and honeypot deployment.

## Architecture

| Component | Address | Purpose |
|---|---|---|
| PLC simulator | 172.30.0.10:5020 | Modbus/TCP device |
| HMI poller | scada-net | Normal PLC monitoring |
| Conpot honeypot | 172.30.0.20:5020 | Simulated ICS target |
| Suricata | Offline PCAP | Signature-based detection |
| Zeek | Offline PCAP | Modbus protocol analysis |

Docker network: `scada-net`  
Subnet: `172.30.0.0/24`

## Tasks Completed

1. Environment setup and security tool installation.
2. Modbus/TCP PLC simulator deployment.
3. HMI baseline polling.
4. Nmap reconnaissance.
5. Unauthorized Modbus coil and register write simulation.
6. Packet capture and Modbus function-code analysis.
7. Suricata IDS detection rules.
8. Zeek Modbus protocol analysis.
9. Conpot ICS honeypot deployment.
10. Evidence collection and validation.

## Suricata Detection Results

| SID | Detection |
|---|---|
| 1000001 | Modbus Write Single Coil (FC5) |
| 1000002 | Modbus Write Single Register (FC6) |
| 1000003 | Modbus Write Multiple Coils (FC15) |
| 1000004 | Modbus Write Multiple Registers (FC16) |
| 1000010 | Modbus Device Identification (FC43) |

Both FC5 and FC6 alerts were verified.

## Zeek Analysis Results

Zeek successfully identified:
- WRITE_SINGLE_COIL
- WRITE_SINGLE_REGISTER

## Evidence

- `pcaps/attack.pcap` — captured Modbus traffic.
- `suricata/rules/scada.rules` — custom detection signatures.
- `suricata/output/eve.json` — Suricata event records.
- `zeek-logs/modbus.log` — Zeek Modbus records.
- `evidence/` — reconnaissance, attack, detection, and honeypot evidence.
- `validate.sh` — final lab validation script.

## Validation

Run:

```bash
./validate.sh
```
