# codyssey-ai-team-tools-linux-monitor

> 공통 운영 지침 V1.0.0 적용. 기존 파일 전체는 [backup/](backup/)에 원본 그대로 보관했습니다. 기존 학습 목차와 순서를 유지합니다. 아래 기존 교안은 보관 자료이며 새 기준에 따른 검증은 별도 수행합니다.

- [AGENTS.md](AGENTS.md) · [미션 정보](docs/mission.md) · [진행 상태](docs/progress.md) · [기존 README](backup/README.md)
- 기존 [agent-app.zip](backup/assets/agent-app.zip), [monitor.sh](backup/scripts/monitor.sh)는 보관 경로에서 확인할 수 있습니다.
- 기존 실습의 파일 경로는 backup/ 기준으로 확인하세요. 최상위 경로에서 기존 명령이 동작한다고 가정하지 마세요.


## 미션 B4-1. 컴퓨터가 알아서 자기 상태를 점검하게 만들기

Linux Monitor (리눅스 시스템 관제 및 자동화)

# 따라하기 목차

## 제1장. 미션 이해

[제1장 상세 따라하기 — CH01-MISSION-INTRO.md](backup/docs/CH01-MISSION-INTRO.md)

- 1.1 미션 소개
- 1.2 학습 목표
- 1.3 미션 요구사항
- 1.4 핵심 기술 및 개념
- 1.5 전체 시스템 아키텍처
- 1.6 전체 개발 및 실행 과정

## 제2장. 개발환경 구축

[제2장 상세 따라하기 — CH02-DEVELOPMENT-ENVIRONMENT.md](backup/docs/CH02-DEVELOPMENT-ENVIRONMENT.md)

- 2.1 iMac 시스템 환경 확인
- 2.2 OrbStack 설치 및 환경 확인
- 2.3 미션 전용 Ubuntu 생성
- 2.4 Ubuntu 기본 환경 설정
- 2.5 필수 패키지 설치
- 2.6 GitHub 저장소 연결
- 2.7 제공 애플리케이션 파일 준비
- 2.8 개발환경 정상 작동 확인

## 제3장. 서버 보안 및 네트워크 설정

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

## 제4장. 사용자 및 그룹 관리

[제4장 상세 따라하기 — CH04-USER-GROUP-MANAGEMENT.md](backup/docs/CH04-USER-GROUP-MANAGEMENT.md)

- 4.1 리눅스 사용자 및 그룹 개념
- 4.2 운영 관리자 `agent-admin` 생성
- 4.3 개발자 `agent-dev` 생성
- 4.4 테스트 사용자 `agent-test` 생성
- 4.5 공통 그룹 `agent-common` 생성
- 4.6 핵심 그룹 `agent-core` 생성
- 4.7 사용자별 그룹 배정
- 4.8 사용자 및 그룹 설정 확인

## 제5장. 디렉터리 및 접근 권한 관리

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

## 제6장. 애플리케이션 실행 환경 구축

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

## 제7장. 시스템 관제 스크립트 개발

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

## 제8장. 로그 기록 및 관리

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

## 제9장. 시스템 자동 실행 설정

[제9장 상세 따라하기 — CH09-SYSTEM-AUTOMATION.md](backup/docs/CH09-SYSTEM-AUTOMATION.md)

- 9.1 Cron(예약 실행)의 개념과 원리
- 9.2 Cron 설치 및 서비스 실행
- 9.3 Crontab 설정 방법
- 9.4 `agent-admin` 자동 실행 등록
- 9.5 `monitor.sh` 매분 자동 실행
- 9.6 자동 로그 누적 확인
- 9.7 자동 실행 오류 해결

## 제10장. 통계 보고서 개발 (보너스)

- 10.1 `report.sh` 파일 생성
- 10.2 로그 데이터 읽기 및 분석
- 10.3 CPU 평균·최대·최소 계산
- 10.4 메모리 평균·최대·최소 계산
- 10.5 디스크 평균·최대·최소 계산
- 10.6 전체 데이터 샘플 수 계산
- 10.7 기간별 로그 분석 (추가 선택)
- 10.8 통계 보고서 출력

## 제11장. 로그 보존 자동화 (보너스)

- 11.1 로그 보존 정책 이해
- 11.2 7일 경과 로그 검색
- 11.3 로그 파일 압축
- 11.4 아카이브 디렉터리 생성
- 11.5 압축 로그 이동
- 11.6 30일 경과 아카이브 삭제
- 11.7 권한 및 예외 처리
- 11.8 로그 보존 자동화 실행

## 제12장. 통합 시험 및 문제 해결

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

## 제13장. 결과물 정리 및 저장

- 13.1 전체 소스코드 정리
- 13.2 요구사항 수행 내역서 작성
- 13.3 `README.md` 작성
- 13.4 설치 및 실행 방법 문서화
- 13.5 GitHub 저장소 반영
- 13.6 Ubuntu 실습 환경 백업
- 13.7 시스템 복구 방법 정리

## 제14장. 미션 4-2 연계 준비

- 14.1 미션 4-1 운영환경 유지
- 14.2 시스템 설정 정보 보존
- 14.3 관제 스크립트 및 로그 데이터 보존
- 14.4 미션 4-2 장애 진단 환경 인계
