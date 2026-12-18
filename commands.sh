#!/usr/bin/env bash
# Run only against your own isolated lab or systems you are authorised to assess.
TARGET="192.168.56.103"
OUT="$HOME/metasploitable-recon"
mkdir -p "$OUT"
cd "$OUT" || exit 1
date -Is | tee started-at.txt

sudo nmap -sn 192.168.56.0/24 -oA host-discovery
sudo nmap -sS -sV --reason -oA initial "$TARGET"
sudo nmap -sS -p- -T3 --reason -oA all-tcp "$TARGET"
sudo nmap -sV -sC -p 21,22,23,25,80,139,445,3306 -oA services "$TARGET"
sudo nmap -sU --top-ports 20 -sV -oA udp "$TARGET"

curl -I --max-time 15 "http://$TARGET" 2>&1 | tee http-headers.txt
smbclient -L "//$TARGET" -N 2>&1 | tee smb-shares.txt
rpcinfo -p "$TARGET" 2>&1 | tee rpc-services.txt
showmount -e "$TARGET" 2>&1 | tee nfs-exports.txt
dig -x "$TARGET" | tee reverse-dns.txt
ls -lh *.txt
