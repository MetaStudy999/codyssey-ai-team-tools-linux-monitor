# B4-1 제1장 실습. 미션 이해와 서버 운영 설계

> 상태: 실습 문서 작성 완료 · 실제 실행 NOT_VERIFIED. 예시·예상 출력과 관측 결과를 구분한다.

[제1장 교안](../chapters/01-mission-and-operations.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md) · [추적표](../evaluation/traceability.md)

**실습 목표:** 필수 제출물 두 가지와 8개 증거를 구분한다. SSH·방화벽·권한·관제·로그의 역할을 자신의 말로 설명한다. 목표 구성과 장애 시 확인 순서를 그림으로 설명한다.

**준비:** 저장소, Linux Bash, Git. 예상 소요 20~35분(학습자에 따라 다름). 시스템 설정·운영 서비스 변경 금지.

## 실습 1.1 — 저장소와 제출물 확인

**실행 위치:** 이미 받아 둔 미션 저장소의 최상위 폴더. 없다면 README의 빠른 시작을 먼저 읽는다. Bash 터미널에서 실행한다. sudo 및 시스템 변경은 하지 않는다.

```bash
pwd
git rev-parse --show-toplevel
git rev-parse --short HEAD
test -f docs/mission.md && echo "mission: present"
test -f docs/evaluation/criteria.md && echo "criteria: present"
test -f assets/agent-app.zip && echo "app archive: present"
```

- pwd는 현재 경로, git rev-parse는 저장소 위치와 현재 커밋을 표시한다.
- test -f는 파일 존재 여부를 확인한다. &&는 앞 명령이 성공할 때만 뒤 명령을 실행한다.
- 예상: 미션·평가·ZIP 존재 메시지가 각각 출력된다. 존재 확인은 압축 무결성이나 앱 실행 성공이 아니다.

## 실습 1.2 — 로그 기록의 의미 체험

**실행 위치:** 일반 계정의 Bash. 임시 폴더만 사용한다. 아래 값은 가상 입력이다. 실제 /var/log를 수정하지 않는다.

```bash
(
  work=$(mktemp -d) || exit 1
  trap 'rm -f -- "$work/sample.log"; rmdir -- "$work"' EXIT
  printf '%s\n' '[2026-01-01 10:00:00] PID:123 CPU:10% MEM:5% DISK_USED:30%' > "$work/sample.log"
  printf '%s\n' '[2026-01-01 10:01:00] PID:123 CPU:25% MEM:6% DISK_USED:30%' >> "$work/sample.log"
  cat "$work/sample.log"
  wc -l < "$work/sample.log"
)
```

- mktemp -d는 고유 임시 디렉터리를 만든다. 괄호는 별도 셸 범위이며 trap은 이 예제의 임시 파일만 정리한다.
- >는 새 파일을 만들거나 덮어쓰고, >>는 마지막에 추가한다. wc -l은 행 수를 센다.
- 예상: 가상 로그 두 줄 및 숫자 2. 두 번째 샘플의 CPU 25%는 20%를 초과한다. 경고는 수동 판정으로 연습한다. 실제 monitor.sh의 동작 증거로 제출하지 않는다.

## 실습 1.3 — 목표 설계 및 확인 순서

다음 표를 직접 채운다. 이 단계에서는 설정 명령을 실행하지 않는다.

| 가상 상태 | 예상 판정 |
|---|---|
| 프로세스 정상, 포트 정상, CPU 20% | 자원 CPU 초과 경고 없음 |
| 프로세스 정상, 포트 없음 | Health Check 실패, exit 1 |
| 프로세스/포트 정상, CPU 25% | WARNING, 수집 계속 |
| 프로세스/포트 정상, 방화벽 비활성 | WARNING, 수집 계속 |

8종 증거 목록에 필요한 확인 명령이나 화면을 계획한다. 실제 SSH, 방화벽, 계정, 앱 및 cron은 후속 장에서 격리 환경과 복구 접근을 확보한 뒤 구성한다.

### 오류 대응

- not a git repository: 현재 폴더를 확인하고 해당 저장소로 이동한다.
- ZIP 누락: 저장소의 assets 경로 및 현재 커밋을 확인한다. 다른 파일로 대체하지 않는다.
- 임시 폴더 생성 실패: 쓰기 가능한 일반 계정 환경을 확인한다. 관리자 권한으로 강제 실행하지 않는다.

## 실습 완료 체크리스트

- [ ] 공식 미션과 필수 결과물을 읽고 설명했다.
- [ ] 예제 실행 또는 관측을 직접 수행했다.
- [ ] 예상 결과와 실제 결과를 구분하여 기록했다.
- [ ] 관련 평가 질의에 답변하고 부족한 개념을 표시했다.

## 실제 수행 기록 (사용자 작성)

| 항목 | 값 |
|---|---|
| 날짜·시간 / 환경 / Git 커밋 | 미기록 |
| 실제 명령과 출력 | 미실행 |
| 예상과 일치 여부 | NOT_VERIFIED |
| 개인 이해도·재현 여부 | 미확인 |

가상 예제는 SIMULATED 또는 REFERENCE로 표시하고, 실제 미션 증거는 후속 장에서 확보한다.
