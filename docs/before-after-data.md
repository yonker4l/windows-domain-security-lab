# Before / after comparison data (Phase 4 vs Phase 6)

Provenance: GENUINE for numbers read from the evidence files in `evidence/` (see Provenance at the end for what was carried over). Numbers and structure only; no conclusions. "Before" = Phase 4 (2026-12-01 daytime). "After" = Phase 6 (2026-12-01 night).

## T1. Audit script (Invoke-EcorpAudit, v1.1.1 produced both runs)
| Id | Check | DC01 before | DC01 after | WS01 before | WS01 after | Phase 5 row |
|---|---|---|---|---|---|---|
| H1 | SMBv1 disabled | FAIL | PASS | PASS | PASS | W2 |
| H2 | SMB signing required | PASS | PASS | FAIL | PASS | W7 |
| H3 | No share open to Everyone | FAIL | PASS | PASS | PASS | W3 |
| H4 | LLMNR disabled by policy | FAIL | PASS | FAIL | PASS | W4 |
| H5 | NetBIOS over TCP/IP disabled | FAIL | PASS | FAIL | PASS | W4 |
| H6 | Windows LAPS | FAIL (schema absent) | PASS (schema present) | FAIL (not configured) | PASS (BackupDirectory=2, ManagedAccount=ws01) | W5 |
| D1 | Lockout threshold 1..5 | FAIL (0) | PASS (5) | n/a | n/a | W1 |
| D2 | Min password length >= 14 | FAIL (7) | PASS (14) | n/a | n/a | policy |
| D3 | Domain Admins approved only | FAIL (jchen) | PASS (adm-jchen, Administrator) | n/a | n/a | W6 |
| D4 | Admins in Protected Users | FAIL (0 adm accounts) | PASS (1 adm account) | n/a | n/a | W6 |
| **PASS count** | | **1 / 10** | **10 / 10** | **2 / 6** | **6 / 6** | |

Caveats to state: the WS01 H2 "after" row shows RequireSecuritySignature=True with EnableSecuritySignature=False (PASS under the check as written). The runs used different accounts (before: DC01 jchen, WS01 local ws01; after: DC01 adm-jchen, WS01 ECORP\Administrator). Both are logged in CHANGELOG / decision-log.

## T2. Nessus credentialed scan N3 (plugin 19506 "Credentialed checks: yes")
| Host | Phase | Critical | High | Medium | Low | Info |
|---|---|---|---|---|---|---|
| DC01 (unpatched, UBR 587) | before | 25 | 49 | 5 | 1 | 242 |
| DC01 | after | 25 | 49 | 5 | 1 | 215 |
| WS01 (UBR 9457 to 9974) | before | 1 | 6 | 1 | 0 | 188 |
| WS01 | after | 0 | 4 | 0 | 0 | 175 |

Caveats: DC01 severity counts are identical because DC01 patching failed twice; this is a limitation, not a hardening result. The Hosts tab shows DC01 Medium = 6 in both phases while the reports list 5 (same offset both times, cause unverified).

### T2b. What changed in the N3 reports
| Plugin | Host | Before | After | Cause |
|---|---|---|---|---|
| 378497 KB5132061 Win 11 update | WS01 | High | gone | patched |
| 365472 KB5127648 Win 11 update | WS01 | Critical | gone | patched |
| 366093 .NET Framework (Oct 2026) | WS01 | High | gone | patched |
| 57608 SMB signing not required | WS01 | Medium | gone | W7 |
| 97086 / 96982 SMBv1 enabled | DC01 | Info | gone | W2 |
| 53513 LLMNR detection | DC01 | Info | gone | W4 |
| 166555 CVE-2013-3900 (EnableCertPaddingCheck) | DC01, WS01 | High | still open | not in Phase 5 |
| 346896 WebP extension (CVE-2026-70351) | WS01 | High | still open | Store app not updated |
| 366539 HEVC, 366090 Raw Image extensions | WS01 | High | still open | Store apps |
| 378500 KB5131090 Server update | DC01 | High | still open | DC01 unpatched |
| 171859 curl (CVE-2022-43552) | DC01 | Medium | still open | DC01 unpatched |
| 117885 Intermittent Authentication Failure | DC01, WS01 | not present | new (Info) | link to 84 WS01 4625 events unverified |

Note: p4-17 labels plugins 346896, 378500, 378497 "Critical"; both reports show High. Log in discrepancies, do not edit p4 files.

## T3. PingCastle 4.1.2.0
| Measure | Before | After |
|---|---|---|
| Global | 85 | 75 |
| Stale Objects | 50 | 40 |
| Privileged Accounts | 40 | 30 |
| Trusts | 0 | 0 |
| Anomalies | 85 | 75 |
| Rules gone | A-LAPS-Not-Installed 15, A-MinPwdLen 10, P-ProtectedUsers 10, S-SMB-v1 10 | |
| Rule new | | A-AdminSDHolder 15 (consistent with jchen adminCount=1 and no protected group, img/p6-35; not proven: adminCount not cleared, PingCastle not re-run) |
| Still open | P-Delegated 20, S-OldNtlm 15, A-BackupMetadata 15, A-AuditDC 10, A-DC-Coerce 10, A-DC-Spooler 10, P-SchemaAdmin 10, S-ADRegistration 10, S-AesNotEnabled 10, plus 5-point rules A-DCLdapSign, A-HardenedPaths, A-NotEnoughDC, S-DC-SubnetMissing | |

