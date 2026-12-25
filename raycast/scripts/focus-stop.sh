#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 结束专注
# @raycast.mode silent
# @raycast.icon ⏹️
# @raycast.packageName 专注
# @raycast.description 结束并把这段时间记进今天日记的 Focus Log（不到 15 秒不记）

source "$(dirname "$0")/../lib.sh"
out=$("$FOCUS_CTL" stop 2>&1) || { echo "$out"; exit 1; }
# 记了几分钟以 entry.min 为准（和日记里一致）；没 entry：要么本来没在做 / 在休息（work_sec 0），要么不到 15 秒
if [[ $out =~ \"min\":\ ([0-9]+) ]]; then echo "⏹ 已结束，记了 ${BASH_REMATCH[1]} 分钟"
elif [[ $out == *'"work_sec": 0,'* ]]; then echo "⏹ 已结束（没有要记的时间）"
else echo "⏹ 已结束（不到 15 秒，没记）"; fi
