# Audit p6 - DC01 (DomainController)

- Run: 2026-12-01 23:28:35 -08:00 by ECORP\adm-jchen (elevated: True)
- Script: Invoke-EcorpAudit.ps1 v1.1.1 (read-only)
- Result: **10 / 10 PASS**

| ID | Check | Expected | Actual | Result | Controls |
|---|---|---|---|---|---|
| H1 | SMBv1 server protocol disabled | EnableSMB1Protocol = False | EnableSMB1Protocol=False; SMB1Protocol feature=Disabled | PASS | NIST CM-7 |
| H2 | SMB server signing required | RequireSecuritySignature = True | RequireSecuritySignature=True; EnableSecuritySignature=True | PASS | NIST SC-8 |
| H3 | No share open to Everyone/Anonymous | None (NETLOGON/SYSVOL Read allowed) | Shares checked=4; open=none | PASS | NIST AC-3, AC-6 |
| H4 | LLMNR disabled by policy | EnableMulticast = 0 | EnableMulticast=0 | PASS | NIST CM-7 |
| H5 | NetBIOS over TCP/IP disabled (effective) | All adapters: Disabled | ipconfig=Disabled; WMI=TcpipNetbiosOptions=2 | PASS | NIST CM-7 |
| H6 | Windows LAPS in place | DC: schema extended \| WS: BackupDirectory=2 (AD) | Schema attribute msLAPS-PasswordExpirationTime present=True | PASS | NIST IA-5, AC-2 |
| D1 | Account lockout threshold set | 1..5 | lockoutThreshold=5 | PASS | NIST AC-7 |
| D2 | Minimum password length | >= 14 | minPwdLength=14 | PASS | NIST IA-5(1) |
| D3 | Domain Admins = approved only | Administrator + ^adm- | members=adm-jchen,Administrator; unapproved=none | PASS | NIST AC-6(5), AC-2 |
| D4 | Admin accounts in Protected Users | Every adm-* DA in Protected Users | adm accounts=1; not protected=none | PASS | NIST AC-6(5), IA-5 |
