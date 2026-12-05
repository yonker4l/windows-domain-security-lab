# Audit p4 - DC01 (DomainController)

- Run: 2026-12-01 14:10:53 -08:00 by ECORP\jchen (elevated: True)
- Script: Invoke-EcorpAudit.ps1 v1.1.0 (read-only)
- Result: **1 / 10 PASS**

| ID | Check | Expected | Actual | Result | Controls |
|---|---|---|---|---|---|
| H1 | SMBv1 server protocol disabled | EnableSMB1Protocol = False | EnableSMB1Protocol=True; SMB1Protocol feature=Enabled | FAIL | NIST CM-7 |
| H2 | SMB server signing required | RequireSecuritySignature = True | RequireSecuritySignature=True; EnableSecuritySignature=True | PASS | NIST SC-8 |
| H3 | No share open to Everyone/Anonymous | None (NETLOGON/SYSVOL Read allowed) | Shares checked=4; open=Public:Everyone:Full | FAIL | NIST AC-3, AC-6 |
| H4 | LLMNR disabled by policy | EnableMulticast = 0 | EnableMulticast=not set (LLMNR on by default) | FAIL | NIST CM-7 |
| H5 | NetBIOS over TCP/IP disabled (effective) | All adapters: Disabled | ipconfig=Enabled; WMI=TcpipNetbiosOptions=0 | FAIL | NIST CM-7 |
| H6 | Windows LAPS in place | DC: schema extended \| WS: BackupDirectory=2 (AD) | Schema attribute msLAPS-PasswordExpirationTime present=False | FAIL | NIST IA-5, AC-2 |
| D1 | Account lockout threshold set | 1..5 | lockoutThreshold=0 | FAIL | NIST AC-7 |
| D2 | Minimum password length | >= 14 | minPwdLength=7 | FAIL | NIST IA-5(1) |
| D3 | Domain Admins = approved only | Administrator + ^adm- | members=System.Object[]; unapproved=System.Object[] | FAIL | NIST AC-6(5), AC-2 |
| D4 | Admin accounts in Protected Users | Every adm-* DA in Protected Users | adm accounts=0; not protected=none | FAIL | NIST AC-6(5), IA-5 |
