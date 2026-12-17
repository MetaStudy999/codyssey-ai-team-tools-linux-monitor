# B4-1 요구사항·평가·검증 추적표

[평가 문항별 함수·학습 장·발표 연결 지도](code-map.md) · [개선 도구의 별도 시험 기록](../evidence/improvement-verification.md). 기존 19개 문항 및 과거 시험 상태는 변경하지 않는다.

[공식 요구사항](../mission.md) · [공식 평가 원문](criteria.md). 내부 ID이며 공식 배점이 아니다. 요구사항은 원문 절 단위로 묶었으며 세부 조건은 원문을 우선한다. 표의 PASS는 [직전 격리 시험](../progress.md#시험-명령과-실제-결과)과 [후속 전용 VM 시험](../evidence/verification.md#전용-vm-시험-결과)에 한정한다. 2026-12-17 사용자 환경의 직접 관측은 [최신 보고서의 공식 평가 19문항별 증거](../submission/final-report-user-environment-20261217.md#4-공식-평가-19문항별-증거-및-설명)에 별도 연결한다. 아래 표의 기존 시험 상태는 보존하며, 사용자 미실행 실패 분기와 학습자 설명·시연 및 공식 채점은 NOT_VERIFIED다. 기술 자료 상태는 준비한 문서의 상태를 뜻한다. 기존 [보관 코드](../../backup/scripts/monitor.sh)와 현행 [실행 코드](../../bin/monitor.sh)를 보존한다.

## 필수 요구사항 및 시험 계획

| REQ-ID | 원문 절 | 요구사항 | TEST-ID / 계획 | 코드·증거 | 상태 |
|---|---|---|---|---|---|
| B4-1-R01 | 2 | 수행 내역서·증거 8종·monitor.sh 소스 제출 | B4-1-T01: 문서와 실습 증거 확인 | [요구사항 수행 내역과 증거 8종](../evidence/verification.md#공식-증거-8종과-소스) · [실행 코드](../../bin/monitor.sh) | PASS (전용 VM 산출물) |
| B4-1-R02 | 4.1.1 | SSH 20022, Root 원격 차단 | B4-1-T02: sshd 설정·리스닝·접속 검증 | [실제 SSH 리슨·접속](../evidence/verification.md#ssh-20022-및-root-접속-차단) | PASS (전용 VM) |
| B4-1-R03 | 4.1.2 | UFW/firewalld 활성화, TCP 20022/15034만 허용 | B4-1-T03: 방화벽 규칙·접속 확인 | [UFW 활성·두 포트 허용·제3포트 차단](../evidence/verification.md#ufw-허용차단) | PASS (전용 VM) |
| B4-1-R04 | 4.2 | 계정/그룹/디렉토리·ACL 최소 권한 | B4-1-T04: id·ls·getfacl·허용/차단 검증 | [역할별 실제 읽기·쓰기 허용과 차단](../evidence/verification.md#계정권한-및-앱-부트) | PASS (전용 VM) |
| B4-1-R05 | 4.3 | 일반 계정·환경 변수·키 파일·Boot 5단계·15034 | B4-1-T05: 부트 로그·포트 확인 | [공식 파일 경로로 실행](evidence.md#b4-1-e04). 제공 x86 바이너리의 직접 실행 불일치는 [호환 실행 스크립트](../../bin/start-agent.sh)로 처리 | PASS (전용 VM, 실행 스크립트 경유) |
| B4-1-R06 | 4.4.1 | monitor.sh 경로·소유자·그룹·750·cron 실행자 | B4-1-T06: stat 및 계정별 실행 확인 | [실제 소유권·실행 권한](../evidence/verification.md#계정권한-및-앱-부트) · [cron 실행 계정](../evidence/verification.md#매분-cron과-관제-로그) | PASS (전용 VM) |
| B4-1-R07 | 4.4.2 | 프로세스/포트 Health Check, 비정상 exit 1 | B4-1-T07: 각 실패 조건·종료 코드 확인 | [정상과 각각의 실패](evidence.md#b4-1-e05) | PASS (격리 실제 실행) |
| B4-1-R08 | 4.4.3~4.4.5 | 방화벽 상태·CPU/MEM/DISK 수집 및 20/10/80 초과 경고 | B4-1-T08: 정상·경계·경고에도 계속 실행 확인 | [실제 UFW 활성·비활성 및 세 자원 초과 경고](../evidence/verification.md#관제-출력과-자원-경고) · [직전 모의 경계 시험](evidence.md#b4-1-e15) | PASS (전용 VM 및 별도 경계 시험) |
| B4-1-R09 | 4.4.6~4.4.7 | 로그 포맷·10MB/10개 유지 | B4-1-T09: 누적 기록 및 회전 확인 | [실제 로그](evidence.md#b4-1-e06) · [10 MB 회전 시험](evidence.md#b4-1-e08) | PASS (격리 실제 파일) |
| B4-1-R10 | 4.5 | agent-admin 매분 cron·1~2분 내 로그 증가 | B4-1-T10: crontab 및 시간대별 로그 비교 | [실제 cron 실행과 17초 뒤 로그 2→3줄](../evidence/verification.md#매분-cron과-관제-로그) | PASS (전용 VM) |
| B4-1-R11 | 7 | Bash만, 필요한 경우 sudo, 제공 앱 실행 대상 | B4-1-T11: 코드·실행 계정 검토 | [관제 Bash](../../bin/monitor.sh), [일반계정의 제공 앱 실행](evidence.md#b4-1-e04) | PASS (격리 실제 실행) |

## 평가 문항별 추적 (원문 순서)

| EVAL-ID | 공식 평가 문항 | 관련 REQ / TEST | 답변·설명·재현·증거 | 학습 장 / 기술 자료 상태 | 시험 상태 |
|---|---|---|---|---|---|
| B4-1-E01 | SSH 포트가 20022로 변경되었고, Root 원격 접속이 차단되었는가? | B4-1-R02 / B4-1-T02 | [answers](answers.md#b4-1-e01) · [explanations](explanations.md#b4-1-e01) · [evidence](evidence.md#b4-1-e01) · [reproduction](reproduction.md#b4-1-e01) | 3장 / 완료 | PASS (전용 VM) |
| B4-1-E02 | 방화벽이 활성화되어 있고(택1: UFW 또는 firewalld), 20022/tcp와 15034/tcp만 허용되는가? | B4-1-R03 / B4-1-T03 | [answers](answers.md#b4-1-e02) · [explanations](explanations.md#b4-1-e02) · [evidence](evidence.md#b4-1-e02) · [reproduction](reproduction.md#b4-1-e02) | 3장 / 완료 | PASS (전용 VM) |
| B4-1-E03 | agent-admin/dev/test 계정과 agent-common/core 그룹이 요구사항대로 구성되어 있는가? | B4-1-R04 / B4-1-T04 | [answers](answers.md#b4-1-e03) · [explanations](explanations.md#b4-1-e03) · [evidence](evidence.md#b4-1-e03) · [reproduction](reproduction.md#b4-1-e03) | 4·5장 / 완료 | PASS (전용 VM) |
| B4-1-E04 | 앱이 Boot Sequence 5단계 [OK]를 통과하고 “Agent READY”가 출력되는가? | B4-1-R05 / B4-1-T05 | [answers](answers.md#b4-1-e04) · [explanations](explanations.md#b4-1-e04) · [evidence](evidence.md#b4-1-e04) · [reproduction](reproduction.md#b4-1-e04) | 6장 / 완료 | PASS (격리 실행) |
| B4-1-E05 | monitor.sh가 프로세스/포트 상태를 점검하고, 비정상 상태에서 exit 1로 종료되는가? | B4-1-R07 / B4-1-T07 | [answers](answers.md#b4-1-e05) · [explanations](explanations.md#b4-1-e05) · [evidence](evidence.md#b4-1-e05) · [reproduction](reproduction.md#b4-1-e05) | 7·10장 / 완료 | PASS (격리 실행) |
| B4-1-E06 | /var/log/agent-app/monitor.log가 지정 포맷으로 누적 기록되는가? | B4-1-R09 / B4-1-T09 | [answers](answers.md#b4-1-e06) · [explanations](explanations.md#b4-1-e06) · [evidence](evidence.md#b4-1-e06) · [reproduction](reproduction.md#b4-1-e06) | 8·9장 / 완료 | PASS (격리 실행) |
| B4-1-E07 | cron 매분 실행으로 monitor.log가 자동 증가하는가? | B4-1-R10 / B4-1-T10 | [answers](answers.md#b4-1-e07) · [explanations](explanations.md#b4-1-e07) · [evidence](evidence.md#b4-1-e07) · [reproduction](reproduction.md#b4-1-e07) | 10장 / 완료 | PASS (전용 VM) |
| B4-1-E08 | monitor.log 용량 관리(10MB/10개)가 설정되어 있고 동작을 설명할 수 있는가? | B4-1-R09 / B4-1-T09 | [answers](answers.md#b4-1-e08) · [explanations](explanations.md#b4-1-e08) · [evidence](evidence.md#b4-1-e08) · [reproduction](reproduction.md#b4-1-e08) | 9장 / 완료 | PASS (격리 실행) |
| B4-1-E09 | monitor.sh에서 프로세스 식별(pgrep/ps 등)과 포트 확인(ss/netstat 등)에 사용한 명령과 선택 이유를 설명할 수 있는가? | B4-1-R07 / B4-1-T07 | [answers](answers.md#b4-1-e09) · [explanations](explanations.md#b4-1-e09) · [evidence](evidence.md#b4-1-e09) · [reproduction](reproduction.md#b4-1-e09) | 7장 / 완료 | NOT_VERIFIED |
| B4-1-E10 | CPU/MEM/DISK 값을 어떤 방식으로 추출/파싱했고, 로그 포맷을 왜 그 형태로 고정했는지 설명할 수 있는가? | B4-1-R08 / B4-1-T08; B4-1-R09 / B4-1-T09 | [answers](answers.md#b4-1-e10) · [explanations](explanations.md#b4-1-e10) · [evidence](evidence.md#b4-1-e10) · [reproduction](reproduction.md#b4-1-e10) | 8·9장 / 완료 | NOT_VERIFIED |
| B4-1-E11 | 소유자(agent-dev)와 실행자(agent-admin, cron) 권한 정책을 어떻게 만족시켰는지(소유/그룹/권한) 설명할 수 있는가? | B4-1-R06 / B4-1-T06 | [answers](answers.md#b4-1-e11) · [explanations](explanations.md#b4-1-e11) · [evidence](evidence.md#b4-1-e11) · [reproduction](reproduction.md#b4-1-e11) | 4·5·7·10장 / 완료 | NOT_VERIFIED |
| B4-1-E12 | 용량 기반 로그 관리(10MB/10개)를 어떤 방식(logrotate/스크립트)으로 구현했는지 설명할 수 있는가? | B4-1-R09 / B4-1-T09 | [answers](answers.md#b4-1-e12) · [explanations](explanations.md#b4-1-e12) · [evidence](evidence.md#b4-1-e12) · [reproduction](reproduction.md#b4-1-e12) | 9장 / 완료 | NOT_VERIFIED |
| B4-1-E13 | SSH 포트 변경과 Root 접속 차단이 왜 보안에 효과적인지 위협 모델 관점에서 설명할 수 있는가? | B4-1-R02 / B4-1-T02 | [answers](answers.md#b4-1-e13) · [explanations](explanations.md#b4-1-e13) · [evidence](evidence.md#b4-1-e13) · [reproduction](reproduction.md#b4-1-e13) | 3장 / 완료 | NOT_VERIFIED |
| B4-1-E14 | api_keys와 로그 디렉토리를 agent-core로 제한한 이유를 “최소 권한 원칙”으로 설명할 수 있는가? | B4-1-R04 / B4-1-T04 | [answers](answers.md#b4-1-e14) · [explanations](explanations.md#b4-1-e14) · [evidence](evidence.md#b4-1-e14) · [reproduction](reproduction.md#b4-1-e14) | 4·5장 / 완료 | NOT_VERIFIED |
| B4-1-E15 | “경고는 출력하되 종료하지 않는 항목”(방화벽 비활성/임계치 초과)을 분리한 운영상의 이유를 설명할 수 있는가? | B4-1-R08 / B4-1-T08 | [answers](answers.md#b4-1-e15) · [explanations](explanations.md#b4-1-e15) · [evidence](evidence.md#b4-1-e15) · [reproduction](reproduction.md#b4-1-e15) | 7·8장 / 완료 | NOT_VERIFIED |
| B4-1-E16 | 리다이렉션 기호 `>` 와 `>>` 차이를 설명하고, 로그 누적에 `>>`가 필요한 이유를 설명할 수 있는가? | B4-1-R09 / B4-1-T09 | [answers](answers.md#b4-1-e16) · [explanations](explanations.md#b4-1-e16) · [evidence](evidence.md#b4-1-e16) · [reproduction](reproduction.md#b4-1-e16) | 9장 / 완료 | NOT_VERIFIED |
| B4-1-E17 | 모니터링 대상이 웹 서버(Nginx 등)로 바뀐다면, monitor.sh에서 바꿔야 할 핵심 포인트(프로세스/포트/로그/임계값)를 설명할 수 있는가? | B4-1-R07 / B4-1-T07; B4-1-R08 / B4-1-T08; B4-1-R09 / B4-1-T09 | [answers](answers.md#b4-1-e17) · [explanations](explanations.md#b4-1-e17) · [evidence](evidence.md#b4-1-e17) · [reproduction](reproduction.md#b4-1-e17) | 7·8·9·12장 / 완료 | NOT_VERIFIED |
| B4-1-E18 | “프로세스는 살아있는데 포트가 안 열리는 상황”을 발견했다면, 원인 후보와 확인 순서를 설명할 수 있는가? | B4-1-R05 / B4-1-T05; B4-1-R07 / B4-1-T07 | [answers](answers.md#b4-1-e18) · [explanations](explanations.md#b4-1-e18) · [evidence](evidence.md#b4-1-e18) · [reproduction](reproduction.md#b4-1-e18) | 3·6·7장 / 완료 | NOT_VERIFIED |
| B4-1-E19 | 로그가 급증해 디스크가 가득 찰 위험이 있다면, 운영자가 취할 대응(단기/중기)을 설명할 수 있는가? | B4-1-R09 / B4-1-T09 | [answers](answers.md#b4-1-e19) · [explanations](explanations.md#b4-1-e19) · [evidence](evidence.md#b4-1-e19) · [reproduction](reproduction.md#b4-1-e19) | 9·11·12장 / 완료 | NOT_VERIFIED |

## 선택 과제와 검증 기록

원문 §5 report.sh 및 7일 압축/30일 삭제는 선택 범위다. 평가의 확장 문항은 기술 설명 대상이다. 실행 일시·환경·명령·결과·커밋은 [진행 기록](../progress.md#시험-명령과-실제-결과)에 있다.
