#!/bin/sh
# 연결 확인 (각 줄의 실행 위치를 주석으로 표시)
# [ATK] 경로 A 허용 → 200
curl -s -o /dev/null -w '%{http_code}\n' http://10.10.10.20/
# [ATK] ATK→INT:22 는 허용 규칙이 없어 DROP → timed out
nc -vz -w 3 10.10.20.30 22
# [DMZ] 경로 B: 비밀번호 입력 후 INT hostname 출력
#   ssh labuser@10.10.20.30 hostname
# [FW] 최근 방화벽 로그 5줄
#   sudo journalctl -k --no-pager -o short-iso | grep FW- | tail -n 5
