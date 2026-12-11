# B4-1 제11장 실습. 선택 과제: 통계 및 시간 기반 로그 보존

> Bash 5.2.37 격리 시험 7/7 PASS. 선택 과제, 실제 VM NOT_VERIFIED.

[교안](../chapters/11-optional-statistics-and-retention.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 11.1 — 임시 폴더 및 report.sh

```bash
work=$(mktemp -d) && cd "$work"
cat > report.sh <<'SH'
#!/usr/bin/env bash
# Fixed-format monitor.log; optional inclusive local-time range.
set -eu
file=${1:?log path required}; start=${2:-}; end=${3:-}
[[ -f "$file" && ! -L "$file" && -r "$file" ]] || { echo 'ERROR: unreadable log' >&2; exit 1; }
if [[ -n "$start" && -n "$end" && "$start" > "$end" ]]; then exit 2; fi
LC_ALL=C awk -v start="$start" -v end="$end" '
NF==6 && $1 ~ /^\[[0-9-]+$/ && $2 ~ /^[0-9:]+\]$/ && $3 ~ /^PID:[0-9]+$/ && $4 ~ /^CPU:[0-9]+(\.[0-9]+)?%$/ && $5 ~ /^MEM:[0-9]+(\.[0-9]+)?%$/ && $6 ~ /^DISK_USED:[0-9]+(\.[0-9]+)?%$/ {
 t=substr($1,2) " " substr($2,1,length($2)-1)
 if ((start!="" && t<start) || (end!="" && t>end)) next
 for(i=1;i<=3;i++){v=$(i+3); sub(/^[^:]+:/,"",v); sub(/%$/,"",v); v+=0; sum[i]+=v; if(!n||v<lo[i])lo[i]=v; if(!n||v>hi[i])hi[i]=v}
 n++; next
}
{bad++}
END {print "samples=" n+0, "malformed=" bad+0; if(!n)exit 1; for(i=1;i<=3;i++)printf "%s avg=%.2f min=%.2f max=%.2f\n",(i==1?"CPU":i==2?"MEM":"DISK"),sum[i]/n,lo[i],hi[i]}
' "$file"
SH
```

실패하면 중단한다. awk는 필드를 나누어 합계, 최소, 최대 및 개수를 구한다. -v는 셸 값을 awk 변수로 전달한다.

## 실습 11.2 — 시간 범위

실제 로그를 읽을 경우 bash report.sh /var/log/agent-app/monitor.log 또는 시작·끝 시각을 큰따옴표 인자로 추가한다. 파일을 변경하지 않는다. 접근 권한이 없는 경우 관리자 권한을 확대하지 않고 중단한다.

## 실습 11.3 — 보존 계획과 격리 실행

```bash
cat > retain.sh <<'SH'
#!/usr/bin/env bash
# Dedicated directories only. Dry-run by default; active log excluded.
set -eu
src=${1:?source directory}; dst=${2:?archive directory}; mode=${3:-plan}
[[ "$mode" == plan || "$mode" == apply ]] || exit 2
[[ -d "$src" && -d "$dst" && ! -L "$src" && ! -L "$dst" ]] || exit 1
src=$(realpath -e -- "$src"); dst=$(realpath -e -- "$dst")
[[ "$src" != / && "$dst" != / && "$src" != "$dst" && -r "$src" && -x "$src" && -r "$dst" && -x "$dst" ]] || exit 1
if [[ "$mode" == apply ]]; then [[ -w "$src" && -w "$dst" ]] || exit 1; fi
# Caller must stop writers to archived candidates and serialize maintenance.
while IFS= read -r -d '' f; do
  name=${f##*/}; target="$dst/$name.gz"
  [[ ! -e "$target" && ! -L "$target" ]] || { echo "SKIP collision: $name"; continue; }
  printf 'ARCHIVE %s\n' "$name"
  if [[ "$mode" == apply ]]; then
    tmp=$(mktemp "$dst/.archive.XXXXXX")
    if gzip -c -- "$f" > "$tmp" && gzip -t "$tmp" && touch -r "$f" "$tmp" && ln -- "$tmp" "$target"; then
      rm -- "$tmp"; rm -- "$f"
    else rm -f -- "$tmp"; exit 1; fi
  fi
done < <(find "$src" -maxdepth 1 -type f -name '*.log' ! -name monitor.log -mmin +10079 -print0)
while IFS= read -r -d '' f; do
  printf 'EXPIRE %s\n' "${f##*/}"
  if [[ "$mode" == apply ]]; then rm -- "$f"; fi
done < <(find "$dst" -maxdepth 1 -type f -name '*.gz' -mmin +43199 -print0)
SH
```

find -mmin은 수정 시각 기준 분 단위다. -print0은 공백 포함 이름을 안전하게 구분한다. ln은 기존 목적지 이름을 덮어쓰지 않고 확정한다. 압축 검사 후에만 실습 원본을 제거한다. plan을 우선 사용하고 실제 운영 경로에 apply를 실행하지 않는다.

## 실습 11.4 — 독립 시험과 결과

```bash
cat > test_bonus.sh <<'SH'
#!/usr/bin/env bash
set -eu
w=$(mktemp -d); trap 'rm -rf -- "$w"' EXIT
printf '%s\n' '[2026-01-01 10:00:00] PID:1 CPU:10% MEM:2% DISK_USED:20%' '[2026-01-01 10:01:00] PID:1 CPU:30% MEM:4% DISK_USED:40%' bad > "$w/monitor.log"
out=$(bash report.sh "$w/monitor.log")
[[ "$out" == *'samples=2 malformed=1'* && "$out" == *'CPU avg=20.00 min=10.00 max=30.00'* ]]; echo 'PASS statistics'
[[ $(bash report.sh "$w/monitor.log" '2026-01-01 10:01:00' '2026-01-01 10:01:00') == *'samples=1'* ]]; echo 'PASS inclusive range'
if bash report.sh "$w/monitor.log" '2027-01-01' >/dev/null; then exit 1; fi; echo 'PASS no samples'
mkdir "$w/src" "$w/dst"
for f in old.log monitor.log young.log collision.log; do echo demo > "$w/src/$f"; done
touch -d '8 days ago' "$w/src/old.log" "$w/src/monitor.log" "$w/src/collision.log"
echo previous > "$w/dst/collision.log.gz"
printf old | gzip > "$w/dst/expired.gz"; touch -d '31 days ago' "$w/dst/expired.gz"
bash retain.sh "$w/src" "$w/dst" >/dev/null
[[ -f "$w/src/old.log" && -f "$w/dst/expired.gz" ]]; echo 'PASS dry run'
bash retain.sh "$w/src" "$w/dst" apply >/dev/null
[[ ! -e "$w/src/old.log" && $(gzip -dc "$w/dst/old.log.gz") == demo && ! -e "$w/dst/expired.gz" ]]; echo 'PASS archive and expiry'
[[ -f "$w/src/monitor.log" && -f "$w/src/young.log" && -f "$w/src/collision.log" && $(cat "$w/dst/collision.log.gz") == previous ]]; echo 'PASS active young collision protected'
if bash retain.sh "$w/missing" "$w/dst" apply; then exit 1; fi; echo 'PASS missing directory'
SH
bash -n report.sh && bash -n retain.sh && bash -n test_bonus.sh
bash test_bonus.sh
sha256sum report.sh retain.sh test_bonus.sh
```

실제 2026-12-12 격리 Bash 5.2.37: 통계, 양끝 포함 시간 구간, 빈 샘플 거부, dry-run, 압축/30일 삭제, 활성·새 파일·이름 충돌 보호, 경로 누락 거부 7/7 PASS. 시험 자료만 삭제했으며 실제 7/30일 경계 분 단위 시험, 권한 부족 조건 및 운영 배치는 미검증이다.

- report.sh SHA-256: 9996e212b15551a2dc5190a512ab90efa0d25aa70454462454af77f764c81bbe
- retain.sh SHA-256: fc3982d2849c2382f2dfca203c4712256ebcbeb68aca1936a1a7f1cce51863a7
- test_bonus.sh SHA-256: 6f7bb9e0cb925fccb40f778ffddd3fccd2db00094602bd8dd1774dff6acbb4a3

## 사용자 수행 기록

- [ ] 가상 로그 통계와 시간 범위 재현
- [ ] plan 출력 확인 및 임시 폴더의 apply 시험
- [ ] E19 및 실제 보존 정책 한계 설명
- [ ] 실제 환경·날짜·커밋·출력 기록: NOT_VERIFIED
