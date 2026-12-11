# B4-1 제6장. 제공 앱 실행 및 부트 점검

> 공식 미션 기반 교안 V1.0. 실제 사용자 VM은 미검증.

[제5장](05-directory-and-access-control.md) · [공식 원문](../mission.md) · [실습](../labs/06-agent-boot-check.md)

## 학습 목표 및 준비

- 제5장까지의 안전 조건 및 공식 설정을 확인한다.
- 실제 프로세스·로그·포트/자원 관측을 설명하고 증거를 기록한다.
- 정상·실패·복구를 구분한다.

## 6.1 agent-app.zip 및 아키텍처별 실행 파일 확인

공식 제공 ZIP은 assets/agent-app.zip이다. Linux 게스트의 uname -m과 압축 목록을 비교한다. 원문에 명시된 agent-app-linux-x86 및 agent-app-linux-arm64 중 실제 아키텍처에 맞는 파일을 선택한다. 파일명과 실제 형식은 file로 대조한다. macOS나 Windows 호스트의 아키텍처만으로 게스트 실행 파일을 판단하지 않는다. ZIP 무결성 검사와 실행 성공은 다른 시험이다.

## 6.2 AGENT_HOME/PORT/UPLOAD_DIR/KEY_PATH/LOG_DIR 및 t_secret.key 구성

| 실제 환경 변수 | 값(제5장 설계 적용) |
|---|---|
| AGENT_HOME | /srv/agent-app |
| AGENT_PORT | 15034 |
| AGENT_UPLOAD_DIR | $AGENT_HOME/upload_files |
| AGENT_KEY_PATH | $AGENT_HOME/api_keys/t_secret.key |
| AGENT_LOG_DIR | /var/log/agent-app |

t_secret.key의 내용은 공식 실습 문자열 agent_api_key_test 한 줄이다. 실제 서비스 비밀키는 사용하지 않는다. 4-2는 AGENT_KEY_PATH에 디렉터리를 지정하지만 4-1은 파일 경로를 지정한다. 제5장의 그룹 정책을 유지한다.

## 6.3 일반 계정 Boot Sequence 5단계와 Agent READY

부트 시퀀스(Boot Sequence)는 실행 조건을 순차 확인하는 과정이다. 원문 기준 일반 계정으로 실행하고 5단계 모두 [OK], 마지막 Agent READY를 확인한다. 실제 출력 문구와 단계는 앱 로그를 근거로 기록한다. 관리 권한으로 디렉터리를 준비하는 것과 Root로 앱을 실행하는 것은 다르다.

```mermaid
flowchart LR
 A[제공 ZIP과 CPU 확인] --> B[경로·키·권한]
 B --> C[일반 계정 시작]
 C --> D[5단계 OK와 READY]
 D --> E[TCP 15034 LISTEN]
 E --> F[Ctrl+C 종료]
```

## 6.4 0.0.0.0:15034 LISTEN 확인 및 안전 종료

0.0.0.0은 모든 IPv4 인터페이스를 의미한다. 외부 공개가 필요하지 않으므로 제3장의 전용 격리 네트워크 및 방화벽 정책을 유지한다. ss로 리슨 주소·포트와 실제 프로세스를 대조한다. READY만으로 리슨을 증명할 수 없으며 다른 프로세스가 해당 포트를 사용하는지 확인한다. 앱 종료는 공식 요구대로 Ctrl+C이다. 종료 후 해당 프로세스와 포트가 사라졌는지 확인한다. 실제 앱 동작과 장애 원인은 사용자 VM에서 증거를 수집한 후 판단한다.

## 평가 연결

[B4-1-E04](../evaluation/EVALUATION_GUIDE.md#b4-1-e04) · [B4-1-E18](../evaluation/EVALUATION_GUIDE.md#b4-1-e18)

[추적표](../evaluation/traceability.md). 실제 근거 NOT_VERIFIED.

## 이해 확인

1. 4-1 키 변수는 파일인가? — 그렇다. 4-2와 다르다.
2. READY만으로 포트가 열린 것인가? — 아니다. ss로 확인한다.
3. 앱 실행 계정은? — 일반 계정.
4. 종료 방법은? — Ctrl+C 후 잔류 확인.

## 다음 장

제7장. Bash 관제 스크립트와 정상 동작 확인.
