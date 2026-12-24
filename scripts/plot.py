"""monitor.csv를 텍스트 그래프로 그린다. 사용법: python3 scripts/plot.py evidence/oom-before/monitor.csv [rss_mb|cpu_percent]"""
import csv
import sys

if len(sys.argv) < 2:
    sys.exit(__doc__)
column = sys.argv[2] if len(sys.argv) > 2 else "rss_mb"
with open(sys.argv[1], encoding="utf-8") as file:
    rows = [(row["time"][11:], float(row[column])) for row in csv.DictReader(file)]
if not rows:
    sys.exit("기록이 없습니다.")
step = max(1, len(rows) // 30)  # 30줄 안팎으로 줄이되, 구간 최댓값을 써서 급상승을 놓치지 않는다
groups = [rows[i:i + step] for i in range(0, len(rows), step)]
top = max(value for _, value in rows) or 1
print(f"{column} (한 줄 = {step}개 구간의 최댓값, 전체 최댓값 {top:.1f})")
for group in groups:
    peak = max(value for _, value in group)
    print(f"{group[0][0]} {peak:>8.1f} {'#' * round(peak / top * 50)}")
