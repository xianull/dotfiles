#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 开始专注
# @raycast.mode silent
# @raycast.icon 🍅
# @raycast.packageName 专注
# @raycast.argument1 { "type": "text", "placeholder": "做什么", "optional": true }
# @raycast.argument2 { "type": "text", "placeholder": "分钟", "optional": true }
# @raycast.argument3 { "type": "dropdown", "placeholder": "模式", "optional": true, "data": [{"title": "番茄钟", "value": "pomodoro"}, {"title": "单次专注", "value": "task"}, {"title": "正念", "value": "mindfulness"}] }
# @raycast.description 和 SketchyBar 番茄钟同一个计时；结束时记进今天日记的 Focus Log。不填分钟用番茄钟设置的时长

source "$(dirname "$0")/../lib.sh"
mode=${3:-pomodoro}
args=(start --mode "$mode")
[ -n "$1" ] && args+=("--title=$1")  # 写成一个参数：标题以 - 开头也不会被当成选项
if [ -n "$2" ]; then
  # 10#：08、09 这种前导 0 不按八进制算
  [[ $2 =~ ^[0-9]+$ ]] && (( 10#$2 >= 1 && 10#$2 <= 180 )) || { echo "分钟填 1–180 的整数"; exit 1; }
  args+=(--duration $((10#$2 * 60)))
fi
out=$("$FOCUS_CTL" "${args[@]}" 2>&1) || { echo "$out"; exit 1; }
[[ $out =~ \"duration_sec\":\ ([0-9]+) ]] && min=$((BASH_REMATCH[1] / 60))
case $mode in pomodoro) name=番茄钟 ;; task) name=专注 ;; *) name=正念 ;; esac
echo "▶ ${name} ${min} 分钟${1:+：$1}"
