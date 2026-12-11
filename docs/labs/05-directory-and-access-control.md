# B4-1 제5장 실습. 디렉터리와 접근 제어

> 문서 작성 완료. 실제 사용자 환경 실행 NOT_VERIFIED. 안전 조건 미충족 시 중단한다.

[교안](../chapters/05-directory-and-access-control.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 5.1 — 선행 조건 및 신규 경로 확인

전용 격리 VM의 콘솔에서만 실행한다. 제4장 계정 구성, 스냅샷과 복구 접속 및 승인된 관리자 권한을 확인한다. sudo -n이 실패하면 암호를 요구하지 않고 중단한다. 기존 경로, 운영 파일, 심볼릭 링크가 있으면 아래 생성 블록을 실행하지 않는다.

```bash
id agent-admin
id agent-dev
id agent-test
getent group agent-common
getent group agent-core
command -v setfacl
command -v getfacl
sudo -n true
ls -ld /srv /var/log
```

제4장 검증을 먼저 완료한다. agent-test가 core에 포함되어 있으면 중단한다. ACL 도구가 없으면 승인된 실습 VM에서 acl 패키지를 준비한다.

## 실습 5.2 — 디렉터리 및 기본 ACL 생성 (신규 경로 전용)

```bash
(
  set -e
  sudo -n true
  for path in /srv/agent-app /var/log/agent-app; do
    if sudo -n test -e "$path" || sudo -n test -L "$path"; then
      echo "STOP: existing path $path"; exit 1
    fi
  done
  sudo -n install -d -o agent-admin -g agent-common -m 2750 /srv/agent-app
  sudo -n install -d -o agent-admin -g agent-common -m 2770 /srv/agent-app/upload_files
  sudo -n install -d -o agent-admin -g agent-core -m 2770 /srv/agent-app/api_keys
  sudo -n install -d -o agent-admin -g agent-core -m 2770 /var/log/agent-app
  for path in /srv/agent-app/upload_files /srv/agent-app/api_keys /var/log/agent-app; do
    sudo -n setfacl -m d:u::rwx,d:g::rwx,d:o::--- "$path"
  done
  sudo -n stat -c '%A %a %U %G %n' /srv/agent-app /srv/agent-app/upload_files /srv/agent-app/api_keys /var/log/agent-app
  sudo -n getfacl -p /srv/agent-app/upload_files /srv/agent-app/api_keys /var/log/agent-app
)
```

install -d는 디렉터리를 지정된 소유권과 모드로 생성한다. -m은 모드, -o는 소유자, -g는 그룹이다. setfacl의 d:는 기본 ACL이다. 기존 경로가 있으면 임의 변경하지 않고 현재 정책을 확인한다. 중간 실패 시 실제 생성 결과를 기록하고 스냅샷 복구 등 승인된 절차를 사용한다. chmod -R/chown -R 및 광범위한 권한 변경은 하지 않는다.

## 실습 5.3 — 가상 파일로 실제 계정별 접근 확인

다음 블록은 앞 단계가 성공한 새 실습 경로에만 실행한다. 실제 키·로그 대신 이름이 겹치지 않는 가상 파일을 사용한다.

```bash
(
  set -e
  for u in agent-admin agent-dev agent-test; do
    sudo -n -u "$u" true
  done
  for path in /srv/agent-app/upload_files /srv/agent-app/api_keys /var/log/agent-app; do
    file=$(sudo -n -u agent-admin mktemp "$path/ch5-demo.XXXXXX")
    sudo -n -u agent-admin chmod 660 "$file"
    for u in agent-admin agent-dev; do
      sudo -n -u "$u" sh -c 'printf "demo\n" >> "$1" && cat "$1" >/dev/null' sh "$file"
      printf 'ALLOW %s %s\n' "$u" "$path"
    done
    if [ "$path" = /srv/agent-app/upload_files ]; then
      sudo -n -u agent-test sh -c 'printf "demo\n" >> "$1" && cat "$1" >/dev/null' sh "$file"
      echo 'ALLOW agent-test upload_files'
    else
      sudo -n -u agent-test sh -c '
        if cat "$1" >/dev/null 2>&1 || (printf "demo\n" >> "$1") 2>/dev/null; then
          echo "FAIL: unexpected access"; exit 1
        fi
        echo "DENY: read and write"
      ' sh "$file"
    fi
    sudo -n stat -c '%a %U %G %n' "$file"
    sudo -n -u agent-admin rm -- "$file"
  done
)
```

mktemp의 기본 파일 모드는 제한적이므로 가상 파일에만 660을 명시한다. sh -c의 $1은 전달받은 가상 파일 경로다. 허용 시험은 실제 읽기·추가 쓰기이며, 차단 시험은 읽기와 쓰기가 모두 실패해야 통과한다. 중단되면 출력된 경로를 확인해 이 실습에서 생성한 가상 파일만 정리한다.

새 일반 파일의 기본 ACL 상속은 별도로 확인한다. 기존 파일에 쓰지 않도록 noclobber를 사용한다.

```bash
sudo -n -u agent-dev sh -c '
  set -C
  file=/srv/agent-app/upload_files/ch5-inherit-demo
  printf "demo\n" > "$file" || exit 1
  stat -c "%a %U %G %n" "$file"
  getfacl -p "$file"
  rm -- "$file"
'
```

예상: agent-common 그룹, 프로그램 생성 모드와 ACL에 따른 그룹 읽기/쓰기. 실제 결과를 확인한다. 제6장에서 /srv/agent-app을 AGENT_HOME으로 사용할 경우 같은 경로를 유지한다.

| 사용자 | upload_files R/W | api_keys R/W | 로그 R/W |
|---|---|---|---|
| admin | 허용 | 허용 | 허용 |
| dev | 허용 | 허용 | 허용 |
| test | 허용 | 거부 | 거부 |

위 표는 기대 정책이다. 실제 환경에서는 신규 파일 생성·다른 계정의 읽기·쓰기와 디렉터리 통과를 함께 확인한다. 증거: id, stat, getfacl 및 허용/거부 출력. 실제 권한 미검증. 기존 앱의 파일을 시험 대상으로 사용하지 않는다.

## 완료 점검 및 실제 기록

- [ ] 환경·승인·복구 조건 확인
- [ ] 직접 실행과 기대/실제 결과 비교
- [ ] 평가 질의 설명 및 근거 연결

| 기록 | 상태 |
|---|---|
| 환경·날짜·Git 커밋 | 미기록 |
| 실제 출력·증거 경로 | 미확인 |
| 사용자 숙달·재현 | NOT_VERIFIED |
