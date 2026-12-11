# 제5장. 디렉터리 및 접근 권한 관리

> 미션 B4-1 — Linux Monitor (리눅스 시스템 관제 및 자동화)
>
> 대상: 리눅스 파일 권한을 처음 배우는 입문자
>
> 목표: 공유 자료와 보안 자료를 분리하고, 역할 그룹과 ACL을 이용해 실제 사용자별 읽기·쓰기 권한을 구현한다.

[전체 따라하기 목차](../README.md) | [이전 장: 제4장 사용자 및 그룹 관리](CH04-USER-GROUP-MANAGEMENT.md)

## 시작하기 전에

제4장에서 생성한 agent-admin, agent-dev, agent-test와 agent-common, agent-core를 사용합니다. 제2장에서 준비한 별도 Ubuntu 실습 머신 codyssey-linux-lab에서만 실행하세요. 기존 MCP, 터널, Codex 운영 머신은 변경하지 않습니다.

이 장에서는 디렉터리와 권한을 준비합니다. 실제 API 키 생성 및 앱 배치는 제6장, monitor.sh 구현은 제7장, 로그 기록은 제8장에서 수행합니다.

**실습 방법과 안전 수칙**

- 명령 블록만 복사하여 Ubuntu 터미널에 붙여넣습니다. 예상 출력은 입력하지 않습니다.
- 각 실습을 순서대로 수행합니다. 오류가 나면 다음 변경 단계로 넘어가지 않습니다.
- sudo -n은 암호 입력이 필요한 경우 실패합니다. 권한을 우회하지 않습니다.
- 기존 파일, 디렉터리 및 링크를 발견하면 자동으로 덮어쓰거나 삭제하지 않습니다.
- chmod -R 777과 같은 일괄 권한 변경을 사용하지 않습니다.
- 실제 키나 로그 내용, 사용자별 개인정보를 공개 GitHub에 올리지 않습니다.
- 이 가이드는 Linux의 일반적인 소유자·그룹·POSIX ACL을 지원하는 로컬 파일시스템을 기준으로 합니다. Mac 공유 폴더에서 권한이 다르게 동작하면 실습 머신 내부의 Linux 파일시스템을 사용하세요.

## 장별 세부 목차

- [5.1 리눅스 파일 및 디렉터리 권한 이해](#51-리눅스-파일-및-디렉터리-권한-이해)
- [5.2 애플리케이션 디렉터리 구성](#52-애플리케이션-디렉터리-구성)
- [5.3 upload_files 공유 디렉터리 생성](#53-upload_files-공유-디렉터리-생성)
- [5.4 api_keys 보안 디렉터리 생성](#54-api_keys-보안-디렉터리-생성)
- [5.5 /var/log/agent-app 로그 디렉터리 생성](#55-varlogagent-app-로그-디렉터리-생성)
- [5.6 소유자 및 그룹 설정](#56-소유자-및-그룹-설정)
- [5.7 ACL(접근 제어 목록) 설정](#57-acl접근-제어-목록-설정)
- [5.8 최소 권한 정책 적용](#58-최소-권한-정책-적용)
- [5.9 사용자별 접근 권한 확인](#59-사용자별-접근-권한-확인)

## 5.1 리눅스 파일 및 디렉터리 권한 이해

### 개념 이해

Linux에서는 파일과 디렉터리마다 소유자(Owner), 소유 그룹(Group), 기타 사용자(Other)가 구분됩니다. 같은 컴퓨터에 로그인하더라도 사용자에 따라 읽거나 수정할 수 있는 범위가 다릅니다.

| 기호 | 숫자 | 일반 파일 | 디렉터리 |
|---|---:|---|---|
| r(Read) | 4 | 파일 내용 읽기 | 내부 파일 이름 목록 읽기 |
| w(Write) | 2 | 파일 내용 수정 | 내부 항목 생성·삭제·이름 변경(통과 권한도 필요) |
| x(Execute) | 1 | 프로그램 실행 | 해당 경로를 통과하거나 알려진 이름에 접근 |
| - | 0 | 권한 없음 | 권한 없음 |

권한 숫자는 해당 범위에 필요한 값을 더해 계산합니다. 7=4+2+1, 6=4+2, 5=4+1, 1=통과 또는 실행만, 0=권한 없음입니다.

| 모드 | 소유자 | 그룹 | 기타 | 용도 예시 |
|---|---|---|---|---|
| 700 | rwx | --- | --- | 개인 폴더 |
| 750 | rwx | r-x | --- | 실행 스크립트 또는 제한 디렉터리 |
| 660 | rw- | rw- | --- | 그룹 공유 파일 |
| 770 | rwx | rwx | --- | 그룹 공유 디렉터리 |
| 2770 | rwx | rwx | --- | 그룹 상속 기능이 있는 공유 디렉터리 |

2770의 앞자리 2는 SetGID(그룹 상속) 비트입니다. 디렉터리에 적용하면 그 안에 새로 생성되는 항목이 부모 디렉터리의 소유 그룹을 상속하도록 합니다. 그룹에 쓰기 권한을 자동으로 부여하는 기능은 아니므로 기본 ACL도 함께 사용합니다.

### 실습 1 — 실습 머신에 접속하기

**macOS 터미널:**

```bash
orb list
orb -m codyssey-linux-lab
```

orb list는 머신 목록을 표시하고, -m은 접속할 머신을 명시합니다. 독립 VM을 사용한다면 해당 실습 VM의 직접 콘솔을 엽니다.

**Ubuntu 터미널:**

```bash
hostname
whoami
id
uname -s
cat /etc/os-release
command -v getfacl
command -v setfacl
```

- hostname: 현재 머신 이름을 확인합니다.
- whoami / id: 사용자 이름, UID(사용자 번호), GID(그룹 번호), 소속 그룹을 확인합니다.
- uname -s: Linux인지 확인합니다.
- cat: 파일 내용을 출력합니다.
- command -v: 필요한 명령이 설치되어 있는지 확인합니다.

getfacl 또는 setfacl이 없으면 제2장의 acl 패키지 설치 절차를 수행하세요. 여기서는 기존 머신에 패키지를 설치하지 않습니다.

### 실습 2 — 일반 권한의 동작을 먼저 이해하기

아래는 관리자 권한 없이 임시 파일에서 실습하는 예제입니다.

```bash
(
  set -e
  D=$(mktemp -d)
  printf 'Linux permission practice\n' > "$D/sample.txt"
  chmod 640 "$D/sample.txt"
  ls -l "$D/sample.txt"
  stat -c '%a %U:%G %n' "$D/sample.txt"
  cat "$D/sample.txt"
  rm -- "$D/sample.txt"
  rmdir -- "$D"
)
```

| 명령/문법 | 설명 |
|---|---|
| ( ... ) | 별도 셸 환경에서 실행하여 내부 변수를 남기지 않습니다. |
| set -e | 일반적인 명령 실패 시 해당 블록을 중단합니다. |
| mktemp -d | 이름이 겹치지 않는 임시 디렉터리를 생성합니다. |
| printf ... > | 문자열을 파일에 기록합니다. 기존 파일은 덮어쓸 수 있으므로 새 임시 파일에만 사용합니다. |
| chmod 640 | 소유자 읽기·쓰기, 그룹 읽기, 기타 사용자 권한 없음으로 변경합니다. |
| ls -l | 상세 권한과 소유자·그룹을 표시합니다. |
| stat -c | 지정한 형식으로 파일 정보를 출력합니다. %a=숫자 권한, %U=소유자, %G=그룹, %n=경로입니다. |
| rm -- | 이 실습에서 만든 지정 파일만 삭제합니다. |
| rmdir -- | 비어 있는 지정 디렉터리만 삭제합니다. |

예상 출력은 -rw-r-----, 숫자 권한 640입니다. 사용자 이름과 경로는 다를 수 있습니다.

### 실습 3 — 실습 전 안전 검사 및 계정 확인

Ubuntu의 Bash에서 아래 전체 블록을 실행합니다. 함수 정의는 아직 시스템을 변경하지 않습니다.

```bash
LAB_HOME=/home/agent-admin
AGENT_HOME="$LAB_HOME/agent-app"
LOG_DIR=/var/log/agent-app

lab_guard() {
  [ "$(uname -s)" = Linux ] &&
  [ "$(hostname)" = codyssey-linux-lab ] &&
  [ "$(id -u)" != 0 ] &&
  grep -qx 'ID=ubuntu' /etc/os-release &&
  sudo -n true || {
    echo "[STOP] 실습 전용 Ubuntu 또는 관리자 권한을 확인하세요." >&2
    return 1
  }
}

role_guard() (
  set -e
  lab_guard || exit 1

  for account in agent-admin agent-dev agent-test; do
    getent passwd "$account" >/dev/null || exit 1
    [ "$(id -gn "$account")" = "$account" ] || exit 1
    expected="$account agent-common"
    if [ "$account" != agent-test ]; then
      expected="$expected agent-core"
    fi
    actual=$(id -Gn "$account")
    [ "$(printf '%s\n' $expected | LC_ALL=C sort -u)" = "$(printf '%s\n' $actual | LC_ALL=C sort -u)" ] || {
      echo "[STOP] 계정 그룹 불일치: $account"
      exit 1
    }
  done

  for group in agent-common agent-core; do
    entry=$(getent group "$group") || exit 1
    members=$(printf '%s\n' "$entry" | cut -d: -f4 | tr ',' '\n' | LC_ALL=C sort -u)
    gid=$(printf '%s\n' "$entry" | cut -d: -f3)
    if [ "$group" = agent-common ]; then
      expected=$(printf '%s\n' agent-admin agent-dev agent-test | LC_ALL=C sort)
    else
      expected=$(printf '%s\n' agent-admin agent-dev | LC_ALL=C sort)
    fi
    [ "$members" = "$expected" ] || {
      echo "[STOP] 역할 그룹 회원 불일치: $group"
      exit 1
    }
    if getent passwd | awk -F: -v gid="$gid" '$4 == gid {found=1} END {exit !found}'; then
      echo "[STOP] 역할 그룹을 기본 그룹으로 사용하는 계정이 있습니다."
      exit 1
    fi
  done

  [ "$(getent passwd agent-admin | cut -d: -f6)" = "$LAB_HOME" ] || exit 1
  for dir in /home "$LAB_HOME" /var /var/log; do
    sudo -n test -d "$dir" && ! sudo -n test -L "$dir" || {
      echo "[STOP] 상위 경로 확인 필요: $dir"
      exit 1
    }
  done
  [ "$(sudo -n stat -c '%U:%G' "$LAB_HOME")" = agent-admin:agent-admin ] || exit 1
  echo "[OK] 실습 머신, 사용자, 그룹 및 상위 경로 확인"
)

role_guard
```

| 문법 | 설명 |
|---|---|
| LAB_HOME / AGENT_HOME / LOG_DIR | 실습 경로를 변수에 저장합니다. 이 장의 AGENT_HOME은 현재 셸의 변수이며 영구 환경 변수 설정은 제6장입니다. |
| lab_guard / role_guard | 실습 머신과 계정 구성이 올바른지 확인하는 함수입니다. |
| grep -qx | 정확히 일치하는 줄이 있는지 조용히 검사합니다. |
| sudo -n true | 암호 없이 관리자 명령을 실행할 수 있는지 확인합니다. |
| getent passwd / group | 사용자 및 그룹 데이터베이스를 조회합니다. |
| cut -d: -f6 | 콜론으로 구분된 사용자 레코드에서 홈 경로를 읽습니다. |
| LC_ALL=C sort -u | 이름 순서를 일정하게 정렬하고 중복을 없앱니다. |
| tr ',' '\n' | 그룹 회원 목록의 쉼표를 줄바꿈으로 바꿉니다. |
| awk -F: | 사용자 정보에서 네 번째 항목인 기본 GID를 비교합니다. |
| test -L | 해당 경로가 다른 경로를 가리키는 심볼릭 링크인지 검사합니다. |

함수의 마지막 [OK]가 표시되어야 합니다. 실패하면 제4장의 계정 및 그룹 설정을 먼저 확인합니다. 새 터미널을 열면 변수와 함수를 다시 정의하세요. 머신 이름만 일치한다고 안전이 보장되는 것은 아니므로 실제 전용 머신인지 먼저 확인합니다.

## 5.2 애플리케이션 디렉터리 구성

### 최종 디렉터리 설계

```text
/home/agent-admin/                         # 운영 계정 홈
└── agent-app/                             # AGENT_HOME
    ├── upload_files/                      # 공통 그룹 읽기·쓰기
    ├── api_keys/                          # 핵심 그룹 읽기·쓰기
    │   └── t_secret.key                   # 제6장에서 생성
    └── bin/                               # 개발자가 스크립트 작성
        └── monitor.sh                     # 제7장에서 생성

/var/log/agent-app/
└── monitor.log                            # 제8장에서 기록
```

다음 표는 교재에서 선택한 권한 설계입니다. 원본 미션은 역할별 접근 정책을 요구하며 디렉터리의 구체적인 숫자 모드는 구현자가 선택할 수 있습니다.

| 경로 | 소유자:그룹 | 목표 권한 |
|---|---|---|
| /home/agent-admin | agent-admin:agent-admin | 소유자 rwx, 공통 그룹 ACL --x, 그 외 --- |
| AGENT_HOME | agent-admin:agent-common | 2710 (그룹 경로 통과만) |
| upload_files | agent-admin:agent-common | 2770 및 기본 ACL |
| api_keys | agent-admin:agent-core | 2770 및 기본 ACL |
| bin | agent-dev:agent-core | 2750 |
| /var/log/agent-app | agent-admin:agent-core | 2770 및 기본 ACL |

홈과 AGENT_HOME에서 공통 그룹에 경로 통과(x) 권한만 제공하므로 개발자와 테스트 사용자가 홈 폴더 전체를 나열할 필요가 없습니다. 하위 디렉터리에서는 각 역할에 맞는 권한을 별도로 확인합니다.

### 실습 4 — 변경 전 상태 기록

```bash
role_guard &&
sudo -n ls -ld "$LAB_HOME" /var/log &&
sudo -n getfacl -p "$LAB_HOME"
```

- getfacl -p: 전체 경로를 포함하여 ACL 정보를 조회합니다.
- ACL은 기존 소유자·그룹·기타 권한에 추가로 특정 사용자 또는 그룹의 권한을 지정하는 기능입니다.

기존 홈에 다른 업무용 ACL, 특수 권한 또는 실습과 무관한 파일이 있다면 중단합니다. 이 교재는 제4장에서 신규 생성한 미션 전용 계정의 홈을 전제로 합니다.

```bash
role_guard && (
  set -e
  for p in "$AGENT_HOME" "$LOG_DIR"; do
    if sudo -n test -e "$p" || sudo -n test -L "$p"; then
      echo "[STOP] 기존 경로 보존: $p"
      exit 1
    fi
  done
  ACL_BACKUP=$(sudo -n mktemp -d /root/b4-1-ch05.XXXXXXXX)
  sudo -n getfacl -p "$LAB_HOME" | sudo -n tee "$ACL_BACKUP/home-before.acl" >/dev/null
  printf '변경 전 홈 권한 백업: %s/home-before.acl\n' "$ACL_BACKUP"
)
```

mktemp로 관리자 전용 백업 폴더를 생성하고 getfacl 출력을 저장합니다. 경로를 개인 실습 노트에 기록하세요. ACL 백업은 파일의 내용 자체를 보관하는 데이터 백업과 다릅니다.

기존 앱 경로나 로그 경로가 있는 경우 아래 생성 절차를 처음부터 반복하지 말고 본인이 이전에 만든 경로인지 5.9절의 조회 명령으로 확인합니다. 기존 경로를 삭제하지 않습니다.

### 실습 5 — 디렉터리 생성 및 소유권 설정 함수

```bash
make_lab_dir() (
  set -e
  role_guard || exit 1
  TARGET="$1"
  case "$TARGET" in
    /home/agent-admin/agent-app|/home/agent-admin/agent-app/bin|\
    /home/agent-admin/agent-app/upload_files|/home/agent-admin/agent-app/api_keys|\
    /var/log/agent-app) ;;
    *) echo "[STOP] 지정된 실습 경로가 아닙니다."; exit 1 ;;
  esac

  PARENT=$(dirname "$TARGET")
  sudo -n test -d "$PARENT" && ! sudo -n test -L "$PARENT" || exit 1
  if sudo -n test -e "$TARGET" || sudo -n test -L "$TARGET"; then
    echo "[STOP] 기존 경로 보존: $TARGET"
    exit 1
  fi
  sudo -n mkdir -m 700 -- "$TARGET"
  sudo -n ls -ld "$TARGET"
)

apply_lab_owner() (
  set -e
  role_guard || exit 1
  TARGET="$1"
  case "$TARGET" in
    /home/agent-admin/agent-app)
      OWNER=agent-admin; GROUP=agent-common; MODE=2710 ;;
    /home/agent-admin/agent-app/bin)
      OWNER=agent-dev; GROUP=agent-core; MODE=2750 ;;
    /home/agent-admin/agent-app/upload_files)
      OWNER=agent-admin; GROUP=agent-common; MODE=2770 ;;
    /home/agent-admin/agent-app/api_keys|/var/log/agent-app)
      OWNER=agent-admin; GROUP=agent-core; MODE=2770 ;;
    *) echo "[STOP] 지정된 실습 경로가 아닙니다."; exit 1 ;;
  esac
  PARENT=$(dirname "$TARGET")
  sudo -n test -d "$PARENT" && ! sudo -n test -L "$PARENT" || exit 1
  sudo -n test -d "$TARGET" && ! sudo -n test -L "$TARGET" || exit 1
  [ "$(sudo -n stat -c '%U:%G:%a' "$TARGET")" = root:root:700 ] || {
    echo "[STOP] 신규 생성 직후의 권한이 아닙니다: $TARGET"
    exit 1
  }
  sudo -n chown "$OWNER:$GROUP" "$TARGET"
  sudo -n chmod "$MODE" "$TARGET"
  sudo -n stat -c '%a %U:%G %n' "$TARGET"
)
```

- mkdir -m 700: 우선 소유자만 접근하도록 새 디렉터리를 만듭니다.
- dirname: 경로의 부모 디렉터리를 알아냅니다.
- chown 소유자:그룹: 해당 디렉터리 자체의 소유권을 변경합니다.
- chmod 모드: 해당 디렉터리 자체의 접근 권한을 지정합니다.
- case: 허용된 다섯 경로와 각 경로에 필요한 설정만 선택합니다.
- 이 함수는 하위 파일을 재귀 변경하지 않습니다.

신규 디렉터리를 먼저 Root 소유로 제한한 후 소유권을 적용합니다. 부모 경로의 SetGID 때문에 새 디렉터리의 그룹이 달라지는 경우를 고려하여 아래에서는 모두 소유권 변경 전 생성부터 마칩니다. 기본 ACL이나 특수 상속 설정이 이미 있는 환경에서 신규 디렉터리의 상태가 다르면 원인을 확인한 뒤 중단하세요.

### 실습 6 — 애플리케이션 기본 폴더 생성

```bash
make_lab_dir "$AGENT_HOME" &&
make_lab_dir "$AGENT_HOME/bin"
```

AGENT_HOME과 bin을 만듭니다. 아직 Root 소유의 임시 제한 상태(700)이며 애플리케이션 사용자에게 사용 권한을 주는 것은 5.6절입니다.

## 5.3 upload_files 공유 디렉터리 생성

이 디렉터리는 운영·개발·테스트 사용자 모두가 자료를 공유하는 장소입니다.

### 실습 7 — 공유 디렉터리 생성

```bash
make_lab_dir "$AGENT_HOME/upload_files"
```

공유 그룹은 agent-common이며 최종 소유자는 agent-admin, 권한은 2770입니다. 제5.6절에서 적용합니다.

## 5.4 api_keys 보안 디렉터리 생성

이 디렉터리는 제공 앱의 API 키(Application Programming Interface Key, 프로그램 간 인증에 사용하는 값)를 저장할 장소입니다.

### 실습 8 — 보안 디렉터리 생성

```bash
make_lab_dir "$AGENT_HOME/api_keys"
```

agent-admin과 agent-dev만 접근할 수 있는 agent-core 그룹을 사용합니다. agent-test는 접근할 수 없어야 합니다. 지금은 디렉터리만 생성하며 테스트 키 파일은 제6장에서 만듭니다.

실제 비밀 키는 Git 저장소에 복사하거나 터미널에 출력하지 않습니다. 미션의 테스트 키와 실제 서비스 비밀 키를 구분합니다.

## 5.5 /var/log/agent-app 로그 디렉터리 생성

/var/log는 Linux 시스템 및 서비스의 실행 기록을 보관하는 대표적인 경로입니다. 미션의 로그는 그 아래 agent-app 폴더에 따로 기록합니다.

### 실습 9 — 앱 전용 로그 디렉터리 생성

```bash
make_lab_dir "$LOG_DIR"
```

현재는 로그 파일을 만들지 않습니다. 제6장의 제공 앱과 제8장의 관제 스크립트가 이후 이 경로를 사용합니다.

다른 애플리케이션의 /var/log 권한이나 로그 파일에는 손대지 않습니다.

## 5.6 소유자 및 그룹 설정

### 실습 10 — 신규 디렉터리의 역할별 권한 적용

먼저 위에서 생성한 다섯 디렉터리가 모두 비어 있고 예상한 상태인지 확인합니다.

```bash
role_guard &&
sudo -n ls -ld "$AGENT_HOME" "$AGENT_HOME/bin" \
  "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$LOG_DIR"
```

본인이 앞 절에서 만든 새 디렉터리에 한해서만 다음을 실행합니다.

```bash
apply_lab_owner "$AGENT_HOME/upload_files" &&
apply_lab_owner "$AGENT_HOME/api_keys" &&
apply_lab_owner "$AGENT_HOME/bin" &&
apply_lab_owner "$LOG_DIR" &&
apply_lab_owner "$AGENT_HOME"
```

부모 AGENT_HOME을 마지막에 변경하므로 자식 폴더의 초기 소유권 검사에 영향을 주지 않습니다. chown 후 chmod를 실행하는 이유는 소유권 변경 과정에서 특수 권한 비트가 변경될 수 있기 때문입니다.

예상 결과:

```text
2770 agent-admin:agent-common /home/agent-admin/agent-app/upload_files
2770 agent-admin:agent-core /home/agent-admin/agent-app/api_keys
2750 agent-dev:agent-core /home/agent-admin/agent-app/bin
2770 agent-admin:agent-core /var/log/agent-app
2710 agent-admin:agent-common /home/agent-admin/agent-app
```

이 시점에는 운영 계정 홈의 통과 권한에 따라 agent-dev 및 agent-test의 실제 접근이 아직 막힐 수 있습니다. 5.7절에서 해결합니다.

### 실습 11 — SetGID와 기본 권한 확인

```bash
sudo -n ls -ld "$AGENT_HOME" "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$AGENT_HOME/bin" "$LOG_DIR"
sudo -n stat -c '%a %U:%G %n' "$AGENT_HOME" "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$AGENT_HOME/bin" "$LOG_DIR"
```

ls 출력에서 그룹 실행 자리에 s 또는 S가 보이면 SetGID 비트가 설정된 것입니다. 그룹 x가 있는 경우 소문자 s로 표시됩니다.

예시: drwxrws--- 는 2770, drwxr-s--- 는 2750, drwx--s--- 는 2710입니다. 디렉터리 앞의 d는 Directory(디렉터리)를 나타냅니다.

## 5.7 ACL(접근 제어 목록) 설정

### ACL의 두 종류

| 종류 | 의미 |
|---|---|
| Access ACL(접근 ACL) | 현재 파일·디렉터리 자체에 적용되는 권한 |
| Default ACL(기본 ACL) | 디렉터리 아래 새로 생성되는 항목의 권한 설정에 사용하는 상속 규칙 |
| Mask(마스크) | 소유 그룹 및 이름이 지정된 사용자·그룹 ACL의 최대 유효 권한 |

ACL이 설정되면 ls -l에 권한 뒤 +가 표시될 수 있습니다. 확장 ACL이 있는 파일에서 ls의 그룹 권한 칸은 소유 그룹의 실제 권한이 아니라 ACL 마스크를 나타낼 수 있으므로 getfacl로 확인해야 합니다.

### 실습 12 — 상위 홈 디렉터리 통과 권한 설정

공통 그룹의 사용자가 upload_files까지 도달하려면 /home/agent-admin과 agent-app을 통과할 수 있어야 합니다. 하위 디렉터리에 권한이 있더라도 상위 경로에 x가 없으면 접근할 수 없습니다.

```mermaid
flowchart TD
    H["/home/agent-admin: 공통 그룹 ACL --x"] --> A["agent-app: 공통 그룹 --x"]
    A --> U["upload_files: agent-common rwx"]
    A --> K["api_keys: agent-core rwx"]
    A --> B["bin: agent-dev 소유 / agent-core r-x"]
    L["/var/log/agent-app: agent-core rwx"]
    T["agent-test"] --> U
    T -. "접근 거부" .-> K
    T -. "접근 거부" .-> L
```

홈에 기존 확장 ACL이나 기본 ACL이 없는 미션 전용 신규 계정에만 다음을 적용합니다. 백업을 먼저 확보했는지 확인하세요.

```bash
role_guard && (
  set -e
  current=$(sudo -n getfacl -cp "$LAB_HOME")
  if printf '%s\n' "$current" | grep -Eq '^(user:[^:]+:|group:[^:]+:|mask:|default:)'; then
    echo "[STOP] 기존 ACL 보존: 홈 디렉터리"
    exit 1
  fi
  sudo -n chmod 700 "$LAB_HOME"
  sudo -n setfacl -m g:agent-common:--x,m::--x "$LAB_HOME"
  sudo -n getfacl -p "$LAB_HOME"
)
```

| 명령/옵션 | 설명 |
|---|---|
| getfacl -c | 설명 주석을 제외하고 ACL 항목만 출력 |
| -p | 전체 경로 유지 |
| grep -Eq | 지정 패턴이 있는지 검색하여 기존 ACL 확인 |
| chmod 700 | 홈 소유자만 전체 접근하도록 기본 권한 제한 |
| setfacl -m | ACL 항목을 추가하거나 수정 |
| g:agent-common:--x | 공통 그룹에 경로 통과 권한만 추가 |
| m::--x | 이름이 지정된 ACL의 유효 권한 상한을 통과만 허용하도록 설정 |

예상 ACL:

```text
user::rwx
group::---
group:agent-common:--x
mask::--x
other::---
```

공통 그룹은 알려진 하위 경로를 통과할 수 있지만 홈 자체를 나열하거나 파일을 생성할 권한은 없습니다. 홈 안에 이미 존재하는 개별 파일의 권한은 이 명령이 바꾸지 않습니다.

### 실습 13 — 세 역할 디렉터리에 기본 ACL 설정

upload_files, api_keys, 로그 디렉터리는 각 소유 그룹의 구성원이 새로 만드는 파일을 함께 읽고 수정할 수 있어야 합니다. SetGID와 기본 ACL을 같이 사용합니다.

```bash
role_guard && (
  set -e
  for D in "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$LOG_DIR"; do
    sudo -n test -d "$D" && ! sudo -n test -L "$D" || exit 1
    case "$D" in
      "$AGENT_HOME/upload_files") EXPECTED=agent-admin:agent-common:2770 ;;
      *) EXPECTED=agent-admin:agent-core:2770 ;;
    esac
    [ "$(sudo -n stat -c '%U:%G:%a' "$D")" = "$EXPECTED" ] || {
      echo "[STOP] 소유권 또는 모드 불일치: $D"
      exit 1
    }
    current=$(sudo -n getfacl -cp "$D")
    if printf '%s\n' "$current" | grep -Eq '^(user:[^:]+:|group:[^:]+:|mask:|default:)'; then
      echo "[STOP] 기존 ACL을 덮어쓰지 않습니다: $D"
      exit 1
    fi
  done

  for D in "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$LOG_DIR"; do
    sudo -n setfacl -m d:u::rwx,d:g::rwx,d:m::rwx,d:o::--- "$D"
    sudo -n getfacl -p "$D"
  done
)
```

| ACL 항목 | 의미 |
|---|---|
| d:u::rwx | 새 항목의 기본 소유자 권한 |
| d:g::rwx | 새 항목의 기본 소유 그룹 권한 |
| d:m::rwx | 기본 ACL의 그룹 계열 유효 권한 상한 |
| d:o::--- | 기타 사용자는 기본 접근 불가 |

예상 ACL(그룹 이름은 경로마다 다름):

```text
# owner: agent-admin
# group: agent-common
# flags: -s-
user::rwx
group::rwx
other::---
default:user::rwx
default:group::rwx
default:mask::rwx
default:other::---
```

기본 ACL이 있다고 모든 새 파일에 실행(x) 권한이 붙는 것은 아닙니다. 일반 파일을 0666 모드로 생성하면 대개 660, 새 디렉터리를 0777로 생성하면 대개 2770을 기대할 수 있습니다. 프로그램이 명시적으로 0600으로 파일을 만들거나 이후 chmod로 변경하면 그룹 쓰기가 제한될 수 있습니다.

제6장의 테스트 키 파일과 제8장의 monitor.log 및 logrotate 설정은 역할별 파일 권한을 다시 확인합니다. 파일을 외부 경로에서 이동하는 경우 새로 생성하는 것과 달리 기존 소유권·ACL이 그대로 남을 수 있으므로 배치 후 점검합니다.

## 5.8 최소 권한 정책 적용

### 실습 14 — 최종 접근 권한 구조 확인

```bash
sudo -n getfacl -p "$LAB_HOME" "$AGENT_HOME" "$AGENT_HOME/upload_files" \
  "$AGENT_HOME/api_keys" "$AGENT_HOME/bin" "$LOG_DIR"
```

| 경로 | agent-admin | agent-dev | agent-test |
|---|---|---|---|
| 운영 계정 홈 | 소유자 전체 권한 | 경로 통과 | 경로 통과 |
| AGENT_HOME | 소유자 전체 권한 | 경로 통과 | 경로 통과 |
| upload_files | 읽기·쓰기·통과 | 읽기·쓰기·통과 | 읽기·쓰기·통과 |
| api_keys | 읽기·쓰기·통과 | 읽기·쓰기·통과 | 접근 불가 |
| bin | 읽기·통과 | 소유자 전체 권한 | 접근 불가 |
| /var/log/agent-app | 읽기·쓰기·통과 | 읽기·쓰기·통과 | 접근 불가 |

이 표의 권한은 세 실습 계정에 대한 것입니다. Root와 승인된 관리자 권한까지 막는다는 뜻은 아닙니다.

공통 그룹 쓰기 권한을 가진 사용자는 같은 공유 디렉터리 안의 파일을 삭제하거나 이름을 변경할 수도 있습니다. 그룹 내 공동 편집을 위한 선택이며, 파일별 삭제 보호가 추가로 필요하다면 별도의 정책 설계가 필요합니다. 미션 범위를 넘어서는 권한 확대는 하지 않습니다.

### 실습 15 — 상위 경로와 실제 사용자의 접근 권한 확인

```bash
sudo -n namei -l "$AGENT_HOME/upload_files"
sudo -n namei -l "$AGENT_HOME/api_keys"
sudo -n namei -l "$LOG_DIR"
```

namei -l은 경로를 구성하는 각각의 디렉터리와 소유권을 확인하는 명령입니다. ACL의 세부 권한 자체는 getfacl로 확인합니다. namei가 없는 경우 제2장의 기본 도구 설치 상태를 확인하거나 상위 경로마다 ls -ld와 getfacl을 사용합니다.

다음은 사용자별 접근 권한을 읽기 전용으로 조회하는 블록입니다.

```bash
role_guard && (
  for U in agent-admin agent-dev agent-test; do
    echo "=== $U ==="
    for D in "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$AGENT_HOME/bin" "$LOG_DIR"; do
      printf '%s : ' "$D"
      for P in r w x; do
        if sudo -n -u "$U" -H -- test "-$P" "$D"; then
          printf '%s' "$P"
        else
          printf '-'
        fi
      done
      printf '\n'
    done
  done
)
```

- sudo -u: 지정한 일반 사용자 권한으로 검사합니다.
- test -r / -w / -x: 읽기, 쓰기, 실행 또는 경로 통과 권한을 확인합니다.
- "-$P": 반복 중인 r, w, x를 각각 -r, -w, -x 옵션으로 사용합니다.

예상 결과(경로는 축약):

```text
=== agent-admin ===
upload_files : rwx
api_keys : rwx
bin : r-x
logs : rwx
=== agent-dev ===
upload_files : rwx
api_keys : rwx
bin : rwx
logs : rwx
=== agent-test ===
upload_files : rwx
api_keys : ---
bin : ---
logs : ---
```

test는 권한 확인용이며 실제 파일 내용 읽기와 쓰기 실습은 다음 절에서 별도로 합니다.

## 5.9 사용자별 접근 권한 확인

### 실습 16 — 실제 공유 파일 읽기·쓰기 및 그룹 상속 체험

아래 블록은 upload_files 아래에 겹치지 않는 임시 시험 디렉터리를 만들고, 운영 계정이 파일을 작성한 다음 개발자와 테스트 사용자가 같은 파일에 내용을 추가합니다. 실제 업무 파일은 수정하지 않습니다.

```bash
role_guard && (
  set -e
  D=$(sudo -n -u agent-admin -H -- mktemp -d "$AGENT_HOME/upload_files/ch05-test.XXXXXXXX")
  F="$D/shared.txt"
  sudo -n -u agent-admin -- chmod 2770 "$D"

  sudo -n -u agent-admin -- bash -c 'printf "admin wrote\n" > "$1"' _ "$F"
  sudo -n -u agent-dev -- bash -c 'printf "dev wrote\n" >> "$1"' _ "$F"
  sudo -n -u agent-test -- bash -c 'printf "test wrote\n" >> "$1"' _ "$F"

  sudo -n -u agent-test -- cat "$F"
  sudo -n stat -c '%a %U:%G %n' "$F"
  sudo -n getfacl -p "$F"

  sudo -n -u agent-admin -- rm -- "$F"
  sudo -n -u agent-admin -- rmdir -- "$D"
  echo "[OK] 공유 파일 실습 완료 및 시험 파일 정리"
)
```

| 명령/문법 | 설명 |
|---|---|
| sudo -u agent-admin mktemp -d | 운영 계정 권한으로 새 시험 디렉터리 생성 |
| chmod 2770 | mktemp가 만든 700의 제한을 실습용 공유 권한으로 조정 |
| bash -c '...' _ "$F" | 지정 사용자 권한의 Bash 안에서 명령 실행. _는 $0, 파일 경로는 $1 |
| > | 새 파일 작성 |
| >> | 기존 파일 끝에 내용 추가 |
| cat | 실제 파일을 읽어 출력 |
| stat / getfacl | 파일 그룹 상속과 권한 확인 |
| rmdir | 시험 디렉터리가 비었을 때만 삭제 |

예상 출력:

```text
admin wrote
dev wrote
test wrote
660 agent-admin:agent-common .../shared.txt
[OK] 공유 파일 실습 완료 및 시험 파일 정리
```

중간에 실패하면 set -e에 의해 실행이 중단되어 시험 파일이 남을 수 있습니다. 실습 출력에서 경로를 확인하고 해당 시험용 파일만 정리하세요. 전체 upload_files를 삭제하지 않습니다.

### 실습 17 — 보안 키 및 로그 디렉터리의 접근 차단 시험

아래는 실제 비밀 키가 아닌 임시 문자열을 이용하는 실습입니다. api_keys와 로그 디렉터리에서 운영·개발 사용자의 읽기·쓰기, 테스트 사용자의 실제 파일 읽기 및 생성 거부를 비교합니다.

```bash
role_guard && (
  set -e
  ISSUES=0
  for BASE in "$AGENT_HOME/api_keys" "$LOG_DIR"; do
    echo "=== $BASE ==="
    D=$(sudo -n -u agent-admin -H -- mktemp -d "$BASE/ch05-test.XXXXXXXX")
    F="$D/sample.txt"
    DENIED="$D/test-write.txt"
    sudo -n -u agent-admin -- chmod 2770 "$D"

    sudo -n -u agent-admin -- bash -c 'printf "admin sample\n" > "$1"' _ "$F"
    sudo -n -u agent-dev -- bash -c 'printf "dev sample\n" >> "$1"' _ "$F"
    sudo -n -u agent-dev -- cat "$F"
    sudo -n stat -c '%a %U:%G %n' "$F"
    sudo -n -u agent-test -- id

    if sudo -n -u agent-test -- cat "$F" >/dev/null; then
      echo "[ERROR] 테스트 계정의 읽기가 허용되었습니다."
      ISSUES=$((ISSUES + 1))
    else
      echo "[예상] 테스트 계정 읽기 거부"
    fi

    if sudo -n -u agent-test -- touch "$DENIED"; then
      echo "[ERROR] 테스트 계정의 파일 생성이 허용되었습니다."
      ISSUES=$((ISSUES + 1))
      sudo -n -u agent-admin -- rm -- "$DENIED"
    else
      echo "[예상] 테스트 계정 파일 생성 거부"
    fi

    sudo -n -u agent-admin -- rm -- "$F"
    sudo -n -u agent-admin -- rmdir -- "$D"
  done
  printf '확인 필요 항목: %s개\n' "$ISSUES"
  [ "$ISSUES" -eq 0 ]
)
```

정상 환경에서는 agent-core 그룹을 가진 운영·개발 계정의 작업이 성공하고, agent-test 작업에서는 Permission denied(권한 부족)가 발생합니다. 이 경우는 의도한 접근 차단 결과입니다. sudo 자체가 실패하거나 대상 파일이 없는 오류를 권한 차단 성공으로 오인하지 않도록 앞의 파일 생성, 개발 계정 읽기, 테스트 계정 id 결과를 먼저 확인하세요.

실습 파일의 예상 그룹은 agent-core, 일반 파일 권한은 660입니다. 예상과 다른 경우 다음 종합 점검으로 넘어가기 전에 원인을 확인합니다.

### 실습 18 — 제5장 종합 준비 상태 확인

아래 블록은 설정된 소유권·숫자 권한, ACL 상속 규칙, 실제 사용자별 권한을 조회합니다. 파일을 만들거나 변경하지 않습니다.

```bash
role_guard && (
  ISSUES=0

  check_mode() {
    local path="$1" expected="$2" actual
    if ! sudo -n test -d "$path" || sudo -n test -L "$path"; then
      echo "[확인 필요] 디렉터리 또는 링크: $path"
      ISSUES=$((ISSUES + 1))
      return
    fi
    actual=$(sudo -n stat -c '%U:%G:%a' "$path")
    if [ "$actual" = "$expected" ]; then
      echo "[OK] $path : $actual"
    else
      echo "[확인 필요] $path : $actual (예상 $expected)"
      ISSUES=$((ISSUES + 1))
    fi
  }

  check_mode "$AGENT_HOME" agent-admin:agent-common:2710
  check_mode "$AGENT_HOME/upload_files" agent-admin:agent-common:2770
  check_mode "$AGENT_HOME/api_keys" agent-admin:agent-core:2770
  check_mode "$AGENT_HOME/bin" agent-dev:agent-core:2750
  check_mode "$LOG_DIR" agent-admin:agent-core:2770

  HOME_ACL=$(sudo -n getfacl -cp "$LAB_HOME") || exit 1
  for ENTRY in user::rwx group::--- group:agent-common:--x mask::--x other::---; do
    if ! printf '%s\n' "$HOME_ACL" | grep -Fxq "$ENTRY"; then
      echo "[확인 필요] 홈 ACL: $ENTRY"
      ISSUES=$((ISSUES + 1))
    fi
  done

  for D in "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$LOG_DIR"; do
    ACL=$(sudo -n getfacl -cp "$D") || exit 1
    for ENTRY in default:user::rwx default:group::rwx default:mask::rwx default:other::---; do
      if ! printf '%s\n' "$ACL" | grep -Fxq "$ENTRY"; then
        echo "[확인 필요] $D ACL: $ENTRY"
        ISSUES=$((ISSUES + 1))
      fi
    done
    if printf '%s\n' "$ACL" | grep -Eq '^(default:)?(user|group):[^:]+:'; then
      echo "[확인 필요] 예상하지 못한 이름 지정 ACL: $D"
      ISSUES=$((ISSUES + 1))
    fi
  done

  for U in agent-admin agent-dev agent-test; do
    sudo -n -u "$U" -- id >/dev/null || exit 1
    for D in "$LAB_HOME" "$AGENT_HOME" "$AGENT_HOME/upload_files" "$AGENT_HOME/api_keys" "$AGENT_HOME/bin" "$LOG_DIR"; do
      EXPECTED=rwx
      if [ "$D" = "$LAB_HOME" ] || [ "$D" = "$AGENT_HOME" ]; then
        [ "$U" = agent-admin ] || EXPECTED=--x
      elif [ "$D" = "$AGENT_HOME/bin" ]; then
        case "$U" in
          agent-admin) EXPECTED=r-x ;;
          agent-test) EXPECTED=--- ;;
        esac
      elif [ "$D" != "$AGENT_HOME/upload_files" ] && [ "$U" = agent-test ]; then
        EXPECTED=---
      fi

      ACTUAL=""
      for P in r w x; do
        if sudo -n -u "$U" -- test "-$P" "$D"; then
          ACTUAL="$ACTUAL$P"
        else
          ACTUAL="$ACTUAL-"
        fi
      done
      if [ "$ACTUAL" = "$EXPECTED" ]; then
        printf '[OK] %s %s %s\n' "$U" "$D" "$ACTUAL"
      else
        printf '[확인 필요] %s %s : %s (예상 %s)\n' "$U" "$D" "$ACTUAL" "$EXPECTED"
        ISSUES=$((ISSUES + 1))
      fi
    done
  done

  printf '\n확인 필요 항목: %s개\n' "$ISSUES"
  if [ "$ISSUES" -eq 0 ]; then
    echo "[READY] 제5장 기본 디렉터리 및 권한 구성 확인"
  else
    echo "[NOT READY] 표시된 항목을 해결하세요."
    exit 1
  fi
)
```

- local: 함수 안에서만 사용하는 변수를 정의합니다.
- ISSUES=$((ISSUES + 1)): 확인이 필요한 항목의 수를 하나 증가시킵니다.
- grep -Fxq: ACL 문자열 한 줄이 정확히 존재하는지 확인합니다.
- -eq: 숫자가 같은지 비교합니다.
- READY는 이 블록의 기본 구성 확인 결과입니다. 실제 앱과 로그 파일은 후속 장에서 별도로 확인해야 하며, 실습 16~17의 실제 파일 시험도 수행해야 합니다.

### 자주 발생하는 문제

| 증상 | 원인 및 조치 |
|---|---|
| Permission denied가 공유 폴더에서도 발생 | 상위 경로의 x 권한과 실제 사용자 그룹을 namei, getfacl, sudo -u id로 확인 |
| 그룹에 속했는데 쓰기 불가 | ACL mask, 파일 자체의 권한, 디렉터리 접근 권한 확인 |
| 새 파일의 그룹이 개인 그룹으로 생성 | 부모 디렉터리 SetGID 비트와 실제 파일 생성 경로 확인 |
| 새 파일 권한이 600 | 앱이 명시적으로 제한 권한으로 생성했는지 확인. 기본 ACL만으로 강제할 수 없음 |
| getfacl에 #effective가 표시 | ACL 마스크가 지정 권한을 제한하고 있으므로 mask 항목 확인 |
| Operation not supported | 파일시스템의 ACL 기능 미지원 가능. 공유 폴더 대신 실습 머신 내부 Linux 파일시스템 사용 |
| 기존 디렉터리 또는 심볼릭 링크 발견 | 기존 데이터 보존. 소유권과 실제 경로 확인 후 다음 작업 결정 |
| 함수가 없음 | 같은 Ubuntu 터미널에서 실습 3과 5의 함수 재정의 |
| agent-test가 보안 경로에 접근 가능 | 그룹 소속, ACL, 기타 사용자 권한 및 부모 경로 확인. 정상 판정 금지 |

### 권한 백업 및 복구

권한 변경 직후 문제가 발생하면 무작정 chmod 777 또는 chown -R을 실행하지 않습니다.

**정상 상태의 ACL 백업(권한 정보만):**

```bash
role_guard && (
  set -e
  BACKUP=$(sudo -n mktemp -d /root/b4-1-ch05-final.XXXXXXXX)
  sudo -n getfacl -p "$LAB_HOME" "$AGENT_HOME" "$AGENT_HOME/upload_files" \
    "$AGENT_HOME/api_keys" "$AGENT_HOME/bin" "$LOG_DIR" |
    sudo -n tee "$BACKUP/directories.acl" >/dev/null
  printf '권한 백업 위치: %s/directories.acl\n' "$BACKUP"
)
```

위 백업은 지정 디렉터리 자체의 소유자, 그룹, ACL과 특수 권한 정보를 기록합니다. 내부 파일 내용은 백업하지 않습니다.

**변경 전 홈 권한만 복구(장애 시에만 실행):**

실습 4에서 저장한 실제 home-before.acl 경로를 확인합니다. 해당 파일은 개인 실습 노트에 기록한 관리자 전용 경로여야 합니다. 복구하면 다른 역할 계정의 경로 통과가 다시 막힐 수 있습니다.

```bash
role_guard && (
  set -e
  printf '실습 4에서 기록한 home-before.acl 전체 경로: '
  IFS= read -r BACKUP_FILE
  case "$BACKUP_FILE" in
    /root/b4-1-ch05.*/home-before.acl) ;;
    *) echo "[STOP] 예상한 백업 경로가 아닙니다."; exit 1 ;;
  esac
  sudo -n test -f "$BACKUP_FILE" && ! sudo -n test -L "$BACKUP_FILE" || exit 1
  sudo -n grep -qFx '# file: /home/agent-admin' "$BACKUP_FILE" || exit 1
  [ "$(sudo -n grep -c '^# file:' "$BACKUP_FILE")" = 1 ] || exit 1
  sudo -n setfacl --test --restore="$BACKUP_FILE"
  printf '위 복구 대상과 결과를 확인했다면 YES 입력: '
  IFS= read -r CONFIRM
  [ "$CONFIRM" = YES ] || exit 1
  sudo -n setfacl --restore="$BACKUP_FILE"
  sudo -n getfacl -p "$LAB_HOME"
)
```

setfacl --test는 실제 변경 없이 복구 결과를 보여주며, --restore는 getfacl로 저장한 권한 정보를 복원합니다. 복구는 지정된 홈 하나에만 적용합니다. 신규 생성 디렉터리는 자동 삭제하지 않으며, 운영 중인 앱이 있다면 복구 전 영향을 먼저 검토합니다.

### 제5장 마무리

이번 장의 실습을 완료하면 다음 장의 앱 실행에 필요한 경로와 역할별 권한이 준비됩니다.

- 공통 그룹 3명은 upload_files를 함께 읽고 쓸 수 있습니다.
- 핵심 그룹 2명은 api_keys 및 로그 디렉터리를 읽고 쓸 수 있습니다.
- 테스트 사용자는 핵심 자료에 접근할 수 없습니다.
- SetGID 및 기본 ACL로 새 파일의 그룹과 공유 권한을 관리할 수 있습니다.
- 개발 계정이 bin 디렉터리의 스크립트를 작성하고 운영 계정이 읽고 실행할 기반을 확보합니다.

다음은 제6장 애플리케이션 실행 환경 구축입니다. 제공 ZIP의 실제 파일 구조를 확인하고 환경 변수와 테스트 키를 준비합니다. 제5장의 경로 및 권한을 그대로 이어 사용합니다.

### 참고 자료

- [Linux getfacl 매뉴얼](https://man7.org/linux/man-pages/man1/getfacl.1.html)
- [Linux setfacl 매뉴얼](https://man7.org/linux/man-pages/man1/setfacl.1.html)
- [Ubuntu ACL 안내](https://help.ubuntu.com/community/FilePermissionsACLs)

[전체 따라하기 목차로 돌아가기](../README.md)
