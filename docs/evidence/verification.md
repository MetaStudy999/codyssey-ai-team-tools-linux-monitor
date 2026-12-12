# B4-1 요구사항 수행 내역 및 시험 근거

[공식 미션](../mission.md) · [평가 추적표](../evaluation/traceability.md) · [진행 기록](../progress.md)

## 시험 환경

이 기록의 가상머신은 B4-1 검증 전용이다. QEMU의 소프트웨어 CPU 모방(TCG)으로 Ubuntu Minimal 24.04 LTS x86_64를 실행했다. 서명과 SHA-256을 확인한 원본 이미지에 쓰기 분리 디스크를 연결했다. 원본 이미지에서 새 디스크를 만드는 방식과 직렬 콘솔을 복구 수단으로 마련했다. SSH·방화벽 시험 클라이언트는 게스트 내부의 별도 네트워크 공간에 두었다. 호스트 방향으로 포트를 전달하지 않았다. [Ubuntu 이미지](https://cloud-images.ubuntu.com/minimal/releases/noble/release/) · [cloud-init의 QEMU 실행 안내](https://docs.cloud-init.io/en/latest/howto/launch_qemu.html)

## 재현 명령

깨끗한 스냅샷과 직렬 콘솔을 갖춘 전용 Ubuntu QEMU 게스트에서 수행한다. 게스트 호스트명은 `b41-disposable-lab`, DMI 일련번호는 `B41-DISPOSABLE-20261212`다. [시험 스크립트](../../tests/monitor-vm.sh)는 세 조건과 관리자 권한을 확인한 뒤에만 계정·SSH·방화벽·cron을 변경한다. 호스트에서 이 스크립트를 실행할 필요는 없다. 앞선 실행이 계정이나 정책을 바꿨다면 새 쓰기 분리 디스크에서 다시 시작한다.

시험 입력은 `bin/monitor.sh`, `bin/start-agent.sh`, `deploy/agent-admin.crontab`, `assets/agent-app.zip`, `tests/monitor-vm.sh`다. 이번 실행에서는 이 파일만 게스트의 `/mnt/b41`에 읽기 전용으로 연결했다. 게스트 준비 및 실행 명령은 다음과 같다.

```bash
apt-get update
apt-get -y --no-install-recommends install acl cron openssh-server openssh-client ufw unzip procps iproute2 sudo
bash /mnt/b41/tests/monitor-vm.sh /mnt/b41
```

`apt-get` 두 줄은 전용 게스트 콘솔의 관리자 권한으로만 실행한다. 검증 스크립트에는 각 시험의 확인 명령과 실패 조건이 포함되어 있다.

## 공식 키 파일을 사용한 앱 실행

공식 키 파일은 `$AGENT_HOME/api_keys/t_secret.key`에 일반 파일로 유지한다. 제공 x86 바이너리는 `AGENT_KEY_PATH`가 디렉터리이고, 그 안에 `secret.key`가 있을 때만 부트를 통과했다. 호환 실행 스크립트는 호출자가 지정한 공식 파일 경로를 검증하고, 바이너리를 시작할 때만 환경 변수에 디렉터리를 전달한다. 같은 디렉터리 안의 상대 심볼릭 링크 `secret.key -> t_secret.key`를 사용해 키를 두 번 만들 필요 없이 접근 제어 범위를 유지했다.

전용 실습 VM에서 그룹과 디렉터리를 준비하고 기존 파일을 확인한 뒤 적용한다. 아래 첫 줄은 저장소에서 신규 실행 경로에 설치할 때 사용한다. 두 번째 줄은 `secret.key`가 없는 상태에서만 실행하며, 이미 존재하면 경로를 확인한다.

```bash
sudo -n install -o root -g agent-core -m 750 bin/start-agent.sh /srv/agent-app/bin/start-agent.sh
sudo -n -u agent-admin ln -sT t_secret.key /srv/agent-app/api_keys/secret.key
sudo -n -u agent-admin env AGENT_HOME=/srv/agent-app AGENT_PORT=15034 AGENT_UPLOAD_DIR=/srv/agent-app/upload_files AGENT_KEY_PATH=/srv/agent-app/api_keys/t_secret.key AGENT_LOG_DIR=/var/log/agent-app /srv/agent-app/bin/start-agent.sh
```

실행 계정은 `agent-admin`이다. 전용 VM 콘솔에서 수동 실행을 끝낼 때 Ctrl+C를 사용한다.

별도 사용자 네임스페이스에서 `unshare --user --map-root-user -- bash bin/start-agent.sh`를 실행했다. 루트로 보이는 실행은 앱을 시작하기 전에 종료 코드 2와 `Run the supplied app as non-root agent-admin.`을 반환했다.

## 첫 VM 실행의 환경 오류

2026-12-12 04:59 UTC에 계정·그룹, 접근 제어 목록(ACL), 스크립트 권한, 호환 링크 누락 거부, 제공 앱 부트, UFW 비활성 경고를 확인했다. 이어서 `sshd -t`가 `Missing privilege separation directory: /run/sshd`를 반환해 게스트 시험이 종료 코드 255로 중단됐다. 검증 스크립트에서 게스트의 SSH 런타임 디렉터리를 준비한 뒤 원본 이미지 위에 새 쓰기 분리 디스크를 만들어 다시 검증했다.

## 전용 VM 시험 결과

재검증은 2026-12-12 05:04:09 UTC에 시작했다. 게스트는 Ubuntu 24.04.5 LTS, 커널 `6.8.0-155-generic`이며 OpenSSH `1:9.6p1-3ubuntu13.20`, UFW `0.36.2-6`, ACL `2.3.2-1build1.1`, cron `3.0pl1-184ubuntu2`를 사용했다. 서명 검증한 베이스 이미지의 SHA-256은 `998917f30f02a11770923b651ee0b8526b54096b375981b4b3d1fbf232e59b60`이다.

검증한 소스는 [1a40d2c6](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/1a40d2c69cd187250b7e406920152463ae8ddf8d)이다. 최종 VM 시험은 **11건 PASS, 0건 FAIL**, 게스트 검증 종료 코드는 0이었다. 별도로 루트 실행 거부 1건과 Bash 문법·ShellCheck가 통과했다. 첫 VM의 SSH 준비 오류 1건은 최종 집계와 구분했다.

### 계정·권한 및 앱 부트

```text
uid=1001(agent-admin) gid=1003(agent-admin) groups=1003(agent-admin),1001(agent-common),1002(agent-core)
uid=1002(agent-dev) gid=1004(agent-dev) groups=1004(agent-dev),1001(agent-common),1002(agent-core)
uid=1003(agent-test) gid=1005(agent-test) groups=1005(agent-test),1001(agent-common)
ALLOW agent-test read/write /srv/agent-app/upload_files
DENY agent-test read/write /srv/agent-app/api_keys
DENY agent-test read/write /var/log/agent-app
agent-dev:agent-core:750 /srv/agent-app/bin/monitor.sh
[1/5] Checking User Account               [OK]
[2/5] Verifying Environment Variables     [OK]
[3/5] Checking Required Files             [OK]
[4/5] Checking Port Availability          [OK]
[5/5] Verifying Log Permission            [OK]
Agent READY
```

`getfacl`에서 세 디렉터리의 기본 그룹 권한과 다른 사용자 접근 차단을 확인했다. `agent-admin`과 `agent-dev`는 세 경로 모두 읽기·쓰기에 성공했다. `agent-admin`은 관제를 실행했고 `agent-test`는 실행 권한이 없었다. 앱의 리슨 소켓은 `0.0.0.0:15034`, 게스트 PID는 `1576`이었다. 공식 파일 경로를 넘긴 실행 스크립트로 부트했으며, 호환 링크를 준비하기 전에는 종료 코드 2로 거부했다.

### SSH 20022 및 Root 접속 차단

`sshd -t`와 `sshd -T -C user=root,host=b41-client,addr=192.0.2.2`를 사용했다. `ss`에서 20022 리슨과 22 리슨 부재를 확인했다. 게스트 내부의 별도 클라이언트에서 공개 키로 `agent-admin` 접속 및 `id -un` 실행을 확인하고 Root 접속 거부를 관측했다. [Ubuntu OpenSSH 안내](https://ubuntu.com/server/docs/how-to/security/openssh-server/)

```text
port 20022
permitrootlogin no
root@192.0.2.1: Permission denied (publickey).
PASS T02/E01 SSH 20022 non-root success and root denied
```

### UFW 허용·차단

게스트에서 `ufw status verbose`로 활성 상태, 기본 인바운드 거부 및 TCP 20022·15034 허용을 확인했다. 두 포트의 IPv4 접속은 별도 클라이언트에서 성공했다. 15035에 임시 리스너를 두어 UFW 적용 전에는 접속이 가능했고, 적용 후에도 리스너가 살아 있는 상태에서 접속이 차단됐다. [Ubuntu UFW 안내](https://ubuntu.com/server/docs/how-to/security/firewalls/)

```text
Status: active
Default: deny (incoming), allow (outgoing), disabled (routed)
20022/tcp                 ALLOW IN    Anywhere
15034/tcp                 ALLOW IN    Anywhere
20022/tcp (v6)            ALLOW IN    Anywhere (v6)
15034/tcp (v6)            ALLOW IN    Anywhere (v6)
PASS T03/E02 UFW permits SSH and app, denies a reachable third TCP port
```

### 관제 출력과 자원 경고

`agent-admin`에게 정확한 UFW 상태 조회 명령만 허용했다. 첫 관제 실행은 UFW 비활성 경고를 출력하고 로그를 남겼다. 두 번째 실행은 UFW 활성 상태에서 전용 게스트에 제한된 CPU·메모리·디스크 부하를 주었다. 각 항목이 임계값을 초과했고, 세 경고를 출력한 뒤 로그를 추가했다. 동일값에서는 경고하지 않는 규칙과 10 MB·10개 회전은 [직전 시험](../progress.md#시험-명령과-실제-결과)에 기록되어 있으며 관제 코드와 회전 설정의 변경이 없다.

```text
[OK] Agent process found
[OK] Agent LISTEN port 15034 (PID:1576)
[WARNING] UFW inactive
[2026-12-12 05:04:27] PID:1576 CPU:49.07% MEM:19.18% DISK_USED:12%
[OK] UFW active
[WARNING] CPU 46.91943128% > 20%
[WARNING] MEM 42.02160614% > 10%
[WARNING] DISK_USED 84% > 80%
[2026-12-12 05:05:32] PID:1576 CPU:46.92% MEM:42.02% DISK_USED:84%
```

### 매분 cron과 관제 로그

`crontab -u agent-admin`으로 저장소의 매분 일정을 등록했다. `journalctl -u cron`에서 실행 계정을 대조했다. 05:05:50 UTC 등록 후 17초에 기록이 2줄에서 3줄로 증가한 것을 관측했다. 로그의 자동 표본 시각은 05:06:06 UTC였다. 시험을 마칠 때 서비스 설정의 SIGINT로 앱을 종료했고 TCP 15034가 해제됐다. 이후 검증 VM이 정상 종료했다.

```text
* * * * * AGENT_HOME=/srv/agent-app /srv/agent-app/bin/monitor.sh
cron started 2026-12-12T05:05:50Z, lines 2 -> 3, wait 17 seconds
2026-12-12T05:06:01+00:00 b41-disposable-lab CRON[2321]: (agent-admin) CMD (AGENT_HOME=/srv/agent-app /srv/agent-app/bin/monitor.sh)
[2026-12-12 05:04:27] PID:1576 CPU:49.07% MEM:19.18% DISK_USED:12%
[2026-12-12 05:05:32] PID:1576 CPU:46.92% MEM:42.02% DISK_USED:84%
[2026-12-12 05:06:06] PID:1576 CPU:10.50% MEM:17.97% DISK_USED:12%
PASS T10/E07 real agent-admin cron append within 120 seconds
B41-VM-END 0
```

## 공식 증거 8종과 소스

| 번호 | 요구 증거 | 전용 VM 근거 |
|---|---|---|
| 1 | SSH 20022 및 Root 원격 접속 차단 | [실제 리슨과 접속](#ssh-20022-및-root-접속-차단) |
| 2 | 방화벽 활성 및 TCP 20022·15034 허용 | [별도 클라이언트에서 허용 포트와 제3포트 차단](#ufw-허용차단) |
| 3 | 계정 3개와 그룹 2개 | [실제 사용자와 그룹](#계정권한-및-앱-부트) |
| 4 | 디렉터리와 ACL | [역할별 읽기·쓰기 성공 및 거부](#계정권한-및-앱-부트) |
| 5 | 부트 5단계와 Agent READY | [공식 키 파일을 사용한 실제 부트](#계정권한-및-앱-부트) |
| 6 | 관제 실행 결과 | [프로세스·포트·자원·경고](#관제-출력과-자원-경고) |
| 7 | 지정 경로의 누적 로그 | [실측 3줄](#매분-cron과-관제-로그) |
| 8 | 매분 cron 및 자동 증가 | [실행 계정과 증가 전후](#매분-cron과-관제-로그) |

자동화 소스는 [monitor.sh](../../bin/monitor.sh), [공급 앱 실행 스크립트](../../bin/start-agent.sh), [cron 일정](../../deploy/agent-admin.crontab)이다. 사용자 소유 VM의 설치·재현과 학습자 시연은 미확인이다.

## 이전 격리 시험의 관제 근거

아래 결과는 기존 실행 기록과 시험 코드에서 확인한 것이다. 전용 VM의 실측과 회전 시험의 임시 파일 경로를 구분한다. [이전 실행 명령 및 결과](../progress.md#시험-명령과-실제-결과)

### 관제의 정상·실패 분기

`timeout 30s bash tests/monitor-live.sh`에서 제공 x86 앱의 정상 리슨과 관제 기록 2줄을 확인했다. 앱을 끝낸 뒤 관제는 종료 코드 1을 반환했고 줄 수는 2였다. 별도 네트워크에서 앱을 실행했을 때 관제는 실행 파일을 볼 수 있었으나 자기 네트워크에서 리슨 소켓을 찾지 못했다. 이 경우에도 종료 코드 1과 로그 2줄 유지를 확인했다. [격리 시험의 조건과 검사](../../tests/monitor-live.sh#L78) · [관제의 프로세스·포트 조건](../../bin/monitor.sh#L190)

### 회전 경계와 동시 기록

`bash tests/monitor-test.sh`의 실제 임시 파일 시험에서 두 번 누적, 정확히 10,000,000바이트에서 회전 보류, 초과 시 `.1` 생성, 활성 파일을 포함한 총 10개 유지, 두 동시 기록의 보존, 심볼릭 링크 거부를 확인했다. 경계·개수 시험은 희소 파일의 논리 크기를 이용했다. 이 시험에는 격리 임시 파일만 사용했다. [임시 파일 시험](../../tests/monitor-test.sh#L33) · [잠금·회전·추가 쓰기 코드](../../bin/monitor.sh#L118)
