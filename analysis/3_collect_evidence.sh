#!/bin/sh
# [FW] 증거 정리와 해시 기록 → UTM 공유 폴더(VirtFS)로 Mac에 옮긴다.
sudo journalctl -k -o short-iso --no-pager | grep 'FW-' > ~/fw_fw-log.txt
sudo nft list ruleset > ~/fw_nft_ruleset.txt
ip -br a > ~/fw_ip.txt
sha256sum ~/lab.pcap ~/fw_*.txt | tee ~/SHA256SUMS.txt

sudo mkdir -p /mnt/share
sudo mount -t 9p -o trans=virtio,version=9p2000.L share /mnt/share
sudo cp ~/lab.pcap ~/fw_*.txt ~/SHA256SUMS.txt /mnt/share/ && ls -l /mnt/share && sha256sum /mnt/share/lab.pcap
# [Mac] cd ~/Desktop/lab_evidence && shasum -a 256 lab.pcap   → FW 값과 같아야 무결성 확인
