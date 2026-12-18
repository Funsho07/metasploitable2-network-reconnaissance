# Metasploitable 2 Network Reconnaissance

An authorised reconnaissance and service-enumeration lab using Kali Linux and Metasploitable 2 in an isolated Oracle VirtualBox Internal Network.

**Scope:** Reconnaissance and enumeration only. No exploitation or post-exploitation activity was performed.

## Lab environment

| Component | Finding |
|---|---|
| Scanner | Kali Linux |
| Scanner lab interface | `eth1` — `192.168.56.104/24` |
| Target | Metasploitable 2 — `192.168.56.103` |
| Virtual network | Internal Network (`intnet`) |
| Lab subnet | `192.168.56.0/24` |
| Exercise started | `2026-12-16 21:30:14 -0500` |

Kali also had a separate `eth0` address (`192.168.1.103/24`). The target scanned was `192.168.56.103`.

## Methodology

1. Nmap host discovery.
2. Initial TCP SYN/service-version scan.
3. Full TCP port scan.
4. Targeted service/version detection and default scripts.
5. Top-20 UDP scan.
6. HTTP, SMB, RPC, NFS, and reverse-DNS enumeration.

## Key findings

### Host discovery
Two live hosts were identified: `192.168.56.103` (Metasploitable 2) and `192.168.56.104` (Kali).

### TCP
The full TCP scan identified **30 open TCP ports**:

```text
21, 22, 23, 25, 53, 80, 111, 139, 445, 512,
513, 514, 1099, 1524, 2049, 2121, 3306, 3632,
5432, 5900, 6000, 6667, 6697, 8009, 8180,
8787, 48132, 50715, 52212, 59605
```

Selected service identifications:

| Port | Service | Observed identification |
|---:|---|---|
| 21/tcp | FTP | vsftpd 2.3.4; anonymous login accepted |
| 22/tcp | SSH | OpenSSH 4.7p1 Debian 8ubuntu1 |
| 23/tcp | Telnet | Linux telnetd |
| 25/tcp | SMTP | Postfix smtpd; SSLv2 and legacy ciphers reported |
| 53/tcp | DNS | ISC BIND 9.4.2 (initial scan) |
| 80/tcp | HTTP | Apache 2.2.8 (Ubuntu), DAV/2 |
| 139/tcp | SMB | Samba smbd 3.x–4.x |
| 445/tcp | SMB | Samba 3.0.20-Debian |
| 3306/tcp | MySQL | MySQL 5.0.51a-3ubuntu5 |

HTTP headers also disclosed PHP 5.2.4-2ubuntu5.10 and returned `HTTP/1.1 200 OK`.

### UDP
The top-20 UDP scan reported:

| Port | Service | State |
|---:|---|---|
| 53/udp | DNS | open |
| 68/udp | DHCP client | open\|filtered |
| 69/udp | TFTP | open\|filtered |
| 137/udp | NetBIOS Name Service | open |
| 138/udp | NetBIOS Datagram | open\|filtered |

UDP/53 was identified as ISC BIND 9.4.2. UDP/137 was identified as NetBIOS Name Service. `open|filtered` is inconclusive and is not counted as a confirmed open service.

### Service enumeration
- **HTTP:** `curl -I` returned `HTTP/1.1 200 OK`; headers disclosed Apache 2.2.8 and PHP 5.2.4.
- **SMB:** Anonymous enumeration succeeded. Shares listed: `print$`, `tmp`, `opt`, `IPC$`, and `ADMIN$`.
- **SMB security:** Nmap reported SMB message signing disabled.
- **RPC:** `rpcinfo -p` listed portmapper, status, NFS, NLOCKMGR, and mountd-related services.
- **NFS:** `showmount -e` reported `/` as an export (`/ *`).
- **Reverse DNS:** `dig -x` returned `NXDOMAIN`; no PTR record was found.

## Security observations

1. Anonymous FTP login was accepted.
2. Anonymous SMB share enumeration disclosed share names.
3. SMB message signing was reported as disabled.
4. SMTP enumeration reported SSLv2 support and legacy cipher suites.
5. Telnet was exposed.
6. Older service versions were identified, including Apache 2.2.8, OpenSSH 4.7p1, MySQL 5.0.51a, and Samba 3.0.20.
7. NFS enumeration reported `/` as an export.

These are observations in a deliberately vulnerable lab, not proof that each item is exploitable in every configuration. SMB share listing does not prove read/write access to each share; NFS enumeration was performed, but no mount or file access was attempted.

## Limitations

- Only the top 20 UDP ports were scanned, not all UDP ports.
- UDP/68, UDP/69, and UDP/138 were `open|filtered`, not confirmed open.
- Detailed service enumeration was performed only against selected TCP ports.
- No exploit validation, exploitation, credential attacks, or post-exploitation was performed.
- Nmap service fingerprints and banners may be incomplete or inaccurate.

## Reproduction

See [`commands.sh`](commands.sh) for the command sequence. Run it only against systems you own or are explicitly authorised to assess.

The raw Nmap outputs (`initial.*`, `all-tcp.*`, `services.*`, `udp.*`) and enumeration text files were saved on the Kali VM during the exercise. Copy those into a `results/` folder if you want the raw scan artifacts included in the GitHub repository.

## Disclaimer

This project was conducted in an isolated, deliberately vulnerable training environment for educational purposes. Do not scan systems or networks without explicit authorisation.
