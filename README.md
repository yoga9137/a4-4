# 🚀 컴퓨터가 갑자기 느려지거나 멈췄을 때 원인 찾아 고치기

## 🗂️ 미션 소개

메모리 누수, CPU 과점유, 교착상태를 일으키는 프로그램을 실행하고, 관제 기록과 로그를 근거로 원인을 분석해 GitHub Issue 형식의 리포트를 쓴다.

## 📌 진행 상태

증거를 모으는 도구와 리포트 양식이 준비되어 있다. 도구는 가짜 앱으로 시험했고, **제공된 `agent-leak-app`은 아직 실행하지 않았다.** 분석 결과는 실제 증거가 있어야 쓸 수 있으므로 비워 두었다.

- [ ] 미션 페이지에서 `agent-app-leak.zip` 받기 (저장소에는 올리지 않음)
- [ ] 장애 3종을 조치 전후로 각각 실행
- [ ] `docs/reports/`의 리포트 3건 작성 후 GitHub Issue로 등록

## 🗂️ 실행 방법

리눅스의 일반 계정에서 실행한다. 격리된 환경(가상 머신, 컨테이너)을 권한다. 압축을 저장소 루트에 풀고, 실행 파일 이름이 다르면 모든 명령 앞에 `APP=./파일이름`을 붙인다.

```bash
bash scripts/setup.sh                                          # 폴더와 키 파일 준비

MEMORY_LIMIT=128 bash scripts/run_case.sh oom-before           # 메모리 누수
MEMORY_LIMIT=512 bash scripts/run_case.sh oom-after

CPU_MAX_OCCUPY=20 bash scripts/run_case.sh cpu-before          # CPU 과점유
CPU_MAX_OCCUPY=90 bash scripts/run_case.sh cpu-after

MULTI_THREAD_ENABLE=true  bash scripts/run_case.sh deadlock-before 300   # 교착상태
MULTI_THREAD_ENABLE=false bash scripts/run_case.sh deadlock-after 300

python3 scripts/plot.py evidence/oom-before/monitor.csv rss_mb # 텍스트 그래프
```

위 값은 시작점이다. 원하는 장애가 먼저 나타나지 않으면 로그를 보고 조정한다. 예를 들어 CPU를 볼 때 메모리 종료가 먼저 일어나면 `MEMORY_LIMIT=512`를 함께 준다.

## 🗂️ 모이는 증거

`evidence/<이름>/`에 저장된다.

| 파일 | 내용 |
| --- | --- |
| `summary.txt` | 설정값, 생존 시간, 종료 코드와 신호, 최대 CPU·메모리 |
| `app.log` | 프로그램 실행 로그 원문 |
| `monitor.csv` | 1초 간격의 CPU, 물리 메모리, 스레드 수, 상태 |
| `snapshot-*.txt` | 5초 간격으로 두 번 찍은 `ps`, `ps -L`, `top -H` |

## 🗂️ 폴더 구조

```text
a4-4
├── docs/reports/
│   ├── 01-oom.md                  # 산출물
│   ├── 02-cpu.md                  # 산출물
│   ├── 03-deadlock.md             # 산출물
│   └── 04-scheduling-bonus.md     # 보너스
└── scripts/
    ├── setup.sh
    ├── run_case.sh                # 한 번 실행하고 증거를 모음
    ├── monitor.sh                 # 프로세스와 자손의 자원 측정
    ├── snapshot.sh                # 멈춘 프로세스의 상태 기록
    └── plot.py
```

## 🗂️ 평가 때 설명할 내용

**Q. 메모리 누수는 시스템에 어떤 영향을 주는가?**

다 쓴 메모리를 놓지 않아 사용량이 계속 오른다. 여유가 줄면 다른 프로그램까지 느려지고, 결국 커널이나 앱의 보호 장치가 프로세스를 끝낸다.

**Q. 앱이 스스로 끝난 것과 커널이 끝낸 것을 어떻게 구분하는가?**

앱의 정책이라면 실행 로그에 한도와 이유가 남는다. 커널의 OOM Killer라면 앱 로그가 갑자기 끊기고 `dmesg`에 기록이 남는다.

**Q. 한 프로세스의 CPU 과점유가 왜 전체를 느리게 하는가?**

코어 수는 정해져 있어 실행할 일이 많으면 줄을 서야 한다. 한 프로세스가 오래 차지할수록 나머지의 대기 시간이 길어진다.

**Q. 교착상태를 어떻게 진단하는가?**

PID가 있고(종료 아님), CPU 시간과 로그가 두 시점에서 그대로이며(느린 것이 아님), 마지막 로그에서 스레드들이 서로 가진 자원을 기다리는 순환이 보이면 교착상태로 판단한다.

**Q. 조치 후에도 끝난 것이 아닌 이유는?**

환경변수 조정은 종료를 늦추거나 상황을 피할 뿐이다. 근본 해결은 필요 없는 데이터를 해제하고, 락을 모든 스레드가 같은 순서로 잡도록 코드를 고치는 것이다.

## 🗂️ AI 활용

증거 수집 도구와 리포트 양식을 AI(Claude)로 작성했다. 분석 내용은 포함하지 않았다. 제출 전에 직접 실행하고 이해한 내용으로 고친다.
