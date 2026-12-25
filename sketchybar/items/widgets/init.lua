-- 加载哪些小组件由方案决定（helpers/layout.lua），默认就是下面这份
-- 系统监控岛（CPU / GPU / 内存 / 温度 / 网速）和微信 QQ 只放主屏。
-- 专注组（番茄钟 + Obsidian 待办 + 共用胶囊）放最后：顺序决定右侧排布，focus_bracket 要在两者之后。
-- 番茄钟不能拿掉：Home 看板到点不自己结算，靠它的 tick 调 focus_ctl phase-complete 写日记。
for _, mod in ipairs(require("helpers.layout").list("widgets", {
  "items.widgets.battery",
  "items.widgets.volume",
  "items.widgets.cpu_temp",
  "items.widgets.cpu",
  "items.widgets.memory",
  "items.widgets.gpu",
  "items.widgets.wifi",
  "items.widgets.wechat_and_qq",
  "items.widgets.ai_usage",
  "items.widgets.pomodoro",
  "items.widgets.obsidian_todos",
  "items.widgets.focus_bracket",
})) do
  require(mod)
end

-- 监控岛只放主屏（1 号屏；写 "main" 会算成第 0 位，哪都不显示），副屏栏只留苹果 / 空间 / 前台应用 / 日期 / 电量
-- sketchybar 的组件正则是基础正则，不认 (a|b)：一个前缀一条
for _, p in ipairs({ "cpu", "gpu", "memory", "wifi", "sys_toggle", "wechat", "qq" }) do
  sbar.set("/^widgets\\." .. p .. "/", { display = 1 })
end
-- 专注组同样只放主屏。写全名：前缀会连弹窗里的行一起匹配到
for _, n in ipairs({
  "pomodoro.ring", "pomodoro", "pomodoro.time", "pomodoro.bracket",
  "obsidian_todos", "obsidian_todos.bracket", "focus.bracket", "focus.padding",
}) do
  sbar.set("widgets." .. n, { display = 1 })
end
