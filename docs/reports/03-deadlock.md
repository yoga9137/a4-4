# [Bug] Deadlock - (한 줄 요약)

> ⏳ 작성 전 양식이다. 증거는 **내 환경에서 직접 실행한 결과**만 붙이고, ✍️ 표시는 본인의 분석으로 쓴다.
> 다 채우면 GitHub Issue에도 같은 내용을 등록하고 이 안내를 지운다. Issue 링크: 

## 1. Description (현상 설명)

- 어떤 현상이 발생했는가: ✍️
- 언제, 어떤 조건에서 발생했는가: ✍️ (환경변수 값, 실행 후 경과 시간)

재현 방법:

```bash
MULTI_THREAD_ENABLE=true bash scripts/run_case.sh deadlock-before 300
MULTI_THREAD_ENABLE=false bash scripts/run_case.sh deadlock-after 300
```

## 2. Evidence & Logs (증거 자료)

### PID는 살아 있음

```text
$ ps -ef | grep agent
```

### CPU·메모리·스레드가 멈춰 있음 (snapshot-*.txt의 두 시점 비교)

```text
```

### 마지막 로그 (app.log)

찾을 단서: `WAITING`, `BLOCKED`

```text
```

### 누가 무엇을 가지고 무엇을 기다리는가

| 스레드 | 가지고 있는 자원 | 기다리는 자원 | 근거가 된 로그 |
| --- | --- | --- | --- |
| | | | |

## 3. Root Cause Analysis (원인 분석)

관련 원리:

- 교착상태는 네 조건이 모두 성립할 때 생긴다: 상호 배제, 점유 대기, 비선점, 순환 대기. 하나만 깨도 생기지 않는다.
- 느린 것과 멈춘 것을 구분한다. 느리면 CPU 시간이나 로그가 조금이라도 늘고, 교착이면 시간이 지나도 그대로다.
- `ps -L`의 WCHAN이 `futex`로 시작하면 락을 기다리며 잠든 상태다. 다만 정상적으로 일을 기다리는 스레드도 같은 모습이므로 로그의 순환 관계와 함께 봐야 한다.

✍️ 위 원리와 내 증거를 이어 원인을 설명한다. 추측한 부분은 추측이라고 적는다.

## 4. Workaround & Verification (조치 및 검증)

`MULTI_THREAD_ENABLE`을 바꿔 재현과 회피를 비교한다. 근본 해결책의 예는 모든 스레드가 같은 순서로 락을 잡는 것이다.

| 항목 | Before | After |
| --- | --- | --- |
| MULTI_THREAD_ENABLE | | |
| 로그가 멈춘 시각 | | |
| 300초 뒤 상태 | | |
| 마지막 로그 | | |

- ✍️ 비교 결과:
- ✍️ 근본적으로 해결하려면:
