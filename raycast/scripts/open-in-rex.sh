#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title 在 Rex 中打开当前文件夹
# @raycast.mode silent
# @raycast.icon 📂
# @raycast.packageName Finder
# @raycast.description 用 Rex 打开最前面 Finder 窗口所在的文件夹（没有窗口时用桌面）

source "$(dirname "$0")/../lib.sh"
dir=$(finder_dir) || exit 1
open -a "Rex Beta" "$dir"
