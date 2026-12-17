# 미션 B4-1 · Linux Monitor

컴퓨터가 알아서 자기 상태를 점검하게 만들기 — 리눅스 서버의 보안·권한·자원 관제와 로그 자동화를 학습한다.

> 2026-12-17: 독립 Ubuntu VM 통합 시험 10/10 PASS. 사용자 iMac의 OrbStack Ubuntu 24.04.5 실습 환경에서 핵심 설정·앱 구동·관제·cron 자동 누적을 직접 확인했다(사용자가 제공한 터미널 기록). 일부 실패 분기와 학습자 설명·공식 채점은 별도 검증 범위다.

> 2026-12-17 11:37~11:38 KST에 B4-1 최종 로컬 백업과 B4-2 인수 증거를 보존했다. 이 시점에는 앱의 TCP 15034 리스너가 없었다. cron 실행 기록은 계속 추가됐고 관제 로그는 30줄로 유지됐다. [최종 백업 및 증거 8종·평가 19문항](docs/evidence/2026-12-17-local/README.md)

**대상별 바로가기:** [AI 평가·전문가](docs/evaluation/EVALUATION_GUIDE.md) · [입문자](#13-장별-따라하기) · [개발자](#12-빠른-시작) · [발표·포트폴리오](#19-발표-및-포트폴리오) · [AI 운영 지침](AGENTS.md)

[통합 개선 로드맵](ROADMAP.md) · [설계·함수 책임](docs/architecture/design.md) · [통합 운영 안내](docs/operations.md) · [평가·코드·발표 연결](docs/evaluation/code-map.md) · [최종 인수 점검](docs/evaluation/final-handoff.md) · **[최신 제출용 수행 내역서·평가 19문항](docs/submission/final-report-user-environment-20261217.md)** · [이전 제출 초안](docs/submission/final-report.md) · [발표·평가 최종 점검](docs/submission/presentation-review.md)

## 01. 프로젝트 소개
컴퓨터가 알아서 자기 상태를 점검하게 만들기 — 리눅스 서버의 보안·권한·자원 관제와 로그 자동화를 학습한다.

## 02. 프로젝트 기본 정보
| 항목 | 내용 |
|---|---|
| 미션 | B4-1 |
| 분야 | AI/SW 기초 · Linux와 OS |
| 학습시간 | 40시간 (공식 기준, 실제 투입 시간 아님) |
| 학습 목차 | 12장 (신규) |
| 필수/선택 | 필수 |
| 저장소 | https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor |

[공식 미션](docs/mission.md) · [공통 양식](README_TEMPLATE.md) · [맞춤형 운영 전략](docs/mission-profile.md)

## 03. 문제 정의
장애 발생 시 로그가 없으면 원인을 추적하기 어렵다. 다중 사용자 환경에서 최소 권한을 적용하고 시스템 상태를 자동 수집하여 장애 분석의 근거를 확보하는 것이 목표다.

## 04. 학습 목표
SSH·방화벽·계정/ACL, 환경 변수, Bash 상태 수집, cron 자동 실행 및 로그 보존의 이유와 동작을 설명한다.

## 05. 구현 현황
공식 미션 및 평가 원문과 현행 12장 목차를 유지한다. 관제는 [bin/monitor.sh](bin/monitor.sh), 매분 자동 실행 등록용 일정은 [deploy/agent-admin.crontab](deploy/agent-admin.crontab)에 있다. 제공 앱은 [bin/start-agent.sh](bin/start-agent.sh)를 통해 공식 키 파일 경로를 입력받는다. 격리 시험 결과와 사용자 VM 적용 조건은 진행 기록에서 확인할 수 있다.

[10단계 진행 현황](docs/progress.md)

## 06. 핵심 기능
필수: SSH 20022 및 Root 접속 차단, TCP 20022/15034 방화벽, 3계정/2그룹 및 권한, 앱 시작 점검, monitor.sh, 로그 10MB/10개 및 매분 cron. 선택: report.sh와 시간 기반 로그 보존.

## 07. 기술 스택
Ubuntu 22.04 LTS 또는 동등 환경, Bash, SSH, UFW 또는 firewalld(택1), ACL, cron; logrotate 또는 스크립트. 전용 VM에서는 UFW와 Bash의 자체 로그 회전을 사용하여 검증했다.

## 08. 시스템 아키텍처
**현재 기본 구현:** 격리 Linux 환경에서 SSH·방화벽과 권한을 설정하고 제공 Agent App(TCP 15034)을 기동한다. agent-admin의 매분 cron이 monitor.sh를 실행하여 프로세스·포트·자원 상태를 확인하고 정상 표본을 monitor.log에 기록한다.

[실제 구조와 선택 진단 흐름](docs/architecture/design.md#1-시스템의-책임과-흐름). 사전 설정 점검과 별도 시스템 로그 진단은 추가 보조 도구이며 기존 cron은 그대로다.

## 09. 내부 동작 원리
프로세스 및 포트 확인 실패 시 exit 1; 방화벽 비활성 및 CPU/MEM/DISK 초과는 경고만 출력; 정상 수집값을 타임스탬프·PID와 함께 기록한다.

## 10. 프로젝트 구조
[제공 ZIP](assets/agent-app.zip), [현행 관제 스크립트](bin/monitor.sh), [기존 관제 스크립트](backup/scripts/monitor.sh), [보관 교안](backup/docs/), [미션](docs/mission.md), [평가](docs/evaluation/criteria.md).

| 위치 | 책임 |
|---|---|
| bin/ | 기존 관제·앱 실행 및 선택 사전 점검·진단, [초기 패키지 준비](bin/mission-4-1-install-packages.sh) |
| config/ | [공식 환경 설정 예시](config/mission.env.example) |
| deploy/ | 기존 매분 cron 설정 |
| tests/ | 기능·격리·VM 시험 및 [개선 도구 시험](tests/improvement-test.sh) |
| docs/ | 설계·운영·교육·평가·증거·발표 |
| assets/·backup/ | 제공 원본 및 기존 자료 보존 |

[파일별 책임과 함수 지도](docs/architecture/design.md#2-저장소와-파일-책임)

## 11. 개발환경
Ubuntu 22.04 LTS 또는 동등 환경. CPU 아키텍처에 맞는 x86/ARM64 제공 파일 사용. 일반 계정 원칙, 필요한 경우에만 sudo. SSH/방화벽/계정 변경은 격리 VM 및 복구 접속 확보 후 실행.

## 12. 빠른 시작
새 격리 Ubuntu 22.04/24.04 LTS 실습 VM에서 Git이 없으면 먼저 `sudo apt-get update && sudo apt-get install -y git`을 실행한다. 운영 호스트에는 설치하지 않는다.

저장소 열기(기존 작업 폴더와 충돌하지 않는 위치에서 실행):

```bash
git clone https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor.git
cd codyssey-ai-team-tools-linux-monitor
```

저장소 루트에서 [초기 패키지 준비 스크립트](bin/mission-4-1-install-packages.sh)를 사용한다. `gh`(GitHub 명령줄 도구)와 `nano`(터미널 편집기)를 포함하며 이미 설치된 패키지는 건너뛴다.

```bash
bash bin/mission-4-1-install-packages.sh --check
bash bin/mission-4-1-install-packages.sh
```

첫 명령은 조회만 하고, 두 번째는 부족한 기본 패키지를 설치하므로 승인된 실습 VM에서만 실행한다. SSH 서버·UFW·cron은 VM 콘솔 및 스냅샷 확보 후 `--services` 옵션으로 별도 설치한다. 패키지 설치가 서비스를 시작할 수 있으므로 [제2장 실습](docs/labs/02-isolated-ubuntu-environment.md)과 제3장 안전 절차를 먼저 확인한다.

다음은 [초기 시스템 설정 스크립트](bin/mission-4-1-setup-system.sh)이다. 전용 Ubuntu VM 콘솔과 스냅샷을 확보하고 먼저 조회한다. 패키지의 `--services` 설치가 완료되어 있어야 한다.

```bash
sudo bash bin/mission-4-1-setup-system.sh all --check
sudo bash bin/mission-4-1-setup-system.sh ssh --apply
```

**별도 PC에서 일반 관리 계정으로 20022 포트 SSH 로그인 및 설정을 확인한 뒤**, 전용 VM 콘솔에서 방화벽과 계정을 각각 준비한다.

```bash
sudo bash bin/mission-4-1-setup-system.sh firewall --apply
sudo bash bin/mission-4-1-setup-system.sh users --apply
sudo bash bin/mission-4-1-setup-system.sh all --check
```

`--apply`마다 표시된 확인 문구를 직접 입력한다. 원격 SSH 연결 및 기존 충돌 정책은 자동 변경하지 않는다. [제3장 SSH·방화벽 실습](docs/labs/03-ssh-and-firewall.md) · [제4장 계정·그룹 실습](docs/labs/04-users-and-groups.md). 실제 로그인·외부 연결·접근 권한 검증은 별도 수행한다. `all`은 조회 전용이며 일괄 강제 변경은 금지한다.

저장소 루트에서 확인한다. 시스템 설정을 변경하지 않는다.

```bash
bash bin/check-config.sh
bash tests/monitor-test.sh
bash tests/improvement-test.sh
bash tests/system-setup-test.sh
```

첫 명령은 환경 변수 계약 검사이고 나머지는 격리 임시 파일/모의 데이터 시험이다. 신규 시스템 설정 시험은 실제 SSH·방화벽·사용자를 변경하지 않는다. 전용 VM 설치, 제공 앱의 키 경로 조건, cron 적용 및 복구는 [실행 및 인계 기록](docs/progress.md#전용-실습-vm-실행-및-b4-2-인계)과 [통합 운영 안내](docs/operations.md)를 따른다.

## 13. 장별 따라하기

공식 미션 및 평가항목을 근거로 구성한 12장 학습 목차이다. 기존 교안 12장과 실습 12장의 작성 완료 상태를 유지하고 실제 사용자 재현과 구분한다. 과거 자료는 [원본 백업](backup/)에서 참고한다. 공식 평가 질문 원문은 별도 평가 문서에 유지한다.

### 제1장. 미션 이해와 서버 운영 설계

[제1장 따라하기 교안](docs/chapters/01-mission-and-operations.md) · [제1장 실습](docs/labs/01-mission-and-operations.md) — 문서 작성 완료, 사용자 직접 실습 미검증.

- 1.1 미션 목표 및 필수 제출물
- 1.2 장애 대응에서 로그·권한·보안의 역할
- 1.3 목표 아키텍처와 전체 실습 순서

### 제2장. 격리 Ubuntu 실습 환경 구축

[제2장 따라하기 교안](docs/chapters/02-isolated-ubuntu-environment.md) · [제2장 실습](docs/labs/02-isolated-ubuntu-environment.md) — 문서 완료, 사용자 환경 및 패키지 19종 확인.

- 2.1 Ubuntu 22.04 LTS 또는 동등 환경 및 CPU 아키텍처 확인
- 2.2 실습 VM/컨테이너와 운영 호스트 분리
- 2.3 GitHub·필수 명령·제공 ZIP 확인
- 2.4 변경 전 백업·복구 접속 확보

### 제3장. SSH 보안과 방화벽 구성

[제3장 따라하기 교안](docs/chapters/03-ssh-and-firewall.md) · [제3장 실습](docs/labs/03-ssh-and-firewall.md) — 사용자 SSH 20022·Root 차단 설정 및 UFW 정책 확인; 실제 제3포트 차등 차단은 독립 VM 증거 참고.

- 3.1 SSH와 포트·리스닝·Root 원격 로그인 원리
- 3.2 SSH 20022 및 Root 차단 설정·검증
- 3.3 UFW 또는 firewalld 선택 및 TCP 20022/15034만 허용
- 3.4 접속 단절·포트 미개방 원인 분석 및 복구

### 제4장. 역할 기반 사용자·그룹 구성

[제4장 따라하기 교안](docs/chapters/04-users-and-groups.md) · [제4장 실습](docs/labs/04-users-and-groups.md) — 사용자 역할 계정·그룹 구성 확인.

- 4.1 Linux UID/GID와 최소 권한
- 4.2 agent-admin/dev/test 및 agent-common/core 생성
- 4.3 id를 통한 그룹·역할 확인

### 제5장. 디렉터리와 접근 제어

[제5장 따라하기 교안](docs/chapters/05-directory-and-access-control.md) · [제5장 실습](docs/labs/05-directory-and-access-control.md) — 사용자 디렉터리·ACL 및 실제 파일 접근 시험 9/9 확인.

- 5.1 AGENT_HOME 및 upload_files/api_keys/로그 디렉터리
- 5.2 소유자·그룹·모드·ACL의 차이
- 5.3 공유/보안 영역 R/W 및 테스트 계정 차단 검증

### 제6장. 제공 앱 실행 및 부트 점검

[제6장 따라하기 교안](docs/chapters/06-agent-boot-check.md) · [제6장 실습](docs/labs/06-agent-boot-check.md) — 사용자 Boot 5/5·Agent READY·15034 리슨 및 iMac 접속 확인.

- 6.1 agent-app.zip 및 아키텍처별 실행 파일 확인
- 6.2 AGENT_HOME/PORT/UPLOAD_DIR/KEY_PATH/LOG_DIR 및 t_secret.key 구성
- 6.3 일반 계정 Boot Sequence 5단계와 Agent READY
- 6.4 0.0.0.0:15034 LISTEN 확인 및 안전 종료

### 제7장. Bash 관제 스크립트와 정상 동작 확인

[제7장 따라하기 교안](docs/chapters/07-bash-health-check.md) · [제7장 실습](docs/labs/07-bash-health-check.md) — 격리 Bash 분기 시험 4/4 PASS, 사용자 정상 실행 확인(실제 앱 중단 후 실패 검사는 별도 시험).

- 7.1 Bash 조건문·함수·종료 코드 기초
- 7.2 프로세스 식별(pgrep/ps)과 포트 확인(ss 등)
- 7.3 비정상 exit 1 및 방화벽 경고 분리
- 7.4 $AGENT_HOME/bin/monitor.sh 소유자·그룹·750 검증

### 제8장. CPU·메모리·디스크 측정과 임계값

[제8장 따라하기 교안](docs/chapters/08-resource-metrics-and-thresholds.md) · [제8장 실습](docs/labs/08-resource-metrics-and-thresholds.md) — Bash 독립 시험 8/8 PASS, 사용자 자원 측정·MEM 초과 경고 및 기록 성공 확인.

- 8.1 자원 사용률 개념과 측정 도구 선택
- 8.2 CPU/MEM/root partition 사용률 수집·파싱
- 8.3 CPU>20%, MEM>10%, DISK>80% 경고 및 경계 조건

### 제9장. 로그 누적 및 용량 관리

[제9장 따라하기 교안](docs/chapters/09-log-append-and-rotation.md) · [제9장 실습](docs/labs/09-log-append-and-rotation.md) — 사용자 실제 로그 누적 및 임시 파일 회전·보존 시험 확인.

- 9.1 시간·PID·자원 수치 로그 형식
- 9.2 리다이렉션 >와 >>의 차이
- 9.3 monitor.log 권한·누적·10MB/10개 회전 검증
- 9.4 로그 급증 대응과 운영상 한계

### 제10장. cron 자동 실행과 운영 검증

[제10장 따라하기 교안](docs/chapters/10-cron-and-operational-verification.md) · [제10장 실습](docs/labs/10-cron-and-operational-verification.md) — 독립 VM 및 사용자 환경에서 매분 cron·로그 증가 확인.

- 10.1 cron/crontab·실행 계정·환경 변수
- 10.2 agent-admin 매분 실행 등록 및 경로 확인
- 10.3 1~2분 내 자동 로그 증가 검증
- 10.4 정상/비정상 시나리오 및 복구

### 제11장. 선택 과제: 통계 및 시간 기반 로그 보존

[제11장 따라하기 교안](docs/chapters/11-optional-statistics-and-retention.md) · [제11장 실습](docs/labs/11-optional-statistics-and-retention.md) — 선택 독립 시험 7/7 PASS, 운영 적용 미검증.

- 11.1 report.sh CPU/MEM/DISK 평균·최대·최소·샘플 수
- 11.2 선택 시간 구간 분석
- 11.3 7일 로그 압축·아카이브 이동·30일 삭제
- 11.4 권한 부족·파일 없음 등 안전한 예외 처리

### 제12장. 통합 검증 및 제출 자료 정리

[제12장 따라하기 교안](docs/chapters/12-integration-and-deliverables.md) · [제12장 실습](docs/labs/12-integration-and-deliverables.md) — 기존 관제 통합 분기 재시험 6/6 PASS, 전체 교안 12/12장 완료, 실제 인수 미검증.

- 12.1 필수 증거 8종 및 수행 내역서
- 12.2 monitor.sh 소스·재현 방법·검증 결과
- 12.3 기술 선택·Nginx 등 확장 가능성과 한계
- 12.4 실습 환경 복구 및 미션 4-2 관제 자료 인계

## 14. 실행 화면 및 시연
저장된 2026-12-12 전용 VM 실측: SSH/방화벽/계정 권한 → Boot Sequence 5단계 및 Agent READY → 포트·monitor.sh → cron 로그 증가. [시연 절차와 대체 기록](docs/presentation/demo.md). 신규 사용자 시연은 미검증.

## 15. 기능 시험 및 검증
기존 전용 VM에서 필수 11/11 PASS를 기록했다. 2026-12-16 개선 후보의 관제 시험 8/8, 보조 도구 시험 6/6에 실제 시스템 로그 전달 시험 2/2를 추가했다. [개발 브랜치 Actions #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49628682047) 및 [main 병합 후 Actions #4](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49631987702)에서 각각 16개 PASS를 확인했다. 로그 전달은 임시 GitHub Ubuntu 환경에서 가상 관제 출력과 실제 logger/journal을 사용한 결과이며 사용자 VM 전체 재시험은 아니다.

[기존 VM 증거](docs/evidence/verification.md) · [이번 시험 기록](docs/evidence/improvement-verification.md) · [요구사항·시험 추적표](docs/evaluation/traceability.md).

## 16. 평가 준비
[공식 평가 원문](docs/evaluation/criteria.md) · [요구사항 및 평가 추적표](docs/evaluation/traceability.md) · [미션 요구사항](docs/mission.md)

공식 체크리스트 19문항을 원문 순서대로 매핑했다. 기존 기능형 시험 E01~E08의 8/19 PASS와 E09~E19 학습자의 설명·시연 미검증을 구분한다. [평가·실제 코드·학습 장·발표 연결](docs/evaluation/code-map.md).

[실전 평가 안내](docs/evaluation/EVALUATION_GUIDE.md) · [답변](docs/evaluation/answers.md) · [기술 설명](docs/evaluation/explanations.md) · [실제 근거](docs/evaluation/evidence.md) · [재현 명령](docs/evaluation/reproduction.md) · [모의 평가](docs/evaluation/rehearsal.md) · [학습자 체크리스트](docs/evaluation/checklist.md). 학습자 숙달과 공식 채점은 미확인이다.

## 17. 트러블슈팅
SSH 접속 단절, 앱 포트 충돌, 디렉터리 권한 실패, cron 환경 변수 및 로그 증가 여부를 우선 확인한다. [통합 운영·장애 대응 안내](docs/operations.md#4-상태와-장애-대응표)를 참고한다. 사용자 실습 결과와 남은 복구 검증 범위는 [최신 보고서](docs/submission/final-report-user-environment-20261217.md)에 기록했다.

## 18. 한계 및 확장 방향
제공 바이너리는 실행 대상이며 Bash 자동화가 핵심이다. Nginx 등 다른 대상에 적용하거나 중앙 로그 관리로 확장하는 것은 제안이며 실제 구현이 아니다.

## 19. 발표 및 포트폴리오
실제 전용 VM에서 확인한 SSH·권한·앱 관제·로그 자동화를 발표 자료로 정리했다. 사용자 직접 리허설은 미확인이다.

[발표 슬라이드](docs/presentation/slides.md) · [8분 대본](docs/presentation/script.md) · [핵심 시연과 대체 경로](docs/presentation/demo.md) · [포트폴리오 요약](docs/presentation/portfolio.md)

## 20. 개발 이력 및 참고 자료
기존 1~9장 교안 및 스크립트를 보존했고 공식 원문·평가 체크리스트를 확보했다. [main 병합 커밋 5982fab](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/5982fab724bd5efa9c358655f85e775d3810d7fe)에서 기술 개선과 자동 시험을 완료했다. 사용자 직접 실습 기록은 [최신 보고서](docs/submission/final-report-user-environment-20261217.md)에 반영했다. 개인 기여 서술·공식 채점은 별도 확인한다.

[Git 이력](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commits/main/) · [원본 백업](backup/) · [이전 목차 원본(참고)](backup/README.md) · [공통 운영 지침](AGENTS.md). 기술 선택 기록·라이선스는 별도 확인하고, 사용자 직접 수행 기록은 최신 보고서를 참고한다.
