# B4-1 Linux Monitor 발표 슬라이드

발표 기준 시간은 8분이다. [발표 대본](script.md) · [핵심 시연](demo.md) · [검증 원본](../evidence/verification.md) · [평가·코드·슬라이드 연결 지도](../evaluation/code-map.md)

## 01. 미션 목표

- 장애가 나면 앱이 떠 있는지, 지정 포트가 열려 있는지, 자원이 부족한지를 증거로 확인한다.
- 역할별 접근 권한과 SSH·방화벽 정책을 적용하고, 매분 관제 결과를 기록한다.
- 검증 범위는 필수 요구사항 11개와 공식 평가 문항 19개다. [미션 원문](../mission.md) · [평가 추적표](../evaluation/traceability.md)

## 02. 기술 선택

- Bash로 상태 검사와 로그 기록을 묶는다. `ps`, `/proc/<PID>/exe`, `ss`를 조합해 실행 파일과 리슨 소유자를 대조한다.
- SSH TCP 20022, Root 원격 로그인 차단, UFW TCP 20022·15034 허용을 전용 VM에서 확인했다.
- 공통 그룹은 업로드를 공유하고, 운영 그룹은 키와 로그를 관리한다. [실제 VM 구성](../evidence/verification.md#전용-vm-시험-결과)

## 03. 아키텍처

```mermaid
flowchart LR
    client["별도 실습 클라이언트"]
    subgraph guest["검증 전용 Ubuntu VM"]
        firewall["UFW"]
        firewall -->|"TCP 20022"| ssh["OpenSSH"]
        firewall -->|"TCP 15034"| app["제공 Agent · agent-admin"]
        schedule["agent-admin cron"] -->|"매분"| monitor["monitor.sh"]
        monitor -->|"프로세스·소켓 검사"| app
        monitor -->|"상태 조회"| firewall
        os["/proc · df"] -->|"자원 수치"| monitor
        monitor -->|"추가·회전"| log["monitor.log · .1~.9"]
    end
    client --> firewall
```

[실행 스크립트](../../bin/start-agent.sh) · [관제 코드](../../bin/monitor.sh) · [cron 일정](../../deploy/agent-admin.crontab)

## 04. 핵심 기능

- 앱 실행 파일의 PID와 `0.0.0.0:15034` 리슨 소유자가 일치해야 한다. 프로세스나 포트 확인이 실패하면 종료 코드 1이다.
- CPU·메모리·디스크가 각각 20%·10%·80%를 넘으면 경고하고 기록을 계속한다.
- 새 줄까지 합쳐 10,000,000바이트를 넘으면 회전한다. 활성 파일과 아카이브를 합쳐 최대 10개를 보존한다. [실제 관제 출력](../evidence/verification.md#관제-출력과-자원-경고) · [회전 시험](../evidence/verification.md#회전-경계와-동시-기록)

## 05. 실행 시연

- VM 기록에서 부트 5단계와 `Agent READY`를 확인한 뒤 리슨 주소·PID를 연결한다.
- 수동 표본과 cron 저널의 실행 계정을 맞춰 본다. 자동 실행 등록 후 17초에 2줄에서 3줄로 증가했다.

```text
[2026-12-12 05:05:32] PID:1576 CPU:46.92% MEM:42.02% DISK_USED:84%
[2026-12-12 05:06:06] PID:1576 CPU:10.50% MEM:17.97% DISK_USED:12%
```

전용 VM의 저장 로그이며 시각은 UTC다. [시연 절차](demo.md) · [실측 로그와 cron 실행](../evidence/verification.md#매분-cron과-관제-로그)

## 06. 시험·평가 근거

| 범위 | 확인 결과 |
|---|---|
| 필수 요구사항 | 검증 근거 11/11 PASS |
| 최종 전용 VM 시험 | 11 PASS, 0 FAIL |
| 평가 기능형 시험 | E01–E08, 8/19 PASS |
| 설명·시연 | E09–E19 근거·재현 자료 준비. 학습자 수행과 공식 채점 미확인 |

[공식 증거 8종](../evidence/verification.md#공식-증거-8종과-소스) · [평가 문항별 근거](../evaluation/traceability.md#평가-문항별-추적-원문-순서)

위 수치는 2026-12-12 기존 시험 기록이다. 2026-12-16의 보조 도구 개선은 [별도 격리 시험 기록](../evidence/improvement-verification.md)을 참고하며, 공식 문항의 추가 PASS 또는 실제 VM 재검증으로 합산하지 않는다.

## 07. 문제 해결

- 제공 바이너리는 `AGENT_KEY_PATH`에 디렉터리와 그 안의 `secret.key`를 요구했다. 실행 스크립트로 공식 `t_secret.key`의 경로를 받아 호환했다.
- 첫 VM의 SSH 검사에서 `/run/sshd`가 없어 종료 255가 발생했다. 게스트 준비 절차를 보완한 뒤 원본 이미지에서 새 디스크를 만들어 통과했다. [키 경로와 첫 VM 오류](../evidence/verification.md#공식-키-파일을-사용한-앱-실행)

## 08. 한계

- 실제 앱 시험은 x86_64 Ubuntu 전용 VM에서 수행했다. ARM64 실행과 사용자 소유 VM의 재현은 미확인이다.
- Nginx 전환, HTTP 응답 점검, 선택 과제인 시간 기준 압축·삭제는 현행 필수 구현의 검증 범위 밖이다.
- 실습 데이터와 기록의 전달 범위는 B4-2 인계 기록을 따른다. [B4-2 인계](../progress.md#b4-2-인계-및-남은-확인) · [확장 설명](../evaluation/explanations.md#b4-1-e17)

## 09. 실행 방법

1. 승인 전용 VM의 격리·복구 콘솔·역할별 권한을 확인한다.
2. `/srv/agent-app`에 제공 앱을 준비하고 `start-agent.sh`로 비루트 실행한다.
3. 관제를 수동 확인한 뒤 기존 일정에 중복 없이 매분 작업을 반영한다. 실행 기록과 로그 시각을 대조한다.

[앱 실행과 키 준비](../evidence/verification.md#공식-키-파일을-사용한-앱-실행) · [시연 명령](demo.md)

## 10. 질의응답

- 프로세스가 떠 있는데 왜 관제에 실패할 수 있나요?
- 임계값 초과에도 왜 기록을 계속하나요?
- 로그가 10개로 제한돼도 전체 디스크가 가득 찰 수 있나요?

[실제 코드에 근거한 답변](../evaluation/answers.md#b4-1-e18) · [추가 질문](../evaluation/expert-qa.md) · [모의 평가](../evaluation/rehearsal.md)
