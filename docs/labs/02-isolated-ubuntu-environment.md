# B4-1 제2장 실습. 격리 Ubuntu 실습 환경 구축

> 문서 작성 완료 · 실제 사용자 환경 실행 NOT_VERIFIED. 예상 결과와 실제 결과를 구분한다.

[교안](../chapters/02-isolated-ubuntu-environment.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md) · [추적표](../evaluation/traceability.md)

**목표:** Ubuntu 버전, CPU 아키텍처 및 실행 환경을 확인한다. 가상머신과 컨테이너의 격리 범위를 설명하고 안전한 환경을 선택한다. 필수 도구와 제공 ZIP을 확인하고 복구 접속을 준비한다.

**준비:** 격리 Linux, 일반 계정, Git 저장소. 예상 30~60분(환경별 차이). 패키지 설치/설정 변경은 명시된 조건에서만 수행한다.

## 실습 2.1 — 게스트 환경 식별

실행 위치: 본인이 만든 격리 Linux 게스트의 일반 사용자 터미널. 다음 명령은 읽기 전용이다.

```bash
cat /etc/os-release
uname -r
uname -m
command -v dpkg >/dev/null && dpkg --print-architecture
id
ps -p 1 -o comm=
command -v systemd-detect-virt >/dev/null && systemd-detect-virt
```

- uname -m은 현재 실행 환경의 아키텍처, id는 현재 계정과 그룹을 표시한다.
- ps -p 1은 PID 1 프로세스를 선택한다. systemd-detect-virt의 none은 가상화를 검출하지 못했다는 의미일 수 있으므로 단독으로 격리를 증명하지 않는다.
- 예상: 배포판, 커널, 아키텍처 및 실행 계정 정보를 얻는다. 실제 값을 기록한다. root라면 일반 계정으로 전환하고 다음 설정 작업을 보류한다.

## 실습 2.2 — 저장소 및 도구 점검

실행 위치: 4-1 저장소 최상위.

```bash
git rev-parse --show-toplevel
git rev-parse HEAD
for tool in bash git gh nano unzip file ssh sshd ss ps pgrep getfacl setfacl crontab; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf 'FOUND %s\n' "$tool"
  else
    printf 'CHECK %s\n' "$tool"
  fi
done
command -v ufw || command -v firewall-cmd || true
test -f assets/agent-app.zip && echo 'ZIP present'
unzip -l assets/agent-app.zip
unzip -tq assets/agent-app.zip
sha256sum assets/agent-app.zip
```

- command -v는 명령의 위치를 확인한다. 일반 사용자 PATH에 없는 sshd 등의 명령은 설치 여부를 dpkg -s 등으로 추가 확인한다.
- unzip -l은 내용 목록, -tq는 압축 무결성 검사다. sha256sum은 파일 지문을 계산한다. 공식 비교값이 없다면 기록용이다.
- 예상: ZIP 목록과 검사 결과를 확인한다. 도구가 없으면 설치 필요로 기록한다. 실제 파일명과 아키텍처는 제6장 실행 준비 때 재확인한다.

## 실습 2.3 — 부족한 도구만 준비 (조건부)

격리 Ubuntu 게스트가 확인되고 사용자에게 설치 권한이 있는 경우에만 실행한다. 네트워크와 패키지 설치 승인이 필요하다. openssh-server, cron, 방화벽 패키지는 설치 시 서비스가 시작될 수 있으므로 제3장 이후의 안전한 설치·설정 절차에서 별도 처리한다.

```bash
sudo apt-get update
sudo apt-get install git gh nano unzip file iproute2 procps acl openssh-client
```

apt-get update는 패키지 목록을 갱신하고 install은 선택 패키지를 설치한다. 이미 갖춘 도구는 제외해 실행할 수 있다. sudo 권한이 없거나 암호를 요구하여 실행할 수 없다면 중지하고 관리자에게 요청한다. 운영 호스트에서는 실행하지 않는다.

### 초기 패키지 자동 준비 스크립트

저장소 최상위 폴더에서 [mission-4-1-install-packages.sh](../../bin/mission-4-1-install-packages.sh)를 실행한다. Ubuntu 22.04/24.04 LTS 대상이며 공식 미션에서 허용한 다른 동등 환경은 이 스크립트의 자동 설치 범위에 포함하지 않는다. 기본 도구 중 없는 것만 설치한다.

