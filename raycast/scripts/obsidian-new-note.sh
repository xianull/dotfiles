#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 新建笔记
# @raycast.mode silent
# @raycast.icon 📝
# @raycast.packageName Obsidian
# @raycast.argument1 { "type": "text", "placeholder": "标题" }
# @raycast.argument2 { "type": "dropdown", "placeholder": "类型", "optional": true, "data": [{"title": "📔 Inbox", "value": "新建「📔Inbox」"}, {"title": "🌲 Evergreen", "value": "新建「🌲Evergreen」"}, {"title": "💎 Permanent", "value": "新建「💎Permanent」"}, {"title": "🗺 MOC", "value": "新建「🗺MOC」"}, {"title": "📔 Literature", "value": "新建「📔Literature」"}, {"title": "📔 Paper Inbox", "value": "新建「📔Paper Inbox」"}] }
# @raycast.description 用 QuickAdd 对应的「新建」（同一个模板和文件夹）建好并在 Obsidian 里打开；不选类型就是 Inbox

source "$(dirname "$0")/../lib.sh"
quickadd "${2:-新建「📔Inbox」}" "$1" || exit 1
open -a Obsidian
