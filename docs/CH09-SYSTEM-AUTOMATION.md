# 제9장. 시스템 자동 실행 설정

> 미션 B4-1 — Linux Monitor(리눅스 시스템 관제 및 자동화)
>
> 대상: 리눅스 예약 실행을 처음 배우는 입문자
>
> 목표: agent-admin의 Crontab에 monitor.sh를 매분 실행하도록 등록하고, 직접 명령을 입력하지 않아도 1~2분 내 정상 측정 로그가 쌓이는지 확인한다.

[전체 따라하기 목차](../README.md) | [이전 장: 제8장 로그 기록 및 관리](CH08-LOGGING-MANAGEMENT.md) | [제8장 관제 스크립트](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/364c50fe1502cfbf97876a8f531c86c589cf9ba0/scripts/monitor.sh)

## 시작하기 전에

이 장은 제2~8장의 실습을 완료한 미션 전용 Ubuntu 머신 codyssey-linux-lab을 기준으로 합니다. 기존 MCP 서버, 터널, Codex 실행기가 운영되는 머신은 변경하지 않습니다.

| 항목 | 기준 |
|---|---|
| 실행 계정 | agent-admin (일반 사용자) |
| 실행 파일 | /home/agent-admin/agent-app/bin/monitor.sh |
| 파일 소유자:그룹 | agent-dev:agent-core |
| 파일 권한 | 750 |
| 실행 주기 | 매분 |
| 자원 측정 로그 | /var/log/agent-app/monitor.log |
| 로그 보존 | 제8장의 파일당 10MB, 현재 파일 포함 10개 |
| 콘솔 진단 기록 | 시스템 로그의 b4-1-monitor 태그 (교재에서 선택한 방식) |

- 제8장의 관제 스크립트는 변경하지 않습니다. Cron은 그 파일을 정해진 시각에 실행하는 역할만 합니다.
- 예약 등록은 실제 시스템 변경입니다. 관리자 승인 및 비대화형 sudo 권한이 필요합니다. 암호 입력을 강제하거나 권한을 우회하지 않습니다.
- 다른 사용자의 Crontab, /etc/crontab, /etc/cron.d 및 기존 예약 작업을 덮어쓰지 않습니다.
- 제공 앱은 제6장 방식으로 먼저 실행해야 합니다. Cron은 이 미션에서 제공 앱을 자동 시작하거나 자동 복구하는 기능이 아닙니다.
- 실습 중에는 Ubuntu 머신이 켜져 있어야 합니다. Mac의 절전, 머신 중지, 재부팅 등으로 서비스가 멈추면 예약 실행도 멈출 수 있습니다.
- 복사 버튼을 눌러 코드 블록만 터미널에 붙여넣습니다. 예상 출력은 입력하지 않습니다. 오류가 발생하면 해당 단계에서 멈춥니다.

| 실행 창 | 사용자 | 역할 |
|---|---|---|
| 터미널 A | agent-admin | 제공 앱 실행 및 Ctrl+C 종료 |
| 터미널 B | 기존 실습 진행자 | Cron 설정, 예약 등록 및 로그 확인 |

Mac에서는 터미널마다 `orb -m codyssey-linux-lab`으로 접속합니다. 독립 VM을 사용하는 경우 해당 실습 VM의 직접 콘솔을 엽니다.

## 장별 세부 목차

