# B4-1 제4장 실습. 역할 기반 사용자·그룹 구성

> 문서 작성 완료. 사용자 환경 실행 NOT_VERIFIED. 실제 계정·앱 상태를 변경하거나 확인했다고 주장하지 않는다.

[교안](../chapters/04-users-and-groups.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

### 사용자·그룹 자동화 (기존 수동 실습도 아래에 보존)

SSH와 방화벽 검증을 마친 전용 VM 콘솔에서 [초기 시스템 설정 스크립트](../../bin/mission-4-1-setup-system.sh)를 사용한다. 운영/공유 시스템에서는 적용하지 않는다. 기존 계정과 그룹을 먼저 조회한다.

```bash
sudo bash bin/mission-4-1-setup-system.sh users --check
sudo bash bin/mission-4-1-setup-system.sh users --apply
```

`APPLY users`를 입력하면 agent-common/agent-core 두 역할 그룹과 agent-admin/agent-dev/agent-test 세 계정을 생성한다. 사용자별 개인 기본 그룹도 자동 생성되므로 리눅스 전체 그룹 수가 두 개라는 뜻은 아니다.

| 계정 | agent-common | agent-core |
|---|---|---|
| agent-admin | 소속 | 소속 |
| agent-dev | 소속 | 소속 |
| agent-test | 소속 | 미소속 |

이미 위 구성 및 개인 기본 그룹, 표준 홈·셸, 정확한 구성원이 일치하면 건너뛴다. 기존 또는 부분 생성된 계정·그룹·홈이 목표와 다르면 덮어쓰거나 자동 삭제하지 않고 중단한다. `/root/b41-users.*`에 계정 데이터 파일을 보호하여 백업한다. 비밀번호 해시가 포함될 수 있으므로 절대 저장소에 올리지 않는다. 부분 실패는 실제 상태를 확인한 뒤 VM 스냅샷으로 복구한다. 비밀번호, SSH 키, sudo 권한 및 디렉터리 ACL은 이 단계에서 설정하지 않는다.

```bash
sudo bash bin/mission-4-1-setup-system.sh users --check
id agent-admin
id agent-dev
id agent-test
getent group agent-common
getent group agent-core
```

계정·그룹 검증은 파일 접근 권한 시험과 다르다. 제5장 ACL 검증은 별도이며 사용자 VM 실제 생성은 NOT_VERIFIED다.

## 실습 4.1 — 변경 전 점검

**전용 격리 VM에서만 실행.** 제2장 스냅샷·콘솔 복구, 제3장 관리 접속을 확보한다. sudo -n 실패 시 중단한다. 이미 있는 계정·그룹은 아래 조회로 확인하고 역할이 다른 기존 항목이 있으면 수정하지 않는다.

```bash
id
for u in agent-admin agent-dev agent-test; do
  getent passwd "$u" || true
done
for g in agent-common agent-core; do
  getent group "$g" || true
done
sudo -n true
```

getent는 읽기 전용 조회다. 기존 상태를 기록하고 승인된 전용 VM 스냅샷을 준비한다. 운영 호스트·공유 서버에서는 실행하지 않는다.

## 실습 4.2 — 그룹 및 사용자 생성

다음 블록은 **세 계정과 두 그룹이 모두 없는 신규 실습 VM** 전용이다. 일부라도 있으면 중단하고 기존 상태를 검토한다. -m은 홈 생성, -s는 쉘 지정이다. -U는 사용자명 기본 그룹 생성이며 동일 이름 그룹이 있다면 useradd가 실패할 수 있으므로 먼저 검사한다. 실행은 원격 호스트가 아닌 VM 콘솔에서 한다.

```bash
(
  set -e
  sudo -n true
  for name in agent-admin agent-dev agent-test; do
    if getent passwd "$name" >/dev/null || getent group "$name" >/dev/null; then
      echo "Existing identity: $name"; exit 1
    fi
  done
  for name in agent-common agent-core; do
    if getent group "$name" >/dev/null; then
      echo "Existing group: $name"; exit 1
    fi
  done
  sudo -n groupadd agent-common
  sudo -n groupadd agent-core
  sudo -n useradd -m -U -s /bin/bash agent-admin
  sudo -n useradd -m -U -s /bin/bash agent-dev
  sudo -n useradd -m -U -s /bin/bash agent-test
  sudo -n usermod -aG agent-common,agent-core agent-admin
  sudo -n usermod -aG agent-common,agent-core agent-dev
  sudo -n usermod -aG agent-common agent-test
)
```

부분 실패 시 재실행하지 않는다. 변경 결과를 조회하고 사전에 승인된 스냅샷 복구를 사용한다. 계정 삭제·기존 그룹 변경은 이 장에서 하지 않는다. 신규 계정은 로그인 인증 설정을 별도 승인 범위에서 진행한다.

## 실습 4.3 — 실제 역할 검증

```bash
(
  set -e
  has_group() { id -nG "$1" | tr ' ' '\n' | grep -Fxq "$2"; }
  for u in agent-admin agent-dev agent-test; do
    id "$u"
    has_group "$u" agent-common
  done
  has_group agent-admin agent-core
  has_group agent-dev agent-core
  if has_group agent-test agent-core; then
    echo 'FAIL: test user in core'; exit 1
  fi
  echo 'Expected memberships present'
)
getent group agent-common
getent group agent-core
```

grep -Fxq는 그룹 이름 전체를 조용히 비교한다. 예상은 세 계정 common 소속, admin/dev core 소속, test core 미소속이다. core에 다른 사용자가 포함되어 있는지도 getent 및 기본 그룹 조회를 통해 확인한다. 기존 계정에 특권 그룹이 있다면 별도 검토한다. 이 시험은 파일 권한·cron 실행을 입증하지 않는다.

### 오류와 복구

useradd 실패는 이름 충돌/홈 경로/권한부터 확인한다. usermod 후 현재 세션의 그룹이 다르면 새 로그인 세션을 확인한다. 부분 실패 시 실제 생성된 대상과 기록을 확인하고 전용 VM 스냅샷 복원 등 승인된 복구 절차를 따른다. 비밀번호 해시, /etc/shadow 및 개인 키를 증거에 포함하지 않는다.

## 완료 점검 및 실제 기록

- [ ] 환경·승인·복구 조건 확인
- [ ] 명령 직접 실행 및 예상/실제 결과 비교
- [ ] 관련 평가 질의 설명 및 증거 연결

| 기록 | 상태 |
|---|---|
| 사용자 환경·날짜·Git 커밋 | 미기록 |
| 실제 실행/출력·증거 경로 | 미확인 |
| 사용자 숙달·재현 | NOT_VERIFIED |
