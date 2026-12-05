# Evidence index (redacted copies)

Copies of the text evidence from `evidence-raw` (kept outside the repo). Naming: `pN-NN-<host>-<what>.<ext>`; the same name after the prefix in p4 and p6 is a before/after pair.

Unchanged files keep the original SHA-256. Changed files (last column non-empty) differ from the original on purpose; both hashes are listed. The hashes of the originals are the ones in the SHA-256 column.

Not copied to the repo (kept in `evidence-raw`): Nessus HTML/PDF reports, PingCastle HTML/XML, installers, VM files, helper scripts (the audited scripts live in `scripts/`), per-run activity logs, Kali network diagnostics, screenshots (added separately in `img/`).

| Phase | File | Bytes | SHA-256 original | SHA-256 this copy | Change |
|---|---|---|---|---|---|
| p0-baseline | p0-01-host-security-baseline.txt | 3886 | F96F8C5F23D588F4... | DA85621D5154DE5B... | Windows host username x17 |
| p0-baseline | p0-02-download-hashes.txt | 592 | 601794FB27AD716E... | same |  |
| p0-baseline | p0-03-virtualbox-version.txt | 15 | 2AC2B583314B9573... | same |  |
| p0-baseline | p0-04-labnet.txt | 270 | 84EF3370FC0A654A... | same |  |
| p0-baseline | p0-05-gitignore-check.txt | 134 | 8F54EF61B9BC0A9B... | same |  |
| p1-build | p1-01-dc01-vboxlog-nem.txt | 125 | BE753E36D47D1FB8... | same |  |
| p1-build | p1-02-dc01-netcheck.txt | 216 | 309F3B5772D1FE3E... | same |  |
| p1-build | p1-02-dc01-slmgr-dlv.txt | 1046 | E83FAD9A16BAC3C1... | 35EC0490566DE33B... | Activation ID x1; Extended PID x1; Installation ID x1; Partial Product Key x1 |
| p1-build | p1-02-ws01-slmgr-dlv.txt | 762 | B0D536A8DA5DC95B... | 2ACE2334EA7F2786... | Activation ID x1; Extended PID x1; Installation ID x1; Partial Product Key x1 |
| p1-build | p1-03-dc01-addomain.txt | 195 | E61C22755F2D97C3... | same |  |
| p1-build | p1-03-dc01-dcdiag-rerun.txt | 323 | FC1487AF157844B9... | same |  |
| p1-build | p1-03-dc01-dcdiag.txt | 611 | 2F1A61C91EB8432E... | same |  |
| p1-build | p1-03-dc01-dns-srv.txt | 490 | D88BCEF9B2CBA1ED... | same |  |
| p1-build | p1-03-dc01-domainrole.txt | 101 | 4C9B02E2E7E7A33A... | same |  |
| p1-build | p1-03-dc01-fsmo.txt | 302 | AC2E5A51A9A3337A... | same |  |
| p1-build | p1-03-dc01-promotion-times.txt | 182 | 5F0E75A5988E8C68... | same |  |
| p1-build | p1-04-dc01-dns-forwarders.txt | 173 | 76782428CF126BC7... | same |  |
| p1-build | p1-04-dc01-dns-resolve.txt | 2248 | 6DA1A33FAA5F8B1F... | same |  |
| p1-build | p1-04-dc01-dns-zones.txt | 585 | A8FEEDD88F299FA2... | same |  |
| p1-build | p1-04-dc01-user-count.txt | 7 | ADA9128CC125B299... | same |  |
| p1-build | p1-05-dc01-1.9b-console.txt | 1258 | 434A7B6999D023D1... | 9253AEA3D9ADDDB6... | converted UTF-16 to UTF-8 |
| p1-build | p1-05-dc01-auditpol.txt | 435 | F5CDB7091B48DF8D... | same |  |
| p1-build | p1-05-dc01-time.txt | 789 | A24062F776A7AC15... | same |  |
| p1-build | p1-06-dc01-ad-structure.txt | 95 | 2C8C9ED8756DB57D... | same |  |
| p1-build | p1-06-dc01-dhcp.txt | 805 | F44477271CCD42EE... | same |  |
| p1-build | p1-06-dc01-finance-share.txt | 654 | 990A748342CAADD3... | same |  |
| p1-build | p1-06-dc01-helpdesk-delegation.txt | 132 | D257E882524434A4... | same |  |
| p1-build | p1-06-dc01-lab-accounts.txt | 145 | F3EB2C4E27B8A91F... | same |  |
| p1-build | p1-06-dc01-recyclebin.txt | 372 | CD15B3514A061099... | same |  |
| p1-build | p1-07-dc01-leases.txt | 429 | 8FA7D763A9245FBA... | same |  |
| p1-build | p1-07-dc01-ws01-reservation.txt | 390 | A3460A660BC5C23D... | same |  |
| p1-build | p1-07-ws01-ipconfig.txt | 751 | C211B34A72066739... | same |  |
| p1-build | p1-07-ws01-secureboot-tpm.txt | 258 | C7568AA41B62930A... | same |  |
| p1-build | p1-08-ws01-join-proof-Administrator.txt | 2363 | 1E4445DBAA3F5F7D... | same |  |
| p1-build | p1-08-ws01-join-proof-mkhan.txt | 1059 | C7B51A1E79FEF6C8... | same |  |
| p1-build | p1-08-ws01-prejoin-ws01.txt | 2223 | 636637D191A994AF... | same |  |
| p2-monitoring | p2-01-siem01-patch-time-ufw.txt | 741 | 12CA597F55D3B249... | same |  |
| p2-monitoring | p2-01-splunk-ws01-events.txt | 481 | C8F733F9A78ED18D... | same |  |
| p2-monitoring | p2-01-uf-btool-dc01.txt | 6981 | 24BEAA11276B3C09... | same |  |
| p2-monitoring | p2-01-uf-btool-ws01.txt | 7720 | 9765EC008E741410... | same |  |
| p2-monitoring | p2-01-uf-forward-server-dc01.txt | 223 | C5D704E5D7520F3B... | same |  |
| p2-monitoring | p2-01-uf-forward-server-ws01.txt | 268 | 22B404D824B2BF8F... | same |  |
| p2-monitoring | p2-01-uf-msi-hash-dc01.txt | 137 | 6C7543A5B613AB82... | same |  |
| p2-monitoring | p2-01-uf-msi-hash-ws01.txt | 693 | 59DE47067C81AA21... | same |  |
| p2-monitoring | p2-02-splunk-install.txt | 1225 | 59C509A7E3302ABF... | same |  |
| p2-monitoring | p2-03-fieldsummary-4625.txt | 750 | 9BCC33E7D7266A50... | same |  |
| p2-monitoring | p2-03-splunk-addon-hash.txt | 333 | 2F01A388FB81F9A4... | same |  |
| p2-monitoring | p2-04-splunk-license-trial.txt | 485 | 7DA710525BCE019E... | same |  |
| p2-monitoring | p2-06-kali-id.txt | 411 | 81FEE317BB3BD992... | same |  |
| p2-monitoring | p2-07-kali-setup-proof.txt | 329 | 7165948FF1D48850... | same |  |
| p2-monitoring | p2-08-kali-state-check.txt | 2000 | 16FF99DC6FD01B4A... | same |  |
| p3-seeding | p3-01-dc01-password-policy.txt | 211 | C35603215D7C8A94... | same |  |
| p3-seeding | p3-01-ws01-local-account-policy.txt | 577 | 94F1BFF4C8B2A676... | same |  |
| p3-seeding | p3-03-dc01-smb1-config-after.txt | 117 | F8CC471BD6B59E86... | same |  |
| p3-seeding | p3-03-dc01-smb1-config-before.txt | 117 | 0F664E9A4442E21C... | same |  |
| p3-seeding | p3-03-dc01-smb1-feature-before.txt | 154 | D569416FFEE7E5EE... | same |  |
| p3-seeding | p3-03-dc01-smb1-feature.txt | 154 | 93A6459D6B75ED90... | same |  |
| p3-seeding | p3-03-kali-smb-protocols.txt | 637 | 20C5BD60C3F7B126... | same |  |
| p3-seeding | p3-04-dc01-public-share-acl.txt | 585 | 8F07195DA686DF69... | same |  |
| p3-seeding | p3-05-dc01-llmnr-netbios.txt | 243 | ED9D582EC53EDB0F... | same |  |
| p3-seeding | p3-05-kali-nmblookup.txt | 201 | 22B3086448788B8D... | same |  |
| p3-seeding | p3-05-ws01-llmnr-netbios.txt | 243 | 32669491D829C463... | same |  |
| p3-seeding | p3-06-dc01-laps-schema-absent.txt | 65 | 035B7BB1D44A035A... | same |  |
| p3-seeding | p3-07-dc01-domain-admins-before.txt | 57 | 0312E548C1F9B3D0... | same |  |
| p3-seeding | p3-07-dc01-domain-admins.txt | 73 | F6B97A2384989711... | same |  |
| p3-seeding | p3-08-kali-smb2-signing-ws01.txt | 591 | 672FD61E8D2B0361... | same |  |
| p3-seeding | p3-08-ws01-smb-signing-after-seed.txt | 171 | 2E9CAADADD18DF55... | same |  |
| p3-seeding | p3-08-ws01-smb-signing-default.txt | 171 | D9EC30DD498B8A71... | same |  |
| p3-seeding | p3-09-scan-prereqs.txt | 460 | F46D8E9F906DE979... | same |  |
| p3-seeding | p3-10-kali-verify-times.txt | 48 | FE8E6EDE31277A75... | same |  |
| p4-assessment | p4-01-all-nmap-pingsweep.gnmap | 348 | 57C5A5BB204DF2AA... | same |  |
| p4-assessment | p4-01-all-nmap-pingsweep.nmap | 630 | F3DE15A8049ACA5A... | same |  |
| p4-assessment | p4-01-all-nmap-pingsweep.xml | 1744 | 6482CD7936A5044C... | same |  |
| p4-assessment | p4-01b-dc01-ws01-ping-recheck.gnmap | 356 | 311A48FDA09F251F... | same |  |
| p4-assessment | p4-01b-dc01-ws01-ping-recheck.nmap | 550 | 22B1609ED578B41C... | same |  |
| p4-assessment | p4-01b-dc01-ws01-ping-recheck.xml | 1487 | 1D00F0B2317CFEF6... | same |  |
| p4-assessment | p4-02b-dc01-ws01-ports-recheck.gnmap | 695 | 738D1194CB3E9076... | same |  |
| p4-assessment | p4-02b-dc01-ws01-ports-recheck.nmap | 817 | 58CE5ADBA3B19B2B... | same |  |
| p4-assessment | p4-02b-dc01-ws01-ports-recheck.xml | 3393 | 63FCB0BA9C5C9BBA... | same |  |
| p4-assessment | p4-02c-dc01-ws01-nmap-tcp-full.gnmap | 2175 | 17BC1F93BC201A4E... | same |  |
| p4-assessment | p4-02c-dc01-ws01-nmap-tcp-full.nmap | 3865 | 90AE0C154F7E1930... | same |  |
| p4-assessment | p4-02c-dc01-ws01-nmap-tcp-full.xml | 13176 | 1B56F6A25B278528... | same |  |
| p4-assessment | p4-03-win-nmap-nse.gnmap | 937 | F48750AE06354FFD... | same |  |
| p4-assessment | p4-03-win-nmap-nse.nmap | 6372 | 02EBFC91D37A1E63... | same |  |
| p4-assessment | p4-03-win-nmap-nse.xml | 10210 | B4EDB54C6659F0D8... | same |  |
| p4-assessment | p4-03b-ws01-nmap-nse.gnmap | 568 | 6E93C939870FE959... | same |  |
| p4-assessment | p4-03b-ws01-nmap-nse.nmap | 827 | 38471099CE696785... | same |  |
| p4-assessment | p4-03b-ws01-nmap-nse.xml | 2814 | 5EA582BF066509E6... | same |  |
| p4-assessment | p4-04-win-nmap-udp-nbns-llmnr.gnmap | 579 | 2A31D084F2BF3C57... | same |  |
| p4-assessment | p4-04-win-nmap-udp-nbns-llmnr.nmap | 731 | 9A888CE1BBC73BA7... | same |  |
| p4-assessment | p4-04-win-nmap-udp-nbns-llmnr.xml | 2768 | 0ACD284E0087DF30... | same |  |
| p4-assessment | p4-05-10.10.10.10-5985-nc-GET.txt | 530 | 5F608BE537459260... | same |  |
| p4-assessment | p4-05-10.10.10.10-5985-nc-HEAD.txt | 215 | 6C2878B1C4618817... | same |  |
| p4-assessment | p4-05-10.10.10.10-5985-nc-OPTIONS.txt | 530 | 5F608BE537459260... | same |  |
| p4-assessment | p4-05-10.10.10.20-8000-nc-GET.txt | 645 | D0FF28719106C36E... | same |  |
| p4-assessment | p4-05-10.10.10.20-8000-nc-HEAD.txt | 320 | 7D9BF12346C178DF... | same |  |
| p4-assessment | p4-05-10.10.10.20-8000-nc-OPTIONS.txt | 645 | D0FF28719106C36E... | same |  |
| p4-assessment | p4-06-dc01-5985-headers.txt | 331 | 71809EA1814F44E4... | same |  |
| p4-assessment | p4-06-dc01-5985-wsman.txt | 0 | E3B0C44298FC1C14... | same |  |
| p4-assessment | p4-06-siem01-8000-headers.txt | 3065 | 49F276BEFFFC3386... | same |  |
| p4-assessment | p4-06-siem01-8000-robots.txt | 26 | 331EA9090DB0C9F6... | same |  |
| p4-assessment | p4-07-10.10.10.10-enum4linux.txt | 4513 | 1D8033447B97C37E... | same |  |
| p4-assessment | p4-07-10.10.10.101-enum4linux.txt | 1279 | 27A0E56B83B20579... | same |  |
| p4-assessment | p4-07-10.10.10.20-enum4linux.txt | 1070 | 00E035AC62AA4FFA... | same |  |
| p4-assessment | p4-07-10.10.10.50-enum4linux.txt | 1070 | 0CDBE03E3324D2E7... | same |  |
| p4-assessment | p4-08-10.10.10.10-e4lng-anon.json | 4166 | 1A1E9D2D8355B3E8... | same |  |
| p4-assessment | p4-08-10.10.10.10-e4lng-anon.txt | 5735 | 186F57E2B6A09C17... | same |  |
| p4-assessment | p4-08-10.10.10.101-e4lng-anon.json | 2806 | 0DB044E00558F751... | same |  |
| p4-assessment | p4-08-10.10.10.101-e4lng-anon.txt | 3392 | E61061EF8B0A946F... | same |  |
| p4-assessment | p4-08-10.10.10.20-e4lng-anon.json | 1391 | 8B47F382C553ABCA... | same |  |
| p4-assessment | p4-08-10.10.10.20-e4lng-anon.txt | 1205 | 1C5A5E10E1F152D9... | same |  |
| p4-assessment | p4-08-10.10.10.50-e4lng-anon.json | 1427 | 0ADBA3702F9CE6BF... | same |  |
| p4-assessment | p4-08-10.10.10.50-e4lng-anon.txt | 1241 | FAE9990614388B34... | same |  |
| p4-assessment | p4-09-dc01-e4lng-auth.json | 17070 | F019AF76278C65B3... | same |  |
| p4-assessment | p4-09-dc01-e4lng-auth.txt | 13328 | 3830C5DFD34AED28... | same |  |
| p4-assessment | p4-10-ws01-nbtstat-dc01.txt | 651 | CCBDFACF9541817D... | same |  |
| p4-assessment | p4-10-ws01-nbtstat-local.txt | 356 | F7A42A67C731FD18... | same |  |
| p4-assessment | p4-11-ws01-netview-dc01.txt | 406 | C87178A4B93397CD... | same |  |
| p4-assessment | p4-11-ws01-netview-domain.txt | 104 | 2218F46AE869D866... | same |  |
| p4-assessment | p4-12-dc01-nmblookup.txt | 420 | 89B91AB23CB60253... | same |  |
| p4-assessment | p4-12-ws01-nmblookup.txt | 201 | 6287AC1CCCEFA5D9... | same |  |
| p4-assessment | p4-17-cve-notes.md | 3201 | 07FF0D89262E4C6B... | same |  |
| p4-assessment | p4-18-pingcastle-console.txt | 1732 | 751A06B235D82499... | 9A9891548A8A71EA... | converted UTF-16 to UTF-8 |
| p4-assessment | p4-18-pingcastle-download.txt | 1875 | 1FB456978780485B... | same |  |
| p4-assessment | p4-19-dc01-audit-v1.1.0-superseded.csv | 2030 | B51DE002B8BC238C... | ECA44A8B1EC49392... | CIS placeholder label dropped (decision-log 7) x7 |
| p4-assessment | p4-19-dc01-audit-v1.1.0-superseded.md | 1623 | 5562BFEDCB27BF02... | FFFDC5E7A6811425... | CIS placeholder label dropped (decision-log 7) x7 |
| p4-assessment | p4-19-dc01-audit.csv | 2024 | 2731F59A9B8F28EF... | B6A1C6EE49459D16... | CIS placeholder label dropped (decision-log 7) x7 |
| p4-assessment | p4-19-dc01-audit.md | 1617 | 818C0AB86AE00B4E... | 22FEE5BC734BA939... | CIS placeholder label dropped (decision-log 7) x7 |
| p4-assessment | p4-19-ws01-audit.csv | 1855 | 6F57E989CA56ADDD... | C77D3B7573525DD4... | CIS placeholder label dropped (decision-log 7) x7 |
| p4-assessment | p4-19-ws01-audit.md | 1535 | F5AAA065D036596F... | BE667680A670CE0F... | CIS placeholder label dropped (decision-log 7) x7 |
| p4-assessment | p4-20-splunk-audit-script.csv | 73 | 49A53A30BE33D9C7... | same |  |
| p4-assessment | p4-20-splunk-burst.csv | 45 | 595C477B44B70143... | same |  |
| p4-assessment | p4-20-splunk-enum-anon.csv | 83 | F22A31C061D3E71C... | same |  |
| p4-assessment | p4-20-splunk-enum-auth.csv | 198 | 350A975008D3F42D... | same |  |
| p4-assessment | p4-20-splunk-nessus-n3.csv | 219 | 8E348E476B910155... | same |  |
| p4-assessment | p4-20-splunk-nessus-window.csv | 45 | 95DE7A120662CCBA... | same |  |
| p4-assessment | p4-20-splunk-pingcastle.csv | 141 | E1ACAC91DC224E82... | same |  |
| p4-assessment | p4-20-splunk-searches.md | 2348 | 2156C55F4130E4E4... | same |  |
| p4-assessment | p4-burst-ws01-20261201-141730-summary.txt | 445 | 4C0EC69C7AA58436... | same |  |
| p4-assessment | p4-burst-ws01-20261201-141730.csv | 552 | 86DD3B1457DC6202... | same |  |
| p4-assessment | p4-diag-enum-anon-dc01.txt | 2264 | BFAD2A7E02C096AA... | same |  |
| p5-hardening | p5-01-dc01-patch-before.txt | 723 | 70191A3148480914... | same |  |
| p5-hardening | p5-01-ws01-patch-after.txt | 891 | 3C1822E03A48B2B3... | same |  |
| p5-hardening | p5-01-ws01-patch-before.txt | 797 | F38F1E2BE998E889... | same |  |
| p5-hardening | p5-02-dc01-password-policy.txt | 779 | 98C3746A3DBCDD71... | same |  |
| p5-hardening | p5-03-dc01-smb1-audit-events.txt | 3967 | A625D4F23E4CBC98... | same |  |
| p5-hardening | p5-03-dc01-smb1-removed.txt | 622 | D1633387AE856C1A... | same |  |
| p5-hardening | p5-04-dc01-public-share-acl.txt | 617 | 28A6EAD095760C38... | same |  |
| p5-hardening | p5-05-ws01-gpresult.txt | 1747 | 971309AC6AEA28D4... | same |  |
| p5-hardening | p5-05-ws01-smb-signing.txt | 87 | A5C55CB16E0D649E... | same |  |
| p5-hardening | p5-06-dc01-netbios.txt | 58 | C0E609B2E8C8471C... | same |  |
| p5-hardening | p5-06-ws01-ipconfig-netbios.txt | 521 | C482155C6A5D7406... | same |  |
| p5-hardening | p5-07-dc01-admin-groups.txt | 347 | BD1FEA8A225BA7ED... | same |  |
| p5-hardening | p5-08-ws01-laps-status.txt | 1076 | B86E6302311A2AAD... | same |  |
| p5-hardening | p5-09-dc01-scan-prereqs.txt | 251 | D36ABABB3D7AD926... | same |  |
| p6-reassessment | p6-01-all-nmap-pingsweep.gnmap | 494 | 55FA17AF3B7CF285... | same |  |
| p6-reassessment | p6-01-all-nmap-pingsweep.nmap | 882 | 18822DD01D031938... | same |  |
| p6-reassessment | p6-01-all-nmap-pingsweep.xml | 2284 | 3C793E41C4C8674E... | same |  |
| p6-reassessment | p6-02-all-nmap-tcp-full.gnmap | 2358 | D1DEE23206B8EFE9... | same |  |
| p6-reassessment | p6-02-all-nmap-tcp-full.nmap | 4914 | E4691329CB338F1B... | same |  |
| p6-reassessment | p6-02-all-nmap-tcp-full.xml | 18760 | 76FE3532A3C6A10C... | same |  |
| p6-reassessment | p6-03-win-nmap-nse.gnmap | 903 | 1884A09D42643559... | same |  |
| p6-reassessment | p6-03-win-nmap-nse.nmap | 6208 | 42840DE37B7BA0EB... | same |  |
| p6-reassessment | p6-03-win-nmap-nse.xml | 9761 | 711C656F1D5C726A... | same |  |
| p6-reassessment | p6-04-win-nmap-udp-nbns-llmnr.gnmap | 611 | 372AAA7A5C1635AB... | same |  |
| p6-reassessment | p6-04-win-nmap-udp-nbns-llmnr.nmap | 754 | F87E546E57FB682B... | same |  |
| p6-reassessment | p6-04-win-nmap-udp-nbns-llmnr.xml | 2820 | D0F2655F5E515188... | same |  |
| p6-reassessment | p6-05-10.10.10.10-5985-nc-GET.txt | 530 | C8E21CACDF2FCCCD... | same |  |
| p6-reassessment | p6-05-10.10.10.10-5985-nc-HEAD.txt | 215 | 277A5FDCA27E0C25... | same |  |
| p6-reassessment | p6-05-10.10.10.10-5985-nc-OPTIONS.txt | 530 | C8E21CACDF2FCCCD... | same |  |
| p6-reassessment | p6-05-10.10.10.20-8000-nc-GET.txt | 645 | A9B6DC4DCE129144... | same |  |
| p6-reassessment | p6-05-10.10.10.20-8000-nc-HEAD.txt | 320 | 7054AA7309FA602A... | same |  |
| p6-reassessment | p6-05-10.10.10.20-8000-nc-OPTIONS.txt | 645 | A9B6DC4DCE129144... | same |  |
| p6-reassessment | p6-06-dc01-5985-headers.txt | 331 | 1C8DC62DE1CA4C05... | same |  |
| p6-reassessment | p6-06-dc01-5985-wsman.txt | 0 | E3B0C44298FC1C14... | same |  |
| p6-reassessment | p6-06-siem01-8000-headers.txt | 3065 | 30EE32F372CEE4BC... | same |  |
| p6-reassessment | p6-06-siem01-8000-robots.txt | 26 | 331EA9090DB0C9F6... | same |  |
| p6-reassessment | p6-07-10.10.10.10-enum4linux.txt | 3981 | 68A57A5BB9F9597D... | same |  |
| p6-reassessment | p6-07-10.10.10.101-enum4linux.txt | 1074 | 0D23A73840E00D5A... | same |  |
| p6-reassessment | p6-07-10.10.10.20-enum4linux.txt | 1070 | 3E87D3F79355B968... | same |  |
| p6-reassessment | p6-07-10.10.10.50-enum4linux.txt | 1070 | 09D07334295D2FC6... | same |  |
| p6-reassessment | p6-08-10.10.10.10-e4lng-anon.json | 3883 | E58CBD8C43B2C2E3... | same |  |
| p6-reassessment | p6-08-10.10.10.10-e4lng-anon.txt | 5037 | D3AAB108896DD9BF... | same |  |
| p6-reassessment | p6-08-10.10.10.101-e4lng-anon.json | 2937 | 91E7299BAD2F0F77... | same |  |
| p6-reassessment | p6-08-10.10.10.101-e4lng-anon.txt | 3168 | 2C9183490883337F... | same |  |
| p6-reassessment | p6-08-10.10.10.20-e4lng-anon.json | 1391 | AF787553F2DDE24D... | same |  |
| p6-reassessment | p6-08-10.10.10.20-e4lng-anon.txt | 1205 | 75BDA740B04E20DA... | same |  |
| p6-reassessment | p6-08-10.10.10.50-e4lng-anon.json | 1427 | 73490B3CDD193420... | same |  |
| p6-reassessment | p6-08-10.10.10.50-e4lng-anon.txt | 1241 | A807BB0C2E34ADC6... | same |  |
| p6-reassessment | p6-09-dc01-e4lng-auth-attempt1-FAILED-logon.json | 2821 | 3BEB6350301285B4... | same |  |
| p6-reassessment | p6-09-dc01-e4lng-auth-attempt1-FAILED-logon.txt | 3486 | 3CF9962A64457F4F... | same |  |
| p6-reassessment | p6-09-dc01-e4lng-auth.json | 17016 | A984BEFB90BBFFAB... | same |  |
| p6-reassessment | p6-09-dc01-e4lng-auth.txt | 12810 | D2DB6191D4C73622... | same |  |
| p6-reassessment | p6-10-ws01-nbtstat-dc01-attempt1-DC01-unreachable.txt | 80 | 32C2E68FF2628499... | same |  |
| p6-reassessment | p6-10-ws01-nbtstat-dc01.txt | 80 | 32C2E68FF2628499... | same |  |
| p6-reassessment | p6-10-ws01-nbtstat-local.txt | 82 | EB78600CDA58E987... | same |  |
| p6-reassessment | p6-11-ws01-netview-dc01-attempt1-DC01-unreachable.txt | 68 | A13792CDE232BEBB... | same |  |
| p6-reassessment | p6-11-ws01-netview-dc01.txt | 406 | C87178A4B93397CD... | same |  |
| p6-reassessment | p6-11-ws01-netview-diag-attempt1-DC01-unreachable.txt | 612 | 21AD9C3E70A32D94... | same |  |
| p6-reassessment | p6-11-ws01-netview-domain-attempt1-DC01-unreachable.txt | 37 | B44C505B721E93E2... | same |  |
| p6-reassessment | p6-11-ws01-netview-domain.txt | 37 | B44C505B721E93E2... | same |  |
| p6-reassessment | p6-12-dc01-nmblookup.txt | 60 | 4FD714401B82D93F... | same |  |
| p6-reassessment | p6-12-ws01-nmblookup.txt | 62 | 62F8135A69D7E2D0... | same |  |
| p6-reassessment | p6-15-svc-nessus-closed.txt | 467 | AD09C880F625CCB1... | same |  |
| p6-reassessment | p6-15-svc-nessus-open.txt | 638 | 140C6FF967F13FA5... | same |  |
| p6-reassessment | p6-17-cve-notes.md | 5147 | 1C74D3F7D37B7C04... | same |  |
| p6-reassessment | p6-18-pingcastle-console.txt | 1766 | E054573761D280E5... | same |  |
| p6-reassessment | p6-19-dc01-audit.csv | 1986 | 80F1B36AE0919C6F... | 3BA42BCE868A808F... | CIS placeholder label dropped (decision-log 7) x7 |
| p6-reassessment | p6-19-dc01-audit.md | 1584 | 8581548473F6B207... | 21BC0FF0881D5EAA... | CIS placeholder label dropped (decision-log 7) x7 |
| p6-reassessment | p6-19-ws01-audit.csv | 1815 | 2A7F4AC0A81EF934... | 1915C6C30E90239E... | CIS placeholder label dropped (decision-log 7) x7 |
| p6-reassessment | p6-19-ws01-audit.md | 1505 | 21C70FB966B27FD3... | 82F41D85D713A6CC... | CIS placeholder label dropped (decision-log 7) x7 |
| p6-reassessment | p6-20-splunk-audit-script.csv | 71 | 546EC05D164ECB99... | same |  |
| p6-reassessment | p6-20-splunk-burst.csv | 57 | 82C249D79B0CEA56... | same |  |
| p6-reassessment | p6-20-splunk-enum-anon.csv | 108 | 8B0670055C19C6D1... | same |  |
| p6-reassessment | p6-20-splunk-enum-auth-failed.csv | 45 | A8ADF22DD5F5DC27... | same |  |
| p6-reassessment | p6-20-splunk-enum-auth.csv | 59 | AD53118804D30788... | same |  |
| p6-reassessment | p6-20-splunk-liveness-nc-wget.csv | 26 | E717C15818C6FE35... | same |  |
| p6-reassessment | p6-20-splunk-liveness-nmap.csv | 30 | F2800DEF96B802F2... | same |  |
| p6-reassessment | p6-20-splunk-nc-wget.csv | 0 | E3B0C44298FC1C14... | same |  |
| p6-reassessment | p6-20-splunk-nessus-n3.csv | 220 | C20367D307C4E765... | same |  |
| p6-reassessment | p6-20-splunk-nessus-window-close.csv | 45 | FA06D6F842A597F5... | same |  |
| p6-reassessment | p6-20-splunk-nessus-window.csv | 45 | 95DE7A120662CCBA... | same |  |
| p6-reassessment | p6-20-splunk-nmap.csv | 0 | E3B0C44298FC1C14... | same |  |
| p6-reassessment | p6-20-splunk-pingcastle.csv | 83 | D1FF02861B984D43... | same |  |
| p6-reassessment | p6-21-dc01-ubr.txt | 13 | C9EFE06D249A4850... | same |  |
| p6-reassessment | p6-21-ws01-scan-prereqs.txt | 317 | 42669B3892FB783A... | same |  |
| p6-reassessment | p6-22-dc01-password-reset.txt | 257 | 44E3AD28B2F19CA5... | same |  |
| p6-reassessment | p6-23-after-snapshots.txt | 912 | 0B578EA6419C284E... | same |  |
| p6-reassessment | p6-burst-dc01-lockstate.txt | 186 | 12FA6C82B5B4036F... | same |  |
| p6-reassessment | p6-burst-ws01-20261201-233206-summary.txt | 452 | 4FE0B3F0AEFF4832... | same |  |
| p6-reassessment | p6-burst-ws01-20261201-233206.csv | 552 | DA1AEE78C3C09589... | same |  |
