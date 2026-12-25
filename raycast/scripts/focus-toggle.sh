#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 暂停 / 继续专注
# @raycast.mode silent
# @raycast.icon ⏯️
# @raycast.packageName 专注

source "$(dirname "$0")/../lib.sh"
st=$("$FOCUS_CTL" status 2>&1) || { echo "$st"; exit 1; }
case $st in
  *'"mode": "idle"'*) echo "现在没有在专注" ;;
  *'"is_running": true'*) out=$("$FOCUS_CTL" pause) && msg="⏸ 已暂停" ;;
  *) out=$("$FOCUS_CTL" resume) && msg="▶ 继续" ;;
esac
# 这一段其实已经到点：focus_ctl 直接结算了（输出里有 next）
[[ ${out-} == *'"next": '* ]] && msg="⏹ 这一段已经到点，已结算"
[ -n "${msg-}" ] && echo "$msg"
