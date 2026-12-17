# B4-1 독립 Ubuntu VM 실제 통합 검증 보고서

- 완료: 2026-12-17 07:27:19 KST (GitHub 로그: 2026-12-16 22:27:19 UTC)
- 제품 기준: `c295dbea9d8bb50b2f7abb868a7dae6388ce9f33`
- 검증 후보: `635b091231f02bbf52f03df3e74177494ffbd61c`
- 결과: **실제 통합 10/10 PASS, 종료 코드 0**
- [1차 실제 VM 실행(실패)](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49918705749)
- [2차 실제 VM 실행(성공)](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49919749954/job/153854883341)
- [Bash 품질 검사(성공)](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49919750002)

## 환경/안전
- GitHub 표준 호스팅 실행기에서 QEMU 독립 x86_64 VM, Ubuntu 24.04.5 LTS, Linux 6.8.0-155-generic, systemd, 전용 직렬 콘솔 ttyS0.
- 공식 Ubuntu 이미지 서명 검증: D2EB44626FDDC30B513D5BB71A5D6C4C7DB87C81, SHA-256 `998917f30f02a11770923b651ee0b8526b54096b375981b4b3d1fbf232e59b60`.
- 읽기 전용 원본 이미지 + 쓰기 분리 qcow2 디스크, 저장소 읽기 전용 연결, 외부 공개 포트 없음. 실습 VM 식별 확인 후에만 테스트 콘솔의 확인 문구를 자동 입력. 사용자의 기존 PC/컨테이너는 변경하지 않음.
- 내부 별도 네트워크 이름공간의 클라이언트에서 실제 SSH 및 TCP 접속을 시험했다. 별도 물리 PC에서 사람이 직접 로그인한 것은 아니다.
- 실습 VM만 설정을 변경했으며 정상 종료 후 임시 디스크를 정리한다. 지속 운영 서버나 사용자 실습용 영구 VM을 생성한 것은 아니다.

## 1차 발견 및 수정
1차 실행에서 V01/02 통과 후 UFW 초기 상태에 표시되는 `(None)`을 기존 규칙으로 잘못 판단하여 자동 변경이 안전하게 중단되었다. UFW 규칙 삭제 등의 우회는 하지 않았다.
- 수정: `bin/mission-4-1-setup-system.sh`의 빈 규칙 표시 파서가 `None` 및 `(None)`을 지원하고, 빈 표시와 규칙이 뒤섞이면 거부한다. 다른 허용 규칙이나 충돌은 계속 거부한다.
- `tests/system-setup-test.sh`에 실제 초기 빈 상태와 모순 상태의 회귀 시험을 추가했다. 34/34 모의/읽기 전용 시험 통과.
- 직렬 콘솔의 CR(캐리지 리턴) 반복을 완료 마커 처리에서 허용하도록 실행기 오류 처리도 보완했다.
- 2차 독립 VM 실행에서 실제 방화벽과 이후 단계까지 모두 통과했다.

## 실제 검증 결과

| ID | 항목 | 증거 | 결과 |
|---|---|---|---|
| V01 | 초기 패키지 설치 및 조회 | gh 2.45.0, GNU nano 7.2 | PASS |
| V02 | SSH 20022 및 Root 차단 | 일반 계정 b41-check 로그인, Root Permission denied, 유효 설정 PermitRootLogin no 및 22 포트 미리슨 | PASS |
| V03 | UFW 설정 | 활성, 수신 기본 차단/송신 허용, 20022와 15034 IPv4·IPv6 규칙 확인, IPv4 SSH 재접속 성공, 별도 15035 리슨 포트 차단 | PASS |
| V04 | 사용자/그룹 생성 및 통합 조회 | agent-admin/agent-dev/agent-test, agent-common/agent-core, all --check | PASS |
| V05 | 디렉터리 접근 제어 및 소유권 | upload_files 모두 읽기·쓰기 허용, api_keys/로그는 admin/dev만 허용, test 차단, monitor.sh agent-dev:agent-core:750 및 실행 권한 확인 | PASS |
| V06 | 앱 실제 시작 | 원본 앱 시작 검사 5/5, Agent READY, 비-root agent-admin 프로세스 TCP 15034, 클라이언트 접속 성공 | PASS |
| V07 | 관제 | PID 2765, CPU 42.86%, MEM 13.73%, 디스크 12%; UFW active, monitor.log 1줄 기록 및 CPU/MEM 임계 초과 경고 | PASS |
| V08 | cron | agent-admin 예약 작업 실행, monitor.log 1→2줄(60초) | PASS |
| V09 | 로그 회전 | 별도 실제 임시 파일의 정확한 10 MB 경계, 최대 10개 파일, 동시 기록, 심볼릭 링크 거부 등 확인 | PASS |
| V10 | 앱 종료 | 15034 리슨 해제 | PASS |

로그의 핵심 종료 마커:
```text
B41-VM-INTEGRATION-PASS 10/10
B41-SYSTEM-VM-END 0
reboot: Power down
HOST-PASS: guest completed and shut down; temporary disk will be removed
```

## 재현 방법과 범위
- `tests/launch-system-vm.sh`, `tests/system-setup-vm.sh`, `.github/workflows/independent-vm.yml`.
- 검증 전용 브랜치에서만 실행되며 호스팅 실행기 외 환경은 실행하지 않도록 제한한다.
- 실제 로그 회전은 운영 로그가 아닌 분리된 임시 파일에서 확인하였다. IPv6 방화벽 규칙 상태는 확인하였으나 별도 IPv6 클라이언트 접속은 미검증이다. 설정 백업 및 원본 디스크 보존은 적용하였지만 실제 고의 장애에 의한 복구 재현은 이번 10개 항목에 포함하지 않았다.
- 다른 작업자의 기존 보고서 및 진행 기록은 유지하고, 이 보고서를 새 경로에 추가하였다. 사용자 PC에서의 직접 재현 및 장기 운영은 별도 검증 범위이다.
- main에 병합하지 않았다. 검증 시작 후 main에 다른 작업자의 문서 두 건만 추가된 것이 확인되어, 해당 이력은 보존한다.
