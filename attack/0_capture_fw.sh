#!/bin/sh
# [FW] 단계 0 — 모든 구간의 패킷을 한 파일로 저장하고 누적 카운터를 0으로 맞춘다.
# -e: 이더넷 MAC까지 저장 (FW를 지나며 출발 MAC이 바뀌는 증거), ip: IPv4만
sudo nft -f /etc/nftables.conf
sudo tcpdump -i enp0s1 -nn -e -s0 -w ~/lab.pcap ip
