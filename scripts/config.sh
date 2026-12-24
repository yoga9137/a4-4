# shellcheck shell=bash disable=SC2034
# 실행 환경. 값을 바꾸려면 앞에 붙인다. 예: MEMORY_LIMIT=512 bash scripts/run_case.sh oom-after
APP=${APP:-./agent-leak-app}               # 제공된 실행 파일의 경로
APP_NAME=$(basename "$APP")
export AGENT_HOME=${AGENT_HOME:-$HOME/agent-leak}
export AGENT_PORT=15034
export AGENT_UPLOAD_DIR=$AGENT_HOME/upload_files
export AGENT_KEY_PATH=$AGENT_HOME/api_keys
export AGENT_LOG_DIR=${AGENT_LOG_DIR:-$AGENT_HOME/logs}
export MEMORY_LIMIT=${MEMORY_LIMIT:-256}
export CPU_MAX_OCCUPY=${CPU_MAX_OCCUPY:-50}
export MULTI_THREAD_ENABLE=${MULTI_THREAD_ENABLE:-false}
EVIDENCE_DIR=evidence
die() { echo "[오류] $*" >&2; exit 1; }
