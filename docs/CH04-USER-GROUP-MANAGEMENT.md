# 제4장. 사용자 및 그룹 관리

> 미션 B4-1 — Linux Monitor (리눅스 시스템 관제 및 자동화)
>
> 대상: Linux 사용자와 그룹을 처음 배우는 입문자
>
> 목표: 세 개의 실습 계정과 두 개의 역할 그룹을 생성하고, 최소 권한 원칙에 따라 그룹을 배정한 뒤 실제 사용자 권한으로 확인한다.

[전체 따라하기 목차](../README.md) | [이전 장: 제3장 서버 보안 및 네트워크 설정](CH03-SERVER-SECURITY-NETWORK.md)

## 시작하기 전에

제2장에서 준비한 미션 전용 Ubuntu 머신 codyssey-linux-lab에서만 실습합니다. 기존 MCP 서버, 터널, Codex 실행기가 운영되는 Ubuntu의 사용자와 그룹은 변경하지 않습니다.

이 장에서는 계정과 그룹만 준비합니다. 공유 디렉터리, ACL(접근 제어 목록), 앱 실행, monitor.sh 및 Cron 등록은 각각 제5장 이후에 진행합니다.

| 구분 | 계정 | 역할 |
|---|---|---|
| 실습 진행자 | 기존 일반 사용자 | sudo 권한으로 실습 환경 설정 |
| 운영 담당 | agent-admin | 앱 운영 및 이후 Cron 실행 |
| 개발 담당 | agent-dev | monitor.sh 작성 |
| 테스트 담당 | agent-test | 공유 파일 사용 및 접근 권한 시험 |

**agent-admin은 미션 운영 관리자라는 역할명이지 Linux의 Root 또는 sudo 관리자라는 뜻이 아닙니다.** 세 계정에는 sudo 그룹이나 Docker 등 관리자급 권한을 추가하지 않습니다.

- 코드 블록만 복사하여 지정된 터미널에 붙여넣고 Enter를 누르세요. 출력 예시는 입력하지 않습니다.
- 계정 생성은 실제 시스템 변경입니다. 기존 이름이나 홈 디렉터리가 발견되면 자동으로 재사용하거나 덮어쓰지 않습니다.
- 관리자 명령은 sudo -n을 사용합니다. 암호가 필요한 경우 실패하도록 구성했으므로 권한을 우회하지 마세요.
- 세 실습 계정은 처음부터 비밀번호를 지정하지 않고 생성합니다. 실습 진행자의 승인된 sudo 권한으로 해당 사용자로 실행하므로 비밀번호 공유가 필요하지 않습니다.
- 각 단계는 순서대로 진행합니다. 중간에 오류가 발생하면 다음 변경 단계로 넘어가지 않습니다.

## 장별 세부 목차

