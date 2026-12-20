#!/bin/sh
# [FW] tshark 분석 5종 (읽기 전용). FW_MAC 에는 자기 FW의 MAC을 넣는다:
#   ip link show enp0s1 | awk '/link\/ether/{print $2}'
PCAP=${PCAP:-$HOME/lab.pcap}
FW_MAC=${FW_MAC:?FW_MAC 환경변수에 FW의 MAC 주소를 넣으세요}

echo "== G-1 TCP 대화 목록"
tshark -r "$PCAP" -q -z conv,tcp

echo "== G-2 반출 방향(INT→ATK:8443)을 출발 MAC별로 합산 (이중 캡처 확인)"
tshark -r "$PCAP" -Y 'ip.src==10.10.20.30 && tcp.dstport==8443' -T fields -e eth.src -e frame.len 2>/dev/null \
  | awk '{n[$1]++; b[$1]+=$2} END{for(k in n) print k, n[k], b[k]}'

echo "== G-3 HTTP 요청"
tshark -r "$PCAP" -Y http.request -T fields -e frame.time -e ip.src -e http.request.uri -e http.user_agent 2>/dev/null

echo "== G-4 연결 시작(SYN) 목록 — FW가 다시 내보낸 복사본은 제외"
tshark -r "$PCAP" -Y "tcp.flags.syn==1 && tcp.flags.ack==0 && eth.src!=$FW_MAC" \
  -T fields -e frame.time -e ip.src -e ip.dst -e tcp.dstport 2>/dev/null

echo "== G-5 반출 페이로드 합계와 시작 바이트 (gzip이면 1f8b08)"
F="tcp.dstport==8443 && tcp.len>0 && eth.src!=$FW_MAC"
tshark -r "$PCAP" -Y "$F" -T fields -e tcp.len 2>/dev/null | awk '{s+=$1} END{print "payload", s}'
tshark -r "$PCAP" -Y "$F" -T fields -e tcp.payload 2>/dev/null | head -n 1 | cut -c1-16
