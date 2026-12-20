<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:200122,100:6f0000&height=190&section=header&text=Ransomware%20Intrusion%20Forensics%20Lab&fontSize=40&fontColor=ffffff&desc=%EC%B9%A8%ED%95%B4%20%ED%9D%90%EB%A6%84%EC%9D%84%20VM%204%EB%8C%80%EB%A1%9C%20%EC%9E%AC%ED%98%84%ED%95%98%EA%B3%A0%20%EB%84%A4%ED%8A%B8%EC%9B%8C%ED%81%AC%20%EC%A6%9D%EC%A0%81%EC%9C%BC%EB%A1%9C%20%EC%9E%AC%EA%B5%AC%EC%84%B1&descSize=17&descAlignY=72" width="100%"/>

**디지털포렌식 분석 (2026-2) 기말 과제: 2026년 1월 교원그룹 랜섬웨어 사고의 침해 흐름을 격리된 실습망에서 재현하고 포렌식 보고서로 정리**

<br/>

<img src="https://img.shields.io/badge/Ubuntu%2022.04-E95420?style=flat-square&logo=ubuntu&logoColor=white"/>
<img src="https://img.shields.io/badge/UTM%20(QEMU)-1C1C1C?style=flat-square"/>
<img src="https://img.shields.io/badge/nftables-555555?style=flat-square"/>
<img src="https://img.shields.io/badge/tcpdump%20·%20tshark-1679A7?style=flat-square"/>
<img src="https://img.shields.io/badge/Wireshark-1679A7?style=flat-square&logo=wireshark&logoColor=white"/>
<img src="https://img.shields.io/badge/nmap-4682B4?style=flat-square"/>

</div>

<br/>

## 📌 프로젝트 개요

| 항목 | 내용 |
| :-- | :-- |
| **과목** | 디지털포렌식 분석 (2026년 2학기, 개인 과제) |
| **기간** | 2026.12 (실습 12/4~12/5, 보고서 23쪽 제출) |
| **환경** | MacBook Air (Apple M4) · UTM 5.0.9 · Ubuntu Server 22.04.5 arm64 VM 4대 · Host Only 격리망 |
| **목표** | 보도 기사로 사건 흐름(외부 노출 서버 → 내부 이동 → 데이터 반출)을 정리하고, 같은 단계의 **네트워크 흔적**을 실습망에서 만든 뒤 pcap·방화벽·웹·인증 로그로 **타임라인을 재구성** |

> 실제 사건의 침투 취약점, 랜섬웨어 종류, 권한 상승 방법은 공개되지 않았어요. 그래서 실제 공격을 따라 한 것이 아니라 **일반적인 침해 단계의 네트워크 흔적**만 재현했어요. 웹셸은 명령을 실행하지 않는 **표식 텍스트 파일**로 바꿨고, 반출 데이터는 무작위 **더미 파일**이에요. 랜섬웨어 암호화와 협박 단계는 재현하지 않았어요.

<br/>

## 🗺️ 실습망 구성

```mermaid
flowchart LR
    ATK["🟥 ATK 공격자<br/>192.168.100.10<br/>nmap · curl · nc"]
    FW["⬛ FW 방화벽·라우터<br/>192.168.100.1 · 10.10.10.1 · 10.10.20.1<br/>nftables 기본 DROP · tcpdump"]
    DMZ["🟧 DMZ 외부 노출 웹 서버<br/>10.10.10.20<br/>nginx · cmd.jsp(표식 파일)"]
    INT["🟦 INT 내부 데이터 서버<br/>10.10.20.30<br/>sshd · 더미 데이터 20개"]

    ATK -- "A: TCP 80 허용" --> FW --> DMZ
    DMZ -- "B: TCP 22 허용" --> FW --> INT
    INT -- "C: TCP 8443 허용 (반출)" --> FW --> ATK
    ATK -. "ATK→INT:22 직접 접근 ✕ FW-DROP" .-> FW
```

- 가상 스위치 1개에 VM 4대(NIC 1개씩)를 연결하고, 대역만 나눈 뒤 **모든 대역 간 통신이 FW를 거치게** 했어요. 실제 사건의 '외부 노출 서버(DMZ) → 내부망' 구조를 단순화한 것이에요.
- FW는 허용 경로 A·B·C의 **새 연결마다 로그**(`FW-ALLOW-*`)를 남기고, 나머지는 `FW-DROP`으로 기록해요. 반출 경로에는 누적 카운터(`exfil-counter`)를 달았어요.

<br/>

## 🧨 재현한 침해 단계

| 단계 | 실제 사건 (보도 기준) | 실습에서 한 것 | 남는 증적 |
| :--: | :-- | :-- | :-- |
| 1. 침투 | 외부에 열린 서버를 거점으로 웹셸 확보 | ATK가 DMZ에 SYN 스캔, `LabScanner/1.0` UA로 `/`, `/admin`, `/uploads/cmd.jsp?cmd=whoami` 요청 | pcap SYN, nginx access.log, `FW-ALLOW-ATK-DMZ`, `FW-DROP` |
| 2. 횡적 이동 | 계열사 간 네트워크 이동 | DMZ → INT SSH, 비밀번호 3회 실패 후 성공 | auth.log `Failed`·`Accepted`, `FW-ALLOW-DMZ-INT` |
| 3. 유출 | 데이터 유출 정황, 협박 | INT 더미 데이터를 gzip으로 묶어 ATK TCP 8443으로 전송 | `FW-ALLOW-INT-ATK`, exfil-counter, pcap 페이로드, SHA-256 |

<br/>

## 🕒 재구성한 타임라인 (FW 시계 기준, 2026-12-05)

