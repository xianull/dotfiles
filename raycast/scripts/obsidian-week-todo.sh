#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 本周 Todo
# @raycast.mode silent
# @raycast.icon 🗓️
# @raycast.packageName Obsidian
# @raycast.argument1 { "type": "text", "placeholder": "任务" }
# @raycast.description 加到本周周记的 Week's Todo（调用 QuickAdd「✅ 本周 Todo」，Obsidian 要开着）

source "$(dirname "$0")/../lib.sh"
quickadd "✅ 本周 Todo" "$1" || exit 1
echo "🗓️ 已记下"
