# p4-20 Splunk searches (Phase 4 "before")

RULE: Splunk shows MST. Windows machines (DC01, WS01) run PST. Splunk time = Windows time + 1 hour = the Kali and Nessus times in activity-log.md.
Save per activity: p4-20-splunk-<activity>.csv (Export > CSV) and p4-20-splunk-<activity>.png (screenshot of the results).
Leave the time picker alone; earliest/latest inside the search override it.

| # | Activity (file name part) | Search (Splunk time) | Expect |
|---|---|---|---|
| 1 | burst | `index=wineventlog earliest="12/01/2026:15:16:30" latest="12/01/2026:15:19:47" (EventCode=4625 OR EventCode=4771 OR EventCode=4776 OR EventCode=4740) "lab.lockouttest" \| stats count by host, EventCode` | DONE: DC01 4625 x8, 4776 x8, no 4740 |
| 2 | enum-anon | `index=wineventlog earliest="12/01/2026:13:42:00" latest="12/01/2026:13:45:30" ("ANONYMOUS LOGON" OR "10.10.10.50") \| stats count by host, EventCode` | a few events (4624/4625 type 3, 5140 IPC$) |
| 3 | enum-auth | `index=wineventlog earliest="12/01/2026:13:46:30" latest="12/01/2026:14:23:00" "10.10.10.50" mkhan \| stats count by host, EventCode` | clear burst: 4624 type 3, 4768/4769, 4776, 5140 |
| 4 | pingcastle | `index=wineventlog earliest="12/01/2026:15:04:30" latest="12/01/2026:15:05:15" mkhan \| stats count by host, EventCode` | light (4624, 4768, 4769) |
| 5 | audit-script | `index=wineventlog earliest="12/01/2026:15:10:00" latest="12/01/2026:15:17:00" EventCode IN (4624,4672) \| stats count by host, EventCode` | light |
| 6a | nessus-n3 | `index=wineventlog earliest="12/01/2026:16:50:00" latest="12/01/2026:17:14:00" "svc-nessus" \| stats count by host, EventCode \| sort - count` | very noisy |
| 6b | nessus-window | `index=wineventlog earliest="12/01/2026:16:20:00" latest="12/01/2026:16:22:00" EventCode IN (4722,4728,4732) \| stats count by host, EventCode` | account enabled / group add (open 16:20:55 MST) |
| 7 | nmap | `index=wineventlog earliest="11/30/2026:00:35:00" latest="11/30/2026:05:00:00" "10.10.10.50" \| stats count by host, EventCode` | almost nothing |
| 8 | nc-wget | `index=wineventlog earliest="12/01/2026:13:41:00" latest="12/01/2026:13:42:15" "10.10.10.50" \| stats count by host, EventCode` | little or nothing |

Also: screenshot Activity > Triggered Alerts (A01 failed-auth burst alert should show the burst) as p4-20-splunk-triggered-alert.png.
