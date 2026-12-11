# B4-1 실전 평가 현장 안내

사전 설계 자료. 공식 문항 ID로 Ctrl+F 검색한다. 평가자가 요구한 시간에 맞춰 핵심 답변 → 실제 코드 → 근거 → 재현 → 추가 질문 순으로 대응한다. 실제 결과가 없으면 솔직히 미검증이라고 답한다.

[공식 평가](criteria.md) · [추적표](traceability.md) · [평가 현장 안내](EVALUATION_GUIDE.md). 모든 내용은 개발 전 사전 설계(DRAFTED), 실행 미검증(NOT_VERIFIED)이다.

## 사전 점검

- 격리 VM, 복구 접속, 일반 계정, 제공 ZIP, 승인 범위 및 현재 Git 커밋 확인.
- 코드/증거 10초, 재현 시작 30초는 자체 훈련 목표이며 cron·부트 등 실제 소요 시간은 별도.
- 실패 시 원인/로그를 보존하고 안전하게 복구한다. 실제 검증된 대체 캡처만 사용한다. 현재 확보되지 않음.

[체크리스트](checklist.md) · [모의 평가](rehearsal.md)

## B4-1-E01

**공식 질의:** SSH 포트가 20022로 변경되었고, Root 원격 접속이 차단되었는가?

**핵심 답변 초안:** SSH 포트 20022와 Root 직접 로그인 차단이 목표다. 포트 변경은 기본 포트 자동 탐색을 줄일 수 있으나 인증 자체를 강화하지는 않는다.

**학습:** 제3장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R02 / B4-1-T02

