# 미션 B4-1 최종 인수 점검 및 발표 준비

2026-12-16 기준의 인수 점검 기록. **2026-12-17 후속 확인:** [사용자 환경 최종 검증 및 평가 답변](../submission/final-report-user-environment-20261217.md)에서 필수 증거 8종, 직접 시험 48/48 및 남은 사용자 미검증 항목을 구분했다. 이미 확인한 설정·실습은 반복할 필요가 없으며 공식 평가와 설명 연습은 별도이다.

이하 2026-12-16 기준. [공식 요구사항](../mission.md) · [평가 원문](criteria.md) · [코드·교안·발표 지도](code-map.md).

## 1. 확인된 기술 증거

| 구분 | 결과 | 근거 |
|---|---|---|
| 이전 전용 Ubuntu VM | 필수 11/11 PASS | [VM 실측](../evidence/verification.md#전용-vm-시험-결과) |
| 공식 기능형 평가 | E01~E08 기존 8 PASS | [공식 문항 추적표](traceability.md) |
| 개선 코드 및 main 병합 후 GitHub 자동 시험 | 기존 8 + 신규 6 + 실제 journal 2 = 16 PASS | [CI #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49628682047) · [main CI #4](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49631987702) |
| 사용자 소유 VM 및 학습자 설명 | NOT_VERIFIED | [사용자 체크리스트](checklist.md) |

시험의 분모와 환경이 다르므로 결과를 합산하여 공식 평가 점수를 만들지 않는다.

## 2. 사용자가 한 번 직접 확인할 것

이미 준비된 승인 전용 실습 VM에서 진행한다. 일반 운영 서버나 macOS 호스트에서 아래 관제·권한 명령을 실행하지 않는다. 미설치 상태라면 [통합 운영 안내](../operations.md)를 참고하고 설정 변경 전에 별도 승인·백업·복구 콘솔을 확인한다.

### 2-1. 개발 버전과 현재 설치 상태 조회

저장소가 있는 VM 터미널에서 실행한다. 조회만 수행한다.

```bash
git status --short
git branch --show-current
git rev-parse HEAD
bash bin/check-config.sh
```

현재 변경이 있거나 [검증된 main 커밋](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/5982fab724bd5efa9c358655f85e775d3810d7fe)과 버전이 다르면 기존 작업을 보존하고 검토한다. 강제 초기화 금지. check-config.sh는 설정 계약만 조회한다.

### 2-2. 이미 실행 중인 서비스 상태 확인

```bash
id agent-admin
id agent-dev
id agent-test
stat -c '%U:%G %a %n' /srv/agent-app/bin/monitor.sh
sudo -n ss -4 -H -ltnp 'sport = :15034'
sudo -n crontab -u agent-admin -l
sudo -n -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
```

관제 소유자 agent-dev·그룹 agent-core·750, 앱 포트 15034, 매분 일정과 로그를 확인한다. 약 1~2분 뒤 새 기록을 확인하고 수동 실행과 자동 실행을 구별한다. 실패 시 기존 설정을 임의 수정하지 않는다.

### 2-3. 별도 진단 전달

선택 진단 도구는 운영 설치가 승인된 경우에만 [실행 절차](../operations.md#3-기본-관제와-선택-진단)에 따라 일반 계정으로 실행한다. 정상 표본이 추가될 수 있으므로 단순 조회가 아니다. GitHub의 실제 journal 검증 결과와 기존 VM 관제 시험 결과를 이미 대체 근거로 사용할 수 있다.

## 3. 발표 8분 리허설

기존 [10장 발표](../presentation/slides.md)와 [8분 대본](../presentation/script.md)을 변경하지 않는다. 발표 전 다음 다섯 가지를 말로 연결한다.

1. SSH 접속·방화벽·계정 권한을 왜 분리했는가?
2. 제공 앱 실행 파일과 포트 소유 프로세스 ID(PID)를 함께 확인하는 이유는?
3. CPU·메모리·디스크 측정과 경고 조건은 어떻게 동작하는가?
4. 정상 로그 누적, 회전, 매분 자동 실행이 어떤 순서로 이어지는가?
5. 이전 VM 시험, GitHub 자동 시험, 직접 수행의 차이는 무엇인가?

[공식 19문항 모의 평가](rehearsal.md), [핵심 답변](answers.md), [실제 시연·대체 기록](../presentation/demo.md)을 활용한다. 답변을 외우기보다 자신의 말로 설명한다.

## 4. 종료 조건

- 기술 개선 및 GitHub 자동 시험: 완료.
- 사용자가 직접 VM 조회 및 기능 재현을 기록하고 E09~E19 설명·시연을 수행한 경우에만 [학습자 체크리스트](checklist.md)를 갱신한다.
- 실제 키 값·토큰·비밀번호·개인 정보는 공유하지 않는다. 공식 채점은 평가기관 결과가 나왔을 때 별도 기록한다.
- main 기술 개선 병합과 해당 자동 검증은 완료했다. [제출 내역서](../submission/final-report.md)와 [발표·평가 점검](../submission/presentation-review.md)을 준비했다. 사용자 환경 변경·실제 제출 및 공식 평가는 별도 확인한다.
