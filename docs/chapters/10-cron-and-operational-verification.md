# B4-1 제10장. cron 자동 실행과 운영 검증

> 교안 V1.0 · 공식 원문 4.4~4.5. 통합 모의 분기 6/6 PASS. 실제 cron, 앱 및 사용자 VM NOT_VERIFIED.

[제9장](09-log-append-and-rotation.md) · [미션 원문](../mission.md) · [실습](../labs/10-cron-and-operational-verification.md)

## 학습 목표

- 실행 계정·경로·환경과 cron의 매분 실행 원리를 이해한다.
- 제7~9장의 상태 확인, 자원 수집, 로그를 하나의 monitor.sh로 연결한다.
- 자동 로그 증가와 실패 시 복구를 실제 증거로 설명한다.

## 10.1 cron/crontab·실행 계정·환경 변수

cron은 예약 시간마다 명령을 실행하는 Linux 서비스다. crontab은 계정별 일정표다. 공식 조건은 agent-admin의 crontab에서 monitor.sh를 매분 실행하는 것이다.

| 필드 | 값 | 뜻 |
|---|---|---|
| 분 | * | 매분 |
| 시 | * | 매시간 |
| 일 | * | 매일 |
| 월 | * | 매월 |
| 요일 | * | 모든 요일 |

cron은 로그인 셸과 환경이 다를 수 있다. 절대경로 및 APP_PATH/FIREWALL을 명시한다. PATH에 필요한 도구가 없거나 sudo -n이 권한 거부하면 확인 불가로 기록한다. 권한 확대는 하지 않는다. cron 서비스가 활성인 전용 VM에서만 설정한다.

## 10.2 agent-admin 매분 실행 등록 및 경로 확인

제7장 모듈을 health.sh라는 이름으로 복사해 보존하고, 제8장 resources.sh, 제9장 log_writer.sh를 연결하는 진입점 monitor.sh를 작성한다. 모두 Bash이다.

```mermaid
flowchart TD
 A[cron: agent-admin 매분] --> B[monitor.sh]
 B --> C[health.sh]
 C -->|정상| D[resources.sh]
 D --> E[log_writer.sh]
 E --> F[monitor.log]
 C -->|프로세스/포트 실패| G[exit 1]
```

공식 경로 $AGENT_HOME/bin/monitor.sh, agent-dev:agent-core, 750을 적용한다. 보조 파일도 동일 그룹의 읽기 가능 권한을 부여한다. 제5장 상위 디렉터리 권한과 제6장 앱 실제 이름을 먼저 확인한다. 기존 계정 일정표는 보존하고 새 줄만 추가한다. crontab -r 또는 전체 덮어쓰기는 사용하지 않는다.

## 10.3 1~2분 내 자동 로그 증가 검증

등록 전 로그의 마지막 시각·inode·행 수를 기록한다. 공식 요구대로 1~2분 내 자동 생성된 기록을 확인한다. 수동 실행 결과와 자동 실행 결과를 구분한다. 회전이 일어나면 현재 파일 행 수가 줄어들 수 있으므로 보관 파일과 시각을 함께 대조한다. 실제 cron 서비스 로그의 실행 시각도 확인한다.

## 10.4 정상/비정상 시나리오 및 복구

프로세스/포트 실패 시 기록하지 않고 exit 1, 방화벽 비활성 또는 확인 불가·자원 초과는 경고 후 수집 계속이다. 수집 실패와 기록 실패는 이 예제에서 exit 1로 처리한다. 임의 0값을 쓰지 않는다. 앱 정지는 제6장 본인 앱의 Ctrl+C 절차만 이용한다. 실제 cron 실행 시간, 중복 등록, 권한, 환경, 파일 증가를 점검한다. 종료할 때 추가한 한 줄만 제거하고 이전 모듈은 사전 백업에서 승인된 절차로 복구한다. 제11장 통계는 선택 과제다.

## 평가 연결

[B4-1-E05](../evaluation/EVALUATION_GUIDE.md#b4-1-e05) · [B4-1-E07](../evaluation/EVALUATION_GUIDE.md#b4-1-e07) · [B4-1-E11](../evaluation/EVALUATION_GUIDE.md#b4-1-e11). [추적표](../evaluation/traceability.md) 유지. 실제 cron 증거와 권한은 미검증.

## 이해 확인

1. cron의 다섯 *는? — 매분 실행.
2. 왜 절대경로인가? — cron의 작업 위치와 PATH가 로그인 셸과 다를 수 있다.
3. 행 수가 감소하면 실패인가? — 회전 여부와 기록 시각을 함께 확인한다.

## 다음 장

제11장. 선택 과제: 통계 및 시간 기반 로그 보존.
