#!/bin/sh
# base VM (Ubuntu Server 22.04.5 arm64) — 복제 원본에 한 번만 실행
sudo apt-get update
sudo apt-get install -y nginx nmap tcpdump tshark nftables netcat-openbsd openssh-server
sudo systemctl disable --now nginx            # 웹 서버는 DMZ에서만 켠다
sudo timedatectl set-timezone Asia/Seoul
sudo sh -c 'echo "network: {config: disabled}" > /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg'
sudo rm -f /etc/netplan/*.yaml                # IP는 VM마다 lab/netplan/*.yaml로 직접 설정
sudo poweroff
