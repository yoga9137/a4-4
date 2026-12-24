# [Bug] OOM Crash - (한 줄 요약)

> ⏳ 작성 전 양식이다. 증거는 **내 환경에서 직접 실행한 결과**만 붙이고, ✍️ 표시는 본인의 분석으로 쓴다.
> 다 채우면 GitHub Issue에도 같은 내용을 등록하고 이 안내를 지운다. Issue 링크: 

## 1. Description (현상 설명)

- 어떤 현상이 발생했는가: ✍️
- 언제, 어떤 조건에서 발생했는가: ✍️ (환경변수 값, 실행 후 경과 시간)

재현 방법:

```bash
MEMORY_LIMIT=128 bash scripts/run_case.sh oom-before
MEMORY_LIMIT=512 bash scripts/run_case.sh oom-after
python3 scripts/plot.py evidence/oom-before/monitor.csv rss_mb
```

## 2. Evidence & Logs (증거 자료)

### 메모리 상승 수치 (monitor.csv 또는 plot.py 출력)

```text
```

### 종료 직전·직후 실행 로그 (app.log)

찾을 단서: `MemoryGuard`, `Memory limit exceeded`, `SELF-TERMINATED`

```text
```

## 3. Root Cause Analysis (원인 분석)

관련 원리:

- 프로세스가 실제로 차지한 물리 메모리가 RSS다. 다 쓴 데이터를 계속 참조하면 힙이 줄지 않고 RSS가 계속 오른다.
- 종료의 주체를 구분한다. 앱의 보호 정책이 스스로 끝냈다면 앱 로그에 이유가 남는다.
  커널의 OOM Killer가 끝냈다면 앱 로그는 갑자기 끊기고 `dmesg`에 기록이 남는다.

✍️ 위 원리와 내 증거를 이어 원인을 설명한다. 추측한 부분은 추측이라고 적는다.

## 4. Workaround & Verification (조치 및 검증)

`MEMORY_LIMIT`를 조정해 생존 시간을 비교한다. 한도를 늘리는 것은 종료를 늦출 뿐 누수를 고치지는 않는다.

| 항목 | Before | After |
| --- | --- | --- |
| MEMORY_LIMIT (MB) | | |
| 생존 시간 (초) | | |
| 최대 RSS (MB) | | |
| 종료 코드 / 신호 | | |

- ✍️ 비교 결과:
- ✍️ 근본적으로 해결하려면:
