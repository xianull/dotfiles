#!/bin/bash
# 勿扰开关串行化：pomodoro.lua 只把想要的状态（1 开 / 0 关）交给这里。
# 同一时间只有一个 shortcuts 在跑；跑的过程中状态又变了（快速暂停又继续），跑完再按最新的来一次，
# 不会因为两次并发、后发先至，停在相反的状态。
DIR="${TMPDIR:-/tmp}"
WANT="$DIR/sbar_dnd_want"
LOCK="$DIR/sbar_dnd.lock"
echo "$1" > "$WANT"
while :; do
  # 锁超过 1 分钟还在：上一次被杀掉了，清掉（shortcuts 一次约 1 秒）
  [ -n "$(find "$LOCK" -maxdepth 0 -mmin +1 2>/dev/null)" ] && rmdir "$LOCK" 2>/dev/null
  mkdir "$LOCK" 2>/dev/null || exit 0  # 已经有一个在跑：它跑完会接着处理最新的状态
  want=$(cat "$WANT")
  if [ "$want" = 1 ]; then shortcuts run "DND On"; else shortcuts run "DND Off"; fi
  rmdir "$LOCK"
  [ "$(cat "$WANT")" = "$want" ] && exit 0
done
