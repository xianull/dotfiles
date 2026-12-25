#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 打开日记 / 周记 / 月记
# @raycast.mode silent
# @raycast.icon 📅
# @raycast.packageName Obsidian
# @raycast.argument1 { "type": "dropdown", "placeholder": "哪一篇", "optional": true, "data": [{"title": "今天的日记", "value": "day"}, {"title": "本周周记", "value": "week"}, {"title": "本月月记", "value": "month"}] }
# @raycast.description 已经有了就打开；还没建就用 QuickAdd 对应的模板新建

source "$(dirname "$0")/../lib.sh"
case ${1:-day} in
  week) note="Periodic/Week/$(date +%G-W%V).md"; choice="新建「📆Week」" ;;
  month) note="Periodic/Month/$(date +%Y-%m).md"; choice="新建「🗓Month」" ;;
  *) note="Periodic/Diary/$(date +%Y-%m-%d).md"; choice="新建「📅Day」" ;;
esac
if [ -f "$VAULT_DIR/$note" ]; then
  open "obsidian://open?vault=$(urlquote "$VAULT")&file=$(urlquote "$note")"
else
  quickadd "$choice" || exit 1
  open -a Obsidian
fi
