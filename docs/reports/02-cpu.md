# [Bug] CPU 과점유 - (한 줄 요약)

> ⏳ 작성 전 양식이다. 증거는 **내 환경에서 직접 실행한 결과**만 붙이고, ✍️ 표시는 본인의 분석으로 쓴다.
> 다 채우면 GitHub Issue에도 같은 내용을 등록하고 이 안내를 지운다. Issue 링크: 

## 1. Description (현상 설명)

- 어떤 현상이 발생했는가: ✍️
- 언제, 어떤 조건에서 발생했는가: ✍️ (환경변수 값, 실행 후 경과 시간)

재현 방법:

```bash
CPU_MAX_OCCUPY=20 bash scripts/run_case.sh cpu-before
CPU_MAX_OCCUPY=90 bash scripts/run_case.sh cpu-after
python3 scripts/plot.py evidence/cpu-before/monitor.csv cpu_percent
```

## 2. Evidence & Logs (증거 자료)

### CPU 급상승 구간 (monitor.csv, top 또는 ps 출력)

```text
```

### 시스템 전체가 아니라 이 프로세스가 원인이라는 근거

```text
$ top -b -n 1 | head -15
```

### 종료 로그 (app.log)

찾을 단서: `WATCHDOG`, `SIGTERM`

```text
```

## 3. Root Cause Analysis (원인 분석)

관련 원리:

- 실행할 일이 코어 수보다 많으면 나머지는 순서를 기다린다. 한 프로세스가 CPU를 오래 쓰면 다른 작업의 대기 시간이 길어져 시스템이 느려진다.
- Watchdog은 정해 둔 기준을 넘는지 감시하다가 조치하는 장치다. 정책에 따른 종료라면 로그에 기준값과 이유가 남는다.
- `SIGTERM`(15)은 정리할 기회를 주는 종료 요청이고, `SIGKILL`(9)은 거부할 수 없는 강제 종료다.

✍️ 위 원리와 내 증거를 이어 원인을 설명한다. 추측한 부분은 추측이라고 적는다.

## 4. Workaround & Verification (조치 및 검증)

`CPU_MAX_OCCUPY`를 조정해 종료 여부와 생존 시간을 비교한다. 어느 방향으로 바꿀 때 살아남는지는 실행 결과로 판단한다.

| 항목 | Before | After |
| --- | --- | --- |
| CPU_MAX_OCCUPY (%) | | |
| 생존 시간 (초) | | |
| 최대 CPU (%) | | |
| 종료 코드 / 신호 | | |

- ✍️ 비교 결과:
- ✍️ 근본적으로 해결하려면:
