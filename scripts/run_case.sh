#!/usr/bin/env bash
# 앱을 한 번 실행하면서 관제 기록과 실행 로그를 evidence/<이름>/ 에 모은다.
# 사용법: [환경변수=값 ...] bash scripts/run_case.sh <이름> [최대 실행 시간(초), 기본 900]
#   MEMORY_LIMIT=128 bash scripts/run_case.sh oom-before
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=scripts/config.sh
. scripts/config.sh
[ "$(id -u)" -ne 0 ] || die "root가 아닌 일반 계정으로 실행하세요."
[[ ${1:-} =~ ^[a-z0-9-]+$ ]] || die "사용법: bash $0 <영문-소문자-이름> [초]"
[ -x "$APP" ] || die "$APP 를 실행할 수 없습니다. scripts/setup.sh를 먼저 실행하세요."
[ -z "$(ss -ltnH "sport = :$AGENT_PORT")" ] || die "포트 $AGENT_PORT 를 이미 쓰고 있습니다. 먼저 실행한 앱을 끝내세요."
limit=${2:-900} dir=$EVIDENCE_DIR/$1
[ ! -e "$dir" ] || die "$dir 가 이미 있습니다. 증거를 덮어쓰지 않도록 다른 이름을 쓰세요."
mkdir -p "$dir"

{ echo "case=$1"; echo "MEMORY_LIMIT=$MEMORY_LIMIT"; echo "CPU_MAX_OCCUPY=$CPU_MAX_OCCUPY"
  echo "MULTI_THREAD_ENABLE=$MULTI_THREAD_ENABLE"; echo "started=$(date '+%F %T')"; } | tee "$dir/summary.txt"
"$APP" > "$dir/app.log" 2>&1 &
pid=$!
bash scripts/monitor.sh "$pid" "$dir/monitor.csv" & monitor=$!
stop_all() { kill "$pid" "$monitor" 2>/dev/null || true; }
trap stop_all EXIT
echo "실행 중 (PID $pid). 다른 창에서 실시간 로그: tail -f $dir/app.log / 멈춘 것 같으면: bash scripts/snapshot.sh $pid $dir"

started=$SECONDS reason="스스로 종료"
while kill -0 "$pid" 2>/dev/null; do
    if [ $((SECONDS - started)) -ge "$limit" ]; then
        reason="제한 시간 ${limit}초까지 생존하여 직접 종료"
        bash scripts/snapshot.sh "$pid" "$dir" > /dev/null
        kill "$pid" 2>/dev/null || true; sleep 3; kill -KILL "$pid" 2>/dev/null || true
        break
    fi
    sleep 1
done
code=0; wait "$pid" || code=$?
elapsed=$((SECONDS - started))
# 128보다 크면 신호로 끝난 것이다. 예: 137=SIGKILL(9), 143=SIGTERM(15)
{ echo "ended=$(date '+%F %T')"; echo "elapsed_seconds=$elapsed"; echo "exit_code=$code"
  [ "$code" -le 128 ] || echo "signal=SIG$(kill -l $((code - 128)))"
  echo "reason=$reason"
  awk -F, 'NR > 1 { if ($2 + 0 > c) c = $2 + 0; if ($3 + 0 > m) m = $3 + 0; n++ } END { printf "samples=%d\nmax_cpu_percent=%.1f\nmax_rss_mb=%.1f\n", n, c, m }' "$dir/monitor.csv"
} | tee -a "$dir/summary.txt"
echo "증거 저장: $dir"
