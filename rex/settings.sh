#!/bin/bash
# Rex 的设置存在 macOS defaults（com.superlogical.rex），没有配置文件可链接。
# 这里记录稳定的偏好项，改完运行 ./rex/settings.sh 再重启 Rex 生效。
# 终端渲染（配色/键位等）Rex 直接读 ~/.config/ghostty/config，已由 ghostty/ 管理。
# 窗口位置、服务端状态、Sparkle 更新时间等运行时状态不记录。

D=com.superlogical.rex

defaults write $D Workspace.appearance -string dark
defaults write $D Workspace.interfaceStyle -string useTheme
defaults write $D Workspace.darkThemeID -string sonoran-dusk
defaults write $D Workspace.lightThemeID -string sunlit-parchment
defaults write $D Workspace.paneDensity -string comfortable
defaults write $D Workspace.inactivePaneFadeMode -string both
defaults write $D Workspace.sidebarPosition -string left
defaults write $D Workspace.tabStyle -string vertical
defaults write $D Workspace.tabsFillAvailableSpace -bool false
defaults write $D Workspace.tabIconColorMode -string always
defaults write $D Workspace.tabIconCount -int 3
defaults write $D Workspace.tabIconTintMode -string off
defaults write $D Workspace.shellIconTheme -string default
defaults write $D Workspace.terminalCursorStyle -string block
defaults write $D Workspace.terminalFontName -string "Maple Mono NF CN"
defaults write $D Workspace.terminalFontPointSize -int 16
defaults write $D Workspace.terminalFontSmoothing -int 0
