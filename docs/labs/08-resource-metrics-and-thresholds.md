# B4-1 제8장 실습. CPU·메모리·디스크 측정과 임계값

> Bash 독립 시험 8/8 PASS. 실제 사용자 환경과 평가 재현 NOT_VERIFIED.

[교안](../chapters/08-resource-metrics-and-thresholds.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 8.1 — 새 임시 폴더 및 수집 모듈

일반 계정 Linux Bash에서 실행한다. 실패 시 중단한다. CPU 부하를 인위적으로 만들거나 디스크를 채우지 않는다.

```bash
work=$(mktemp -d) && cd "$work"
cat > resources.sh <<'SH'
#!/usr/bin/env bash
export LC_ALL=C
cpu_sample() {
  local label u n s idle wait irq soft steal rest
  read -r label u n s idle wait irq soft steal rest < "$1" || return 1
  [[ "$label" == cpu ]] || return 1
  printf '%s %s\n' "$((u+n+s+idle+wait+irq+soft+steal))" "$((idle+wait))"
}
cpu_percent() {
  local total=$(( $3-$1 )) idle=$(( $4-$2 ))
  (( total > 0 && idle >= 0 && idle <= total )) || return 1
  awk -v t="$total" -v i="$idle" 'BEGIN {printf "%.2f\n",100*(t-i)/t}'
}
mem_percent() {
  awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2; found=1} END {if(t>0 && found && a>=0 && a<=t) printf "%.2f\n",100*(t-a)/t; else exit 1}' "$1"
}
disk_percent() {
  awk 'NR==2 {v=$5; sub(/%$/, "", v); if(v ~ /^[0-9]+$/) {print v; ok=1}} END {if(!ok) exit 1}'
}
warn_if() {
  local name=$1 value=$2 limit=$3
  [[ "$value" =~ ^[0-9]+([.][0-9]+)?$ ]] || return 1
  if awk -v v="$value" -v l="$limit" 'BEGIN {exit !(v>l)}'; then
    printf '[WARNING] %s %s%% > %s%%\n' "$name" "$value" "$limit"
  fi
  return 0
}
collect_resources() {
  local a b t1 i1 t2 i2 cpu mem disk
  a=$(cpu_sample /proc/stat) || return 1
  sleep 1
  b=$(cpu_sample /proc/stat) || return 1
  read -r t1 i1 <<< "$a"; read -r t2 i2 <<< "$b"
  cpu=$(cpu_percent "$t1" "$i1" "$t2" "$i2") || return 1
  mem=$(mem_percent /proc/meminfo) || return 1
  disk=$(df -P / | disk_percent) || return 1
  printf 'CPU:%s%% MEM:%s%% DISK_USED:%s%%\n' "$cpu" "$mem" "$disk"
  warn_if CPU "$cpu" 20 && warn_if MEM "$mem" 10 && warn_if DISK "$disk" 80
}
SH
```

read는 필드 분리, $((...))는 정수 산술, awk -v는 값을 전달하며 printf는 출력 형식을 고정한다. sleep 1은 두 CPU 표본 사이 1초 대기이다. df -P는 POSIX 출력 형식이다. warn_if는 소수 비교를 위해 awk를 사용하고 초과 경고 후 0을 반환한다.

## 실습 8.2 — 가상 표본 및 경계값 시험

```bash
cat > test_resources.sh <<'SH'
#!/usr/bin/env bash
set -eu
source ./resources.sh
work=$(mktemp -d); trap 'rm -f "$work/stat" "$work/mem"; rmdir "$work"' EXIT
printf 'cpu 10 0 10 70 10 0 0 0 5 0\n' > "$work/stat"
[[ $(cpu_sample "$work/stat") == '100 80' ]]; echo 'PASS cpu sample'
[[ $(cpu_percent 100 80 200 160) == 20.00 ]]; echo 'PASS CPU calculation'
if cpu_percent 100 80 100 80; then exit 1; fi; echo 'PASS invalid delta'
printf 'MemTotal: 1000 kB\nMemAvailable: 900 kB\n' > "$work/mem"
[[ $(mem_percent "$work/mem") == 10.00 ]]; echo 'PASS MEM calculation'
printf 'MemTotal: 1000 kB\n' > "$work/mem"
if mem_percent "$work/mem"; then exit 1; fi; echo 'PASS missing MEM'
[[ $(printf 'header\n/dev/x 100 80 20 80%% /\n' | disk_percent) == 80 ]]; echo 'PASS disk parsing'
for pair in 'CPU 20' 'MEM 10' 'DISK 80'; do read -r n v <<< "$pair"; [[ -z $(warn_if "$n" "$v" "$v") ]]; done; echo 'PASS equal thresholds'
[[ $(warn_if CPU 20.01 20) == *WARNING* && $(warn_if MEM 10.01 10) == *WARNING* && $(warn_if DISK 81 80) == *WARNING* ]]; echo 'PASS above thresholds'
SH
bash -n resources.sh && bash -n test_resources.sh
bash test_resources.sh
sha256sum resources.sh test_resources.sh
```

예상: PASS 8줄. set -eu는 오류 및 미설정 변수 검출, trap은 이 시험에서 만든 임시 파일만 정리한다. 실제 2026-12-12 격리 컨테이너 Bash 5.2.37에서 8/8 PASS.
- resources.sh SHA-256: 65fb3833c650f907d1a4d0e25aa297080959a0bce0caeea38ef80009524f947d
- test_resources.sh SHA-256: 5061bad4158ce87398ba5a17347ca2c535c70367a65e1733ec1ffcb0859c7a88

## 실습 8.3 — 실제 읽기 전용 관측 및 제7장 연계

```bash
source ./resources.sh
collect_resources
```

실제 수치는 환경별로 다르다. /proc 읽기 실패, df 출력 불일치 시 원인을 기록한다. 제7장 monitor.sh를 새 실습 폴더에 복사한 후 진입점에서 main 성공 후 collect_resources를 호출하도록 구성한다(기존 파일 덮어쓰기 금지). 예시: source ./monitor.sh; source ./resources.sh; main && collect_resources. 실제 APP_PATH와 계정 조건을 확인한 격리 VM에서만 수행한다. 운영 관제 설치 및 로그 파일 변경은 이번 장에서 하지 않는다. 실제 VM 결과와 사용자 재현은 NOT_VERIFIED.

## 사용자 수행 기록

- [ ] 환경·날짜·Git 커밋 및 실제 증거 기록
- [ ] 예상/실제 차이와 오류·조치 기록
- [ ] 평가 질의 설명 및 직접 재현

실제 수행 및 사용자 숙달: NOT_VERIFIED.
