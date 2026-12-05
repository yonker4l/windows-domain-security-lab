# Audit p6 - WS01 (Member)

- Run: 2026-12-01 23:26:36 -08:00 by ECORP\Administrator (elevated: True)
- Script: Invoke-EcorpAudit.ps1 v1.1.1 (read-only)
- Result: **6 / 6 PASS**

| ID | Check | Expected | Actual | Result | Controls |
|---|---|---|---|---|---|
| H1 | SMBv1 server protocol disabled | EnableSMB1Protocol = False | EnableSMB1Protocol=False; SMB1Protocol feature=Disabled | PASS | NIST CM-7 |
| H2 | SMB server signing required | RequireSecuritySignature = True | RequireSecuritySignature=True; EnableSecuritySignature=False | PASS | NIST SC-8 |
| H3 | No share open to Everyone/Anonymous | None (NETLOGON/SYSVOL Read allowed) | Shares checked=0; open=none | PASS | NIST AC-3, AC-6 |
| H4 | LLMNR disabled by policy | EnableMulticast = 0 | EnableMulticast=0 | PASS | NIST CM-7 |
| H5 | NetBIOS over TCP/IP disabled (effective) | All adapters: Disabled | ipconfig=Disabled; WMI=TcpipNetbiosOptions=0 | PASS | NIST CM-7 |
| H6 | Windows LAPS in place | DC: schema extended \| WS: BackupDirectory=2 (AD) | BackupDirectory=2; ManagedAccount=ws01 | PASS | NIST IA-5, AC-2 |
| D1 | Account lockout threshold set | 1..5 | Runs on DC01 only | N/A | NIST AC-7 |
| D2 | Minimum password length | >= 14 | Runs on DC01 only | N/A | NIST IA-5(1) |
| D3 | Domain Admins = approved only | Administrator + ^adm- | Runs on DC01 only | N/A | NIST AC-6(5), AC-2 |
| D4 | Admin accounts in Protected Users | Every adm-* DA in Protected Users | Runs on DC01 only | N/A | NIST AC-6(5), IA-5 |
