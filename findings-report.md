# Reconnaissance Findings Report

## Executive summary

A reconnaissance exercise was conducted from Kali Linux against Metasploitable 2 on an isolated VirtualBox Internal Network. Host discovery identified the scanner and target. A full TCP scan found 30 open TCP ports. The top-20 UDP scan confirmed UDP/53 (DNS) and UDP/137 (NetBIOS Name Service); UDP/68, UDP/69, and UDP/138 were inconclusive (`open|filtered`).

Enumeration identified anonymous FTP login, anonymous SMB share listing, SMB message signing disabled, legacy SSLv2 support reported by SMTP enumeration, a Telnet service, and an NFS export listing for `/`. The exercise ended at reconnaissance; no exploitation was performed.

## Scope

| Item | Finding |
|---|---|
| Start time | 2026-12-16 21:30:14 -0500 |
| Scanner | Kali Linux, `eth1` |
| Scanner IP | `192.168.56.104/24` |
| Target | Metasploitable 2, `192.168.56.103` |
| Network | VirtualBox Internal Network (`intnet`) |
| Subnet | `192.168.56.0/24` |

Kali's other interface (`eth0`) had `192.168.1.103/24`; the target of this assessment was `192.168.56.103`.

## Host discovery

Nmap host discovery identified two live hosts: `192.168.56.103` and `192.168.56.104`.

## TCP findings

The full TCP scan found 30 open ports:

```text
21, 22, 23, 25, 53, 80, 111, 139, 445, 512,
513, 514, 1099, 1524, 2049, 2121, 3306, 3632,
5432, 5900, 6000, 6667, 6697, 8009, 8180,
8787, 48132, 50715, 52212, 59605
```

| Port | Service | Observed version / result |
|---:|---|---|
| 21 | FTP | vsftpd 2.3.4; anonymous login accepted |
| 22 | SSH | OpenSSH 4.7p1 Debian 8ubuntu1 |
| 23 | Telnet | Linux telnetd |
| 25 | SMTP | Postfix; SSLv2 and legacy cipher support reported |
| 53 | DNS | ISC BIND 9.4.2 |
| 80 | HTTP | Apache 2.2.8 (Ubuntu), DAV/2 |
| 139 | SMB | Samba smbd 3.x–4.x |
| 445 | SMB | Samba 3.0.20-Debian |
| 3306 | MySQL | MySQL 5.0.51a-3ubuntu5 |

HTTP headers returned `HTTP/1.1 200 OK` and disclosed PHP 5.2.4-2ubuntu5.10.

## UDP findings

| Port | Service | State |
|---:|---|---|
| 53 | DNS | open |
| 68 | DHCP client | open\|filtered |
| 69 | TFTP | open\|filtered |
| 137 | NetBIOS Name Service | open |
| 138 | NetBIOS Datagram | open\|filtered |

UDP/53 was identified as ISC BIND 9.4.2. UDP/137 was identified as NetBIOS Name Service. The `open|filtered` states are inconclusive.

## Additional enumeration

- **HTTP:** `curl -I` returned `200 OK`; Apache 2.2.8 and PHP 5.2.4 were disclosed.
- **SMB:** Anonymous enumeration succeeded and listed `print$`, `tmp`, `opt`, `IPC$`, and `ADMIN$`.
- **SMB signing:** Nmap reported message signing disabled.
- **RPC:** Portmapper, status, NFS, NLOCKMGR, and mountd-related RPC services were listed.
- **NFS:** `showmount -e` reported `/` as an export (`/ *`). No mount was attempted.
- **Reverse DNS:** `NXDOMAIN`; no PTR record was found.

## Defensive observations

| Observation | Suggested defensive action |
|---|---|
| Anonymous FTP login | Disable anonymous access unless explicitly required; restrict service exposure |
| Anonymous SMB share listing | Restrict guest access and review share permissions |
| SMB signing disabled | Require SMB signing where supported and appropriate |
| Telnet exposed | Disable Telnet and use SSH |
| SSLv2/legacy SMTP ciphers reported | Disable obsolete protocols and cipher suites; configure supported TLS |
| Older service versions | Upgrade supported services and remove unnecessary services |
| NFS `/` export reported | Restrict exports to necessary paths and trusted clients; review permissions and root mapping |

These recommendations are based on lab observations. Actual risk depends on configuration, exposure, authentication, and permissions.

## Uncertain results and limitations

- Only the top 20 UDP ports were scanned.
- UDP/68, UDP/69, and UDP/138 were `open|filtered`, not confirmed open.
- Detailed service enumeration was limited to selected TCP ports.
- SMB share names were listed, but read/write access to each share was not tested.
- NFS exports were enumerated, but no mount or file access was attempted.
- Reverse DNS returned `NXDOMAIN`.
- Service banners and Nmap fingerprints may be incomplete or inaccurate.
- No exploitation or post-exploitation was performed.

## Conclusion

The playbook's reconnaissance activities were completed: host discovery, full TCP scanning, top-20 UDP scanning, selected service enumeration, and HTTP/SMB/RPC/NFS/reverse-DNS checks. The results were saved on the Kali VM and terminal evidence was captured. The project demonstrates a structured reconnaissance workflow and careful treatment of inconclusive results.

**End state:** Reconnaissance completed; exploitation was outside scope.
