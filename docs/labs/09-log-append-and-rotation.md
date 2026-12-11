# B4-1 제9장 실습. 로그 누적 및 용량 관리

> Bash 5.2.37 독립 시험 8/8 PASS. 실제 VM NOT_VERIFIED.

[교안](../chapters/09-log-append-and-rotation.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 9.1 — 임시 폴더와 리다이렉션

```bash
work=$(mktemp -d) && cd "$work"
printf '%s\n' first > sample.log
printf '%s\n' second >> sample.log
cat sample.log
```

실패 시 중단한다. 예상은 두 줄이다. 기존 /var/log 파일을 변경하지 않는다.

## 실습 9.2 — 로그 기록 모듈

```bash
cat > log_writer.sh <<'SH'
#!/usr/bin/env bash
# Trusted, dedicated log directory; all writers must use the same lock.
append_log() (
  set -o pipefail
  export LC_ALL=C
  local dir=$1 pid=$2 metrics=$3 limit=${4:-10485760} count=${5:-10}
  local log line bytes size i
  [[ -d "$dir" && ! -L "$dir" && "$pid" =~ ^[0-9]+$ && "$limit" =~ ^[1-9][0-9]*$ && "$count" =~ ^[1-9][0-9]*$ ]] || return 1
  [[ "$metrics" =~ ^CPU:[0-9]+(\.[0-9]+)?%\ MEM:[0-9]+(\.[0-9]+)?%\ DISK_USED:[0-9]+(\.[0-9]+)?%$ ]] || return 1
  log="$dir/monitor.log"
  umask 007
  [[ ! -L "$log.lock" ]] || return 1
  exec 9>>"$log.lock" || return 1
  flock -x 9 || return 1
  for ((i=0;i<count;i++)); do
    local path="$log"
    ((i==0)) || path="$log.$i"
    [[ ! -L "$path" ]] && { [[ ! -e "$path" ]] || [[ -f "$path" ]]; } || return 1
  done
  line="[$(date '+%Y-%m-%d %H:%M:%S')] PID:$pid $metrics"
  bytes=$((${#line}+1))
  ((bytes<=limit)) || return 1
  size=0
  if [[ -f "$log" ]]; then size=$(stat -c %s "$log") || return 1; fi
  if ((size+bytes>limit)); then
    if ((count==1)); then
      : > "$log" || return 1
    else
      for ((i=count-1;i>=2;i--)); do
        if [[ -f "$log.$((i-1))" ]]; then mv -f -- "$log.$((i-1))" "$log.$i" || return 1; fi
      done
      mv -f -- "$log" "$log.1" || return 1
    fi
  fi
  printf '%s\n' "$line" >> "$log"
)
SH
```

LC_ALL=C는 바이트 길이 계산, stat -c %s는 크기, flock -x는 배타 잠금, mv는 회전 파일 이동이다. count=1의 절단은 예외 정책이며 실제 기본값은 10이다. 일반 계정의 전용 로그 디렉터리에서만 실행한다.

## 실습 9.3 — 단위 시험

```bash
cat > test_log_writer.sh <<'SH'
#!/usr/bin/env bash
set -eu
source ./log_writer.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
m='CPU:20.00% MEM:10.00% DISK_USED:80%'
append_log "$work" 123 "$m" 10000 10
append_log "$work" 123 "$m" 10000 10
[[ $(wc -l < "$work/monitor.log") == 2 ]]
grep -Eq '^\[[0-9-]+ [0-9:]+\] PID:123 CPU:20.00% MEM:10.00% DISK_USED:80%$' "$work/monitor.log"
echo 'PASS append and format'
n=$(head -n1 "$work/monitor.log" | wc -c)
mkdir "$work/rotate"
append_log "$work/rotate" 123 "$m" "$((2*n))" 10
append_log "$work/rotate" 123 "$m" "$((2*n))" 10
[[ ! -e "$work/rotate/monitor.log.1" ]]
echo 'PASS exact boundary'
append_log "$work/rotate" 123 "$m" "$((2*n))" 10
[[ -f "$work/rotate/monitor.log.1" && $(wc -l < "$work/rotate/monitor.log") == 1 ]]
echo 'PASS rotation'
for i in {1..25}; do append_log "$work/rotate" 123 "$m" "$((2*n))" 10; done
[[ $(find "$work/rotate" -name 'monitor.log*' ! -name '*.lock' | wc -l) == 10 ]]
for f in "$work/rotate"/monitor.log "$work/rotate"/monitor.log.[1-9]; do [[ $(stat -c %s "$f") -le $((2*n)) ]]; done
echo 'PASS retention and size'
if append_log "$work" 123 "$m" 1 10; then exit 1; fi
echo 'PASS oversized record rejected'
if append_log "$work" 123 'bad' 10000 10; then exit 1; fi
echo 'PASS malformed record rejected'
mkdir "$work/parallel"
for i in {1..8}; do append_log "$work/parallel" 123 "$m" 10000 10 & done
wait
[[ $(wc -l < "$work/parallel/monitor.log") == 8 ]]
echo 'PASS concurrent append'
mkdir "$work/link"; ln -s "$work/monitor.log" "$work/link/monitor.log"
if append_log "$work/link" 123 "$m" 10000 10; then exit 1; fi
echo 'PASS symlink rejected'
SH
bash -n log_writer.sh
bash -n test_log_writer.sh
bash test_log_writer.sh
sha256sum log_writer.sh test_log_writer.sh
```

2026-12-12 격리 Bash 5.2.37 실제 8/8 PASS: 누적·형식, 정확한 경계, 회전, 10개 유지 및 크기, 초과 줄 거부, 잘못된 형식, 동시 추가, 심볼릭 링크 거부. 작은 용량으로 회전 경계를 검증했으며 실제 10MiB 채우기는 하지 않았다. trap은 이 시험에서 생성한 임시 폴더만 정리한다.
- log_writer.sh SHA-256: fd4cd581f694a2e4ed7bf3cf5659e0c488b6856770375e90d2972a68cadca251
- test_log_writer.sh SHA-256: b5ae10933f43fc66c9579b27a340021347f0dfd9cefd111ff35921b3add6efc8

## 실습 9.4 — 앞 장 연결 계획

같은 임시 폴더에 제7장 monitor.sh 및 제8장 resources.sh를 준비한다. 다음 연결 예제는 실제 앱이 준비된 전용 VM에서만 적용한다. 전체 실행은 아직 미검증이다.

```bash
source ./monitor.sh
source ./resources.sh
source ./log_writer.sh
if main; then
  pid=$(find_pid) && result=$(collect_resources) && {
    printf '%s\n' "$result"
    metrics=${result%%$'\n'*}
    append_log "$PWD" "$pid" "$metrics"
  }
else
  echo 'Health check failed; no log written'
fi
```

실제 경로 적용 전 제5장 권한·제6~8장 앱 및 측정 확인이 필요하다. /var/log/agent-app/monitor.log의 stat, getfacl, wc -l, tail, 보관본 크기·개수를 확인한다. 기존 로그는 임의로 수정하지 않는다. 권한·실제 10MiB·cron·전체 통합 NOT_VERIFIED.

## 사용자 수행 기록

- [ ] 시험 8개 재현
- [ ] 실제 환경·날짜·커밋·출력 기록
- [ ] E06/E08/E12/E16 근거 및 재현
- [ ] 실제 사용자 숙달: NOT_VERIFIED
