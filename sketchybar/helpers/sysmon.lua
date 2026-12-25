-- 硬件监控（cpu / gpu / 内存 / 温度 / 网速）共用的样式，和 AI 用量仪表同一套语言：
-- 平时全用主题前景色（曲线淡一点、数字实色），只有高负载才变橙 / 红。
-- 之前 cpu / gpu / memory 是三份复制粘贴的代码，样式改一次要改三遍，现在收在这里。
local colors = require("colors")
local settings = require("settings")

local M = {}

local LINE = colors.with_alpha(colors.white, 0.6) -- 平时的曲线色

-- value 到 orange 变橙、到 red 变红；返回 数字色, 曲线色
function M.tint(value, orange, red)
  if value >= red then
    return colors.red, colors.red
  elseif value >= orange then
    return colors.orange, colors.orange
  end
  return colors.white, LINE
end

-- 只有 CPU 画曲线（extra.curve）：三条并排太占地方，内存变化又慢，看数字就够
local curves = {}

-- cpu / gpu / memory 共用：：图标 + 曲线 + 数字，三者同一行、垂直居中（和温度、音量的数字在一条线上）
function M.graph(name, icon, extra)
  local props = {
    position = "right",
    graph = { color = LINE, fill_color = colors.with_alpha(colors.white, 0.1), line_width = 1.0 },
    -- 数字在曲线右边、不再叠在上面，所以曲线可以做高一点
    background = { height = 12, color = { alpha = 0 }, border_color = { alpha = 0 }, drawing = true },
    icon = { string = icon, color = colors.grey, font = extra and extra.icon_font or { size = 14.0 } },
    label = {
      string = "--%",
      font = { family = settings.font.numbers, size = 12.0 },
      align = "right",
      padding_left = 4,
      padding_right = 0,
      width = 33, -- 定宽右对齐：数字位数变化时整组不抖；够放 "100%"
    },
    padding_right = settings.paddings + 6,
  }
  for k, v in pairs(extra or {}) do
    if k ~= "icon_font" and k ~= "curve" then
      props[k] = v
    end
  end
  if extra and extra.curve then
    curves[name] = true
    return sbar.add("graph", name, 42, props)
  end
  props.graph, props.background = nil, nil
  return sbar.add("item", name, props)
end

function M.show(item, value, orange, red)
  local text, line = M.tint(value, orange, red)
  if curves[item.name] then
    item:push({ value / 100. })
    item:set({ graph = { color = line, fill_color = colors.with_alpha(line, 0.12) } })
  end
  item:set({
    label = { string = string.format("%d%%", math.floor(value + 0.5)), color = text },
  })
end

function M.idle(item)
  if curves[item.name] then item:set({ graph = { color = colors.grey } }) end
  item:set({ label = { string = "--%", color = colors.grey } })
end

-- 岛上的数据都来自一个 C provider（event_providers/sys_load）：每 2s 读一次 cpu / 内存 / gpu / 温度 / 网速，
-- 只发一个 sys_update。每个组件都订阅（sketchybar 只给显示着的组件发：栏隐藏时整岛不跑，收起时还有内存在收），
-- 同一拍只处理第一次，把各组件的 set / push 打成一条消息，岛每拍只重画一次。
local watchers = {}
local last_seq
local function on_update(env)
  if env.seq == last_seq then
    return
  end
  last_seq = env.seq
  sbar.begin_config()
  for _, f in ipairs(watchers) do
    f(env)
  end
  sbar.end_config()
end

function M.watch(item, fn)
  if #watchers == 0 then
    -- 旧的 cpu_load / network_load 也一起杀掉：重启后 launchd 名下还挂着上一轮的
    sbar.exec("killall sys_load cpu_load network_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/sys_load/bin/sys_load sys_update 2.0 en0")
    sbar.add("event", "sys_update")
  end
  watchers[#watchers + 1] = fn
  item:subscribe("sys_update", on_update)
end

return M
