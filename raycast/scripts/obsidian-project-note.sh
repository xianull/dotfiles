#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 打开当前项目的 Obsidian 笔记
# @raycast.mode silent
# @raycast.icon 📓
# @raycast.packageName Obsidian
# @raycast.description Finder 最前面窗口在 ~/Projects/<项目>（或已归档的）里时，打开同名项目笔记；找不到就在 Obsidian 里搜这个名字

source "$(dirname "$0")/../lib.sh"
dir=${1:-$(finder_dir)} || exit 1  # 参数只给测试用；Raycast 不传参
dir=${dir%/}
case "$dir" in
  */Projects/*) rest=${dir#*/Projects/}; name=${rest%%/*} ;;  # ~/Projects/x/... 和 ~/Archived/Projects/x/... 都取 x
  *) name=$(basename "$dir") ;;
esac
for note in "Projects/$name.md" "Projects/Archived/$name.md"; do
  if [ -f "$VAULT_DIR/$note" ]; then
    open "obsidian://open?vault=$(urlquote "$VAULT")&file=$(urlquote "$note")"
    exit
  fi
done
open "obsidian://search?vault=$(urlquote "$VAULT")&query=$(urlquote "$name")"
echo "没有叫「${name}」的项目笔记，已在 Obsidian 里搜索"
