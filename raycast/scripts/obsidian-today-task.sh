#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 今日任务
# @raycast.mode silent
# @raycast.icon ✅
# @raycast.packageName Obsidian
# @raycast.argument1 { "type": "text", "placeholder": "任务" }
# @raycast.description 加到今天日记的 Todo（调用 QuickAdd「✅ 今日任务」，Obsidian 要开着）

source "$(dirname "$0")/../lib.sh"
quickadd "✅ 今日任务" "$1" || exit 1
echo "✅ 已记下"
