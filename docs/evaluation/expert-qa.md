# B4-1 예상 전문가 추가 질문

공식 평가 번호에 연결한 연습 질문이다. 질문을 먼저 제시하고, 답변은 학습자 설명 후 비교한다. 실제 검증 범위는 답변과 근거에 연결되어 있다.

[공식 평가 원문](criteria.md) · [평가 추적표](traceability.md) · [전용 VM 근거](../evidence/verification.md) · [모의 평가 진행](rehearsal.md)

## B4-1-E01

**공식 질의:** SSH 포트가 20022로 변경되었고, Root 원격 접속이 차단되었는가?

**추가 질의 및 답변:** 포트 변경만으로 충분한가? 아니다. 키 인증과 접근 제한도 중요하다.

[저장된 실제 근거](../evidence/verification.md#ssh-20022-및-root-접속-차단) · [기술 설명](explanations.md#b4-1-e01) · [재현](reproduction.md#b4-1-e01)

## B4-1-E02

**공식 질의:** 방화벽이 활성화되어 있고(택1: UFW 또는 firewalld), 20022/tcp와 15034/tcp만 허용되는가?

**추가 질의 및 답변:** LISTEN과 외부 접속은 같은가? 아니다. 방화벽·경로도 확인해야 한다.

[저장된 실제 근거](../evidence/verification.md#ufw-허용차단) · [기술 설명](explanations.md#b4-1-e02) · [재현](reproduction.md#b4-1-e02)

## B4-1-E03

**공식 질의:** agent-admin/dev/test 계정과 agent-common/core 그룹이 요구사항대로 구성되어 있는가?

**추가 질의 및 답변:** 왜 그룹을 나누나? 공유와 비밀 영역을 분리한다.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [기술 설명](explanations.md#b4-1-e03) · [재현](reproduction.md#b4-1-e03)

## B4-1-E04

**공식 질의:** 앱이 Boot Sequence 5단계 [OK]를 통과하고 “Agent READY”가 출력되는가?

**추가 질의 및 답변:** 포트만 열리면 정상인가? 부트 및 서비스 응답도 확인한다.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [기술 설명](explanations.md#b4-1-e04) · [재현](reproduction.md#b4-1-e04)

## B4-1-E05

**공식 질의:** monitor.sh가 프로세스/포트 상태를 점검하고, 비정상 상태에서 exit 1로 종료되는가?

**추가 질의 및 답변:** 프로세스가 살아있어도 실패할 수 있나? 포트 조건을 만족하지 않으면 실패다.

[저장된 실제 근거](../evidence/verification.md#관제의-정상실패-분기) · [기술 설명](explanations.md#b4-1-e05) · [재현](reproduction.md#b4-1-e05)

## B4-1-E06

**공식 질의:** /var/log/agent-app/monitor.log가 지정 포맷으로 누적 기록되는가?

**추가 질의 및 답변:** 시간을 함께 저장하는 이유? 사건과 측정치를 연결하기 위해서다.

[저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그) · [기술 설명](explanations.md#b4-1-e06) · [재현](reproduction.md#b4-1-e06)

## B4-1-E07

**공식 질의:** cron 매분 실행으로 monitor.log가 자동 증가하는가?

**추가 질의 및 답변:** 터미널에서는 되는데 cron에서 실패한다면? PATH·환경·권한·서비스를 확인한다.

[저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그) · [기술 설명](explanations.md#b4-1-e07) · [재현](reproduction.md#b4-1-e07)

## B4-1-E08

**공식 질의:** monitor.log 용량 관리(10MB/10개)가 설정되어 있고 동작을 설명할 수 있는가?

**추가 질의 및 답변:** 용량 제한만으로 전체 디스크 안전이 보장되나? 다른 로그와 주기도 고려한다.

[저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록) · [기술 설명](explanations.md#b4-1-e08) · [재현](reproduction.md#b4-1-e08)

## B4-1-E09

**공식 질의:** monitor.sh에서 프로세스 식별(pgrep/ps 등)과 포트 확인(ss/netstat 등)에 사용한 명령과 선택 이유를 설명할 수 있는가?

**추가 질의 및 답변:** 왜 두 조건인가? 살아 있음과 연결 가능 준비는 다르다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [기술 설명](explanations.md#b4-1-e09) · [재현](reproduction.md#b4-1-e09)

## B4-1-E10

**공식 질의:** CPU/MEM/DISK 값을 어떤 방식으로 추출/파싱했고, 로그 포맷을 왜 그 형태로 고정했는지 설명할 수 있는가?

**추가 질의 및 답변:** CPU 순간값과 평균값이 다른 이유? 측정 구간이 다르기 때문이다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [기술 설명](explanations.md#b4-1-e10) · [재현](reproduction.md#b4-1-e10)

## B4-1-E11

**공식 질의:** 소유자(agent-dev)와 실행자(agent-admin, cron) 권한 정책을 어떻게 만족시켰는지(소유/그룹/권한) 설명할 수 있는가?

**추가 질의 및 답변:** 750의 5는? 그룹 읽기와 실행 권한이다.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [기술 설명](explanations.md#b4-1-e11) · [재현](reproduction.md#b4-1-e11)

## B4-1-E12

**공식 질의:** 용량 기반 로그 관리(10MB/10개)를 어떤 방식(logrotate/스크립트)으로 구현했는지 설명할 수 있는가?

**추가 질의 및 답변**　회전 중 다른 관제 쓰기는 어떻게 처리하는가? 동일한 flock으로 크기 확인·회전·추가 쓰기를 순서대로 처리한다.

[저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록) · [기술 설명](explanations.md#b4-1-e12) · [재현](reproduction.md#b4-1-e12)

## B4-1-E13

**공식 질의:** SSH 포트 변경과 Root 접속 차단이 왜 보안에 효과적인지 위협 모델 관점에서 설명할 수 있는가?

**추가 질의 및 답변:** 공격자가 새 포트를 알면? 포트 변경의 이점은 제한적이다.

[저장된 실제 근거](../evidence/verification.md#ssh-20022-및-root-접속-차단) · [기술 설명](explanations.md#b4-1-e13) · [재현](reproduction.md#b4-1-e13)

## B4-1-E14

**공식 질의:** api_keys와 로그 디렉토리를 agent-core로 제한한 이유를 “최소 권한 원칙”으로 설명할 수 있는가?

**추가 질의 및 답변:** ACL과 기본 모드가 충돌하면? ACL mask와 실제 유효 권한 확인.

[저장된 실제 근거](../evidence/verification.md#계정권한-및-앱-부트) · [기술 설명](explanations.md#b4-1-e14) · [재현](reproduction.md#b4-1-e14)

## B4-1-E15

**공식 질의:** “경고는 출력하되 종료하지 않는 항목”(방화벽 비활성/임계치 초과)을 분리한 운영상의 이유를 설명할 수 있는가?

**추가 질의 및 답변:** 경고는 왜 무시하지 않나? 운영자가 조치할 신호이기 때문이다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [기술 설명](explanations.md#b4-1-e15) · [재현](reproduction.md#b4-1-e15)

## B4-1-E16

**공식 질의:** 리다이렉션 기호 `>` 와 `>>` 차이를 설명하고, 로그 누적에 `>>`가 필요한 이유를 설명할 수 있는가?

**추가 질의 및 답변:** 동시 append는 항상 안전한가? 레코드 크기·쓰기 방식에 따라 고려가 필요하다.

[저장된 실제 근거](../evidence/verification.md#매분-cron과-관제-로그) · [기술 설명](explanations.md#b4-1-e16) · [재현](reproduction.md#b4-1-e16)

## B4-1-E17

**공식 질의:** 모니터링 대상이 웹 서버(Nginx 등)로 바뀐다면, monitor.sh에서 바꿔야 할 핵심 포인트(프로세스/포트/로그/임계값)를 설명할 수 있는가?

**추가 질의 및 답변:** HTTP 상태 확인도 필요할까? 서비스 수준 점검의 추가 개선이다.

[저장된 실제 근거](../evidence/verification.md#관제-출력과-자원-경고) · [기술 설명](explanations.md#b4-1-e17) · [재현](reproduction.md#b4-1-e17)

## B4-1-E18

**공식 질의:** “프로세스는 살아있는데 포트가 안 열리는 상황”을 발견했다면, 원인 후보와 확인 순서를 설명할 수 있는가?

**추가 질의 및 답변:** 방화벽이 리슨 자체를 막는가? 보통 소켓 리슨과 외부 접근은 구분한다.

[저장된 실제 근거](../evidence/verification.md#관제의-정상실패-분기) · [기술 설명](explanations.md#b4-1-e18) · [재현](reproduction.md#b4-1-e18)

## B4-1-E19

**공식 질의:** 로그가 급증해 디스크가 가득 찰 위험이 있다면, 운영자가 취할 대응(단기/중기)을 설명할 수 있는가?

**추가 질의 및 답변:** 압축과 삭제의 차이는? 보존 정책과 복구 가능성이 다르다.

[저장된 실제 근거](../evidence/verification.md#회전-경계와-동시-기록) · [기술 설명](explanations.md#b4-1-e19) · [재현](reproduction.md#b4-1-e19)
