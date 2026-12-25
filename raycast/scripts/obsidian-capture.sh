#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Capture
# @raycast.mode silent
# @raycast.icon ⚡
# @raycast.packageName Obsidian
# @raycast.argument1 { "type": "text", "placeholder": "记点什么" }
# @raycast.description 记到今天日记的 Daily logs（调用 QuickAdd「⚡ Capture」，Obsidian 要开着）

source "$(dirname "$0")/../lib.sh"
quickadd "⚡ Capture" "$1" || exit 1
echo "⚡ 已记下"
