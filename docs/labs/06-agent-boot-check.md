# B4-1 제6장 실습. 제공 앱 실행 및 부트 점검

> 실제 사용자 환경 미검증. 운영 호스트에서 실행하지 않는다.

[교안](../chapters/06-agent-boot-check.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 6.1 — 제공 자료 및 환경 확인

전용 VM 콘솔에서 실행한다. 제2~5장 격리·복구·그룹·권한 시험이 선행되어야 한다. 기존 운영 서비스나 키 파일을 변경하지 않는다. 저장소 최상위에서:

```bash
uname -m
unzip -l assets/agent-app.zip
unzip -tq assets/agent-app.zip
sha256sum assets/agent-app.zip
id agent-admin
ss -ltn 'sport = :15034'
sudo -n true
```

ZIP 목록에 절대 경로·상위 경로·의심스러운 링크가 없는지 zipinfo -l로 추가 확인한다. 포트가 이미 사용 중이면 중단하고 다른 전용 VM을 사용한다. sudo -n 실패 시 중단한다.

## 실습 6.2 — 일반 계정 실행 파일 및 키 준비

제5장에서 만든 /srv/agent-app과 /var/log/agent-app이 정상인지 확인한다. 임시 추출 경로에서 실제 파일을 선택한다. 아래는 동일한 Bash 세션에서 진행한다.

```bash
work=$(mktemp -d)
unzip -q assets/agent-app.zip -d "$work"
find "$work" -type f -exec file {} \;
read -r -p '확인한 실행 파일 절대경로: ' APP
file "$APP"
```

APP이 해당 임시 경로 안의 일반 파일이며 아키텍처가 일치하는지 직접 확인한다. 제공 파일명을 보존한다. 아래 APP_NAME을 설정하고 같은 Bash 세션에서 진행한다.

```bash
APP_NAME=$(basename -- "$APP")
case "$APP_NAME" in
  agent-app-linux-x86|agent-app-linux-arm64) ;;
  *) echo 'STOP: unexpected file name'; unset APP_NAME ;;
esac
```

APP_NAME이 비어 있으면 중단한다. 다음 블록은 신규 경로에만 적용한다.

```bash
(
  set -e
  sudo -n true
  test -n "${APP_NAME:-}"
  for path in "/srv/agent-app/$APP_NAME" /srv/agent-app/api_keys/t_secret.key; do
    if sudo -n test -e "$path" || sudo -n test -L "$path"; then
      echo "STOP: existing $path"; exit 1
    fi
  done
  sudo -n install -o agent-admin -g agent-core -m 750 "$APP" "/srv/agent-app/$APP_NAME"
  sudo -n -u agent-admin sh -c 'set -C; umask 007; printf "%s\n" agent_api_key_test > /srv/agent-app/api_keys/t_secret.key'
  sudo -n -u agent-admin chmod 660 /srv/agent-app/api_keys/t_secret.key
  sudo -n stat -c '%a %U %G %n' "/srv/agent-app/$APP_NAME" /srv/agent-app/api_keys/t_secret.key
)
```

install은 선택 파일을 지정한 권한으로 복사한다. 제공 파일명을 유지하므로 제7장 관제에서도 실제 이름을 식별할 수 있다. 상대경로 부속 자료가 필요한 경우 원래 배치를 확인한다. 기존 파일을 덮어쓰지 않는다. 키 내용은 공개하지 않고 읽기 가능 여부만 확인한다.

## 실습 6.3 — 앱 실행 및 시작 로그

콘솔 A에서 아래 명령을 실행한다. sudo는 일반 계정으로 전환하는 용도이며 앱 자체는 Root가 아니다.

```bash
sudo -n -u agent-admin env AGENT_HOME=/srv/agent-app AGENT_PORT=15034 AGENT_UPLOAD_DIR=/srv/agent-app/upload_files AGENT_KEY_PATH=/srv/agent-app/api_keys/t_secret.key AGENT_LOG_DIR=/var/log/agent-app "/srv/agent-app/$APP_NAME"
```

실제 5단계 [OK]와 Agent READY를 기록한다. 실패 시 재시작을 반복하지 말고 파일 형식, 환경 변수, 권한, 키 경로 및 포트 충돌을 확인한다.

## 실습 6.4 — 리슨 및 종료 검증

콘솔 B에서:

```bash
sudo -n ss -ltnp 'sport = :15034'
ps -u agent-admin -o pid,comm,etime
```

기대: 0.0.0.0:15034 LISTEN 및 동일 앱 PID. 콘솔 A에서 Ctrl+C를 누른 뒤 콘솔 B에서 다시 조회한다. 기존 다른 프로세스를 종료하지 않는다. 증거는 실제 시작 로그, PID·리슨 출력, 종료 후 출력, 날짜·환경·커밋으로 기록한다. 현재 실제 실행 미검증이다.

## 완료 확인

- [ ] 실제 환경 및 승인·복구 조건 확인
- [ ] 명령과 예상/실제 결과 비교, 증거 기록
- [ ] 관련 평가 질문에 직접 답변

실제 날짜·환경·커밋·출력: 미기록. 사용자 직접 재현: NOT_VERIFIED.

### 제공 ZIP 독립 검증 기록

2026-12-12, 제공된 로컬 ZIP의 Git blob SHA-1을 계산하여 GitHub의 assets/agent-app.zip와 일치함을 확인: a5d6f5cbcd3fdddceb5e446d1f404f7c43d2e8e4. Python zipfile CRC 검사 정상(손상 항목 없음). 실제 바이너리 항목: agent-app-linux-x86, agent-app-linux-arm64. __MACOSX 항목은 실행 파일이 아니다. 이 검사는 압축 파일의 동일성·무결성에 한정되며 실행 또는 장애 재현 성공은 아니다.
