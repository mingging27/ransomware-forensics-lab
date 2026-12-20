#!/bin/sh
# [DMZ] 단계 2 — 횡적 이동 (DMZ → INT SSH). 손으로 입력하는 단계라 순서만 적었다.
echo "S2 $(date -Is)"
id; hostname; ip -br a; ss -tn
# 1) 틀린 비밀번호 3번 → Permission denied
ssh -o StrictHostKeyChecking=accept-new labuser@10.10.20.30
# 2) 같은 명령으로 올바른 비밀번호 입력 → 로그인 성공
ssh -o StrictHostKeyChecking=accept-new labuser@10.10.20.30
# [INT 세션 안] hostname; who; ss -tn | grep ':22'; exit
# [INT 다른 터미널] 확인: sudo grep -E 'Failed|Accepted' /var/log/auth.log | tail -n 8
