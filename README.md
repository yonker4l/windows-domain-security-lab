# windows-domain-security-lab

A small Windows Active Directory lab (fictional company E Corp, domain `evilcorp.internal`) that was assessed, hardened, and assessed again with the same tests, with Splunk watching both runs. Built for INFO 3171 System Security (KPU, Fall 2026); instructor: Benjamin Kwan.

## What it does

| Host | IP | Role |
|---|---|---|
| DC01 | 10.10.10.10 | Windows Server 2022 Eval: AD DS, DNS, DHCP, file shares |
| WS01 | 10.10.10.101 | Windows 11 Enterprise Eval, domain-joined |
| SIEM01 | 10.10.10.20 | Ubuntu 24.04, Splunk Enterprise (trial), forwarders on DC01 and WS01 |
| KALI01 | 10.10.10.50 | Kali 2026.3: Nmap, enum4linux(-ng), Nessus Essentials Plus |

1. Build the domain from a CSV roster (`scripts/build/`).
2. Seed seven weaknesses (W1 to W7: no lockout, SMBv1, open share, LLMNR/NetBIOS, no LAPS, user in Domain Admins, SMB signing off).
3. Assess: Nmap, enum4linux, Nessus (uncredentialed and credentialed), PingCastle, own audit script, a failed-logon burst.
4. Harden with GPO and PowerShell (`docs/hardening-change-log.md`).
5. Re-run the same tests and compare (`docs/before-after-data.md`).

Headline result: audit checks 1/10 to 10/10 on DC01 and 2/6 to 6/6 on WS01; PingCastle 85 to 75; the burst test now locks the account at 5 attempts and Splunk alerts on it. DC01 could not be patched (open finding).

## How to run

Requirements: VirtualBox 7.2, four VMs on a NAT network 10.10.10.0/24, Windows Server 2022 and Windows 11 evaluation ISOs, Splunk Enterprise and Universal Forwarder installers, Kali VirtualBox image. Installers and ISOs are not in this repo.

```powershell
# DC01, as a Domain Admin, after promoting the domain
.\scripts\build\New-EcorpOUs.ps1
.\scripts\build\New-EcorpUsers.ps1 -CsvPath .\data\users.csv     # prompts for a temporary password
.\scripts\build\New-EcorpLabAccounts.ps1

# DC01 or WS01, as an administrator: 10 pass/fail checks, CSV + MD output
.\scripts\audit\Invoke-EcorpAudit.ps1 -OutputPath .\out

# WS01: 8 wrong passwords against lab.lockouttest, 2 s apart
.\scripts\test\Invoke-FailedLogonBurst.ps1 -OutputPath .\out
```

Splunk: copy `configs/splunk/siem01/ecorp_searches/` to `$SPLUNK_HOME/etc/apps/` on SIEM01 and `configs/splunk/uf/ecorp_inputs/` to each forwarder. The app holds 12 saved searches and alert A01 (5+ failed authentications for one account in 5 minutes). The `ecorp_sysmon` input is included but Sysmon was not deployed.

Check parameter names with `Get-Help <script> -Full` before running; the scripts were run only in this lab.

## Repository map

| Path | Contents |
|---|---|
| `evidence/` | Redacted text evidence by phase; `evidence/README.md` lists SHA-256 of every original and copy |
| `img/` | Screenshots used in the report (cropped, redacted, highlighted) |
| `docs/decision-log.md` | Every decision: options, choice, reason |
| `docs/hardening-change-log.md` | Every Phase 5 change with NIST SP 800-53 control and rollback |
| `docs/before-after-data.md` | Comparison tables |
| `CHANGELOG.md` | Build log, including what broke |

## One design decision

**Same tests, same flags, before and after.** Every Phase 6 scan reused the Phase 4 command line and file name (only the `p4`/`p6` prefix changes), and every text output was hashed. That makes the comparison a file diff instead of a judgement call, and it is why DC01 was left unpatched rather than rebuilt: a rebuilt DC would no longer be the same system that was assessed.

## Limits

DC01 unpatched (UBR 587); no Sysmon; Kali renamed between phases; evaluation licences only. Details in the report and `CHANGELOG.md`.