| # | 시각 | 출발 → 도착 | 행위 | 근거 증적 |
| :--: | :-- | :-- | :-- | :-- |
| 1 | 00:25:16 | ATK → DMZ :22·80·443·8080 | 포트 스캔, 80만 응답. 막힌 3개 포트는 1.1초 뒤 SYN 재전송 | pcap SYN, FW-DROP |
| 2 | 00:25:55 | ATK → DMZ :80 | `GET /` | nginx, pcap, FW-ALLOW-ATK-DMZ |
| 3 | 00:26:42 | ATK → DMZ :80 | `GET /admin` (404) | nginx, pcap, FW-ALLOW-ATK-DMZ |
| 4 | 00:27:25 | ATK → DMZ :80 | `GET /uploads/cmd.jsp?cmd=whoami` 웹셸 경로 접근 | nginx, pcap, FW-ALLOW-ATK-DMZ |
| 5 | 00:27:43 | ATK → INT :22 | 내부 서버 직접 접근 시도 → 차단 | FW-DROP, pcap SYN |
| 6 | 00:36:54 | DMZ → INT :22 | SSH 비밀번호 3회 실패 | auth.log, FW-ALLOW-DMZ-INT |
| 7 | 00:37:25 | DMZ → INT :22 | SSH 로그인 성공 = **횡적 이동** | auth.log, FW-ALLOW-DMZ-INT |
| 8 | 00:45:58 | INT → ATK :8443 | gzip 반출, 페이로드 1,028,806 B | FW-ALLOW-INT-ATK, exfil-counter, pcap, SHA-256 |

SSH는 암호화돼 pcap에는 세션 수·길이·시각만 남아서, 실패·성공 여부는 auth.log로 판단했어요. 송신 `data.tgz`와 수신 `received.tgz`의 SHA-256이 같아 데이터가 손실 없이 나갔음을 확인했어요.

<br/>

## 🔍 핵심 발견: 같은 유출을 세 가지로 읽으면

실제 사건에서는 유출량이 처음 **80GB로 발표됐다가 약 2GB로 정정**됐어요. 방화벽의 누적 통신량을 한 번의 유출량으로 착각한 오류였어요. 실습에서 같은 현상을 숫자로 확인했어요.

| 구분 | 실측값 | 의미 |
| :-- | :-- | :-- |
| 방화벽 exfil-counter | 52 패킷, 1,031,518 B | 방화벽이 한 번 센 값 (IP 헤더 포함) |
| pcap, INT 출발 MAC | 52 프레임, 1,032,246 B | FW로 들어올 때의 복사본 = 카운터 + 이더넷 헤더 14B × 52 |
| pcap, FW 출발 MAC | 715 프레임, 1,076,004 B | FW가 내보낼 때의 복사본 (MTU로 쪼개져 프레임 수 증가) |
| pcap 두 MAC 합계 | 767 프레임, 약 2,108 kB | 같은 반출을 두 번 캡처한 값 → 그대로 읽으면 **약 2배로 과대 산정** |
| **TCP 페이로드 합계** | **1,028,806 B** | `data.tgz` 크기와 정확히 일치 = **실제 반출량** |

FW의 NIC가 하나라 같은 패킷이 들어올 때와 나갈 때 두 번 캡처돼요. **누적 값은 세션 단위 값과 수신 쪽 파일 크기로 교차 검증해야 한다**는 것이 결론이에요.

<br/>

## 🧾 증거 무결성

- 캡처 종료 직후, 증거 정리 후, Mac으로 옮긴 사본의 `lab.pcap` SHA-256이 모두 같음을 확인했어요.
- tshark 분석은 읽기 전용으로 하고, 분석 전후 해시를 비교했어요.
- 방화벽 로그, 룰셋, IP 정보도 `SHA256SUMS.txt`로 함께 기록했어요.

<br/>

## 📁 구성

```
lab/
├── netplan/        # VM 4대의 고정 IP·정적 경로 (atk, fw, dmz, int)
├── fw/             # 포워딩 sysctl, nftables 규칙 (기본 DROP + 허용 경로 3개 + 로그·카운터)
└── setup/          # base VM 패키지, FW·DMZ·INT 준비, 연결 확인
attack/             # 단계 0~3: 캡처 시작, 정찰, 횡적 이동, 반출 (실행 위치를 주석으로 표시)
analysis/           # 캡처 종료·방화벽 증적, tshark 분석 5종(G-1~G-5), 증거 해시·이송
docs/sources.md     # 사건 조사에 쓴 기사 목록
```

스크립트는 보고서에 적은 절차를 그대로 옮긴 것이에요. 모든 명령은 **인터넷과 분리된 Host Only 실습망 안에서만** 실행해야 해요.

<br/>

## ⚠️ 한계

- 실제 사건의 침투 경로와 공격 도구가 공개되지 않아, 일반적인 침해 단계의 네트워크 흔적만 재현했어요.
- 캡처 지점이 단일 NIC 방화벽 한 곳이라 같은 패킷이 두 번 기록됐어요.
- VM 시계를 NTP로 맞추지 않아 DMZ 시계가 약 1초 어긋났고, 순서는 FW 시계 기준으로 맞췄어요.
- 네트워크 증적(pcap, 방화벽·웹·인증 로그) 위주로 수집했고 메모리·디스크 같은 호스트 아티팩트는 분석하지 않았어요.

<br/>

## 📝 참고

- 제출한 보고서에는 본인 시스템임을 증명하려고 hostname에 학번을 넣고 VM MAC 주소를 함께 기록했어요. 공개 저장소에서는 이 값들과 실습 계정 비밀번호, 실행 화면 캡처를 뺐어요.
- 보고서 작성과 실습 가이드 정리에 AI(Claude) 도움을 받았고, 실습 실행과 측정은 직접 했어요.