```bash
# 설치 여부 조회 (미설치 패키지가 있으면 종료 코드 1)
bash bin/mission-4-1-install-packages.sh --check
# 설치 권한이 있는 격리 Ubuntu VM에서만 기본 패키지 설치
bash bin/mission-4-1-install-packages.sh
# gh와 nano 설치 확인
gh --version
nano --version
```

- `gh`: GitHub 명령줄 인터페이스(Command Line Interface, CLI). 저장소·이슈·변경 요청을 터미널에서 관리한다. 스크립트는 GitHub 로그인이나 토큰 설정을 수행하지 않는다.
- `nano`: 터미널 텍스트 편집기. 예: `nano bin/monitor.sh`로 파일 내용을 열 수 있다. 기존 소스의 수정은 승인된 범위에서만 한다.
- `--check`: 설치된 패키지와 부족한 패키지만 표시한다. `[NEED]`는 설치 필요이며 설치가 실패했다는 뜻이 아니다.

제3장 이후, 실습 2.4에서 확인한 전용 VM 콘솔·복구 스냅샷과 설치 승인이 모두 확보된 경우에만 서비스 패키지를 준비한다. 원격 SSH 세션이나 systemd가 없는 환경에서는 실행하지 않는다. 명령은 일반 사용자로 실행하며 서비스 시작 가능성 안내 후 `INSTALL`을 입력해야 진행한다.

```bash
bash bin/mission-4-1-install-packages.sh --services
bash bin/mission-4-1-install-packages.sh --services --check
```

이 명령은 SSH 서버·UFW·cron 패키지를 준비할 뿐 방화벽 활성화, SSH 포트 변경, 계정 생성, cron 일정 등록을 하지 않는다. 설치 과정 자체는 기본 설정 생성 또는 서비스 시작을 발생시킬 수 있다. 기존 보안 정책과 일정은 별도 제3장 이후 실습에서 확인한다. 실제 Ubuntu 패키지 설치 및 서비스 동작은 NOT_VERIFIED이며 성공 시 패키지 검사와 서비스 기능 검증을 별도로 기록한다.

## 실습 2.4 — 복구 준비 및 증거 계획

```bash
ip -br addr
ss -ltn
git status --short
```

ip -br addr은 인터페이스와 주소를 간략 표시, ss -ltn은 리슨 중인 TCP 포트를 숫자로 표시, git status --short는 변경 파일을 표시한다. IP 등 민감한 값은 공유 전에 가린다.

VM 콘솔에서 기존 계정으로 로그인해 본 후 스냅샷/백업을 준비한다. 실제 VM 관리 방식은 환경별로 달라 이 문서에서 생성했다고 가정하지 않는다.

| 확인 | 기록 |
|---|---|
| 격리 환경 및 아키텍처 | 직접 확인 |
| ZIP 목록/CRC/해시 | 실제 출력 기록 |
| 필수 도구 누락 | 실제 확인 |
| 콘솔 로그인/스냅샷 | 직접 확인 |
| SSH·방화벽 변경 | 이 장에서는 하지 않음 |

오류: unzip 오류는 파일 경로 및 손상 여부를 확인하고 원본을 다시 받는다. systemd 또는 방화벽 지원이 없는 컨테이너는 강제 권한 상승 대신 VM으로 전환하는 것을 검토한다. 설치 실패 시 apt 출력만 기록하고 임의로 시스템 설정을 수정하지 않는다.

## 실습 완료 체크리스트

- [ ] 게스트와 운영 호스트 구분 및 아키텍처 확인
- [ ] 도구·자료 확인, 누락 또는 차단 사유 기록
- [ ] 안전한 복구 접근 및 다음 장 준비 조건 확인
- [ ] 관련 평가 질문을 직접 설명

## 실제 수행 기록

| 항목 | 기록 |
|---|---|
| 실행 날짜·환경·Git 커밋 | 미기록 |
| 실행 명령/출력 및 예상 비교 | 미실행 |
| 차단/오류 및 조치 | 미확인 |
| 환경 구축 및 재현 | NOT_VERIFIED |

실제 로그와 설정 증거를 확보하기 전 PASS로 표시하지 않는다.