- [9.1 Cron(예약 실행)의 개념과 원리](#91-cron예약-실행의-개념과-원리)
- [9.2 Cron 설치 및 서비스 실행](#92-cron-설치-및-서비스-실행)
- [9.3 Crontab 설정 방법](#93-crontab-설정-방법)
- [9.4 agent-admin 자동 실행 등록](#94-agent-admin-자동-실행-등록)
- [9.5 monitor.sh 매분 자동 실행](#95-monitorsh-매분-자동-실행)
- [9.6 자동 로그 누적 확인](#96-자동-로그-누적-확인)
- [9.7 자동 실행 오류 해결](#97-자동-실행-오류-해결)

## 9.1 Cron(예약 실행)의 개념과 원리

### 개념 이해

매분 사람이 직접 monitor.sh를 실행한다면 1시간에 60번, 하루에 1,440번 명령을 입력해야 합니다. Cron을 이용하면 컴퓨터가 정해진 시각에 대신 실행할 수 있습니다.

| 용어 | 쉽게 이해하기 |
|---|---|
| Cron | 리눅스에서 예약된 시각에 명령을 실행하는 기능 |
| Daemon(데몬) | 뒤에서 계속 동작하며 서비스를 제공하는 프로그램 |
| cron.service | Ubuntu에서 Cron 데몬을 관리하는 systemd 서비스 |
| Crontab | 사용자별 예약 실행 목록 및 관리 명령 |
| systemd | 운영체제의 서비스 시작·종료 등을 관리하는 도구 |
| Journal | systemd의 시스템 실행 기록 저장소 |
| PATH | 명령어 실행 파일을 찾는 디렉터리 목록 |

```mermaid
flowchart TD
    U["agent-admin의 Crontab"] --> C["cron.service: 매분 예약 확인"]
    C --> M["agent-admin 권한으로 monitor.sh 실행"]
    M --> H{"제공 앱과 15034 포트 정상?"}
    H -->|아니오| E["오류 / 종료 코드 1"]
    H -->|예| R["CPU·메모리·디스크 측정 및 경고"]
    R --> L["monitor.log에 정상 측정 누적"]
    M --> J["logger: 시스템 진단 기록"]
    L --> ROT["제8장: 10MB / 최대 10개 유지"]
```

Cron은 정확한 분 경계에서 실행을 시도하는 예약 기능이지 실시간 처리 보장 기능은 아닙니다. 시스템 부하, 서비스 상태 등에 따라 지연될 수 있습니다. 일반적인 매분 Cron 작업은 머신이 꺼져 있었던 기간의 누락 데이터를 소급하여 만들지 않습니다.

### 실습 1 — 머신, 계정 및 시간 확인

Ubuntu 터미널 B:

```bash
hostname
whoami
id
date
cat /etc/os-release
ps -p 1 -o comm=
```

| 명령 | 설명 |
|---|---|
| hostname | 현재 실습 머신 이름 확인 |
| whoami | 현재 사용자 확인 |
| id | 사용자·그룹 식별 번호 확인 |
| date | 시스템 날짜와 시간 확인 |
| cat /etc/os-release | Linux 배포판 정보 조회 |
| ps -p 1 -o comm= | 시스템 초기 프로세스의 이름 확인 |

예상 조건: 머신 이름 codyssey-linux-lab, Ubuntu, 초기 프로세스 systemd, 실습 진행자 일반 계정. 실제 출력이 다르면 관리자 변경 실습을 하지 않습니다.

### 실습 2 — 공통 안전 검사 함수

이후 명령은 같은 Bash 셸에서 실행합니다. 새 터미널을 열었다면 이 함수를 다시 정의하세요.

```bash
lab_guard() {
  [ "$(uname -s)" = Linux ] &&
  [ "$(hostname)" = codyssey-linux-lab ] &&
  [ "$(id -u)" != 0 ] &&
  grep -qx 'ID=ubuntu' /etc/os-release &&
  [ "$(ps -p 1 -o comm=)" = systemd ] &&
  sudo -n true || {
    echo "[STOP] 미션 전용 Ubuntu와 관리자 권한을 확인하세요." >&2
    return 1
  }
}
lab_guard && echo "[OK] 실습 대상 확인"
```

- &&는 앞 조건이 성공할 때만 다음 조건을 검사합니다.
- sudo -n true는 암호 없이 허용된 관리자 명령을 실행할 수 있는지 확인합니다.
- return 1은 함수가 실패했다는 뜻입니다.
- 이 함수는 머신을 식별하는 보조 장치입니다. 이름이 일치한다고 실제로 격리된 머신이라는 보장은 아니므로 본인의 전용 머신인지 반드시 확인합니다.

## 9.2 Cron 설치 및 서비스 실행

### 실습 3 — 설치 상태 확인

```bash
command -v crontab
dpkg-query -W -f='${Status}\n' cron
systemctl status cron.service --no-pager
```

- command -v는 명령이 존재하는지 확인합니다.
- dpkg-query -W는 설치 패키지를 조회합니다. -f는 출력 형식입니다. Status가 install ok installed이면 설치된 상태입니다.
- systemctl status는 서비스의 현재 상태를 표시합니다.
- --no-pager는 별도 페이지 보기 프로그램 없이 결과를 표시합니다.

Cron이 없다면 다음 실습을 진행합니다. 이미 설치되어 있다면 불필요하게 다시 설치하지 않습니다. cronie 등 다른 예약 실행 구현을 사용하는 환경이라면 충돌 가능성을 먼저 확인합니다. 이 교재는 Ubuntu의 cron 패키지를 기준으로 합니다.

### 실습 4 — Cron 패키지 설치(없는 경우에만)

```bash
lab_guard &&
sudo -n apt-get update &&
sudo -n env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-remove cron
```

| 명령 또는 옵션 | 설명 |
|---|---|
| apt-get update | 패키지 목록 갱신 |
| apt-get install | 지정한 패키지 설치 |
| -y | 일반 설치 확인 질문에 동의 |
| --no-remove | 기존 패키지 제거가 필요하면 중단 |
| DEBIAN_FRONTEND=noninteractive | 패키지 설정 중 대화형 질문 최소화 |

이 명령은 신규 실습 머신에만 적용합니다. 패키지 설치 중 Cron이 자동 시작될 수 있습니다. 다른 서비스까지 업그레이드하거나 삭제하지 않습니다.

### 실습 5 — Cron 서비스 활성화 및 실행

먼저 이전 서비스 상태를 기록해 두세요.

```bash
systemctl is-enabled cron.service
systemctl is-active cron.service
```

승인된 전용 머신에서 다음을 실행합니다.

```bash
lab_guard &&
sudo -n systemctl enable --now cron.service &&
systemctl is-enabled cron.service &&
systemctl is-active cron.service
```

- enable은 일반적인 부팅 시 서비스가 자동 시작되도록 등록합니다.
- --now는 지금도 서비스를 시작합니다.
- is-enabled는 부팅 시 활성화 여부, is-active는 현재 실행 여부를 확인합니다.

예상 출력: enabled, active. enable 상태만으로 현재 동작 중이라는 뜻은 아니므로 두 결과를 모두 확인합니다. 이미 active라면 불필요한 restart를 하지 않습니다.

OrbStack에서 systemd 서비스가 지원되지 않거나 실행 실패가 반복된다면 독립 Ubuntu VM에서 실습하세요. 기존 MCP 머신의 서비스를 대신 변경하지 않습니다.

## 9.3 Crontab 설정 방법

### 예약 시간의 다섯 칸

```text
분   시   일   월   요일   실행할 명령어
*    *    *    *    *     ...
```

| 위치 | 허용값(기본) | 설명 |
|---|---|---|
| 1. 분 | 0~59 | 매시간 몇 분 |
| 2. 시 | 0~23 | 하루 중 몇 시 |
| 3. 일 | 1~31 | 한 달 중 며칠 |
| 4. 월 | 1~12 | 몇 월 |
| 5. 요일 | 0~7 | 일요일은 0 또는 7 |

별표(*)는 해당 칸의 모든 값을 의미합니다. 다섯 칸이 모두 별표이면 매분 실행을 예약합니다.

| 예약 예시 | 의미 |
|---|---|
| * * * * * | 매분 |
| */5 * * * * | 5분마다 |
| 0 * * * * | 매시간 정각 |
| 0 9 * * 1-5 | 월~금 오전 9시 |

요일과 날짜를 둘 다 제한할 때에는 Cron의 특수한 OR(또는) 규칙이 적용될 수 있으므로 복잡한 일정은 매뉴얼을 확인합니다. 이번 미션은 매분 예약만 사용합니다.

### 사용자별 Crontab과 시스템 Crontab 차이

| 구분 | 사용자별 Crontab | 시스템 Crontab |
|---|---|---|
| 위치/관리 | crontab 명령으로 관리 | /etc/crontab 또는 /etc/cron.d |
| 시간 필드 뒤 | 바로 실행 명령 | 실행 사용자 이름을 추가한 뒤 명령 |
| 이번 미션 | 사용 | 변경하지 않음 |

원본 미션은 agent-admin 계정의 Crontab 등록을 요구합니다. Root의 Crontab에 넣거나 별도의 systemd timer로 대체하지 않습니다.

### 실습 6 — 현재 Crontab 조회

```bash
lab_guard && sudo -n env LC_ALL=C crontab -u agent-admin -l
```

- -u agent-admin은 대상 계정을 지정합니다.
- -l은 예약 목록 조회입니다.
- LC_ALL=C는 오류 메시지를 비교하기 쉬운 영문 형식으로 지정합니다.

처음이면 no crontab for agent-admin이라는 출력과 종료 코드 1이 나올 수 있습니다. 이는 아직 목록이 없다는 뜻입니다. 다른 권한 오류나 시스템 오류를 빈 Crontab으로 취급하면 기존 예약을 잃을 수 있으므로 구분합니다.

사용자가 직접 편집하는 명령은 `sudo -n crontab -u agent-admin -e`입니다. -e는 편집을 뜻합니다. 하지만 이 장에서는 복사·붙여넣기 방식으로 기존 내용을 백업하고 확인한 뒤 등록하기 위해 아래의 안전한 파일 등록 절차를 사용합니다.

Cron은 평소 로그인 셸과 다른 환경에서 명령을 실행합니다. 따라서 절대경로를 사용하고, monitor.sh 자체의 PATH 설정을 유지합니다. 비이스케이프된 % 문자는 Crontab에서 특별한 의미를 가지므로 date 형식을 예약 줄에 직접 넣지 않습니다.

## 9.4 agent-admin 자동 실행 등록

### 실습 7 — 실행 파일과 계정 상태 확인

```bash
lab_guard &&
id agent-admin &&
sudo -n stat -c '%a %U:%G %n' /home/agent-admin/agent-app/bin/monitor.sh &&
sudo -n -u agent-admin -- test -x /home/agent-admin/agent-app/bin/monitor.sh &&
sudo -n -u agent-admin -- bash -n /home/agent-admin/agent-app/bin/monitor.sh &&
sudo -n -u agent-admin -- test -w /var/log/agent-app &&
echo "[OK] 스크립트 및 로그 권한 확인"
```

예상 파일 정보: 750 agent-dev:agent-core. bash -n은 실행하지 않고 문법만 검사합니다. 제8장과 동일한 소스인지 확인할 수 있습니다.

```bash
sudo -n git hash-object /home/agent-admin/agent-app/bin/monitor.sh
```

제8장 Git 객체 식별값:

```text
50cafad5fb7414bfbdb9434613a7e19531cd079e
```

다른 값이 나오면 제8장 배치 여부 또는 사용자 수정 내역을 확인합니다. 임의로 원본으로 덮어쓰지 않습니다.

제4장의 agent-admin은 비밀번호 인증을 잠근 일반 계정입니다. 비밀번호가 잠겨 있는 것과 계정 자체가 만료된 것은 다릅니다. Cron 실행이 거부되는 경우 계정 만료 및 PAM(인증·계정 정책 모듈)을 확인해야 하며 비밀번호 잠금을 임의로 해제하지 않습니다.

```bash
sudo -n passwd -S agent-admin
sudo -n chage -l agent-admin
```

passwd -S는 비밀번호 상태만 표시하고, chage -l은 계정 및 비밀번호 만료 정책을 조회합니다.

### 실습 8 — Cron과 비슷한 환경에서 수동 시험

터미널 A에서 제6장의 제공 앱을 실행하고 Agent READY를 확인합니다. 터미널 B에서:

```bash
sudo -n -u agent-admin -H -- /usr/bin/env -i \
  HOME=/home/agent-admin LOGNAME=agent-admin USER=agent-admin \
  SHELL=/bin/sh PATH=/usr/sbin:/usr/bin:/sbin:/bin \
  /home/agent-admin/agent-app/bin/monitor.sh
```

- env -i는 환경 변수를 비운 뒤 필요한 값만 설정합니다.
- HOME은 운영 계정 홈, LOGNAME과 USER는 사용자 이름입니다.
- SHELL은 기본 명령 해석기, PATH는 실행 파일 검색 경로입니다.

이 명령은 Cron 환경과 유사한 조건에서 실행하는 수동 시험입니다. 실제 Cron이 실행했다는 증거는 아닙니다. 정상이라면 [INFO] Log appended와 종료 코드 0을 확인할 수 있습니다. UFW 상태 UNKNOWN은 제7장의 승인된 조회 권한을 확인해야 하는 경고입니다.

### 실습 9 — 진단 로그 전달 확인

Cron은 화면이 없는 상태로 실행됩니다. 매번 콘솔 출력을 버리기보다는 시스템 로그에 기록하여 오류를 찾을 수 있도록 합니다. 정형화된 자원 기록은 제8장의 monitor.log에만 누적합니다.

```bash
command -v logger
sudo -n -u agent-admin -- /usr/bin/logger -t b4-1-monitor 'CH09 logging channel test'
sudo -n journalctl -t b4-1-monitor -n 5 --no-pager
```

logger는 시스템 로그에 메시지를 보내는 도구입니다. -t는 검색용 태그를 붙입니다. journalctl -t는 해당 태그로 검색하고 -n 5는 최근 5개, --no-pager는 바로 출력하는 옵션입니다.

시험 메시지가 보이지 않으면 시스템 로그 수집 상태와 접근 권한을 확인합니다. rsyslog를 사용하는 환경에서는 /var/log/syslog에 기록될 수도 있습니다. 어떤 로그에도 남지 않는다면 진단 기록 확인이 미완료입니다. 별도의 무제한 파일에 콘솔 출력을 계속 추가하지 않습니다.

## 9.5 monitor.sh 매분 자동 실행

### 등록할 정확한 예약 한 줄

```cron
* * * * * /bin/bash -o pipefail -c '/home/agent-admin/agent-app/bin/monitor.sh 2>&1 | /usr/bin/logger -t b4-1-monitor'
```

| 구성 | 설명 |
|---|---|
| * * * * * | 매분 실행 |
| /bin/bash -o pipefail -c | Bash로 지정 명령을 실행하고 파이프 안의 오류도 종료 상태에 반영 |
| monitor.sh | 제8장에서 구현한 실제 관제 및 로그 기록 |
| 2>&1 | 표준 오류를 표준 출력과 같은 통로에 합침 |
| 파이프와 logger | 콘솔 메시지를 시스템 로그에 전달 |
| -t b4-1-monitor | 진단 로그를 구분하는 태그 |

이 예약은 자원 로그를 별도 명령으로 또 쓰지 않습니다. monitor.sh가 이미 로그 기록과 순환을 관리하므로 중복 기록을 방지합니다. Bash의 pipefail은 관제나 logger 중 어느 한쪽의 오류가 최종 명령 상태에 반영되도록 합니다. Cron 데몬이 해당 종료 코드를 매번 상세히 기록한다고 가정하지 않습니다.

### 실습 10 — 기존 목록을 보존하면서 예약 등록

**Ubuntu 터미널 B에서 아래 전체 블록을 한 번 복사합니다.** 먼저 기존 Crontab을 비공개 백업으로 저장하고, 이번 줄만 추가한 내용의 차이를 확인합니다. 마지막 YES 입력 전까지 예약을 변경하지 않습니다.

다른 사람이 동시에 agent-admin의 Crontab을 편집하지 않는 전용 실습 환경에서 진행합니다. 이 절차는 사전에 다시 비교하지만 별도의 원자적 편집 잠금을 제공하는 것은 아닙니다.

```bash
(
  set -e
  set -o pipefail
  lab_guard || exit 1
  [ "$(systemctl is-active cron.service)" = active ] || exit 1
  TARGET=/home/agent-admin/agent-app/bin/monitor.sh
  [ "$(sudo -n stat -c '%U:%G:%a' "$TARGET")" = agent-dev:agent-core:750 ] || exit 1
  sudo -n test -f "$TARGET" && ! sudo -n test -L "$TARGET" || exit 1
  sudo -n -u agent-admin -- bash -n "$TARGET"
  [ "$(sudo -n git hash-object "$TARGET")" = 50cafad5fb7414bfbdb9434613a7e19531cd079e ] || exit 1

  umask 077
  BACKUP=$(mktemp -d "$HOME/b4-1-cron-backup.XXXXXXXX")
  ENTRY=$(cat <<'CRON_ENTRY'
* * * * * /bin/bash -o pipefail -c '/home/agent-admin/agent-app/bin/monitor.sh 2>&1 | /usr/bin/logger -t b4-1-monitor'
CRON_ENTRY
  )

  snapshot() {
    local out="$1" err="$2" state="$3" rc
    if sudo -n env LC_ALL=C crontab -u agent-admin -l > "$out" 2> "$err"; then
      printf 'present\n' > "$state"
    else
      rc=$?
      if [ "$rc" -eq 1 ] && [ ! -s "$out" ] &&
         [ "$(cat "$err")" = 'no crontab for agent-admin' ]; then
        printf 'absent\n' > "$state"
      else
        cat "$err" >&2
        return 1
      fi
    fi
  }

  snapshot "$BACKUP/before.cron" "$BACKUP/before.err" "$BACKUP/before.state"
  printf '백업 위치: %s\n' "$BACKUP"

  COUNT=$(grep -Fxc -- "$ENTRY" "$BACKUP/before.cron" || true)
  if [ "$COUNT" -gt 1 ]; then
    echo "[STOP] 동일 예약이 여러 개 있습니다."; exit 1
  fi

  if awk -v entry="$ENTRY" '
      /^[[:space:]]*#/ {next}
      $0 != entry && /monitor[.]sh|b4-1-monitor/ {found=1}
      END {exit !found}
    ' "$BACKUP/before.cron"; then
    echo "[STOP] 기존 관제 관련 예약이 있습니다. 직접 확인하세요."
    exit 1
  fi

  if [ "$COUNT" -eq 1 ]; then
    echo "[OK] 이미 같은 예약이 한 번 등록되어 있습니다. 변경 없음."
    exit 0
  fi

  if grep -Eq '^[[:space:]]*SHELL[[:space:]]*=' "$BACKUP/before.cron"; then
    echo "[STOP] 기존 SHELL 환경 설정을 먼저 검토하세요."
    exit 1
  fi

  cat "$BACKUP/before.cron" > "$BACKUP/proposed.cron"
  if [ -s "$BACKUP/proposed.cron" ]; then
    printf '\n' >> "$BACKUP/proposed.cron"
  fi
  printf '%s\n' "$ENTRY" >> "$BACKUP/proposed.cron"

  echo "=== 변경 내용(추가할 예약) ==="
  diff -u "$BACKUP/before.cron" "$BACKUP/proposed.cron" || [ "$?" -eq 1 ]
  printf '기존 예약 보존과 추가 줄을 확인했다면 YES 입력: '
  IFS= read -r ANSWER
  [ "$ANSWER" = YES ] || { echo "취소: 예약 변경 없음"; exit 0; }

  snapshot "$BACKUP/current.cron" "$BACKUP/current.err" "$BACKUP/current.state"
  cmp -s "$BACKUP/before.state" "$BACKUP/current.state" &&
  cmp -s "$BACKUP/before.cron" "$BACKUP/current.cron" || {
    echo "[STOP] 확인 중 기존 예약이 변경되었습니다."; exit 1;
  }

  sudo -n crontab -u agent-admin "$BACKUP/proposed.cron"
  snapshot "$BACKUP/after.cron" "$BACKUP/after.err" "$BACKUP/after.state"
  cmp -s "$BACKUP/proposed.cron" "$BACKUP/after.cron" || {
    echo "[STOP] 저장한 내용과 조회 결과가 다릅니다. 백업 확인 필요."; exit 1;
  }
  echo "[OK] 기존 예약 보존 및 매분 실행 등록 확인"
)
```

| 명령/문법 | 자세한 설명 |
|---|---|
| set -e / pipefail | 일반적인 명령 오류나 파이프 실패에서 중단 |
| umask 077 | 백업 파일을 실습 진행자 중심으로 제한 |
| mktemp -d | 중복되지 않는 새 백업 폴더 생성 |
| cat <<'CRON_ENTRY' | 예약 한 줄을 변수에 정확히 저장 |
| snapshot | 기존 예약 목록과 오류, 목록 존재 여부를 분리해서 저장하는 함수 |
| grep -Fxc | 전체 줄이 정확히 일치하는 예약 수를 계산 |
| awk | 기존 다른 관제 예약 후보를 검사 |
| diff -u | 변경 전·후 내용의 차이 표시 |
| cmp -s | 두 파일 내용이 같은지 조용히 비교 |
| read -r | 사용자가 입력한 YES 여부를 확인 |
| crontab -u 사용자 파일 | 해당 사용자의 예약 목록을 지정 파일 전체로 설치 |

Crontab은 지정 파일로 설치할 때 기존 목록 전체를 교체하므로, 반드시 이전 목록을 포함한 proposed.cron을 사용합니다. 이 절차는 기존 내용을 그대로 복사한 뒤 새 줄 하나를 추가합니다. 기존 목록이 없을 때와 조회 오류를 구분하고, 기존에 같은 예약이 있으면 중복 생성하지 않습니다.

다른 경로의 실행기가 monitor.sh를 간접 호출하는 경우 단순 문자열 검사로 모든 중복 예약을 찾아낼 수 없습니다. 실습 진행자가 기존 예약과 /etc/crontab, /etc/cron.d의 관련 항목을 읽기 전용으로 먼저 확인해야 합니다. 불명확한 작업이 있으면 중단합니다.

백업 디렉터리의 경로를 개인 실습 노트에 기록합니다. 예약 목록에 민감한 설정이 있을 수 있으므로 공개 GitHub에 올리지 않습니다.

### 실습 11 — 등록 상태 조회

```bash
sudo -n crontab -u agent-admin -l
systemctl is-active cron.service
```

예상: 위의 예약 한 줄이 정확히 한 번 포함되고 cron.service는 active입니다. 등록했다고 해서 아직 예약 실행 자체가 성공한 것은 아닙니다. 다음 절에서 실제 자동 기록을 확인합니다.

Crontab 변경 후 일반적으로 cron.service를 재시작할 필요는 없습니다. Cron이 변경된 예약 목록을 읽습니다.

## 9.6 자동 로그 누적 확인

### 실습 12 — 자동 실행 전 기준값 기록

제공 앱은 터미널 A에서 계속 실행 중이어야 합니다. 터미널 B에서 제8장 실습을 완료하여 monitor.log가 이미 존재하는지 확인합니다.

```bash
sudo -n -u agent-admin -- tail -n 3 /var/log/agent-app/monitor.log
sudo -n -u agent-admin -- wc -l /var/log/agent-app/monitor.log
sudo -n stat -c 'inode=%i size=%s mtime=%y' /var/log/agent-app/monitor.log
date '+%Y-%m-%d %H:%M:%S %Z'
```

- tail -n 3은 최신 3줄을 읽습니다.
- wc -l은 기록 줄 수를 셉니다.
- stat의 %i는 inode(파일 식별 번호), %s는 바이트 길이, %y는 최종 수정 시각입니다.
- date의 %Z는 시간대 표시입니다.

이후에는 monitor.sh를 수동 실행하지 않습니다. 다른 자동 실행 작업이 같은 파일에 기록하지 않는 것도 확인합니다.

### 실습 13 — 1~2분 동안 실제 자동 실행 관찰

Ubuntu 터미널 B:

```bash
sleep 125
sudo -n -u agent-admin -- tail -n 5 /var/log/agent-app/monitor.log
sudo -n -u agent-admin -- wc -l /var/log/agent-app/monitor.log
sudo -n stat -c 'inode=%i size=%s mtime=%y' /var/log/agent-app/monitor.log
sudo -n journalctl -t b4-1-monitor --since '3 minutes ago' --no-pager
```

sleep 125는 사용자가 실습 터미널에서 약 2분을 기다리는 명령입니다. Cron의 분 경계와 1초 CPU 측정 및 잠금 대기를 고려한 관찰 시간입니다. sleep 동안에도 Ubuntu와 앱은 실행 중이어야 합니다.

예상 로그 형식:

```text
[2026-12-12 10:00:01] PID:1234 CPU:25.30% MEM:5.20% DISK_USED:23%
[2026-12-12 10:01:01] PID:1234 CPU:18.70% MEM:6.10% DISK_USED:23%
[2026-12-12 10:02:01] PID:1234 CPU:27.50% MEM:8.40% DISK_USED:23%
```

위 숫자와 날짜는 예시이며 실제 측정값이 아닙니다. 약 1분 간격의 새 기록과 Cron 진단 로그의 [INFO] Log appended를 함께 확인하세요. 실제 실행 시각이 항상 1초로 고정되는 것은 아닙니다.

10MB 경계에서 순환했다면 현재 파일의 줄 수나 크기가 줄어들 수 있습니다. 이때는 inode 변경과 보관 파일의 최신 기록을 함께 확인합니다.

```bash
sudo -n -u agent-admin -- ls -lh /var/log/agent-app
sudo -n -u agent-admin -- tail -n 3 /var/log/agent-app/monitor.log
```

자동 실행의 확인 기준은 다음과 같습니다.

| 확인 대상 | 정상 목표 |
|---|---|
| agent-admin Crontab | 매분 예약 정확히 한 번 |
| cron.service | active |
| 제공 앱 | Agent READY 및 TCP 15034 LISTEN |
| 실제 기록 | 수동 실행 없이 1~2분 동안 새 정상 측정 로그 |
| 진단 기록 | Cron 또는 시스템 로그에서 실행 확인 |

### 실습 14 — Cron 실행 기록 조회

```bash
sudo -n journalctl -u cron.service --since '5 minutes ago' --no-pager
sudo -n journalctl -t b4-1-monitor -n 30 --no-pager
```

첫 명령은 Cron 서비스와 관련된 시스템 기록, 둘째는 monitor.sh가 logger로 전달한 콘솔 메시지를 확인합니다. 실제 시스템 로그 구성에 따라 첫 명령에 개별 작업 CMD 기록이 표시되지 않을 수 있습니다.

rsyslog 기반 환경에서 /var/log/syslog가 존재하는 경우:

```bash
sudo -n sh -c 'test -f /var/log/syslog && grep -E "CRON|b4-1-monitor" /var/log/syslog | tail -n 30'
```

다른 사용자의 민감한 명령이 함께 보일 수 있으므로 전체 시스템 로그를 공개 레포에 복사하지 않습니다. 자동 실행 증빙에는 해당 미션의 실행 시각, 사용자, 정상 로그 등 필요한 부분만 기록합니다.

## 9.7 자동 실행 오류 해결

### 실습 15 — 앱이 멈췄을 때의 동작 확인

이 단계는 정상 자동 실행을 먼저 확인한 뒤 미션 전용 머신에서만 합니다. 터미널 A에서 본인이 실행한 제공 앱을 Ctrl+C로 종료합니다. Cron 설정은 변경하지 않습니다.

터미널 B에서:

```bash
ss -ltn '( sport = :15034 )'
sleep 75
sudo -n journalctl -t b4-1-monitor --since '2 minutes ago' --no-pager
sudo -n -u agent-admin -- tail -n 3 /var/log/agent-app/monitor.log
```

예상: 앱 프로세스 또는 소켓 이상 ERROR 기록이 나타나고, 관제 스크립트는 종료 코드 1을 반환합니다. 제8장의 설계대로 새로운 정상 자원 기록을 만들지 않습니다. 기존 로그 파일은 유지됩니다. 이것은 Cron 장애가 아니라 관제 대상 앱의 장애입니다.

제6장 방식으로 제공 앱을 다시 시작하고 다음 예약 시각 이후 정상 측정 기록이 다시 쌓이는지 확인합니다. 이 실습을 위해 방화벽을 끄거나 다른 프로세스를 강제로 종료하지 않습니다.

### 문제 해결 표

| 증상 | 확인 및 조치 |
|---|---|
| crontab: command not found | cron 패키지 설치 확인 |
| no crontab for agent-admin | 실제로 예약이 없는 경우 등록 절차 수행 |
| Permission denied 또는 sudo 오류 | 승인된 실습 진행자 권한 확인. 암호 우회 금지 |
| cron.service inactive/failed | systemctl status 및 journalctl -u cron.service 확인 |
| 예약이 있는데 로그 없음 | 앱 실행, 사용자 권한, 스크립트 해시·문법, 진단 로그 순서대로 확인 |
| 수동 실행만 성공 | Cron 환경의 절대경로, HOME, PATH, PAM 및 Crontab 형식 확인 |
| Agent app process not found | 제6장의 제공 앱 실행 및 실제 바이너리 확인 |
| Agent does not own 0.0.0.0:15034 LISTEN | 제7장의 소켓 및 PID 확인 |
| UFW status unknown | 제7장의 승인된 최소 조회 권한 확인 |
| Log append/rotation failed | 제8장의 로그 권한·잠금·용량 확인 |
| 계정 만료 또는 PAM 오류 | passwd -S, chage -l, 시스템 로그 조회 후 관리자 정책 확인. 계정을 무조건 잠금 해제하지 않음 |
| 동일 로그가 여러 번 기록됨 | 사용자별 Crontab과 시스템 예약의 중복 확인. 임의 전체 삭제 금지 |
| 머신 절전·중지 중 기록 누락 | 실습 머신과 호스트의 실행 상태 확인. 누락 데이터를 꾸며 쓰지 않음 |

### 실습 16 — 이번 미션의 예약만 해제(필요할 때)

정상 운영 중에는 실행하지 않습니다. 이번 미션의 매분 관제를 중지해야 할 때에만 실행합니다. 기존 Crontab의 다른 예약을 보존합니다.

```bash
(
  set -e
  lab_guard || exit 1
  umask 077
  BACKUP=$(mktemp -d "$HOME/b4-1-cron-remove.XXXXXXXX")
  ENTRY=$(cat <<'CRON_ENTRY'
* * * * * /bin/bash -o pipefail -c '/home/agent-admin/agent-app/bin/monitor.sh 2>&1 | /usr/bin/logger -t b4-1-monitor'
CRON_ENTRY
  )
  sudo -n env LC_ALL=C crontab -u agent-admin -l > "$BACKUP/before.cron"
  COUNT=$(grep -Fxc -- "$ENTRY" "$BACKUP/before.cron" || true)
  [ "$COUNT" -eq 1 ] || { echo "[STOP] 지정 예약이 정확히 한 개가 아닙니다."; exit 1; }

  awk -v entry="$ENTRY" '$0 != entry' "$BACKUP/before.cron" > "$BACKUP/after.cron"
  echo "백업: $BACKUP/before.cron"
  diff -u "$BACKUP/before.cron" "$BACKUP/after.cron" || [ "$?" -eq 1 ]
  printf '이번 예약만 제거하려면 YES 입력: '
  IFS= read -r ANSWER
  [ "$ANSWER" = YES ] || exit 0

  sudo -n env LC_ALL=C crontab -u agent-admin -l > "$BACKUP/current.cron"
  cmp -s "$BACKUP/before.cron" "$BACKUP/current.cron" || {
    echo "[STOP] 기존 예약 변경 발견"; exit 1;
  }

  sudo -n crontab -u agent-admin "$BACKUP/after.cron"
  sudo -n env LC_ALL=C crontab -u agent-admin -l > "$BACKUP/verified.cron"
  cmp -s "$BACKUP/after.cron" "$BACKUP/verified.cron"
  echo "[OK] 이번 미션의 예약만 제거"
)
```

awk는 정확히 일치하는 예약 한 줄만 제외합니다. crontab -r은 전체 예약을 삭제할 수 있으므로 이 교재에서는 사용하지 않습니다. 이전에 목록이 없었더라도 이 방법은 빈 Crontab을 남길 수 있습니다. 기능상 예약이 없는 것과 같지만 목록 존재 상태까지 되돌린 것은 아닙니다.

예약 해제는 이미 실행 중인 관제 프로세스를 강제 종료하지 않습니다. 실행 중인 작업이 정상 종료할 때까지 기다립니다. 기존 monitor.log나 과거 로그를 삭제하지 않습니다. 다른 예약 작업이 영향을 받을 수 있으므로 cron.service 전체도 정지하지 않습니다.

다시 운영할 경우 실습 10의 등록 절차를 수행합니다. 이전 백업 전체를 무조건 복원하면 그 이후에 추가된 작업을 잃을 수 있으므로 현재 내용과 비교합니다.

### 작성 및 확인 범위

기존 제8장 monitor.sh의 경로, 소유자, 로그 기록 방식과 Git 객체 식별값을 기준으로 구성했습니다. 이 장의 예약 시간 표현, 사용자별 Crontab 방식, 진단 로그 확인은 Ubuntu 매뉴얼을 참고했습니다.

이 교재에서는 실제 학교 iMac의 Cron 설치·등록·자동 실행 시험을 수행하지 않았습니다. 실습 12~14의 실제 기록으로 자동 실행 여부를 확인해야 합니다. GitHub 문서 저장 자체는 시스템 설정 완료나 미션 완료 증명이 아닙니다.

### 제9장 마무리

이번 장까지 실습하면 agent-admin의 매분 예약을 통해 제공 앱 상태를 자동 점검하고 정상 자원 측정 결과를 monitor.log에 누적할 수 있습니다. 정상 상태에서도 경고는 발생할 수 있으며, 앱 장애가 발생하면 정상 측정 기록을 추가하지 않습니다.

다음 제10장에서는 선택 과제로 report.sh를 작성해 CPU·메모리·디스크의 평균·최대·최소와 데이터 샘플 수를 계산합니다.

### 참고 자료

- [Ubuntu Crontab 매뉴얼](https://manpages.ubuntu.com/manpages/focal/man5/crontab.5.html)
- [Ubuntu 24.04 journalctl 매뉴얼](https://manpages.ubuntu.com/manpages/noble/man1/journalctl.1.html)
- [Ubuntu 시스템 로그 공식 안내](https://ubuntu.com/os/docs/latest/how-to/system-management/system-services/system-logging/)

[전체 따라하기 목차로 돌아가기](../README.md)
