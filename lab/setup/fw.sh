#!/bin/sh
# FW: 포워딩 설정과 방화벽 규칙 적용 (이 저장소의 lab/fw 파일을 복사했다고 가정)
sudo cp 99-lab.conf /etc/sysctl.d/99-lab.conf && sudo sysctl --system | tail -n 3
sudo cp nftables.conf /etc/nftables.conf
sudo nft -c -f /etc/nftables.conf && sudo nft -f /etc/nftables.conf && sudo systemctl enable nftables
sudo nft list ruleset
