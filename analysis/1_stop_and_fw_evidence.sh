#!/bin/sh
# [FW] tcpdump를 Ctrl+C로 끈 뒤 실행 — 캡처 해시, 누적 카운터, 방화벽 로그
echo "E-1 $(date -Is)"; ls -l ~/lab.pcap; sha256sum ~/lab.pcap
sudo nft list chain inet labfw forward | grep exfil
sudo journalctl -k -o short-iso --no-pager | grep 'FW-' \
  | sed 's/MAC=[^ ]* //; s/LEN=.*PROTO/PROTO/' | cut -c1-200