**자료:** [answers](answers.md#b4-1-e01) · [explanations](explanations.md#b4-1-e01) · [evidence](evidence.md#b4-1-e01) · [reproduction](reproduction.md#b4-1-e01) · [expert-qa](expert-qa.md#b4-1-e01)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E02

**공식 질의:** 방화벽이 활성화되어 있고(택1: UFW 또는 firewalld), 20022/tcp와 15034/tcp만 허용되는가?

**핵심 답변 초안:** UFW 또는 firewalld 중 하나를 선택하여 인바운드 TCP 20022·15034만 허용하고 기본 차단 정책을 확인한다.

**학습:** 제3장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R03 / B4-1-T03

**자료:** [answers](answers.md#b4-1-e02) · [explanations](explanations.md#b4-1-e02) · [evidence](evidence.md#b4-1-e02) · [reproduction](reproduction.md#b4-1-e02) · [expert-qa](expert-qa.md#b4-1-e02)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E03

**공식 질의:** agent-admin/dev/test 계정과 agent-common/core 그룹이 요구사항대로 구성되어 있는가?

**핵심 답변 초안:** agent-admin/dev/test를 역할별로 두고 common에는 셋, core에는 admin/dev만 포함시킨다.

**학습:** 제4·제5장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R04 / B4-1-T04

**자료:** [answers](answers.md#b4-1-e03) · [explanations](explanations.md#b4-1-e03) · [evidence](evidence.md#b4-1-e03) · [reproduction](reproduction.md#b4-1-e03) · [expert-qa](expert-qa.md#b4-1-e03)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E04

**공식 질의:** 앱이 Boot Sequence 5단계 [OK]를 통과하고 “Agent READY”가 출력되는가?

**핵심 답변 초안:** 일반 계정에서 환경 변수·키·파일·포트·로그 조건을 만족해야 Boot Sequence 5단계와 Agent READY가 나온다.

**학습:** 제6장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R05 / B4-1-T05

**자료:** [answers](answers.md#b4-1-e04) · [explanations](explanations.md#b4-1-e04) · [evidence](evidence.md#b4-1-e04) · [reproduction](reproduction.md#b4-1-e04) · [expert-qa](expert-qa.md#b4-1-e04)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E05

**공식 질의:** monitor.sh가 프로세스/포트 상태를 점검하고, 비정상 상태에서 exit 1로 종료되는가?

**핵심 답변 초안:** 프로세스와 TCP 15034 리슨을 각각 확인하고 실패하면 exit 1; 경고만 출력하는 조건과 구별한다.

**학습:** 제7·제10장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R07 / B4-1-T07

**자료:** [answers](answers.md#b4-1-e05) · [explanations](explanations.md#b4-1-e05) · [evidence](evidence.md#b4-1-e05) · [reproduction](reproduction.md#b4-1-e05) · [expert-qa](expert-qa.md#b4-1-e05)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E06

**공식 질의:** /var/log/agent-app/monitor.log가 지정 포맷으로 누적 기록되는가?

**핵심 답변 초안:** 시간·PID·CPU/MEM/DISK 수치를 지정 형식으로 append하여 과거 기록을 유지한다.

**학습:** 제8·제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e06) · [explanations](explanations.md#b4-1-e06) · [evidence](evidence.md#b4-1-e06) · [reproduction](reproduction.md#b4-1-e06) · [expert-qa](expert-qa.md#b4-1-e06)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E07

**공식 질의:** cron 매분 실행으로 monitor.log가 자동 증가하는가?

**핵심 답변 초안:** agent-admin의 crontab에서 매분 실행한다. 수동 실행 성공과 자동 실행 성공을 구분한다.

**학습:** 제10장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R10 / B4-1-T10

**자료:** [answers](answers.md#b4-1-e07) · [explanations](explanations.md#b4-1-e07) · [evidence](evidence.md#b4-1-e07) · [reproduction](reproduction.md#b4-1-e07) · [expert-qa](expert-qa.md#b4-1-e07)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E08

**공식 질의:** monitor.log 용량 관리(10MB/10개)가 설정되어 있고 동작을 설명할 수 있는가?

**핵심 답변 초안:** 10MB/10개 유지 규칙은 logrotate 또는 스크립트 방식으로 구현할 수 있다. 실제 선택은 이후 확정한다.

**학습:** 제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e08) · [explanations](explanations.md#b4-1-e08) · [evidence](evidence.md#b4-1-e08) · [reproduction](reproduction.md#b4-1-e08) · [expert-qa](expert-qa.md#b4-1-e08)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E09

**공식 질의:** monitor.sh에서 프로세스 식별(pgrep/ps 등)과 포트 확인(ss/netstat 등)에 사용한 명령과 선택 이유를 설명할 수 있는가?

**핵심 답변 초안:** pgrep/ps는 프로세스 식별, ss는 소켓 리슨 확인에 적합하다. 이름만으로 오탐할 수 있어 실제 대상 PID를 대조한다.

**학습:** 제7장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R07 / B4-1-T07

**자료:** [answers](answers.md#b4-1-e09) · [explanations](explanations.md#b4-1-e09) · [evidence](evidence.md#b4-1-e09) · [reproduction](reproduction.md#b4-1-e09) · [expert-qa](expert-qa.md#b4-1-e09)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E10

**공식 질의:** CPU/MEM/DISK 값을 어떤 방식으로 추출/파싱했고, 로그 포맷을 왜 그 형태로 고정했는지 설명할 수 있는가?

**핵심 답변 초안:** CPU는 측정 구간, MEM은 메모리 사용량 기준, DISK는 루트 파티션 사용률을 정의해 수집한다. 일정 포맷은 비교와 파싱을 돕는다.

**학습:** 제8·제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R08 / B4-1-T08; B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e10) · [explanations](explanations.md#b4-1-e10) · [evidence](evidence.md#b4-1-e10) · [reproduction](reproduction.md#b4-1-e10) · [expert-qa](expert-qa.md#b4-1-e10)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E11

**공식 질의:** 소유자(agent-dev)와 실행자(agent-admin, cron) 권한 정책을 어떻게 만족시켰는지(소유/그룹/권한) 설명할 수 있는가?

**핵심 답변 초안:** monitor.sh 소유자는 agent-dev, 그룹 agent-core, 권한 750이다. agent-admin은 core 그룹으로 읽기/실행 가능하다.

**학습:** 제4·제5·제7·제10장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R06 / B4-1-T06

**자료:** [answers](answers.md#b4-1-e11) · [explanations](explanations.md#b4-1-e11) · [evidence](evidence.md#b4-1-e11) · [reproduction](reproduction.md#b4-1-e11) · [expert-qa](expert-qa.md#b4-1-e11)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E12

**공식 질의:** 용량 기반 로그 관리(10MB/10개)를 어떤 방식(logrotate/스크립트)으로 구현했는지 설명할 수 있는가?

**핵심 답변 초안:** logrotate 또는 자체 스크립트가 크기 기준으로 현재 로그를 회전시키고 보관 수를 제한하도록 설계한다.

**학습:** 제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e12) · [explanations](explanations.md#b4-1-e12) · [evidence](evidence.md#b4-1-e12) · [reproduction](reproduction.md#b4-1-e12) · [expert-qa](expert-qa.md#b4-1-e12)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E13

**공식 질의:** SSH 포트 변경과 Root 접속 차단이 왜 보안에 효과적인지 위협 모델 관점에서 설명할 수 있는가?

**핵심 답변 초안:** 기본 포트 탐색 노출을 줄이고 Root 직접 로그인으로 인한 높은 권한 탈취 위험을 완화한다. 보안의 핵심은 인증과 최소 권한이다.

**학습:** 제3장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R02 / B4-1-T02

**자료:** [answers](answers.md#b4-1-e13) · [explanations](explanations.md#b4-1-e13) · [evidence](evidence.md#b4-1-e13) · [reproduction](reproduction.md#b4-1-e13) · [expert-qa](expert-qa.md#b4-1-e13)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E14

**공식 질의:** api_keys와 로그 디렉토리를 agent-core로 제한한 이유를 “최소 권한 원칙”으로 설명할 수 있는가?

**핵심 답변 초안:** 공유 파일은 common, API 키와 운영 로그는 core로 제한해 테스트 계정이 필요 이상으로 접근하지 못하게 한다.

**학습:** 제4·제5장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R04 / B4-1-T04

**자료:** [answers](answers.md#b4-1-e14) · [explanations](explanations.md#b4-1-e14) · [evidence](evidence.md#b4-1-e14) · [reproduction](reproduction.md#b4-1-e14) · [expert-qa](expert-qa.md#b4-1-e14)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E15

**공식 질의:** “경고는 출력하되 종료하지 않는 항목”(방화벽 비활성/임계치 초과)을 분리한 운영상의 이유를 설명할 수 있는가?

**핵심 답변 초안:** 서비스 필수 상태 실패는 관제 실패로 종료하고, 방화벽 비활성·자원 임계치 초과는 경고로 기록을 지속해 추세를 수집한다.

**학습:** 제7·제8장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R08 / B4-1-T08

**자료:** [answers](answers.md#b4-1-e15) · [explanations](explanations.md#b4-1-e15) · [evidence](evidence.md#b4-1-e15) · [reproduction](reproduction.md#b4-1-e15) · [expert-qa](expert-qa.md#b4-1-e15)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E16

**공식 질의:** 리다이렉션 기호 `>` 와 `>>` 차이를 설명하고, 로그 누적에 `>>`가 필요한 이유를 설명할 수 있는가?

**핵심 답변 초안:** `>`는 파일을 덮어쓰고 `>>`는 끝에 추가한다. 누적 기록에는 `>>`가 적합하다.

**학습:** 제9장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e16) · [explanations](explanations.md#b4-1-e16) · [evidence](evidence.md#b4-1-e16) · [reproduction](reproduction.md#b4-1-e16) · [expert-qa](expert-qa.md#b4-1-e16)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E17

**공식 질의:** 모니터링 대상이 웹 서버(Nginx 등)로 바뀐다면, monitor.sh에서 바꿔야 할 핵심 포인트(프로세스/포트/로그/임계값)를 설명할 수 있는가?

**핵심 답변 초안:** 다른 서버를 대상으로 할 경우 프로세스 식별, 리슨 포트, 로그 경로 및 서비스 특성별 임계값을 바꿔야 한다.

**학습:** 제7·제8·제9·제12장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R07 / B4-1-T07; B4-1-R08 / B4-1-T08; B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e17) · [explanations](explanations.md#b4-1-e17) · [evidence](evidence.md#b4-1-e17) · [reproduction](reproduction.md#b4-1-e17) · [expert-qa](expert-qa.md#b4-1-e17)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E18

**공식 질의:** “프로세스는 살아있는데 포트가 안 열리는 상황”을 발견했다면, 원인 후보와 확인 순서를 설명할 수 있는가?

**핵심 답변 초안:** PID와 리슨 상태를 구분하고 앱 로그·환경 변수·포트 충돌·바인딩 주소를 순서대로 확인한다.

**학습:** 제3·제6·제7장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R05 / B4-1-T05; B4-1-R07 / B4-1-T07

**자료:** [answers](answers.md#b4-1-e18) · [explanations](explanations.md#b4-1-e18) · [evidence](evidence.md#b4-1-e18) · [reproduction](reproduction.md#b4-1-e18) · [expert-qa](expert-qa.md#b4-1-e18)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.

## B4-1-E19

**공식 질의:** 로그가 급증해 디스크가 가득 찰 위험이 있다면, 운영자가 취할 대응(단기/중기)을 설명할 수 있는가?

**핵심 답변 초안:** 단기에는 디스크 사용량·증가 원인을 확인하고 안전한 회전/보관 정책으로 공간을 확보한다. 중기에는 증가율 경보·보존 기간·중앙 로그를 검토한다.

**학습:** 제9·제11·제12장 ([목차](../../README.md#13-장별-따라하기)) · B4-1-R09 / B4-1-T09

**자료:** [answers](answers.md#b4-1-e19) · [explanations](explanations.md#b4-1-e19) · [evidence](evidence.md#b4-1-e19) · [reproduction](reproduction.md#b4-1-e19) · [expert-qa](expert-qa.md#b4-1-e19)

**상태:** DRAFTED / NOT_VERIFIED; 실제 코드·근거·재현 미확인.