- [4.1 리눅스 사용자 및 그룹 개념](#41-리눅스-사용자-및-그룹-개념)
- [4.2 운영 관리자 agent-admin 생성](#42-운영-관리자-agent-admin-생성)
- [4.3 개발자 agent-dev 생성](#43-개발자-agent-dev-생성)
- [4.4 테스트 사용자 agent-test 생성](#44-테스트-사용자-agent-test-생성)
- [4.5 공통 그룹 agent-common 생성](#45-공통-그룹-agent-common-생성)
- [4.6 핵심 그룹 agent-core 생성](#46-핵심-그룹-agent-core-생성)
- [4.7 사용자별 그룹 배정](#47-사용자별-그룹-배정)
- [4.8 사용자 및 그룹 설정 확인](#48-사용자-및-그룹-설정-확인)

## 4.1 리눅스 사용자 및 그룹 개념

### 4.1 개념 이해

Linux는 여러 사람이 같은 컴퓨터를 사용하더라도 각 사람의 파일과 권한을 구분할 수 있는 다중 사용자 운영체제입니다.

학교 연구실에 비유하면 사용자는 연구원, 그룹은 연구팀, 파일 권한은 연구 자료를 읽거나 수정할 수 있는 자격입니다. 개인별로 모든 파일 권한을 따로 주는 대신 같은 역할의 사람을 그룹에 포함하면 관리하기 쉽습니다.

| 용어 | 의미 |
|---|---|
| User(사용자) | 프로그램을 실행하거나 파일을 사용하는 계정 |
| UID(User ID) | 사용자를 식별하는 숫자 |
| Group(그룹) | 공통 권한을 부여하기 위해 사용자를 묶는 단위 |
| GID(Group ID) | 그룹을 식별하는 숫자 |
| Primary Group(기본 그룹) | 사용자에게 기본적으로 연결된 그룹 |
| Supplementary Group(보조 그룹) | 기본 그룹 외에 추가로 소속된 그룹 |
| Home Directory(홈 디렉터리) | 사용자의 개인 작업 공간 |
| Root | UID 0의 최고 관리자 |
| sudo | 승인된 사용자에게 특정 명령을 다른 권한으로 실행하도록 허용하는 도구 |
| Least Privilege(최소 권한) | 작업에 꼭 필요한 권한만 제공하는 원칙 |

기본 그룹은 사용자당 하나이고 보조 그룹은 여러 개일 수 있습니다. 일반적으로 새 파일은 프로세스의 유효 그룹을 따르지만, 디렉터리의 SetGID 등 설정에 따라 부모 디렉터리 그룹을 물려받을 수도 있습니다. 이 부분은 제5장에서 실습합니다.

### 목표 조직 구성

```mermaid
flowchart TD
    A["agent-admin / 운영 담당"] --> C["agent-common / 공통 그룹"]
    D["agent-dev / 개발 담당"] --> C
    T["agent-test / 테스트 담당"] --> C
    A --> K["agent-core / 핵심 그룹"]
    D --> K
    C --> U["upload_files: 공유 자료"]
    K --> S["api_keys: 보안 자료"]
    K --> L["/var/log/agent-app: 로그"]
```

| 사용자 | 기본 그룹 | 공통 그룹 | 핵심 그룹 |
|---|---|---|---|
| agent-admin | agent-admin | 소속 | 소속 |
| agent-dev | agent-dev | 소속 | 소속 |
| agent-test | agent-test | 소속 | 미소속 |

미션 원본에서 요구하는 역할 그룹은 agent-common과 agent-core입니다. 이 교재에서는 각 사용자에게 같은 이름의 개인 기본 그룹도 만들어 권한을 쉽게 관리합니다. 따라서 전체 시스템에는 두 역할 그룹 외에 세 개인 기본 그룹이 추가됩니다.

### 실습 1 — 올바른 Ubuntu 머신에 접속

**실행 위치: macOS 터미널**

```bash
orb list
orb -m codyssey-linux-lab
```

- orb list: Linux 머신 목록을 표시합니다.
- orb -m: 지정한 Linux 머신으로 접속합니다. 머신 이름을 생략하면 기존 운영 머신에 들어갈 수 있으므로 생략하지 않습니다.

이후에는 **Ubuntu 터미널**에서 실행합니다. 독립 VM을 사용한다면 해당 VM의 직접 콘솔을 열어 동일한 실습 이름과 환경인지 확인하세요.

```bash
hostname
whoami
id
uname -s
cat /etc/os-release
```

| 명령 | 설명 |
|---|---|
| hostname | 현재 머신 이름 확인 |
| whoami | 현재 사용자 이름 확인 |
| id | UID, 기본 GID 및 소속 그룹 확인 |
| uname -s | Linux인지 확인 |
| cat /etc/os-release | Ubuntu 배포판 정보 확인 |

예상 결과: 머신 이름 codyssey-linux-lab, 운영체제 Linux, 일반 사용자 계정. 사용자 이름과 숫자 ID는 환경마다 다릅니다.

### 실습 2 — 공통 안전 검사 함수 준비

Ubuntu의 Bash 셸에서 실행합니다. 현재 셸이 Bash가 아니라면 먼저 bash를 실행하세요.

```bash
lab_guard() {
  [ "$(uname -s)" = Linux ] &&
  [ "$(hostname)" = codyssey-linux-lab ] &&
  [ "$(id -u)" != 0 ] &&
  grep -qx 'ID=ubuntu' /etc/os-release &&
  sudo -n true || {
    echo "[STOP] 미션 전용 Ubuntu 및 관리자 권한을 확인하세요." >&2
    return 1
  }
}
lab_guard && echo "[OK] 실습 대상 확인"
```

| 문법 | 설명 |
|---|---|
| lab_guard() | 반복 실행할 안전 검사 함수 정의 |
| $(명령) | 명령의 출력을 가져옴 |
| [ ... ] | 조건 검사 |
| && | 앞 조건이 성공할 때만 다음 조건 실행 |
| grep -qx | 줄 전체가 지정한 문자열과 일치하는지 검사 |
| sudo -n true | 관리자 권한을 암호 입력 없이 시험 |
| return 1 | 함수 실패 상태 반환 |

이 함수는 현재 셸에서만 사용 가능합니다. 새 터미널에서 변경 명령을 실행하려면 다시 정의하세요. 함수가 실패하면 절대 다른 머신에서 실행하거나 검사를 생략하지 않습니다.

### 실습 3 — 사용자와 그룹 정보 읽기

```bash
getent passwd "$USER"
id -u
id -g
id -Gn
getent group "$(id -gn)"
```

- getent: 시스템의 사용자·그룹 정보 조회 서비스입니다.
- passwd: 비밀번호 자체가 아니라 공개 사용자 정보 데이터베이스를 조회합니다.
- id -u: 현재 UID를 출력합니다.
- id -g: 기본 GID를 출력합니다.
- id -Gn: 소속 그룹의 이름을 출력합니다.
- id -gn: 기본 그룹 이름을 출력합니다.

passwd 정보 예시:

```text
student:x:1000:1000:Student:/home/student:/bin/bash
```

콜론으로 구분된 항목은 사용자 이름, 비밀번호 자리 표시자, UID, GID, 설명, 홈 경로, 로그인 셸입니다. x는 실제 비밀번호가 다른 보호된 데이터베이스에 있다는 표시입니다.

실제 비밀번호 해시가 있는 /etc/shadow 또는 /etc/gshadow를 화면에 출력하거나 GitHub에 올리지 않습니다.

### 실습 4 — 이름 충돌과 기존 설정 확인

처음 시작하는 깨끗한 실습 머신을 기준으로 다음 조회를 실행합니다.

```bash
for name in agent-admin agent-dev agent-test; do
  if getent passwd "$name"; then
    echo "[확인 필요] 기존 사용자: $name"
  else
    echo "[미등록 사용자] $name"
  fi
done

for name in agent-admin agent-dev agent-test agent-common agent-core; do
  if getent group "$name"; then
    echo "[확인 필요] 기존 그룹: $name"
  else
    echo "[미등록 그룹] $name"
  fi
done

for name in agent-admin agent-dev agent-test; do
  if [ -e "/home/$name" ] || [ -L "/home/$name" ]; then
    ls -ld "/home/$name"
  fi
done
```

- for / do / done: 이름을 하나씩 반복하여 확인합니다.
- if / then / else / fi: 조회 결과에 따라 다른 문장을 실행합니다.
- -e: 경로 존재 여부, -L: 심볼릭 링크 여부를 확인합니다.
- ls -ld: 디렉터리 내용이 아니라 디렉터리 자체의 정보를 출력합니다.

처음이라면 모두 미등록이며 기존 홈 경로가 없어야 합니다. 기존 계정이나 그룹이 있다면 과거에 직접 생성한 미션 계정인지 확인하세요. 자동 삭제, UID 변경, 홈 디렉터리 덮어쓰기를 하지 않습니다.

### 실습 5 — 미션 계정·그룹 생성용 함수 정의

아래 함수들은 기존 이름이나 홈 경로와 충돌하면 생성하지 않고 중단합니다. 이 장에서 사용할 계정 및 그룹 이름만 허용합니다.

```bash
create_lab_user() (
  set -e
  lab_guard || exit 1
  NAME="$1"
  ROLE="$2"
  case "$NAME" in
    agent-admin|agent-dev|agent-test) ;;
    *) echo "[STOP] 허용된 미션 계정 이름이 아닙니다."; exit 1 ;;
  esac

  if getent passwd "$NAME" >/dev/null ||
     getent group "$NAME" >/dev/null ||
     [ -e "/home/$NAME" ] || [ -L "/home/$NAME" ]; then
    echo "[STOP] 기존 계정, 그룹 또는 홈 경로를 보존합니다: $NAME"
    exit 1
  fi

  sudo -n useradd -m -U -d "/home/$NAME" -s /bin/bash -c "$ROLE" "$NAME"
  getent passwd "$NAME"
  id "$NAME"
  sudo -n ls -ld "/home/$NAME"
  sudo -n passwd -S "$NAME"
)

create_lab_group() (
  set -e
  lab_guard || exit 1
  NAME="$1"
  case "$NAME" in
    agent-common|agent-core) ;;
    *) echo "[STOP] 허용된 미션 그룹 이름이 아닙니다."; exit 1 ;;
  esac

  if getent group "$NAME" >/dev/null; then
    echo "[STOP] 기존 그룹을 보존합니다: $NAME"
    exit 1
  fi

  sudo -n groupadd "$NAME"
  getent group "$NAME"
)

echo "[OK] 생성 함수 정의 완료 (아직 계정 및 그룹을 만들지 않았습니다.)"
```

| 문법/옵션 | 설명 |
|---|---|
| 함수 이름() ( ... ) | 별도 셸 환경에서 함수를 실행. 내부 변수가 현재 셸에 남지 않음 |
| set -e | 일반적인 명령 오류 시 해당 함수 실행 중단 |
| $1, $2 | 함수에 전달한 첫 번째, 두 번째 값 |
| case / esac | 허용된 이름만 선택 |
| >/dev/null | 조회 출력을 숨김. 이 조건에서는 존재 여부만 필요 |
| useradd | 로컬 사용자 계정 생성 |
| -m | 홈 디렉터리 생성 |
| -U | 사용자 이름과 동일한 개인 기본 그룹 생성 |
| -d | 홈 디렉터리 지정 |
| -s /bin/bash | 로그인 셸 지정 |
| -c | 계정 설명 지정 |
| passwd -S | 계정의 비밀번호 상태만 조회(실제 비밀번호 미표시) |
| groupadd | 로컬 그룹 생성 |

비밀번호 옵션을 사용하지 않으므로 새 계정의 비밀번호 인증은 기본적으로 잠긴 상태입니다. passwd -S에서 보통 L이 표시됩니다. 이는 비밀번호 인증 제한이며 모든 실행 방식이 차단된다는 의미는 아닙니다. 이 교재에서는 실습 진행자가 sudo -u를 이용합니다.

## 4.2 운영 관리자 agent-admin 생성

### 개념 이해

agent-admin은 제공 앱을 실행하고 이후 Cron으로 관제 스크립트를 자동 실행할 담당 계정입니다. 운영 역할에 필요한 파일 권한만 부여하며 관리자 권한 전체를 제공하지 않습니다.

### 실습 6 — 운영 계정 생성

**Ubuntu 터미널**

```bash
create_lab_user agent-admin "B4-1 operations account"
```

이 명령은 앞에서 정의한 함수를 호출합니다. 첫 번째 값은 계정 이름, 두 번째 값은 계정 설명입니다.

내부에서 실행되는 핵심 명령은 아래와 같습니다. 함수로 이미 생성했다면 이 명령을 다시 실행하지 마세요.

```bash
sudo -n useradd -m -U -d /home/agent-admin -s /bin/bash -c "B4-1 operations account" agent-admin
```

예상 결과(예시):

```text
agent-admin:x:1001:1001:B4-1 operations account:/home/agent-admin:/bin/bash
uid=1001(agent-admin) gid=1001(agent-admin) groups=1001(agent-admin)
...
agent-admin L ...
```

UID와 GID 번호는 자동 할당됩니다. 예시 번호와 달라도 정상이며 번호를 강제로 맞출 필요가 없습니다.

### 실습 7 — 운영 계정으로 명령 실행

```bash
lab_guard &&
sudo -n -u agent-admin -H -- whoami &&
sudo -n -u agent-admin -H -- id &&
sudo -n -u agent-admin -H -- printenv HOME
```

- sudo -u agent-admin: Root가 아니라 지정된 사용자 권한으로 실행합니다.
- -n: 암호 질문 없이 실행하거나 실패합니다.
- -H: 대상 사용자의 홈 경로를 HOME 환경 변수에 설정합니다.
- --: 이후 문자열을 sudo의 옵션으로 해석하지 않습니다.
- printenv HOME: HOME 환경 변수 값을 출력합니다.

예상 출력: agent-admin, UID/GID 정보, /home/agent-admin.

sudo -u는 실습 진행자가 가진 권한으로 계정을 전환하여 명령을 실행하는 방법입니다. agent-admin에게 sudo 권한을 주는 명령이 아닙니다.

## 4.3 개발자 agent-dev 생성

### 개념 이해

agent-dev는 시스템 관제 스크립트 작성과 운영 파일 관리 담당자입니다. 제7장에서 monitor.sh의 소유자로 지정됩니다.

### 실습 8 — 개발 계정 생성 및 확인

```bash
create_lab_user agent-dev "B4-1 monitoring developer"
```

핵심 명령 설명: useradd는 개발 계정을 만들고, -m은 홈 폴더, -U는 개인 그룹, -d는 홈 위치, -s는 Bash 셸을 지정합니다.

```bash
lab_guard &&
sudo -n -u agent-dev -H -- whoami &&
sudo -n -u agent-dev -H -- id &&
sudo -n -u agent-dev -H -- printenv HOME
```

예상 출력: agent-dev, UID/GID 정보, /home/agent-dev.

운영 계정과 개발 계정을 분리하면 누가 파일을 작성하고 어떤 사용자로 실행하는지 관리하기 쉽습니다. 하나의 Root 계정으로 모두 수행하지 않습니다.

## 4.4 테스트 사용자 agent-test 생성

### 개념 이해

agent-test는 QA(Quality Assurance, 품질 보증) 담당 계정입니다. 공유 자료는 이용하지만 보안 키와 운영 로그에는 접근할 수 없도록 구성합니다.

### 실습 9 — 테스트 계정 생성 및 확인

```bash
create_lab_user agent-test "B4-1 test account"
```

```bash
lab_guard &&
sudo -n -u agent-test -H -- whoami &&
sudo -n -u agent-test -H -- id &&
sudo -n -u agent-test -H -- printenv HOME
```

예상 출력: agent-test, UID/GID 정보, /home/agent-test.

### 실습 10 — 세 계정의 현재 상태 비교

```bash
for name in agent-admin agent-dev agent-test; do
  echo "=== $name ==="
  getent passwd "$name"
  id "$name"
done
```

각 계정이 서로 다른 UID를 사용하고, 기본 그룹이 계정과 같은 이름인지 확인합니다. 아직 agent-common과 agent-core를 배정하지 않은 상태입니다. 예상하지 못한 관리자 그룹이 발견되면 다음 단계로 넘어가지 않습니다.

## 4.5 공통 그룹 agent-common 생성

### 개념 이해

agent-common은 운영·개발·테스트 세 사람이 공통으로 이용할 역할 그룹입니다. 이후 upload_files 디렉터리의 읽기·쓰기 권한을 이 그룹에 연결합니다.

### 실습 11 — 공통 그룹 생성

```bash
create_lab_group agent-common
```

핵심 명령은 sudo -n groupadd agent-common입니다. 이미 함수가 성공했다면 중복 실행하지 않습니다.

```bash
getent group agent-common
```

예상 출력(예시):

```text
agent-common:x:1004:
```

각 항목은 그룹 이름, 비밀번호 자리 표시자, GID, 보조 그룹 회원 목록입니다. 마지막 칸이 비어 있는 것은 아직 사용자를 배정하지 않았기 때문입니다.

## 4.6 핵심 그룹 agent-core 생성

### 개념 이해

agent-core는 운영 및 개발 담당자만 접근해야 하는 보안 그룹입니다. 제5장에서 api_keys와 /var/log/agent-app 디렉터리의 접근 제어에 사용합니다.

### 실습 12 — 핵심 그룹 생성

```bash
create_lab_group agent-core
```

```bash
getent group agent-core
getent group agent-common
```

예상 출력(예시):

```text
agent-core:x:1005:
agent-common:x:1004:
```

두 그룹의 GID는 서로 달라야 합니다. 그룹을 만든 것만으로 파일 권한이 바뀌거나 사용자가 자동 배정되지는 않습니다.

## 4.7 사용자별 그룹 배정

### 개념 이해

원본 미션에서 요구하는 그룹 구성은 다음과 같습니다.

| 사용자 | agent-common | agent-core |
|---|---|---|
| agent-admin | 포함 | 포함 |
| agent-dev | 포함 | 포함 |
| agent-test | 포함 | 제외 |

보조 그룹을 추가할 때는 usermod -aG를 사용합니다. -G만 사용하면 지정하지 않은 기존 보조 그룹을 제거할 수 있으므로 주의합니다.

### 실습 13 — 배정 전 계정 및 그룹 확인

```bash
getent passwd agent-admin agent-dev agent-test
getent group agent-common agent-core
id agent-admin
id agent-dev
id agent-test
```

이미 존재하는 사용자나 그룹을 재사용하는 경우, 이 미션에 전용으로 생성한 것인지 확인하세요. 그룹에 다른 업무의 계정이 들어 있다면 자동 배정하지 않습니다.

아래 실습 블록은 개인 기본 그룹과 허용된 보조 그룹만 가진 미션 계정인지 검사하고, 역할 그룹의 다른 회원이 발견되면 중단합니다. 잘못 생성된 기존 계정이나 그룹을 자동 수정하지 않습니다.

### 실습 14 — 역할 그룹 배정

```bash
lab_guard && (
  set -e

  for name in agent-admin agent-dev agent-test; do
    getent passwd "$name" >/dev/null || exit 1
    [ "$(id -gn "$name")" = "$name" ] || {
      echo "[STOP] 예상과 다른 기본 그룹: $name"
      exit 1
    }
    for group in $(id -Gn "$name"); do
      case "$name:$group" in
        agent-admin:agent-admin|agent-admin:agent-common|agent-admin:agent-core|\
        agent-dev:agent-dev|agent-dev:agent-common|agent-dev:agent-core|\
        agent-test:agent-test|agent-test:agent-common) ;;
        *)
          echo "[STOP] 예상하지 못한 기존 소속: $name / $group"
          exit 1
          ;;
      esac
    done
  done

  for role_group in agent-common agent-core; do
    entry=$(getent group "$role_group") || exit 1
    members=$(printf '%s\n' "$entry" | cut -d: -f4)
    gid=$(printf '%s\n' "$entry" | cut -d: -f3)
    if getent passwd | awk -F: -v gid="$gid" '$4 == gid {found=1} END {exit !found}'; then
      echo "[STOP] 역할 그룹을 기본 그룹으로 사용하는 계정이 있습니다: $role_group"
      exit 1
    fi
    for member in $(printf '%s\n' "$members" | tr ',' ' '); do
      case "$role_group:$member" in
        agent-common:agent-admin|agent-common:agent-dev|agent-common:agent-test|\
        agent-core:agent-admin|agent-core:agent-dev) ;;
        *)
          echo "[STOP] 예상하지 못한 그룹 회원: $role_group / $member"
          exit 1
          ;;
      esac
    done
  done

  sudo -n usermod -aG agent-common,agent-core agent-admin
  sudo -n usermod -aG agent-common,agent-core agent-dev
  sudo -n usermod -aG agent-common agent-test

  id agent-admin
  id agent-dev
  id agent-test
)
```

| 명령 또는 문법 | 상세 설명 |
|---|---|
| usermod | 기존 사용자 계정의 속성을 변경 |
| -a | 기존 보조 그룹을 유지하면서 추가(Append) |
| -G | 보조 그룹 목록 지정 |
| agent-common,agent-core | 쉼표로 구분된 두 그룹. 쉼표 주변에 공백을 넣지 않음 |
| id -gn | 기본 그룹 이름 확인 |
| id -Gn | 모든 그룹 이름 확인 |
| cut -d: -f4 | 콜론으로 나뉜 그룹 레코드에서 네 번째 필드(회원 목록) 추출 |
| cut -d: -f3 | 세 번째 필드(GID) 추출 |
| awk -F: | 사용자 정보의 필드를 콜론으로 분리하여 기본 GID 검사 |
| tr ',' ' ' | 쉼표를 공백으로 바꿔 회원을 하나씩 검사 |
| case | 사용자·그룹 조합이 허용된 값인지 비교 |

마지막 세 usermod 명령은 역할 배정의 핵심입니다. 앞의 조건은 기존 사용자와 그룹을 실수로 변경하지 않기 위한 보호 장치입니다.

성공한 경우 예상 결과(숫자 예시):

```text
uid=1001(agent-admin) gid=1001(agent-admin) groups=1001(agent-admin),1004(agent-common),1005(agent-core)
uid=1002(agent-dev) gid=1002(agent-dev) groups=1002(agent-dev),1004(agent-common),1005(agent-core)
uid=1003(agent-test) gid=1003(agent-test) groups=1003(agent-test),1004(agent-common)
```

그룹 표시 순서와 ID 번호는 달라질 수 있습니다. 중요한 것은 그룹 이름과 사용자 소속 관계입니다.

사용자 그룹을 수정해도 이미 실행 중인 셸이나 프로세스의 그룹 정보는 즉시 바뀌지 않을 수 있습니다. 새 셸이나 새 프로세스를 실행하여 확인하세요. 기존 운영 프로세스를 종료할 필요는 없습니다.

## 4.8 사용자 및 그룹 설정 확인

### 실습 15 — 계정 데이터베이스와 실제 실행 권한 비교

```bash
getent group agent-common
getent group agent-core

for name in agent-admin agent-dev agent-test; do
  echo "=== 계정 데이터베이스: $name ==="
  id "$name"
  echo "=== 실제 사용자 실행: $name ==="
  sudo -n -u "$name" -H -- id
done
```

id 뒤에 사용자 이름을 지정하면 시스템에 등록된 계정의 그룹을 조회합니다. sudo -u로 새 프로세스를 실행한 뒤 id를 호출하면 해당 프로세스가 실제 사용하는 사용자 및 그룹 권한을 확인할 수 있습니다.

agent-test의 실제 실행 결과에 agent-core가 포함되어 있으면 정상 상태가 아닙니다. 잘못된 계정을 자동 삭제하거나 모든 그룹을 강제로 교체하지 않습니다.

### 실습 16 — 임시 공유 자료와 핵심 자료 접근 체험

이 실습은 그룹에 따른 파일 접근 차이를 실제로 체험하기 위한 예제입니다. 본 미션의 upload_files와 api_keys는 제5장에서 생성합니다. 아래 블록은 별도의 임시 폴더에 시험용 공개 문자열 두 개만 만들며 실습 종료 시 해당 폴더만 정리합니다. 실제 비밀 키를 사용하지 않습니다.

```bash
lab_guard && (
  set -e
  TEST_DIR=$(mktemp -d /tmp/b4-1-groups.XXXXXXXX)
  trap 'if [ -n "$TEST_DIR" ] && [[ "$TEST_DIR" == /tmp/b4-1-groups.* ]]; then sudo -n rm -r -- "$TEST_DIR"; fi' EXIT

  chmod 711 "$TEST_DIR"
  printf '공통 그룹 자료\n' > "$TEST_DIR/common.txt"
  printf '핵심 그룹 자료 (실습용)\n' > "$TEST_DIR/core.txt"
  sudo -n chown root:agent-common "$TEST_DIR/common.txt"
  sudo -n chown root:agent-core "$TEST_DIR/core.txt"
  sudo -n chmod 640 "$TEST_DIR/common.txt" "$TEST_DIR/core.txt"

  sudo -n ls -ld "$TEST_DIR"
  sudo -n ls -l "$TEST_DIR"

  for name in agent-admin agent-dev agent-test; do
    echo "=== $name ==="
    for type in common core; do
      if sudo -n -u "$name" -- test -r "$TEST_DIR/$type.txt"; then
        printf '%s: 읽기 가능\n' "$type"
      else
        printf '%s: 읽기 불가\n' "$type"
      fi
    done
  done
)
```

| 명령 또는 권한 | 설명 |
|---|---|
| mktemp -d /tmp/b4-1-groups.XXXXXXXX | 중복 없는 실습용 임시 폴더 생성 |
| trap ... EXIT | 블록 종료 시 생성한 임시 폴더만 정리 |
| [[ ... == 패턴 ]] | Bash의 문자열 패턴 검사. 정리 대상 범위를 제한 |
| rm -r -- | 검증된 임시 폴더와 내부 시험 파일 삭제. 다른 경로에 직접 사용하지 않음 |
| chmod 711 | 소유자는 전체 접근, 그룹과 기타 사용자는 경로 통과만 가능 |
| chown root:agent-common | 시험 파일 소유자를 Root, 그룹을 공통 그룹으로 지정 |
| chmod 640 | 소유자 읽기·쓰기, 그룹 읽기, 기타 사용자 접근 없음 |
| sudo -u ... test -r | 지정된 사용자 권한에서 해당 파일을 읽을 수 있는지 확인 |

예상 출력:

```text
=== agent-admin ===
common: 읽기 가능
core: 읽기 가능
=== agent-dev ===
common: 읽기 가능
core: 읽기 가능
=== agent-test ===
common: 읽기 가능
core: 읽기 불가
```

이 실습의 640은 그룹별 읽기 차이를 이해하기 위한 임시 파일 권한입니다. 최종 미션 디렉터리에는 역할 그룹의 읽기·쓰기 및 디렉터리 통과 권한이 필요하므로 이 숫자를 그대로 적용하면 안 됩니다. 제5장에서 SetGID와 ACL을 사용한 디렉터리 구성을 실습합니다.

### 실습 17 — 전체 계정 및 그룹 종합 점검

다음 블록은 새 계정의 실제 실행 그룹, 홈 폴더, 기본 그룹, 역할 그룹의 회원을 확인합니다. 새 계정이나 파일을 만들지 않습니다.

```bash
lab_guard && (
  ISSUES=0

  for name in agent-admin agent-dev agent-test; do
    echo "=== $name ==="

    if ! getent passwd "$name" >/dev/null; then
      echo "[확인 필요] 사용자 없음"
      ISSUES=$((ISSUES + 1))
      continue
    fi

    expected="$name agent-common"
    if [ "$name" != agent-test ]; then
      expected="$expected agent-core"
    fi

    actual=$(sudo -n -u "$name" -H -- id -Gn) || {
      echo "[확인 필요] 사용자 실행 실패"
      ISSUES=$((ISSUES + 1))
      continue
    }

    expected_sorted=$(printf '%s\n' $expected | LC_ALL=C sort -u)
    actual_sorted=$(printf '%s\n' $actual | LC_ALL=C sort -u)

    if [ "$actual_sorted" = "$expected_sorted" ] && [ "$(id -gn "$name")" = "$name" ]; then
      echo "[OK] 기본 및 보조 그룹 일치"
    else
      echo "[확인 필요] 그룹 불일치: $actual"
      ISSUES=$((ISSUES + 1))
    fi

    if sudo -n -u "$name" -- test -d "/home/$name" &&
       sudo -n -u "$name" -- test -w "/home/$name" &&
       [ "$(sudo -n stat -c '%U' "/home/$name")" = "$name" ]; then
      echo "[OK] 홈 디렉터리 및 소유자 확인"
    else
      echo "[확인 필요] 홈 디렉터리 접근 또는 소유자"
      ISSUES=$((ISSUES + 1))
    fi

    sudo -n -u "$name" -H -- id
  done

  for group in agent-common agent-core; do
    entry=$(getent group "$group") || {
      echo "[확인 필요] 그룹 없음: $group"
      ISSUES=$((ISSUES + 1))
      continue
    }
    members=$(printf '%s\n' "$entry" | cut -d: -f4 | tr ',' '\n' | LC_ALL=C sort -u)
    gid=$(printf '%s\n' "$entry" | cut -d: -f3)
    if [ "$group" = agent-common ]; then
      expected=$(printf '%s\n' agent-admin agent-dev agent-test | LC_ALL=C sort)
    else
      expected=$(printf '%s\n' agent-admin agent-dev | LC_ALL=C sort)
    fi

    if [ "$members" = "$expected" ]; then
      echo "[OK] 역할 그룹 회원 일치: $group"
    else
      echo "[확인 필요] 역할 그룹 회원 불일치: $group"
      ISSUES=$((ISSUES + 1))
    fi

    if getent passwd | awk -F: -v gid="$gid" '$4 == gid {found=1} END {exit !found}'; then
      echo "[확인 필요] 역할 그룹을 기본 그룹으로 사용하는 계정 존재: $group"
      ISSUES=$((ISSUES + 1))
    fi
  done

  printf '\n확인 필요 항목: %s개\n' "$ISSUES"
  if [ "$ISSUES" -eq 0 ]; then
    echo "[READY] 제4장 계정 및 그룹 구성 확인"
  else
    echo "[NOT READY] 위 항목을 확인하세요."
    exit 1
  fi
)
```

| 문법 또는 명령 | 설명 |
|---|---|
| ISSUES=0 | 확인이 필요한 문제의 수를 0으로 초기화 |
| $((ISSUES + 1)) | 문제 수를 1 증가 |
| continue | 현재 반복을 끝내고 다음 계정으로 이동 |
| LC_ALL=C sort -u | 그룹 이름을 일정한 순서로 정렬하고 중복 제거 |
| test -d / -w | 디렉터리 존재 및 쓰기 가능 여부 확인 |
| stat -c '%U' | 파일 또는 폴더 소유자 이름 조회 |
| -eq | 두 정수가 같은지 비교 |

READY는 이 장의 계정 및 그룹 점검이 성공했다는 의미입니다. 아직 실제 앱 디렉터리의 ACL, SSH 인증 및 Cron 실행을 검증한 것은 아닙니다.

### 자주 발생하는 문제와 해결 방법

| 증상 | 해결 방법 |
|---|---|
| lab_guard: command not found | 새 터미널이라면 4.1절 안전 검사 함수를 다시 정의 |
| sudo: a password is required | 실습 관리자 권한 및 학교 장비 정책 확인. 암호를 스크립트에 저장하지 않음 |
| user already exists | getent passwd와 id로 기존 계정 확인. 자동 삭제 금지 |
| group already exists | getent group으로 회원 및 GID 확인. 기존 그룹을 임의로 사용하지 않음 |
| home directory already exists | 소유자 및 기존 작업 파일 확인. 덮어쓰기 금지 |
| 그룹이 기존 터미널에 적용되지 않음 | 새 프로세스에서 sudo -u 사용자 id 명령으로 확인 |
| agent-test가 agent-core에 포함됨 | 잘못된 배정 원인을 확인하고 아래 지정 복구 절차 검토 |
| passwd -S가 L로 표시됨 | 이 교재에서 만든 계정은 비밀번호 인증을 잠근 상태이므로 정상 |
| uid 또는 gid 값이 예시와 다름 | 시스템이 자동 배정하므로 정상. 서로 다른 계정의 UID가 중복되지 않아야 함 |

### 잘못 배정한 그룹만 복구하기

정상 동작 중에는 아래 명령을 실행하지 않습니다. 자신이 이번 미션에서 잘못 배정한 사용자와 그룹이 확실할 때에만 복구합니다.

예를 들어 agent-test를 실수로 agent-core에 보조 그룹 회원으로 추가했다면 먼저 다음 조회를 수행합니다.

```bash
id agent-test
id -gn agent-test
getent group agent-core
```

agent-test의 기본 그룹이 agent-test이고 agent-core에 잘못 추가된 상태가 확인되었을 때에만 아래를 실행합니다.

```bash
lab_guard &&
[ "$(id -gn agent-test)" = agent-test ] &&
sudo -n gpasswd -d agent-test agent-core &&
id agent-test
```

gpasswd -d는 지정한 사용자를 해당 보조 그룹에서만 제거합니다. 다른 그룹이나 사용자 계정, 홈 파일을 삭제하지 않습니다. 이미 실행 중인 해당 사용자 프로세스는 이전 그룹 권한을 유지할 수 있으므로 새 프로세스로 검증합니다.

계정 자체가 잘못 생성되었다면 작업 파일과 소유권을 먼저 확인하고 복구 여부를 별도로 결정합니다. 이 장에서는 userdel -r, groupdel, 전체 /etc/passwd 덮어쓰기 등을 복사·붙여넣기 자동 복구로 제공하지 않습니다.

### 제4장 마무리

이번 장에서는 개인 사용자 계정 3개, 역할 그룹 2개, 개인 기본 그룹 3개를 구성하고 실제 사용자 권한에서 그룹 차이를 확인했습니다.

다음 제5장에서는 다음 경로의 접근 권한을 구현합니다.

| 경로 | 역할 그룹 |
|---|---|
| $AGENT_HOME/upload_files | agent-common |
| $AGENT_HOME/api_keys | agent-core |
| /var/log/agent-app | agent-core |

아직 실제 경로를 만들거나 앱을 설치하지 않았으며, 별도의 평가항목 목차도 추가하지 않았습니다.

### 참고 자료

- [Ubuntu 24.04 useradd 매뉴얼](https://manpages.ubuntu.com/manpages/noble/man8/useradd.8.html)
- [Ubuntu 24.04 usermod 매뉴얼](https://manpages.ubuntu.com/manpages/noble/man8/usermod.8.html)
- [Ubuntu 24.04 groupadd 매뉴얼](https://manpages.ubuntu.com/manpages/noble/man8/groupadd.8.html)
- [Linux useradd 매뉴얼](https://www.man7.org/linux/man-pages/man8/useradd.8.html)

[전체 따라하기 목차로 돌아가기](../README.md)
