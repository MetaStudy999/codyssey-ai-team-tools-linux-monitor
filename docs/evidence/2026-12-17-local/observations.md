# B4-1 로컬 수집 결과

- 수집 환경은 OrbStack의 Ubuntu 24.04.5 LTS, x86_64, LXC이며 프로세스 1은 systemd였다. 저장소는 `main`의 `0573b1f1874cd3b9e0f44be8210f4b792401883d`였다.
- 수집 구간은 2026-12-17 11:37:36~11:38:41 KST(UTC+09:00)이다. 두 운영 상태 조회의 간격은 65초였다.
- Codex가 한 실행기에서 읽기 전용 조회와 원본 복사, 공개용 발췌를 순서대로 수행했다. 앱이나 스크립트 실행, 설정 적용 및 서비스 재시작은 수행 범위에서 제외했다.

## 환경 및 패키지

`/etc/os-release`, `uname -a`, `systemd-detect-virt`, `timedatectl`, `df -P /`, `dpkg-query -W`를 수집했다. 설치 상태로 확인된 패키지 301개 중 미션 설치 목록의 19개가 모두 있었다. 루트 파일시스템 사용률은 2%였다.

| 주요 미션 패키지 | 설치 버전 |
|---|---|
| openssh-server | `1:9.6p1-3ubuntu13.20` |
| ufw | `0.36.2-6` |
| cron | `3.0pl1-184ubuntu2` |
| acl | `2.3.2-1build1.1` |
| iproute2 | `6.1.0-1ubuntu6.4` |
| procps | `2:4.0.4-4ubuntu3.3` |

## SSH

