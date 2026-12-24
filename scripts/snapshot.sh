#!/usr/bin/env bash
# 응답이 없는 프로세스의 상태를 5초 간격으로 두 번 찍는다. 두 결과가 같으면 정체의 근거가 된다.
# 사용법: bash scripts/snapshot.sh <PID> <저장할 폴더>
set -euo pipefail
export LC_ALL=C
pid=$1 out=$2/snapshot-$(date +%H%M%S).txt
kill -0 "$pid"
pids=$(ps -eo pid=,ppid= | awk -v root="$pid" '{ parent[$1] = $2 } END { for (p in parent) { q = p; while (q in parent && q != root) q = parent[q]; if (q == root) printf "%s%s", (n++ ? "," : ""), p } }')
show() { printf '\n$ %s\n' "$*"; "$@" || true; }
{
    for round in 1 2; do
        echo "##### $round 번째: $(date '+%F %T')"
        show ps -o pid,ppid,stat,etime,time,rss,args -p "$pids"
        # WCHAN이 futex로 시작하면 락을 기다리며 잠든 스레드다. TIME이 늘지 않으면 일하지 않는 것이다
        show ps -L -o pid,tid,stat,pcpu,time,wchan:24,comm -p "$pids"
        show top -b -H -n 1 -p "$pids"
        [ "$round" = 2 ] || sleep 5
    done
} | tee "$out"
echo "저장: $out"
