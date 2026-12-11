# 미션 B4-1 · Linux Monitor

컴퓨터가 알아서 자기 상태를 점검하게 만들기 — 리눅스 서버의 보안·권한·자원 관제와 로그 자동화를 학습한다.

> 현재 상태: 문서 표준화 완료 / 실제 구현·실행·평가 답변은 아래 진행 현황 참조. 목표 설계와 실측 성과를 구분한다.

**대상별 바로가기:** [AI 평가·전문가](#16-평가-준비) · [입문자](#13-장별-따라하기) · [개발자](#12-빠른-시작) · [발표·포트폴리오](#19-발표-및-포트폴리오) · [AI 운영 지침](AGENTS.md)

## 01. 프로젝트 소개
컴퓨터가 알아서 자기 상태를 점검하게 만들기 — 리눅스 서버의 보안·권한·자원 관제와 로그 자동화를 학습한다.

## 02. 프로젝트 기본 정보
| 항목 | 내용 |
|---|---|
| 미션 | B4-1 |
| 분야 | AI/SW 기초 · Linux와 OS |
| 학습시간 | 40시간 (공식 기준, 실제 투입 시간 아님) |
| 학습 목차 | 14장 |
| 필수/선택 | 필수 |
| 저장소 | https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor |

[공식 미션](docs/mission.md) · [공통 양식](README_TEMPLATE.md) · [맞춤형 운영 전략](docs/mission-profile.md)

## 03. 문제 정의
장애 발생 시 로그가 없으면 원인을 추적하기 어렵다. 다중 사용자 환경에서 최소 권한을 적용하고 시스템 상태를 자동 수집하여 장애 분석의 근거를 확보하는 것이 목표다.

## 04. 학습 목표
SSH·방화벽·계정/ACL, 환경 변수, Bash 상태 수집, cron 자동 실행 및 로그 보존의 이유와 동작을 설명한다.

## 05. 구현 현황
공식 미션 및 평가 원문 확보, 14장 확정 목차 보존. 기존 1~9장 교안 및 monitor.sh는 backup에 보존되어 있고 제공 ZIP은 assets에 존재한다. 새 기준 구현 및 실습·시험은 미검증.

[10단계 진행 현황](docs/progress.md)

## 06. 핵심 기능
필수: SSH 20022 및 Root 접속 차단, TCP 20022/15034 방화벽, 3계정/2그룹 및 권한, 앱 시작 점검, monitor.sh, 로그 10MB/10개 및 매분 cron. 선택: report.sh와 시간 기반 로그 보존.

## 07. 기술 스택
Ubuntu 22.04 LTS 또는 동등 환경, Bash, SSH, UFW 또는 firewalld(택1), ACL, cron; logrotate 또는 스크립트. 실제 선택은 실습 단계에서 검증한다.

## 08. 시스템 아키텍처
**목표 설계(실제 구현 아님):**

Linux 격리 환경 → SSH/방화벽 및 계정·권한 → Agent App(TCP 15034) → monitor.sh → monitor.log → cron 매분 실행·로그 관리.

## 09. 내부 동작 원리
프로세스 및 포트 확인 실패 시 exit 1; 방화벽 비활성 및 CPU/MEM/DISK 초과는 경고만 출력; 정상 수집값을 타임스탬프·PID와 함께 기록한다.

## 10. 프로젝트 구조
[제공 ZIP](assets/agent-app.zip), [기존 관제 스크립트](backup/scripts/monitor.sh), [보관 교안](backup/docs/), [미션](docs/mission.md), [평가](docs/evaluation/criteria.md). 활성 코드와 신규 실습 문서는 후속 단계에서 작성한다.

## 11. 개발환경
Ubuntu 22.04 LTS 또는 동등 환경. CPU 아키텍처에 맞는 x86/ARM64 제공 파일 사용. 일반 계정 원칙, 필요한 경우에만 sudo. SSH/방화벽/계정 변경은 격리 VM 및 복구 접속 확보 후 실행.

## 12. 빠른 시작
저장소 열기(기존 작업 폴더와 충돌하지 않는 위치에서 실행):

```bash
git clone https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor.git
cd codyssey-ai-team-tools-linux-monitor
```

[제공 앱 ZIP](assets/agent-app.zip)을 확인한다. 기존 스크립트는 [보관본](backup/scripts/monitor.sh)이며 아직 실행 재검증하지 않았다. 실서비스 또는 공유 시스템에 설정을 바로 적용하지 않는다. 환경 구축부터 제13절 순서로 진행한다.

## 13. 장별 따라하기
기존 확정 장·절의 순서를 그대로 유지한다. 보관 교안은 새 기준 미검증 상태이며 없는 교안·실습은 미작성이다. 기존 보관 자료의 실행 경로는 실습 전에 확인한다. 공식 평가 문항은 이 학습 목차에 포함하지 않는다.

### 제1장. 미션 이해

[제1장 상세 따라하기 — CH01-MISSION-INTRO.md](backup/docs/CH01-MISSION-INTRO.md)

- 1.1 미션 소개
- 1.2 학습 목표
- 1.3 미션 요구사항
- 1.4 핵심 기술 및 개념
- 1.5 전체 시스템 아키텍처
- 1.6 전체 개발 및 실행 과정

### 제2장. 개발환경 구축

[제2장 상세 따라하기 — CH02-DEVELOPMENT-ENVIRONMENT.md](backup/docs/CH02-DEVELOPMENT-ENVIRONMENT.md)

- 2.1 iMac 시스템 환경 확인
- 2.2 OrbStack 설치 및 환경 확인
- 2.3 미션 전용 Ubuntu 생성
- 2.4 Ubuntu 기본 환경 설정
- 2.5 필수 패키지 설치
- 2.6 GitHub 저장소 연결
- 2.7 제공 애플리케이션 파일 준비
- 2.8 개발환경 정상 작동 확인

### 제3장. 서버 보안 및 네트워크 설정

[제3장 상세 따라하기 — CH03-SERVER-SECURITY-NETWORK.md](backup/docs/CH03-SERVER-SECURITY-NETWORK.md)

- 3.1 SSH(원격 접속)의 개념과 원리
- 3.2 SSH 서버 설치
- 3.3 SSH 포트 20022 변경
- 3.4 Root 원격 로그인 차단
- 3.5 UFW(리눅스 방화벽) 설치
- 3.6 TCP 20022 포트 허용
- 3.7 TCP 15034 포트 허용
- 3.8 방화벽 활성화
- 3.9 SSH 접속 및 방화벽 작동 확인
- 3.10 보안 설정 백업 및 복구

### 제4장. 사용자 및 그룹 관리

[제4장 상세 따라하기 — CH04-USER-GROUP-MANAGEMENT.md](backup/docs/CH04-USER-GROUP-MANAGEMENT.md)

- 4.1 리눅스 사용자 및 그룹 개념
- 4.2 운영 관리자 `agent-admin` 생성
- 4.3 개발자 `agent-dev` 생성
- 4.4 테스트 사용자 `agent-test` 생성
- 4.5 공통 그룹 `agent-common` 생성
- 4.6 핵심 그룹 `agent-core` 생성
- 4.7 사용자별 그룹 배정
- 4.8 사용자 및 그룹 설정 확인

### 제5장. 디렉터리 및 접근 권한 관리

[제5장 상세 따라하기 — CH05-DIRECTORY-ACCESS-PERMISSIONS.md](backup/docs/CH05-DIRECTORY-ACCESS-PERMISSIONS.md)

- 5.1 리눅스 파일 및 디렉터리 권한 이해
- 5.2 애플리케이션 디렉터리 구성
- 5.3 `upload_files` 공유 디렉터리 생성
- 5.4 `api_keys` 보안 디렉터리 생성
- 5.5 `/var/log/agent-app` 로그 디렉터리 생성
- 5.6 소유자 및 그룹 설정
- 5.7 ACL(접근 제어 목록) 설정
- 5.8 최소 권한 정책 적용
- 5.9 사용자별 접근 권한 확인

### 제6장. 애플리케이션 실행 환경 구축

[제6장 상세 따라하기 — CH06-APPLICATION-RUNTIME.md](backup/docs/CH06-APPLICATION-RUNTIME.md)

- 6.1 제공 애플리케이션 구조 이해
- 6.2 `agent-app.zip` 압축 해제
- 6.3 애플리케이션 파일 배치
- 6.4 `AGENT_HOME` 환경 변수 설정
- 6.5 `AGENT_PORT` 환경 변수 설정
- 6.6 `AGENT_UPLOAD_DIR` 환경 변수 설정
- 6.7 `AGENT_KEY_PATH` 환경 변수 설정
- 6.8 `AGENT_LOG_DIR` 환경 변수 설정
- 6.9 테스트용 API 키 파일 생성
- 6.10 일반 사용자 권한으로 앱 실행
- 6.11 시작 점검(Boot Sequence) 5단계 확인
- 6.12 `Agent READY` 확인
- 6.13 TCP 15034 포트 실행 확인

### 제7장. 시스템 관제 스크립트 개발

[제7장 상세 따라하기 — CH07-SYSTEM-MONITORING-SCRIPT.md](backup/docs/CH07-SYSTEM-MONITORING-SCRIPT.md) · [monitor.sh 소스코드](backup/scripts/monitor.sh)

- 7.1 Bash 셸 스크립트 기본 문법
- 7.2 `monitor.sh` 파일 생성
- 7.3 프로세스 상태 점검 기능 구현
- 7.4 포트 상태 점검 기능 구현
- 7.5 방화벽 상태 점검 기능 구현
- 7.6 CPU 사용률 수집 기능 구현
- 7.7 메모리 사용률 수집 기능 구현
- 7.8 디스크 사용률 수집 기능 구현
- 7.9 임계값 경고 기능 구현
- 7.10 종료 코드 및 예외 처리 구현
- 7.11 스크립트 소유자 및 그룹 설정
- 7.12 스크립트 실행 권한 750 설정
- 7.13 관제 스크립트 실행 확인

### 제8장. 로그 기록 및 관리

[제8장 상세 따라하기 — CH08-LOGGING-MANAGEMENT.md](backup/docs/CH08-LOGGING-MANAGEMENT.md) · [제8장 monitor.sh](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/364c50fe1502cfbf97876a8f531c86c589cf9ba0/scripts/monitor.sh)

- 8.1 로그(Log, 실행 기록)의 개념
- 8.2 `monitor.log` 파일 생성
- 8.3 날짜 및 시간 기록
- 8.4 프로세스 ID 기록
- 8.5 CPU 사용률 기록
- 8.6 메모리 사용률 기록
- 8.7 디스크 사용률 기록
- 8.8 로그 출력 형식 구현
- 8.9 로그 누적 기록 구현
- 8.10 로그 파일 최대 용량 10MB 설정
- 8.11 로그 파일 최대 10개 유지
- 8.12 로그 순환 관리(Log Rotation)

### 제9장. 시스템 자동 실행 설정

[제9장 상세 따라하기 — CH09-SYSTEM-AUTOMATION.md](backup/docs/CH09-SYSTEM-AUTOMATION.md)

- 9.1 Cron(예약 실행)의 개념과 원리
- 9.2 Cron 설치 및 서비스 실행
- 9.3 Crontab 설정 방법
- 9.4 `agent-admin` 자동 실행 등록
- 9.5 `monitor.sh` 매분 자동 실행
- 9.6 자동 로그 누적 확인
- 9.7 자동 실행 오류 해결

### 제10장. 통계 보고서 개발 (보너스)

- 10.1 `report.sh` 파일 생성
- 10.2 로그 데이터 읽기 및 분석
- 10.3 CPU 평균·최대·최소 계산
- 10.4 메모리 평균·최대·최소 계산
- 10.5 디스크 평균·최대·최소 계산
- 10.6 전체 데이터 샘플 수 계산
- 10.7 기간별 로그 분석 (추가 선택)
- 10.8 통계 보고서 출력

### 제11장. 로그 보존 자동화 (보너스)

- 11.1 로그 보존 정책 이해
- 11.2 7일 경과 로그 검색
- 11.3 로그 파일 압축
- 11.4 아카이브 디렉터리 생성
- 11.5 압축 로그 이동
- 11.6 30일 경과 아카이브 삭제
- 11.7 권한 및 예외 처리
- 11.8 로그 보존 자동화 실행

### 제12장. 통합 시험 및 문제 해결

- 12.1 전체 시스템 실행
- 12.2 정상 작동 시험
- 12.3 프로세스 종료 장애 시험
- 12.4 포트 장애 시험
- 12.5 방화벽 장애 시험
- 12.6 CPU 사용률 경고 시험
- 12.7 메모리 사용률 경고 시험
- 12.8 디스크 사용률 경고 시험
- 12.9 사용자 접근 권한 시험
- 12.10 로그 기록 및 순환 시험
- 12.11 Cron 자동 실행 시험
- 12.12 트러블슈팅(문제 해결) 및 복구

### 제13장. 결과물 정리 및 저장

- 13.1 전체 소스코드 정리
- 13.2 요구사항 수행 내역서 작성
- 13.3 `README.md` 작성
- 13.4 설치 및 실행 방법 문서화
- 13.5 GitHub 저장소 반영
- 13.6 Ubuntu 실습 환경 백업
- 13.7 시스템 복구 방법 정리

### 제14장. 미션 4-2 연계 준비

- 14.1 미션 4-1 운영환경 유지
- 14.2 시스템 설정 정보 보존
- 14.3 관제 스크립트 및 로그 데이터 보존
- 14.4 미션 4-2 장애 진단 환경 인계

## 14. 실행 화면 및 시연
예정: SSH/방화벽/계정 권한 → Boot Sequence 5단계 및 Agent READY → 포트·monitor.sh → cron 로그 증가. 실제 캡처·시연 미검증.

## 15. 기능 시험 및 검증
계정별 접근 성공/차단, SSH 및 포트 정책, 앱 시작 및 종료, 프로세스·포트 비정상 시 exit 1, CPU>20%·MEM>10%·DISK>80% 경고, 로그 누적·회전·cron 실행을 검증할 계획이다.

[요구사항·시험 추적표](docs/evaluation/traceability.md). 시험 계획과 실제 결과를 구분한다. 현재 실행 증거는 미확인 상태이며 수치·PASS를 임의로 기입하지 않는다.

## 16. 평가 준비
[공식 평가 원문](docs/evaluation/criteria.md) · [요구사항 및 평가 추적표](docs/evaluation/traceability.md) · [미션 요구사항](docs/mission.md)

공식 체크리스트 19문항을 원문 순서대로 매핑했다. 평가 답변·전문가 질문·시연 근거는 평가 준비 단계에서 작성한다. 공식 채점 방식 및 점수는 확인되지 않았다.

## 17. 트러블슈팅
SSH 접속 단절, 앱 포트 충돌, 디렉터리 권한 실패, cron 환경 변수 및 로그 증가 여부를 우선 확인한다. 해결 기록은 실제 실습 후 작성한다.

## 18. 한계 및 확장 방향
제공 바이너리는 실행 대상이며 Bash 자동화가 핵심이다. Nginx 등 다른 대상에 적용하거나 중앙 로그 관리로 확장하는 것은 제안이며 실제 구현이 아니다.

## 19. 발표 및 포트폴리오
시스템 보안 및 인프라 자동화 역량: 실제 설정 검증, 로그 보존 및 운영 장애 대응 근거를 확보한 뒤 포트폴리오로 활용한다.

발표 슬라이드·대본·심화 질의응답·리허설은 미작성. 공개 시 실제 개인 기여·AI 협업·검증 증거 및 교육 자료 재배포 권한을 구분해 기록한다.

## 20. 개발 이력 및 참고 자료
기존 1~9장 교안 및 스크립트를 보존했고 공식 원문·평가 체크리스트를 확보했다. 이번 작업은 문서 표준화이며 실행·개인 기여 검증은 별도다.

[Git 이력](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commits/main/) · [원본 백업](backup/) · [기존 확정 목차](backup/README.md) · [공통 운영 지침](AGENTS.md). 기술 선택 기록·라이선스·사용자 직접 수행 기록은 확인 후 반영한다.