`sshd -t` 종료 0, `sshd -T`의 유효 설정은 `port 20022`, `permitrootlogin no`였다. 두 시점 모두 `ss -H -ltnp`에서 20022의 IPv4·IPv6 리슨을 확인했고 22 리스너는 발견되지 않았다. `ssh.service`와 `ssh.socket`은 둘 다 `active (running)`이었고 소켓은 `enabled`였다. 외부 로그인 시험의 기존 관측과 독립 VM 근거는 [최종 검증 보고서](../../submission/final-report-user-environment-20261217.md#3-공식-제출-필수-증거-8종)에서 확인할 수 있다.

## UFW

`ufw status verbose`는 두 번 모두 `active`를 반환했다. 기본 정책은 수신 거부, 송신 허용, 경유 거부다. `ufw show added`에 TCP 20022와 15034의 허용 규칙 두 건이 있었고 상태 출력에는 두 포트의 IPv4·IPv6 규칙이 있었다. `ufw.service`는 `active (exited)`였다. 이 결과는 유효 규칙을 확인한 것이며 패킷 차단 시험은 [기존 독립 VM 보고서](../2026-12-17-independent-vm.md)에 기록되어 있다.

## 역할 계정 및 접근 권한

| 조회 그룹 | 확인한 구성원 |
|---|---|
| `agent-common` | `agent-admin`, `agent-dev`, `agent-test` |
| `agent-core` | `agent-admin`, `agent-dev` |

| 경로 | 모드 | 소유자 | 그룹 |
|---|---|---|---|
| `/srv/agent-app` | `2750` | `agent-admin` | `agent-common` |
| `/srv/agent-app/bin` | `2750` | `root` | `agent-core` |
| `/srv/agent-app/upload_files` | `2770` | `agent-admin` | `agent-common` |
| `/srv/agent-app/api_keys` | `2770` | `agent-admin` | `agent-core` |
| `/var/log/agent-app` | `2770` | `agent-admin` | `agent-core` |
| `/srv/agent-app/bin/monitor.sh` | `750` | `agent-dev` | `agent-core` |
| `/var/log/agent-app/monitor.log` | `660` | `agent-admin` | `agent-core` |

`id`, `getent group`, `stat`, `getfacl -p`로 조회했다. 업로드·키·로그 디렉터리의 기본 접근 제어 목록(ACL)은 소유자와 그룹에 `rwx`, 기타 사용자에게 `---`를 지정했다. 세 디렉터리의 setgid도 확인했다. 설치된 `start-agent.sh`와 `monitor.sh`의 SHA-256은 기준 커밋의 저장소 파일과 일치했다. 이전 실제 파일 접근 시험 9/9의 근거는 [최종 검증 보고서](../../submission/final-report-user-environment-20261217.md#3-공식-제출-필수-증거-8종)에 있다.

## Agent App

- 보존된 앱 로그에 11:02:41과 11:20:36의 리슨 기록, 11:34:54의 종료 관련 메시지가 있었다. 종료 원인은 이 기록만으로 확인할 수 없다.
- 11:37:36과 11:38:41에 `ps`와 `/proc`에서 `agent-admin`의 앱 프로세스가 확인되지 않았고, `ss`에서도 TCP 15034 리스너가 없었다. 앱 이름에 해당하는 systemd 유닛은 유닛 목록에서 발견되지 않았다.
- 부트 점검 5/5, `Agent READY`, iMac에서의 15034 접속은 [이전 사용자 제공 터미널 기록](../../submission/final-report-user-environment-20261217.md#3-공식-제출-필수-증거-8종)에 있다. 수집 시점의 앱 가동 상태는 **미가동 관측**이다.

## 관제 로그

| 원본 | 크기 | 줄 수 | 저장된 기록 범위(KST) |
|---|---:|---:|---|
| `/var/log/agent-app/monitor.log` | 1,980바이트 | 30 | 11:04:57~11:34:02 |
| `/var/log/agent-app/agent_app.log` | 92,751바이트 | 1,248 | 11:02:41~11:34:54 |

두 파일의 수집 시점 전체 바이트를 각각 보존했고 두 채취본의 해시가 각 파일별로 일치했다. 수집 범위에서 회전분은 발견되지 않았다. `monitor.log` 30줄 모두 시각·프로세스 식별 번호(PID)·CPU·메모리·디스크 사용률 형식과 일치했다. 아래는 실제 마지막 세 줄이다.

```text
[2026-12-17 11:32:02] PID:12871 CPU:4.03% MEM:14.04% DISK_USED:2%
[2026-12-17 11:33:02] PID:12871 CPU:4.51% MEM:14.14% DISK_USED:2%
[2026-12-17 11:34:02] PID:12871 CPU:4.35% MEM:13.36% DISK_USED:2%
```

관제의 종료 0과 메모리 경고가 나온 수동 실행은 [이전 터미널 기록](../../submission/final-report-user-environment-20261217.md#3-공식-제출-필수-증거-8종)에 있다. 10,000,000바이트 경계 및 회전·유지 시험은 [기존 시험 근거](../verification.md)에서 확인할 수 있다. 운영 로그의 강제 회전과 이번 cron 실행의 종료 코드는 `NOT_VERIFIED`다.

## cron 및 저널

`crontab -u agent-admin -l`로 아래 매분 일정을 확인했다. `cron.service`는 두 번 모두 `active (running)` 및 `enabled`였다. `/etc/crontab`과 `/etc/cron.d`에서는 미션 명령이 따로 발견되지 않았다.

```cron
* * * * * AGENT_HOME=/srv/agent-app /srv/agent-app/bin/monitor.sh
```

| 조회 시각(KST) | 저널의 미션 실행 명령 건수 | 마지막 실행 기록 시각(KST) | 관제 로그 줄 수 |
|---|---:|---|---:|
| 11:37:36 | 31 | 11:37:01 | 30 |
| 11:38:41 | 32 | 11:38:01 | 30 |

저널에서 cron이 명령을 실행한 기록은 한 건 늘었고 관제 표본은 그대로였다. 이전 정상 운영 때 같은 65초 간격으로 관제 로그가 1→2줄 늘었다는 [사용자 터미널 기록](../../submission/final-report-user-environment-20261217.md#3-공식-제출-필수-증거-8종)이 있다. SSH 서비스·소켓, UFW, cron 및 시스템 로그 서비스의 조회 시점 보존 저널과 시스템 로그의 미션 관련 cron 행을 비공개로 보존했다. `b41-monitor` 식별자로 조회한 저널에는 보존된 항목이 없었다.

## 기존 자료 및 보호 백업

- 기준 커밋의 사용자 최종 보고서, 독립 VM, 초기 환경, 기존 검증 문서와 미션·평가 원문을 보존했다. 독립 VM 10/10 및 사용자 시험 48/48은 기존 기록이다. 이번 작업은 운영 환경의 읽기 전용 관측이다.
- 저장소와 접근 가능한 일반 자료 폴더를 대상으로 미션 식별자가 있는 캡처·터미널 내보내기 파일과 수집일의 화면 캡처 이름을 확인했다. 별도 원본 파일은 발견되지 않았다. 기존 문서에 보존된 터미널 발췌와 시험 기록을 근거로 연결했다.
- 보안 초기 설정, 역할 계정, 관리자 명령 정책의 보호 백업 세 곳과 각 필수 항목의 존재를 경로 메타데이터로 확인했다. 내부 파일과 정확한 현지 경로는 공개 자료에서 제외했다. 복원은 `NOT_VERIFIED`다.
- 비공개 목록 `collection.jsonl`은 원본 파일별 수집 시각·출처·용량·SHA-256·조회 종료 상태를 포함한다. 목록에 기록된 파일 63개와 목록 자체를 `SHA256SUMS`로 검증했다. 기록된 파일과 목록의 파일 모드는 `0600`, 디렉터리 모드는 `0700`이었다.
