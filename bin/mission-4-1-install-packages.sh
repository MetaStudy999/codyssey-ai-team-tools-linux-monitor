#!/usr/bin/env bash
# 미션 4-1: Ubuntu 22.04/24.04 LTS 전용 실습 VM 패키지 준비
# 기본 실행: 개발/관제 도구만 설치
# --services: 기본 도구 + SSH 서버/UFW/cron 패키지 설치
# --check: 설치 여부만 확인하며 시스템을 변경하지 않음
set -Eeuo pipefail
export LC_ALL=C

usage() {
    cat <<'HELP'
사용법: bash mission-4-1-install-packages.sh [--services] [--check]
  옵션 없음      기본 도구 중 미설치 패키지 설치
  --services     SSH 서버, UFW, cron도 준비 (전용 VM 콘솔에서만)
  --check        설치 여부만 확인 (미설치 패키지가 있으면 종료 코드 1)
  --help         도움말
HELP
}

with_services=false
check_only=false
for arg in "$@"; do
    case "$arg" in
        --services) with_services=true ;;
        --check) check_only=true ;;
        --help|-h) usage; exit 0 ;;
        *) printf '알 수 없는 옵션: %s\n' "$arg" >&2; usage >&2; exit 2 ;;
    esac
done

# 1. 실습 환경 확인: 다른 배포판에서 임의 설치하지 않는다.
if [[ ! -r /etc/os-release ]]; then
    echo '[ERROR] 운영체제를 확인할 수 없습니다.' >&2
    exit 2
fi
# shellcheck source=/etc/os-release
. /etc/os-release
if [[ "${ID:-}" != ubuntu || ! "${VERSION_ID:-}" =~ ^(22\.04|24\.04)$ ]]; then
    printf '[ERROR] Ubuntu 22.04/24.04 LTS 실습 환경이 필요합니다. 현재: %s\n' "${PRETTY_NAME:-unknown}" >&2
    exit 2
fi
printf 'OS: %s\nCPU 아키텍처: %s\n' "$PRETTY_NAME" "$(uname -m)"

# 2. 패키지 목록: 현재 monitor.sh의 UFW 방식에 맞춘다.
packages=(
    git ca-certificates  # Git 저장소 다운로드 및 HTTPS 인증서
    gh                  # GitHub CLI: 저장소, PR, 이슈 관리
    nano                # 터미널 문서 및 설정 파일 편집기
    unzip file          # 제공 앱 압축 해제, 실행 파일 유형/아키텍처 확인
    iproute2 procps     # ss/ip 및 ps/top/free 등 관제 도구
    acl                 # getfacl/setfacl: 접근 제어 목록
    openssh-client      # SSH 원격 접속 클라이언트
    coreutils util-linux # df/stat/readlink/sha256sum/flock 등
    bsdutils            # logger: 시스템 로그 전달
    grep mawk           # 출력 검색 및 수치 계산
    shellcheck          # Bash 스크립트 정적 검사 (개발 보조)
)
if "$with_services"; then
    packages+=(openssh-server ufw cron)
fi

# 3. 설치된 패키지는 건너뛰고 부족한 패키지만 수집한다.
installed() {
    [[ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null || true)" == 'installed' ]]
}
missing=()
for pkg in "${packages[@]}"; do
    if installed "$pkg"; then
        printf '[OK]   %s\n' "$pkg"
    else
        printf '[NEED] %s\n' "$pkg"
        missing+=("$pkg")
    fi
done
if ((${#missing[@]} == 0)); then
    echo '[PASS] 선택한 패키지가 모두 설치되어 있습니다.'
    exit 0
fi
if "$check_only"; then
    printf '[CHECK] 미설치 패키지: %s개 (시스템 변경 없음)\n' "${#missing[@]}"
    exit 1
fi

# 4. 서비스 패키지는 설치 자체로 서비스 시작/기본 설정 생성 가능.
# SSH 접속 중이나 systemd 없는 환경에서는 서비스 설치를 하지 않는다.
if "$with_services"; then
    if [[ -n "${SSH_CONNECTION:-}${SSH_CLIENT:-}${SSH_TTY:-}" || "$(ps -p 1 -o comm=)" != systemd ]]; then
        echo '[ERROR] 서비스 패키지 설치는 systemd가 실행되는 전용 VM 콘솔에서 진행하세요.' >&2
        exit 2
    fi
    echo '[주의] 패키지 설치 과정에서 SSH/cron 서비스가 시작되거나 기본 설정이 생성될 수 있습니다.'
    echo '전용 실습 VM, 복구 콘솔, 스냅샷을 확인한 경우에만 진행하세요.'
    read -r -p '확인했다면 INSTALL을 입력하세요: ' reply
    [[ "$reply" == INSTALL ]] || { echo '설치를 취소했습니다.'; exit 2; }
fi

# 5. 관리자 권한으로 선택한 패키지만 설치한다.
# 전체 시스템 업그레이드, 방화벽 활성화, SSH 설정, 계정/cron 등록은 하지 않는다.
admin=()
if (( EUID != 0 )); then
    command -v sudo >/dev/null || { echo '[ERROR] sudo 권한이 필요합니다.' >&2; exit 2; }
    sudo -v
    admin=(sudo)
fi
"${admin[@]}" apt-get update
"${admin[@]}" apt-get install -y "${missing[@]}"

# 6. 설치 결과 확인 (서비스 동작 시험과는 별개)
failed=0
for pkg in "${packages[@]}"; do
    if installed "$pkg"; then
        printf '[PASS] %s\n' "$pkg"
    else
        printf '[FAIL] %s\n' "$pkg" >&2
        failed=$((failed + 1))
    fi
done
if ((failed > 0)); then
    printf '[ERROR] 미설치 패키지 %s개\n' "$failed" >&2
    exit 1
fi
echo '[PASS] 패키지 준비 완료. SSH/방화벽/권한/cron 설정 및 실제 기능 검증은 별도 단계입니다.'
