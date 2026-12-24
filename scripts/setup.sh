#!/usr/bin/env bash
# agent-leak-app이 요구하는 폴더와 키 파일을 만든다. 일반 계정으로 실행한다.
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=scripts/config.sh
. scripts/config.sh
[ "$(id -u)" -ne 0 ] || die "root가 아닌 일반 계정으로 실행하세요."
mkdir -p "$AGENT_UPLOAD_DIR" "$AGENT_KEY_PATH" "$AGENT_LOG_DIR"
if [ ! -s "$AGENT_KEY_PATH/secret.key" ]; then
    read -rsp "미션에 적힌 실습용 키 한 줄을 입력하세요(화면에 보이지 않음): " key; echo
    [ -n "$key" ] || die "키가 비어 있습니다."
    (umask 077; printf '%s\n' "$key" > "$AGENT_KEY_PATH/secret.key")
fi
[ -f "$APP" ] || die "$APP 가 없습니다. 미션 페이지에서 agent-app-leak.zip을 받아 저장소 루트에 풀고, 이름이 다르면 APP=./파일이름 을 붙이세요."
chmod u+x "$APP"
echo "준비 완료: $AGENT_HOME"