Note: PingCastle scores are risk points, lower is better. Each category is the sum of its rule points (capped at 100) and the global score is the highest category, so the global score here is the Anomalies score (85, then 75). Re-added from the rule lists on 2026-12-02: Stale 50/40, Privileged 40/30, Anomalies 85/75 all match the rule sums. State the 85 to 75 drop honestly: the score is still high and one rule is new.

## T4. Lockout burst test (8 attempts, 2 s apart, account lab.lockouttest, from WS01)
| Measure | Before (p4, run as ECORP\mkhan) | After (p6, run as ECORP\Administrator) |
|---|---|---|
| BadPwdCount after | 8 | 5 |
| LockedOut after | False | True |
| Window | 14:17:30 to 14:17:47 | 23:32:06 to 23:32:20 |
| Splunk DC01 4625 | 8 | 8 |
| Splunk DC01 4776 | 8 | 8 |
| Splunk DC01 4740 (lockout) | absent | 1 |

Caveat: after the lockout the remaining attempts still count as 4625 events, so the 8 failed logons appear in both runs; the difference is the 4740 event and LockedOut=True.

Alert A01 (`*/5 * * * *`, throttle 30 min per account), read from the Triggered Alerts screenshots (all times MST):
| Phase | Burst window (MST) | A01 triggered | Other A01 triggers in the list |
|---|---|---|---|
| p4 | 15:17:30 to 15:17:47 (14:17 PST on the VM clock) | 2026-12-01 15:20:01 | 16:10:00, 16:25:24, 16:40:10 (during the Nessus N3 window; see finding N-3) |
| p6 | 00:32:06 to 00:32:20 (23:32 PST) | 2026-12-02 00:35:17 | none new; list shows 5 alerts in total (the 4 from p4 plus this one) |

Sources: `p4-20-splunk-triggered-alert.png`, `p6-20-splunk-triggered-alert.png` (viewed directly). Both triggers fell within one 5-minute alert cycle after the burst.

## T5. Nmap (p4 vs p6, from .nmap files)
Sources: full TCP before = p4-02c (DC01, WS01), after = p6-02; scripted SMB scan before = p4-03 (DC01) and p4-03b (WS01), after = p6-03; UDP p4-04 / p6-04.
| Check | Before | After | Fix |
|---|---|---|---|
| DC01 smb-protocols | lists NT LM 0.12 (SMBv1) | SMBv1 absent (2.0.2 to 3.1.1) | W2 |
| DC01 smb-os-discovery | returns OS info | not returned | W2 |
| DC01 TCP 139 | open (p4-02c) | not open in p6-02, filtered in p6-03 | W4 |
| WS01 TCP 139 | open (p4-02c) | not open (p6-02) | W4 |
| Open TCP ports DC01 / WS01 | 22 / 7 | 20 / 5 | 139 gone on both; DC01 also one fewer dynamic RPC port |
| DC01 UDP 137 | open | open or filtered | W4 |
| WS01 smb2-security-mode | signing not required | enabled and required | W7 |
| UDP 5355 (LLMNR) | open or filtered | open or filtered | Nmap cannot tell; audit H4 proves the policy |
| Full TCP scan duration | 236 s (p4-02c, DC01 and WS01 only) | 6,868 s (p6-02, 4 hosts) | not comparable: different host counts; not a finding |
| New open ports | | none (DC01 dynamic RPC ports differ) | |

## T6. Detection (Splunk, event counts per activity window)
| Activity | Before | After | Reading |
|---|---|---|---|
| Nmap scan | no p4 export (screenshots p4-20-splunk-nmap*.png) | 0 rows in p6-20-splunk-nmap.csv; liveness check DC01 1,344 / WS01 228 events | Scan left no Windows event naming Kali (N-2 stays). The liveness check proves Splunk was ingesting |
| nc / wget | screenshots only | 0 rows; liveness check present | same |
| enum4linux anon | DC01 4624 28, 4625 2, 5140 25; WS01 4624 4, 4625 1 | DC01 4624 27, 4625 2, 4634 27, 5140 25; WS01 4624 4, 4625 1, 4634 4 | Same detection. P6 query also counts 4634 |
| enum4linux auth (mkhan) | DC01 4624 mkhan 36, 5140 mkhan 48, 5145 2 | DC01 4624 18, 5140 24, 5145 1 | Half the events (the p6 run was one rerun; attempt 1 failed with an empty password). Account column absent in p6 query |
| Nessus N3 (WS01) | 4625: none | 4625: 84 | New failed logons; link to plugin 117885 unverified |
| Nessus N3 (DC01) 4776 | 3,309 | 3,135 | |
| Audit script | DC01 4624 55 / 4672 34; WS01 4624 23 / 4672 19 | DC01 4624 31 / 4672 28; WS01 4624 2 / 4672 2 | Counts differ because the run account and window differ |
| Nessus window (service account) | DC01 4722 1, 4732 1 | DC01 4722 1, 4732 1 | svc-nessus enable and group add detected both times |

## Provenance
- Read directly from files this session: p4/p6-19 audit CSVs (DC01, WS01), burst summaries, p6-20 and p4-20 Splunk CSVs, p4-17 and p6-17 CVE notes, report-skeleton PingCastle and Nmap data.
- Carried over, not re-read: PingCastle scores and Nmap rows (from report-skeleton, which says they were read from the XML and .nmap files), Nessus counts (from p6-17).
- Viewed directly: the two Triggered Alerts screenshots. Not available as CSV: p4 Splunk exports for nmap, nc-wget and triggered alert (screenshots only).
- Open: the p4 A01 trigger times 16:10, 16:25, 16:40 are attributed to Nessus N3 from the existing N-3 finding; not re-checked here.
