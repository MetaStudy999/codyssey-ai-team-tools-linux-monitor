# B4-1 실전 평가 현장 안내

[제출용 요구사항 수행 내역서](../submission/final-report.md) · [발표·평가 최종 점검](../submission/presentation-review.md). 기존 공식 원문·19문항 상태는 동일하며 사용자 직접 재현·공식 평가는 미확인이다.

공식 ID로 검색한 뒤 짧은 답변, 실제 코드·근거, 재현 순으로 제시한다. 전용 VM과 격리 시험에서 필수 요구사항 11/11, 기능형 시험 E01–E08의 8/19를 확인했다. E09–E19의 설명·시연과 학습자의 직접 수행·공식 채점은 NOT_VERIFIED다.

[공식 평가 원문](criteria.md) · [평가 추적표](traceability.md) · [전용 VM 근거](../evidence/verification.md) · [모의 평가](rehearsal.md) · [재현 체크리스트](checklist.md)

## 시연 전 준비

- 승인 전용 VM, 복구 콘솔, 일반 계정, 대상 커밋을 확인한다.
- 현장 실행을 할 수 없으면 저장된 실제 VM 로그를 제시하고 재생 자료임을 밝힌다. [시연 및 대체 경로](../presentation/demo.md)

## B4-1-E01

**공식 질의:** SSH 포트가 20022로 변경되었고, Root 원격 접속이 차단되었는가?

**핵심 답변**　전용 VM에서 SSH 20022 리슨과 일반 계정 접속을 확인했고 Root 직접 접속은 거부됐습니다.

**학습:** 제3장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R02 / B4-1-T02

