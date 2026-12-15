# B4-1 통합 설계 표준 및 함수 지도

기준: [공식 미션](../mission.md), [공식 평가 추적표](../evaluation/traceability.md).
아래는 기존 구현과 추가 보조 도구를 설명한다. 검증 기록은 실행 버전·환경별로 구분한다.

## 1. 시스템의 책임과 흐름

```mermaid
flowchart TD
    Client["실습 클라이언트"] --> FW["UFW: 20022 / 15034"]
    FW --> App["제공 Agent 앱"]
    Start["start-agent.sh: 비루트·키 경로 호환"] --> App
    Cron["agent-admin cron: 매분"] --> Monitor["monitor.sh"]
    Monitor --> Health["프로세스·리스닝 소유자 확인"]
    Health -->|실패| E1["exit 1 · 표본 추가 없음"]
    Health -->|정상| Measure["UFW 조회 및 CPU/MEM/DISK 수집"]
    Measure -->|측정 실패| E2["exit 2"]
    Measure -->|정상| Warn["임계값 초과 경고"]
    Warn --> Recheck["앱·포트 재확인"]
    Recheck -->|실패| E1
    Recheck -->|정상| Log["권한·잠금·10MB/10개 회전·누적"]
    Log -->|실패| E2
    Log -->|정상| OK["exit 0"]
    Check["check-config.sh (선택 사전 점검)"] -.-> Start
    Diag["선택 진단 실행"] -.-> Monitor
    Diag -.-> Journal["시스템 로그: b41-monitor"]
```

현재 기본 cron은 직접 monitor.sh를 실행한다. 점선은 사용자가 명시적으로 실행하는 별도 도구의 관계이며 기본 cron을 교체하지 않는다. 시스템 로그 전달은 환경의 logger 설정에 의존한다.

## 2. 저장소와 파일 책임

| 위치 | 책임 |
|---|---|
| [bin/monitor.sh](../../bin/monitor.sh) | 공식 관제 소스 및 실행 진입점. 기존 배포 경로를 유지한다. |
| [bin/start-agent.sh](../../bin/start-agent.sh) | 제공 앱 실행·키 파일 호환 |
| [bin/check-config.sh](../../bin/check-config.sh) | 공식 설정값과 환경 변수의 불일치 조회; 변경 없음 |
| [bin/run-monitor-diagnostics.sh](../../bin/run-monitor-diagnostics.sh) | 선택 실행: 경고·오류를 logger에 전달; 표본 형식과 종료 코드 보존 |
| [config/mission.env.example](../../config/mission.env.example) | 공개 가능한 설정 계약 예시; 비밀 저장 금지, 자동 로딩 아님 |
| [deploy/agent-admin.crontab](../../deploy/agent-admin.crontab) | 이전에 검증한 매분 자동 동작 일정 |
| [tests/monitor-test.sh](../../tests/monitor-test.sh) | 함수·경계·동시 기록·링크 검사 |
| [tests/improvement-test.sh](../../tests/improvement-test.sh) | 별도 점검·진단 도구의 정상/실패 분기 |
| [tests/monitor-live.sh](../../tests/monitor-live.sh) | 실제 제공 앱의 격리 연동 |
| [tests/monitor-vm.sh](../../tests/monitor-vm.sh) | 전용 VM 시스템 시험(운영 호스트 실행 금지) |
| [docs/operations.md](../operations.md) | 실행·상태 확인·문제 해결·복구 절차 |
| [backup](../../backup/) | 기존 자료·원본 보존. 제품 동작에 의존하지 않는다. |

기존 bin 파일을 src 등으로 옮기면 교안·배포 경로·시험·증거 링크에 영향이 크다. 이 규모에서는 파일 이동 대신 명료한 함수 분리와 책임 지도를 사용한다. 빈 폴더나 중복 소스를 만들지 않는다.

## 3. 함수 책임·입출력 표준

| 함수 | 목적 및 입력 | 결과/오류 | 평가 |
|---|---|---|---|
| fail_health | 오류 메시지 | stderr, 반환 1 | E05 |
| fail_measure | 오류 메시지 | stderr, 반환 2 | E05/E10 |
| app_path | uname CPU 구조, AGENT_HOME | 제공 바이너리 경로 또는 실패 | E04 |
| find_app_pids | 예상 실행 파일 경로 | 일치하는 PID 목록/조회 실패 | E05/E09 |
| find_listener_pid | ss 출력, 후보 PID | 정확한 IPv4 0.0.0.0:15034 소유 PID 또는 1 | E05/E09/E18 |
| firewall_state | sudo 읽기 전용 UFW 조회 | ACTIVE, INACTIVE, UNKNOWN | E02/E15 |
| cpu_sample | /proc/stat | 전체·유휴 누적 시간 또는 실패 | E10 |
| cpu_percent | 두 CPU 표본 | 1초 사이 사용률 또는 실패 | E10 |
| mem_percent | /proc/meminfo | (전체-사용가능)/전체×100 또는 실패 | E10 |
| disk_percent | df -P / | 루트 파티션 사용률 또는 실패 | E10/E19 |
| warn_if_over | 지표 이름, 값, 임계값 | 초과할 때만 경고 문자열 | E15 |
| append_log | 디렉터리, 한 줄, 선택 바이트 한도 | 잠금·권한 검사·회전·추가 성공 또는 실패 | E06/E08/E12/E16/E19 |
| main | 실제 Linux 계정·환경과 함수 결과 | 전체 순서 제어, 반환 0/1/2 | E05~E08 |
| check_config | 공식 환경 변수와 기본값 | 값 적합 0, 불일치 2 | 개선 KP04 |
| run_monitor | 내부 실행 스크립트 경로 | 경고/오류 전달 시도 및 원래 종료 코드 | 개선 KP06 |

수정 시 함수명·입력·출력·오류 조건·평가 ID를 짧은 주석이나 위 표에 유지한다. 실행부보다 주석이 더 복잡해지지 않게 한다.

## 4. 설계 원칙

| 방법론 | 적용 |
|---|---|
| 단일 책임(SRP)·관심사 분리(SoC) | 측정·정상 확인·경고·기록 함수의 역할을 구분 |
| 최소 권한(PoLP) | 일반 계정 실행, 키·로그 그룹 제한, 읽기 전용 UFW 조회 |
| 방어적 프로그래밍 | 입력과 경계·정상 동작 재확인, 잘못된 권한·링크 거부 |
| 관측 가능성(Observability) | 공식 표본 형식 유지, 선택 진단은 별도 시스템 로그 |
| 멱등성(Idempotency) | 설치·cron 작업은 기존 설정 조회 및 중복 방지 후 적용; 이번에 자동 설치하지 않음 |
| 추적성(Traceability) | [평가·코드·발표 지도](../evaluation/code-map.md)와 기존 시험 증거 연결 |

공식 관제의 고정 설정을 선택 확장 설정으로 바꾸지 않는다. 실제 운영에서 다른 포트 또는 경로가 필요하면 별도 설계 및 시험 후 적용한다.
