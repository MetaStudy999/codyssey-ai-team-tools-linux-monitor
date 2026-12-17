# B4-1 최종 백업 및 B4-2 인수 증거

2026-12-17 11:37:36~11:38:41 KST에 OrbStack Ubuntu 24.04.5 LTS에서 `main`의 `0573b1f`를 기준으로 읽기 전용 수집을 수행했다. [로컬 관측 기록](observations.md)과 [공개 파일 목록 및 해시](manifest.tsv)를 함께 보관한다.

SSH와 방화벽, 역할·권한 구성을 확인했다. 두 시점 모두 앱 프로세스와 TCP 15034 리스너가 없었다. cron 실행 명령 기록은 31→32건으로 늘었고 관제 표본은 30줄로 유지됐다. 기존 앱 정상 구동과 자동 로그 증가 기록은 아래에 연결했다. B4-2에서 보존분을 입력으로 사용하는 경우 원본 30개 표본과 그 수집 시각을 인계할 수 있다. 새 표본이 필요한 실습은 현재 앱 가동과 자동 기록 확인이 선행되어야 한다.

원본 로그·저널과 전체 목록은 저장소 외부의 소유자 전용 로컬 경로에 보존했다. 공개용 문서에는 확인에 필요한 값과 지정 형식의 실제 관제 표본 일부만 담았다. 보호 백업은 존재를 확인했으며 복원은 `NOT_VERIFIED`다. 별도 화면 캡처 원본과 터미널 내보내기 파일은 조사 범위에서 발견되지 않았다. [기존 사용자 터미널 기록](../../submission/final-report-user-environment-20261217.md#3-공식-제출-필수-증거-8종) · [독립 VM 통합 시험 10/10](../2026-12-17-independent-vm.md)

## 필수 제출 증거 8종

| 번호 | 공식 제출 항목 | 연결한 근거 |
|---:|---|---|
| 1 | SSH 20022 및 Root 원격 차단 | [유효 설정과 리슨](observations.md#ssh), 기존 일반 계정 접속 및 독립 VM Root 거부 |
| 2 | 방화벽 활성과 20022/tcp·15034/tcp 허용 | [UFW 조회](observations.md#ufw), 기존 독립 VM 포트 차단 시험 |
| 3 | 역할 계정 및 그룹 | [계정·그룹 조회](observations.md#역할-계정-및-접근-권한) |
| 4 | 디렉터리·권한·ACL | [소유권과 ACL 조회](observations.md#역할-계정-및-접근-권한), 기존 실제 파일 접근 9/9 |
| 5 | 부트 5단계 및 Agent READY | [앱 로그와 두 시점의 상태](observations.md#agent-app), 기존 부트 5/5와 READY 출력 |
| 6 | 관제 스크립트의 프로세스·포트·리소스·경고 | [보존 표본](observations.md#관제-로그), 기존 종료 0 및 메모리 경고 출력 |
| 7 | monitor.log 누적 기록 | [전체 보존분 정보와 최근 3줄](observations.md#관제-로그) |
| 8 | cron 매분 등록 및 자동 로그 증가 | [현재 등록·실행 기록과 표본 비교](observations.md#cron-및-저널), 기존 정상 운영 중 1→2줄 증가 |

## 공식 평가 19문항

ID는 저장소의 평가 추적표와 같다. [공식 평가 원문](../../evaluation/criteria.md) · [기존 평가 추적표](../../evaluation/traceability.md) · [사용자 환경 결과와 답변](../../submission/final-report-user-environment-20261217.md#4-공식-평가-19문항별-증거-및-설명)

| ID | 이번 보존 자료와 기존 근거 |
|---|---|
| [B4-1-E01](../../evaluation/answers.md#b4-1-e01) | [SSH 유효 설정·리스너](observations.md#ssh). 실제 Root 접속 거부는 독립 VM V02 근거. |
| [B4-1-E02](../../evaluation/answers.md#b4-1-e02) | [UFW 활성·허용 규칙](observations.md#ufw). 별도 포트 차단 시험은 독립 VM V03 근거. |
| [B4-1-E03](../../evaluation/answers.md#b4-1-e03) | [역할 계정 및 그룹 구성](observations.md#역할-계정-및-접근-권한). |
| [B4-1-E04](../../evaluation/answers.md#b4-1-e04) | [앱 리슨 이력 및 현재 조회](observations.md#agent-app). Boot 5/5 및 READY는 기존 사용자 출력. |
| [B4-1-E05](../../evaluation/answers.md#b4-1-e05) | [현재 앱 프로세스·리스너 부재](observations.md#agent-app), [cron 및 관제 표본 비교](observations.md#cron-및-저널). 이번 종료 코드는 `NOT_VERIFIED`. 기존 격리 시험에 종료 1 근거가 있다. |
| [B4-1-E06](../../evaluation/answers.md#b4-1-e06) | [지정 형식 30줄·마지막 3줄](observations.md#관제-로그). |
| [B4-1-E07](../../evaluation/answers.md#b4-1-e07) | [매분 등록 및 실행 기록](observations.md#cron-및-저널). 이번 표본은 30→30줄이며 이전 정상 실행에서 1→2줄 증가. |
| [B4-1-E08](../../evaluation/answers.md#b4-1-e08) | [보존 로그 및 회전분 조회](observations.md#관제-로그), [기존 회전·유지 시험](../verification.md). 운영 로그 강제 회전과 구두 설명은 `NOT_VERIFIED`. |
| [B4-1-E09](../../evaluation/answers.md#b4-1-e09) | [앱 프로세스·리스너 조회](observations.md#agent-app)와 [실행 파일·소켓 PID를 대조하는 코드](../../../bin/monitor.sh). |
| [B4-1-E10](../../evaluation/answers.md#b4-1-e10) | [실제 관제 표본](observations.md#관제-로그)과 [측정·형식 코드](../../../bin/monitor.sh). |
| [B4-1-E11](../../evaluation/answers.md#b4-1-e11) | [스크립트 소유자·그룹·모드](observations.md#역할-계정-및-접근-권한), [실행 역할과 cron](observations.md#cron-및-저널). |
| [B4-1-E12](../../evaluation/answers.md#b4-1-e12) | [회전 로직](../../../bin/monitor.sh), [용량 경계·회전·유지 시험](../verification.md), [현장 로그 목록](observations.md#관제-로그). |
| [B4-1-E13](../../evaluation/answers.md#b4-1-e13) | [현재 SSH 정책](observations.md#ssh) 및 [UFW](observations.md#ufw)가 보안 설명의 근거다. |
| [B4-1-E14](../../evaluation/answers.md#b4-1-e14) | [키·로그 디렉터리의 agent-core 제한과 기본 ACL](observations.md#역할-계정-및-접근-권한). |
| [B4-1-E15](../../evaluation/answers.md#b4-1-e15) | [UFW 상태](observations.md#ufw), [관제 표본](observations.md#관제-로그) 및 기존 메모리 경고 후 종료 0 기록. |
| [B4-1-E16](../../evaluation/answers.md#b4-1-e16) | [누적 표본](observations.md#관제-로그)과 [추가 쓰기 구현](../../../bin/monitor.sh). |
| [B4-1-E17](../../evaluation/answers.md#b4-1-e17) | [현재 앱 관측](observations.md#agent-app)과 [실행 코드](../../../bin/monitor.sh)를 확장 설명의 출발점으로 사용한다. |
| [B4-1-E18](../../evaluation/answers.md#b4-1-e18) | [프로세스·포트·로그 대조 사례](observations.md#agent-app). 프로세스만 살아 있는 분기는 기존 평가 답변과 격리 시험 근거를 참고한다. |
| [B4-1-E19](../../evaluation/answers.md#b4-1-e19) | [환경·로그 용량](observations.md#환경-및-패키지), [보존 범위](observations.md#관제-로그), [기존 회전 시험](../verification.md). |

학습자의 실제 설명·시연과 공식 채점은 `NOT_VERIFIED`다. 이번 조회에서 새 SSH 접속·포트 차단 시험·앱 구동·실패 재현·복원은 수행하지 않았다.
