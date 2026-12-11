# B4-1 제8장. CPU·메모리·디스크 측정과 임계값

> 교안 V1.0 · 공식 원문 기반. Bash 독립 시험 8/8 PASS.

[제7장](07-bash-health-check.md) · [공식 미션](../mission.md) · [실습](../labs/08-resource-metrics-and-thresholds.md)

## 학습 목표

- 핵심 기술 및 공식 평가 요구를 설명한다.
- 실제 근거와 예시를 구분하고 재현 결과를 기록한다.
- 안전한 격리 실습 및 후속 검증을 준비한다.

## 8.1 자원 사용률 개념과 측정 도구 선택

CPU(중앙처리장치, Central Processing Unit) 사용률은 일정 관측 구간의 실행 시간 비율이다. MEM(메모리)은 전체 메모리 중 즉시 사용 가능하지 않은 부분의 비율, DISK_USED는 루트 파일시스템의 공간 사용률로 정의한다. 이 장은 시스템 전체 지표를 대상으로 하며 4-2의 대상 프로세스 RSS와 다르다.

| 지표 | 선택 도구 | 이유 |
|---|---|---|
| CPU | /proc/stat 두 시점 | 누적 CPU 시간의 변화량으로 구간 사용률 계산 |
| MEM | /proc/meminfo | MemTotal, MemAvailable로 사용 가능한 메모리 반영 |
| DISK | df -P / | 루트 파일시스템만 조회, 일관된 출력 |

컨테이너에서는 /proc의 수치가 호스트 또는 게스트 기준일 수 있다. 자원 제한과 실제 측정 범위를 확인한다. Bash 자동화 및 표준 Linux 도구만 사용한다.

## 8.2 CPU/MEM/root partition 사용률 수집·파싱

CPU 누적 총량은 user, nice, system, idle, iowait, irq, softirq, steal의 합이다. guest/guest_nice는 이미 포함될 수 있으므로 다시 더하지 않는다. 두 번 읽은 값의 차이로 사용률 = 100 × (총량 차이 - idle 및 iowait 차이) / 총량 차이를 계산한다. iowait 포함은 예제의 정의이다. 카운터가 불일치하거나 차이가 0이면 실패로 기록한다.

MEM = 100 × (MemTotal - MemAvailable) / MemTotal. 디스크는 df -P /의 Use% 열에서 %를 제거한다. awk로 수치를 파싱하고 LC_ALL=C로 소수점 표기를 고정한다. CPU/MEM은 소수 둘째 자리로 표시·판정하고 디스크는 df가 표시한 정수값을 사용한다. 따라서 표시 정밀도보다 작은 차이는 구별하지 못할 수 있다.

제7장의 main이 정상일 때만 collect_resources를 실행하는 방식으로 연결한다. 잘못된 측정치를 0으로 대체하지 않는다. 로그 누적은 제9장이다.

## 8.3 CPU>20%, MEM>10%, DISK>80% 경고 및 경계 조건

| 측정값 | 기대 |
|---|---|
| CPU 20.00%, MEM 10.00%, DISK 80% | 경고 없음 |
| CPU 20.01%, MEM 10.01%, DISK 81% | 각 항목 WARNING, 종료하지 않음 |

공식 조건은 초과(>)이며 이상(>=)이 아니다. 경고 함수의 결과가 정상이라면 후속 로그 기록을 이어간다. 측정 실패는 잘못된 수치 기록을 피하기 위해 별도 오류로 분류한다. CPU/MEM/DISK를 고정된 레이블로 표시하는 것은 제9장의 지정 로그 형식과 연결하기 위한 것이다. 실제 앱과 운영 서비스는 이 장에서 변경하지 않는다.

## 평가 연결

[B4-1-E06](../evaluation/EVALUATION_GUIDE.md#b4-1-e06) · [B4-1-E10](../evaluation/EVALUATION_GUIDE.md#b4-1-e10) · [B4-1-E15](../evaluation/EVALUATION_GUIDE.md#b4-1-e15) · [B4-1-E17](../evaluation/EVALUATION_GUIDE.md#b4-1-e17)

[추적표](../evaluation/traceability.md) 원문 유지. 실제 사용자 환경·평가 증거 NOT_VERIFIED.

## 이해 확인

1. CPU 누적값 한 번만 읽으면 사용률인가? — 아니다. 시간 차이를 계산한다.
2. MEM과 RSS는 같은가? — 시스템 사용량과 프로세스 상주량으로 다르다.
3. 임계값과 같으면 경고인가? — 아니다. 초과만 경고다.

## 다음 장

제9장. 로그 누적 및 용량 관리.
