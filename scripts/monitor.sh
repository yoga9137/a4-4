#!/usr/bin/env bash
# 대상 프로세스를 정해진 간격으로 재서 CSV로 남긴다.
# 사용법: monitor.sh <부모 PID> <출력 파일> [간격(초)]
# 앱이 여러 프로세스로 나뉠 수 있어 부모와 모든 자손의 값을 더한다. CPU는 코어 하나를 100%로 본다.
set -euo pipefail
export LC_ALL=C
root=$1 out=$2 interval=${3:-1}
ticks=$(getconf CLK_TCK) page_kb=$(($(getconf PAGESIZE) / 1024))

family() {  # root와 모든 자손의 PID
    ps -eo pid=,ppid= | awk -v root="$root" '
        { parent[$1] = $2 }
        END { for (p in parent) { q = p; while (q in parent && q != root) q = parent[q]; if (q == root) print p } }'
}

sample() {  # "누적 CPU 틱, 물리 메모리 KB, 스레드 수, 프로세스 수, 상태"
    local pid line tick=0 rss=0 threads=0 count=0 state="" field
    for pid in $(family); do
        line=$(cat "/proc/$pid/stat" 2>/dev/null) || continue
        read -ra field <<< "${line##*) }"  # 이름에 공백이 있어도 안전하게 닫는 괄호 뒤부터 읽는다
        tick=$((tick + field[11] + field[12])); threads=$((threads + field[17]))
        rss=$((rss + field[21] * page_kb)); count=$((count + 1)); state+=${field[0]}
    done
    echo "$tick $rss $threads $count ${state:--}"
}

echo "time,cpu_percent,rss_mb,threads,processes,state" > "$out"
read -r before _ < <(sample); at=$(date +%s%N)
while sleep "$interval"; kill -0 "$root" 2>/dev/null; do
    read -r tick rss threads count state < <(sample); now=$(date +%s%N)
    [ "$count" -gt 0 ] || break
    cpu=$(awk -v d=$((tick - before)) -v ns=$((now - at)) -v hz="$ticks" 'BEGIN { v = d / hz / (ns / 1e9) * 100; printf "%.1f", (v > 0 ? v : 0) }')
    echo "$(date '+%F %T'),$cpu,$(awk -v kb="$rss" 'BEGIN { printf "%.1f", kb / 1024 }'),$threads,$count,$state" >> "$out"
    before=$tick at=$now
done
