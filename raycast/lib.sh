# Raycast 脚本共用的函数，scripts/ 里的脚本 source 这个文件（本文件不在 scripts/ 里，Raycast 不会把它当命令）
OBSIDIAN=/Applications/Obsidian.app/Contents/MacOS/obsidian
VAULT=元亨利贞
VAULT_DIR="$HOME/obsidian/$VAULT"

urlquote() { /usr/bin/python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$1"; }

# Finder 最前面窗口所在的文件夹（没有窗口时用桌面）。由 Raycast 发 Apple 事件，它已有「控制访达」权限
finder_dir() {
  osascript <<'APPLESCRIPT'
tell application "Finder"
	try
		return POSIX path of (target of front Finder window as alias)
	on error
		return POSIX path of (path to desktop folder)
	end try
end tell
APPLESCRIPT
}

# Obsidian 没开就在后台启动，等命令行能连上再返回（最多约 15 秒）
obsidian_up() {
  pgrep -xq Obsidian && return 0
  open -g -a Obsidian
  for _ in $(seq 60); do
    case "$("$OBSIDIAN" eval code=1 2>/dev/null)" in "=>"*) return 0 ;; esac
    sleep 0.25
  done
  echo "Obsidian 没有启动起来"; return 1
}

# quickadd CHOICE [VALUE]：运行 QuickAdd 的 choice，VALUE 填进 {{VALUE}} / {{NAME}}。
# 参数先百分号编码再在 JS 里解开，避免引号、反斜杠被 CLI 或 JS 解析坏
quickadd() {
  local js out
  obsidian_up || return 1
  js="app.plugins.plugins.quickadd.api.executeChoice(decodeURIComponent(\"$(urlquote "$1")\"), {value: decodeURIComponent(\"$(urlquote "${2-}")\")})"
  out=$("$OBSIDIAN" eval code="$js" 2>&1)
  case "$out" in ""|"=>"*) ;; *) echo "$out"; return 1 ;; esac  # 正常时没输出或是 => …；其余（Error、没开 Obsidian 等）算失败
}

# 专注计时：和 SketchyBar 番茄钟、Home 共用 focus_ctl（状态机、写 Focus Log 都在那边）
FOCUS_CTL="$HOME/dotfiles/sketchybar/helpers/focus_ctl.sh"