**자료:** [answers](answers.md#b4-1-e01) · [explanations](explanations.md#b4-1-e01) · [evidence](evidence.md#b4-1-e01) · [reproduction](reproduction.md#b4-1-e01) · [expert-qa](expert-qa.md#b4-1-e01) · [저장된 실제 근거](../evidence/verification.md#ssh-20022-및-root-접속-차단)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E02

**공식 질의:** 방화벽이 활성화되어 있고(택1: UFW 또는 firewalld), 20022/tcp와 15034/tcp만 허용되는가?

**핵심 답변**　UFW의 기본 인바운드 정책을 거부로 두고 TCP 20022와 15034를 허용했습니다.

**학습:** 제3장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R03 / B4-1-T03

**자료:** [answers](answers.md#b4-1-e02) · [explanations](explanations.md#b4-1-e02) · [evidence](evidence.md#b4-1-e02) · [reproduction](reproduction.md#b4-1-e02) · [expert-qa](expert-qa.md#b4-1-e02) · [저장된 실제 근거](../evidence/verification.md#ufw-허용차단)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E03

**공식 질의:** agent-admin/dev/test 계정과 agent-common/core 그룹이 요구사항대로 구성되어 있는가?

**핵심 답변**　세 계정 모두 `agent-common`에 속하고 `agent-admin`과 `agent-dev`만 `agent-core`에도 속합니다.

**학습:** 제4·제5장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R04 / B4-1-T04

**자료:** [answers](answers.md#b4-1-e03) · [explanations](explanations.md#b4-1-e03) · [evidence](evidence.md#b4-1-e03) · [reproduction](reproduction.md#b4-1-e03) · [expert-qa](expert-qa.md#b4-1-e03) · [저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E04

**공식 질의:** 앱이 Boot Sequence 5단계 [OK]를 통과하고 “Agent READY”가 출력되는가?

**핵심 답변**　제공 x86 앱은 `agent-admin`으로 부트 5단계와 `Agent READY`를 출력하고 TCP 15034에서 리슨했습니다.

**학습:** 제6장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R05 / B4-1-T05

**자료:** [answers](answers.md#b4-1-e04) · [explanations](explanations.md#b4-1-e04) · [evidence](evidence.md#b4-1-e04) · [reproduction](reproduction.md#b4-1-e04) · [expert-qa](expert-qa.md#b4-1-e04) · [저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E05

**공식 질의:** monitor.sh가 프로세스/포트 상태를 점검하고, 비정상 상태에서 exit 1로 종료되는가?

**핵심 답변**　관제는 실행 파일의 PID가 TCP 15034를 리슨하는지 확인합니다. 프로세스나 리슨 확인이 실패하면 종료 코드 1입니다.

**학습:** 제7·제10장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R07 / B4-1-T07

**자료:** [answers](answers.md#b4-1-e05) · [explanations](explanations.md#b4-1-e05) · [evidence](evidence.md#b4-1-e05) · [reproduction](reproduction.md#b4-1-e05) · [expert-qa](expert-qa.md#b4-1-e05) · [저장된 실제 근거](../evidence/verification.md#관제의-정상실패-분기)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E06

**공식 질의:** /var/log/agent-app/monitor.log가 지정 포맷으로 누적 기록되는가?

**핵심 답변**　`/var/log/agent-app/monitor.log`에 시각·PID·CPU·메모리·루트 디스크 사용률을 한 줄씩 추가합니다.

**학습:** 제8·제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e06) · [explanations](explanations.md#b4-1-e06) · [evidence](evidence.md#b4-1-e06) · [reproduction](reproduction.md#b4-1-e06) · [expert-qa](expert-qa.md#b4-1-e06) · [저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E07

**공식 질의:** cron 매분 실행으로 monitor.log가 자동 증가하는가?

**핵심 답변**　`agent-admin`의 매분 일정이 실제로 실행됐습니다. 등록 17초 뒤 로그는 두 줄에서 세 줄로 늘었습니다.

**학습:** 제10장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R10 / B4-1-T10

**자료:** [answers](answers.md#b4-1-e07) · [explanations](explanations.md#b4-1-e07) · [evidence](evidence.md#b4-1-e07) · [reproduction](reproduction.md#b4-1-e07) · [expert-qa](expert-qa.md#b4-1-e07) · [저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E08

**공식 질의:** monitor.log 용량 관리(10MB/10개)가 설정되어 있고 동작을 설명할 수 있는가?

**핵심 답변**　새 줄을 합쳐 10,000,000바이트를 넘으면 회전합니다. 활성 파일과 `.1`~`.9`까지 총 10개를 유지합니다.

**학습:** 제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e08) · [explanations](explanations.md#b4-1-e08) · [evidence](evidence.md#b4-1-e08) · [reproduction](reproduction.md#b4-1-e08) · [expert-qa](expert-qa.md#b4-1-e08) · [저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록)

**기술 검증**　기존 기능형 시험 PASS.

## B4-1-E09

**공식 질의:** monitor.sh에서 프로세스 식별(pgrep/ps 등)과 포트 확인(ss/netstat 등)에 사용한 명령과 선택 이유를 설명할 수 있는가?

**핵심 답변**　`ps`로 `agent-admin`의 PID를 얻고 `/proc/<PID>/exe`를 확인한 뒤 `ss`에서 리슨 소켓의 PID가 같은지 대조합니다.

**학습:** 제7장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R07 / B4-1-T07

**자료:** [answers](answers.md#b4-1-e09) · [explanations](explanations.md#b4-1-e09) · [evidence](evidence.md#b4-1-e09) · [reproduction](reproduction.md#b4-1-e09) · [expert-qa](expert-qa.md#b4-1-e09) · [저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E10

**공식 질의:** CPU/MEM/DISK 값을 어떤 방식으로 추출/파싱했고, 로그 포맷을 왜 그 형태로 고정했는지 설명할 수 있는가?

**핵심 답변**　CPU는 1초 간격의 누적 카운터 차이, 메모리는 가용량 기준, 디스크는 루트 파일시스템의 `df` 사용률입니다.

**학습:** 제8·제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R08 / B4-1-T08; B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e10) · [explanations](explanations.md#b4-1-e10) · [evidence](evidence.md#b4-1-e10) · [reproduction](reproduction.md#b4-1-e10) · [expert-qa](expert-qa.md#b4-1-e10) · [저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E11

**공식 질의:** 소유자(agent-dev)와 실행자(agent-admin, cron) 권한 정책을 어떻게 만족시켰는지(소유/그룹/권한) 설명할 수 있는가?

**핵심 답변**　스크립트는 `agent-dev:agent-core`, 모드는 `750`입니다. `agent-admin`은 그룹의 읽기·실행 권한으로 cron에서 실행합니다.

**학습:** 제4·제5·제7·제10장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R06 / B4-1-T06

**자료:** [answers](answers.md#b4-1-e11) · [explanations](explanations.md#b4-1-e11) · [evidence](evidence.md#b4-1-e11) · [reproduction](reproduction.md#b4-1-e11) · [expert-qa](expert-qa.md#b4-1-e11) · [저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E12

**공식 질의:** 용량 기반 로그 관리(10MB/10개)를 어떤 방식(logrotate/스크립트)으로 구현했는지 설명할 수 있는가?

**핵심 답변**　로그 회전은 Bash의 `append_log`에서 처리하며, `flock`으로 크기 확인·회전·추가 쓰기를 한 번에 보호합니다.

**학습:** 제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e12) · [explanations](explanations.md#b4-1-e12) · [evidence](evidence.md#b4-1-e12) · [reproduction](reproduction.md#b4-1-e12) · [expert-qa](expert-qa.md#b4-1-e12) · [저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E13

**공식 질의:** SSH 포트 변경과 Root 접속 차단이 왜 보안에 효과적인지 위협 모델 관점에서 설명할 수 있는가?

**핵심 답변**　20022로 옮기면 기본 포트만 확인하는 접근을 줄일 수 있습니다. Root 직접 접속 차단은 원격 로그인에 최고 권한이 바로 부여되는 경로를 줄입니다.

**학습:** 제3장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R02 / B4-1-T02

**자료:** [answers](answers.md#b4-1-e13) · [explanations](explanations.md#b4-1-e13) · [evidence](evidence.md#b4-1-e13) · [reproduction](reproduction.md#b4-1-e13) · [expert-qa](expert-qa.md#b4-1-e13) · [저장된 실제 근거](../evidence/verification.md#ssh-20022-및-root-접속-차단)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E14

**공식 질의:** api_keys와 로그 디렉토리를 agent-core로 제한한 이유를 “최소 권한 원칙”으로 설명할 수 있는가?

**핵심 답변**　업로드는 `agent-common`의 공유 영역이고, 키와 운영 로그는 `agent-core`에만 읽기·쓰기를 허용합니다.

**학습:** 제4·제5장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R04 / B4-1-T04

**자료:** [answers](answers.md#b4-1-e14) · [explanations](explanations.md#b4-1-e14) · [evidence](evidence.md#b4-1-e14) · [reproduction](reproduction.md#b4-1-e14) · [expert-qa](expert-qa.md#b4-1-e14) · [저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E15

**공식 질의:** “경고는 출력하되 종료하지 않는 항목”(방화벽 비활성/임계치 초과)을 분리한 운영상의 이유를 설명할 수 있는가?

**핵심 답변**　방화벽 비활성·자원 초과는 경고를 남기고 기록을 계속합니다. 프로세스나 리슨 소켓 실패는 오류로 종료합니다.

**학습:** 제7·제8장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R08 / B4-1-T08

**자료:** [answers](answers.md#b4-1-e15) · [explanations](explanations.md#b4-1-e15) · [evidence](evidence.md#b4-1-e15) · [reproduction](reproduction.md#b4-1-e15) · [expert-qa](expert-qa.md#b4-1-e15) · [저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E16

**공식 질의:** 리다이렉션 기호 `>` 와 `>>` 차이를 설명하고, 로그 누적에 `>>`가 필요한 이유를 설명할 수 있는가?

**핵심 답변**　기존 파일을 `>`로 열면 내용이 잘리고, `>>`로 열면 끝에 추가합니다. 관제는 `>>`를 사용해 이전 표본을 보존합니다.

**학습:** 제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e16) · [explanations](explanations.md#b4-1-e16) · [evidence](evidence.md#b4-1-e16) · [reproduction](reproduction.md#b4-1-e16) · [expert-qa](expert-qa.md#b4-1-e16) · [저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E17

**공식 질의:** 모니터링 대상이 웹 서버(Nginx 등)로 바뀐다면, monitor.sh에서 바꿔야 할 핵심 포인트(프로세스/포트/로그/임계값)를 설명할 수 있는가?

**핵심 답변**　대상이 Nginx라면 실행 계정·실행 파일, 리슨 주소·포트, 로그 위치·권한, 임계값을 새 서비스에 맞춰 정합니다.

**학습:** 제7·제8·제9·제12장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R07 / B4-1-T07; B4-1-R08 / B4-1-T08; B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e17) · [explanations](explanations.md#b4-1-e17) · [evidence](evidence.md#b4-1-e17) · [reproduction](reproduction.md#b4-1-e17) · [expert-qa](expert-qa.md#b4-1-e17) · [저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E18

**공식 질의:** “프로세스는 살아있는데 포트가 안 열리는 상황”을 발견했다면, 원인 후보와 확인 순서를 설명할 수 있는가?

**핵심 답변**　먼저 대상 프로세스가 맞는지 확인하고, 같은 네트워크 공간에서 리슨 주소·포트·소유 PID를 검사합니다.

**학습:** 제3·제6·제7장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R05 / B4-1-T05; B4-1-R07 / B4-1-T07

**자료:** [answers](answers.md#b4-1-e18) · [explanations](explanations.md#b4-1-e18) · [evidence](evidence.md#b4-1-e18) · [reproduction](reproduction.md#b4-1-e18) · [expert-qa](expert-qa.md#b4-1-e18) · [저장된 실제 근거](../evidence/verification.md#관제의-정상실패-분기)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.

## B4-1-E19

**공식 질의:** 로그가 급증해 디스크가 가득 찰 위험이 있다면, 운영자가 취할 대응(단기/중기)을 설명할 수 있는가?

**핵심 답변**　단기에는 어느 파일시스템과 로그가 얼마나 증가하는지 확인하고, 필요한 로그를 보존한 상태에서 격리된 복구 절차로 여유 공간을 확보합니다.

**학습:** 제9·제11·제12장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e19) · [explanations](explanations.md#b4-1-e19) · [evidence](evidence.md#b4-1-e19) · [reproduction](reproduction.md#b4-1-e19) · [expert-qa](expert-qa.md#b4-1-e19) · [저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록)

**기술 검증**　설명·시연 및 공식 평가 NOT_VERIFIED.
