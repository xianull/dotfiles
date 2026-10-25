-- Rex 配置，软链到 ~/.config/rex/init.lua；改完运行 `rex config reload`
-- 内置的 Cmd+Shift+P（命令面板）在 Rex Beta 里按了没反应，按键本身能到达 Rex，
-- 不是被别的软件拦截；点工具栏按钮和下面这个备用键都正常。
rex.bind("cmd+shift+o", "client.palette.toggle")
