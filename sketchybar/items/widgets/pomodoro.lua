local icons = require("icons")
local colors = require("colors")
local settings = require("settings")
local popup = require("helpers.popup")

local M = {}

-- Pomodoro settings (defaults; overridden by shared vault config)
local work_duration = 25 * 60
local break_duration = 5 * 60
local long_break_duration = 15 * 60
local SESSIONS_PER_LONG_BREAK = 4

-- 状态只有一份：vault 里的 focus-state.json，由 focus_ctl.py 维护（Home 和这里共用）
-- Pure Lua resolver — never io.popen during load (pclose blocks sketchybarrc)
local vault_res = require("helpers.obsidian_vault")
local VAULT = vault_res.path()
-- SketchyBar exec 会把中文路径拆坏；走纯 ASCII 包装脚本
local FOCUS_WRAP = (os.getenv("HOME") or "") .. "/.config/sketchybar/helpers/focus_ctl.sh"
local FOCUS_STATE = VAULT .. "/Settings/cache/focus-state.json"
-- 与 focus_ctl / Home 看板共用：工作时长、休息时长
local CONFIG_FILE = VAULT .. "/Settings/cache/pomodoro-config.json"

local function focus_ctl_cmd(args)
  return string.format(
    "export PATH=\"/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH\"; %q %s 2>/dev/null",
    FOCUS_WRAP,
    args
  )
end

local function load_config()
  local f = io.open(CONFIG_FILE, "r")
  if not f then return end
  local raw = f:read("*a")
  f:close()
  if not raw or raw == "" then return end
  local w = tonumber(raw:match('"work_sec"%s*:%s*(%d+)'))
  local b = tonumber(raw:match('"break_sec"%s*:%s*(%d+)'))
  local lb = tonumber(raw:match('"long_break_sec"%s*:%s*(%d+)'))
  local s = tonumber(raw:match('"sessions_per_long_break"%s*:%s*(%d+)'))
  if w and w >= 60 then work_duration = w end
  if b and b >= 60 then break_duration = b end
  if lb and lb >= 60 then long_break_duration = lb end
  if s and s >= 1 then SESSIONS_PER_LONG_BREAK = s end
end

local function save_config()
  os.execute(string.format("mkdir -p %q", VAULT .. "/Settings/cache"))
  local f = io.open(CONFIG_FILE, "w")
  if not f then return end
  f:write(string.format(
    '{\n  "v": 1,\n  "work_sec": %d,\n  "break_sec": %d,\n  "long_break_sec": %d,\n  "sessions_per_long_break": %d,\n  "updated_at": %d\n}\n',
    work_duration,
    break_duration,
    long_break_duration,
    SESSIONS_PER_LONG_BREAK,
    os.time()
  ))
  f:close()
end

-- 启动时读共享配置（SketchyBar 弹窗改的时长在这里持久化）
load_config()

-- State
local state = {
  is_running = false,
  is_break = false,
  is_long_break = false,
  remaining_seconds = work_duration,
  total_seconds = work_duration,
  completed_sessions = 0,
  dnd_enabled = false,  -- Track DND state
  -- 运行中这一段的结束时刻（unix 秒）。和 Home / focus_ctl 同一把尺子：tick 每秒按它重算剩余，
  -- 不再自减——自减会累积漂移，合盖睡眠醒来也只减了 1 秒，和 Home 对不上，日记时长也跟着偏长。
  phase_end = nil,
  completing = false,   -- phase-complete / stop 正在跑，别重复触发
  -- shared focus fields
  mode = "idle",          -- idle | task | mindfulness | pomodoro
  label = nil,
  task_path = nil,
  task_title = nil,
}

-- Toggle Do Not Disturb mode via Shortcuts。交给 dnd_sync.sh 串行执行：
-- 快速暂停又继续时两次 shortcuts 并发、后发先至，会停在相反的状态
local DND_SYNC = os.getenv("HOME") .. "/dotfiles/sketchybar/helpers/dnd_sync.sh"
local function set_dnd(enabled)
  if state.dnd_enabled == enabled then return end
  -- 先记下再跑：等回调再记的话，同一事件里连着两次调用都会去跑 shortcuts（一次将近一秒）
  state.dnd_enabled = enabled
  sbar.exec(string.format("%q %d >/dev/null 2>&1 &", DND_SYNC, enabled and 1 or 0))
end

-- Format time as MM:SS
local function format_time(seconds)
  local mins = math.floor(seconds / 60)
  local secs = seconds % 60
  return string.format("%02d:%02d", mins, secs)
end

-- sbar.exec JSON-decodes focus_ctl output into a table. Never call :match
-- on that payload — a nil/table :match used to tight-loop the lua runtime
-- and fill sketchybar.out.log (gigabytes).
local function apply_focus_fields(mode, running, is_break, is_long, rem, total, phase_end, label, task_title, task_path, completed)
  mode = mode or "idle"
  if mode == "idle" then
    state.mode = "idle"
    state.is_running = false
    state.is_break = false
    state.is_long_break = false
    state.label = nil
    state.task_path = nil
    state.task_title = nil
    state.remaining_seconds = work_duration
    state.total_seconds = work_duration
    state.phase_end = nil
    return true
  end

  state.mode = mode
  state.is_running = not not running
  state.is_break = not not is_break
  state.is_long_break = not not is_long
  if phase_end and running then
    local r = phase_end - os.time()
    state.remaining_seconds = r > 0 and r or 0
  elseif rem then
    state.remaining_seconds = math.max(0, rem)
  end
  if total and total > 0 then
    state.total_seconds = total
  end
  if completed then state.completed_sessions = completed end
  state.label = label
  state.task_title = task_title or label
  state.task_path = task_path
  state.phase_end = state.is_running and (phase_end or (os.time() + state.remaining_seconds)) or nil
  return true
end

local function apply_focus_json(raw)
  if type(raw) == "table" then
    local t = type(raw.state) == "table" and raw.state or raw
    local task = type(t.task) == "table" and t.task or {}
    return apply_focus_fields(
      t.mode,
      t.is_running == true,
      t.is_break == true,
      t.is_long_break == true,
      tonumber(t.remaining_sec),
      tonumber(t.total_sec) or tonumber(t.duration_sec),
      tonumber(t.phase_end),
      t.label,
      task.title or t.title,
      task.path,
      tonumber(t.completed_sessions)
    )
  end
  if type(raw) ~= "string" or raw == "" then return false end
  -- Prefer nested "state":{...} when present (phase-complete / stop wrappers)
  local payload = raw:match('"state"%s*:%s*(%b{})') or raw

  local task_blob = payload:match('"task"%s*:%s*(%b{})') or ""
  return apply_focus_fields(
    payload:match('"mode"%s*:%s*"(.-)"') or "idle",
    payload:match('"is_running"%s*:%s*true') ~= nil,
    payload:match('"is_break"%s*:%s*true') ~= nil,
    payload:match('"is_long_break"%s*:%s*true') ~= nil,
    tonumber(payload:match('"remaining_sec"%s*:%s*(%-?%d+)')),
    tonumber(payload:match('"total_sec"%s*:%s*(%-?%d+)'))
      or tonumber(payload:match('"duration_sec"%s*:%s*(%-?%d+)')),
    tonumber(payload:match('"phase_end"%s*:%s*(%d+)')),
    payload:match('"label"%s*:%s*"(.-)"'),
    task_blob:match('"title"%s*:%s*"(.-)"') or payload:match('"title"%s*:%s*"(.-)"'),
    task_blob:match('"path"%s*:%s*"(.-)"'),
    tonumber(payload:match('"completed_sessions"%s*:%s*(%d+)'))
  )
end

-- Read vault focus-state.json directly (sketchybar env may lack python3 on PATH)
local function pull_focus_state(cb)
  local f = io.open(FOCUS_STATE, "r")
  local ok = false
  if f then
    local raw = f:read("*a")
    f:close()
    ok = apply_focus_json(raw or "")
  end
  if cb then cb(ok) end
  return ok
end

-- ============================================================================
-- Layout (position=right → add order is reverse of visual L→R):
--   visual:  [ ring | label | MM:SS ]
--   add:     time, then label/main, then ring
-- Progress bars removed — circular ring image instead.
local RING_SCRIPT = os.getenv("HOME") .. "/dotfiles/sketchybar/helpers/focus_ring.py"
-- focus_ring.py 出 44px 图，0.5 倍 = 22pt，Retina 上 1:1 不糊（原来 28px 放大到 22pt 是糊的）
local RING_SCALE = 0.5
local last_ring = ""
local last_freq = 1  -- time item 创建时的 update_freq
local last_color, last_tag, time_shown
-- 方案可选：空闲时不显示 25:00，只留圆环（zen 开）
local hide_idle_time = (settings.pomodoro or {}).hide_idle_time

-- Time label (rightmost) — wide enough for "MM:SS" with Maple Mono CN
M.time = sbar.add("item", "widgets.pomodoro.time", {
  position = "right",
  padding_left = 0,
  padding_right = 4, -- 空闲时数字隐藏、圆环在最右；4 让两种状态离胶囊右缘都是 11
  icon = { drawing = false },
  label = {
    string = format_time(work_duration),
    font = { family = settings.font.numbers, size = 12.0 },
    color = colors.grey,
    width = 48,
    align = "right",
    padding_left = 4,
    padding_right = 7,
  },
  update_freq = 1,
  -- bar 被 shift+alt+space 藏起来时也要走秒：默认 when_shown 会停 routine，到点没人结算，
  -- 不提醒、不进休息，等 bar 再出来才结，日记时长还会把藏着的时间算进去
  updates = "on",
})

-- Mode chip (Mind / Break only — task title lives in todos popup)
M.pomodoro = sbar.add("item", "widgets.pomodoro", {
  position = "right",
  padding_left = 0,
  padding_right = 2,
  icon = { drawing = false },
  label = {
    string = "",
    drawing = false,
    font = { family = settings.font.text, size = 10.5 },
    color = colors.grey,
    padding_left = 0,
    padding_right = 2,
    max_chars = 6,
  },
})

-- Circular progress ring (balanced size: not huge, not tiny)
M.ring = sbar.add("item", "widgets.pomodoro.ring", {
  position = "right",
  width = 26,
  padding_left = 8,
  padding_right = 2,
  icon = { drawing = false },
  label = { drawing = false },
  background = {
    color = colors.transparent,
    height = 24,
  },
})

-- Popup host (visual capsule is unified in focus_bracket.lua with todos)
M.bracket = sbar.add("bracket", "widgets.pomodoro.bracket", {
  M.ring.name,
  M.pomodoro.name,
  M.time.name,
}, {
  background = { drawing = false },
  popup = { align = "center", height = popup.GAP },
})
popup.gap(M.bracket.name)

-- 色板跟主题走（gruvbox / wallpaper 等）：工作蓝 · 末段橙红 · 休息绿 · 长休青 · 暂停/空闲灰。
-- 圆环和文字同一个颜色（原来圆环写死系统蓝，换主题后和数字不是一个蓝）
local function phase_color(progress)
  if not state.is_running then return colors.grey end
  if state.is_break then return state.is_long_break and colors.cyan or colors.green end
  if state.mode == "mindfulness" then return colors.blue end
  -- 剩余越少越偏红（分阶，避免一秒跳色）
  if progress < 0.12 then return colors.red end
  if progress < 0.28 then return colors.orange end
  return colors.blue
end

-- 每个 (进度 2% 一档, 颜色) 只渲染一次，存在 /tmp 里复用：之后整段番茄都不再起 python，
-- 也不会边写同一个 PNG 边被 bar 读到半张
local function update_ring(percent, color)
  local pct = math.min(100, math.floor(percent / 2 + 0.5) * 2)
  local hex = string.format("%06X", color % 0x1000000)
  local png = string.format("/tmp/sbar_ring_%d_%s.png", pct, hex)
  if png == last_ring then return end
  last_ring = png
  local function show()
    M.ring:set({ background = { image = { string = png, scale = RING_SCALE } } })
  end
  local f = io.open(png, "r")
  if f then
    f:close()
    return show()
  end
  sbar.exec(string.format(
    [[export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"; python3 %q %d %s %q 2>/dev/null]],
    RING_SCRIPT, pct, hex, png
  ), show)
end

local function update_display()
  local total = state.total_seconds > 0 and state.total_seconds or work_duration
  local progress = math.max(0, math.min(1, state.remaining_seconds / total))
  local color = phase_color(progress)
  update_ring((1 - progress) * 100, color) -- ring fill = elapsed portion

  -- Only mode chip on the bar (no task title — see todos right-click popup); ‖ = paused
  local tag = state.is_break and "休"
    or state.mode == "mindfulness" and "念"
    or (not state.is_running and state.mode ~= "idle") and "‖"
    or ""
  local show_time = not (hide_idle_time and state.mode == "idle")
  local text = format_time(math.max(0, state.remaining_seconds))

  if color == last_color and tag == last_tag and show_time == time_shown then
    -- 平时每秒只改数字
    M.time:set({ label = { string = text } })
  else
    -- 换阶段 / 变色 / 显隐时才动画：颜色渐变，从隐藏出现时淡入
    if show_time and not time_shown then
      M.time:set({ label = { drawing = true, string = text, color = colors.with_alpha(color, 0) } })
    end
    sbar.animate("tanh", 10, function()
      M.pomodoro:set({ label = { string = tag, drawing = tag ~= "", color = color } })
      M.time:set({ label = { string = text, color = color, drawing = show_time } })
    end)
    last_color, last_tag, time_shown = color, tag, show_time
  end

  -- 只有在走秒时才每秒唤醒一次 Lua；空闲 / 暂停时不轮询
  local freq = state.is_running and 1 or 0
  if freq ~= last_freq then
    last_freq = freq
    M.time:set({ update_freq = freq })
  end
end

local function sync_dnd()
  set_dnd(state.is_running and not state.is_break)
end

-- 唯一的状态机在 focus_ctl.py：这里只发命令、显示结果。它写完 focus-state.json 会自己
-- trigger focus_sync，所以 Home 和这里不用互相通知；从这里开的番茄钟 Home 也看得到、会记进日记。
local function ctl(args, after)
  if state.completing then return end
  state.completing = true
  sbar.exec(focus_ctl_cmd(args), function(out)
    state.completing = false
    if not apply_focus_json(out) then pull_focus_state() end
    sync_dnd()
    update_display()
    if after then after(out) end
  end)
end

local function notify_phase()
  local title, msg = "番茄钟", "休息结束，继续专注"
  if state.mode == "idle" then
    title, msg = "专注", "本次专注已完成"
  elseif state.is_long_break then
    msg = "长休息时间到，好好歇会儿"
  elseif state.is_break then
    msg = "休息一下"
  end
  sbar.exec(string.format(
    [[osascript -e 'display notification "%s" with title "%s" sound name "Glass"']],
    msg,
    title
  ))
end

-- 每秒按 phase_end 重算剩余（不自减，不漂移，睡眠醒来也对）。到点交给 focus_ctl 结算：
-- 任务 / 正念 → 写日记并空闲；番茄 → 休息 / 下一段工作。
local function tick()
  if not state.is_running or state.completing then return end
  if state.phase_end then
    state.remaining_seconds = math.max(0, state.phase_end - os.time())
  else
    state.remaining_seconds = math.max(0, state.remaining_seconds - 1)
  end
  if state.remaining_seconds <= 0 then
    -- --if-due：Obsidian 的 xianull-home 也会兜底结算（bar 没在跑时），谁先到谁结；后到的拿回 noop，不再提醒一遍
    ctl("phase-complete --if-due", function(out)
      if not (type(out) == "table" and out.next == "noop") then notify_phase() end
    end)
  end
  update_display()
end

M.time:subscribe({ "routine", "system_woke" }, tick)

sbar.add("event", "focus_sync")
local function on_focus_sync()
  pull_focus_state()
  sync_dnd()
  update_display()
end
-- 只挂在一个 item 上：原来 time 和 pomodoro 都订，每次同步读两遍文件、DND 跑两遍
M.time:subscribe("focus_sync", on_focus_sync)

-- Popup items
local popup_width = 150

-- Status row
M.status = sbar.add("item", "widgets.pomodoro.status", {
  position = "popup." .. M.bracket.name,
  background = popup.ROW,
  icon = {
    string = icons.pomodoro.paused,
    color = colors.grey,
    font = { size = 14.0 },
    padding_left = popup.INSET,
    padding_right = 0,
  },
  label = {
    string = "空闲",
    font = { family = settings.font.text, size = 13.0 },
    color = colors.grey,
    padding_left = 4,
    padding_right = 8,
  },
  width = popup_width,
})

popup.divider(M.bracket.name, popup_width)
sbar.add("item", {
  position = "popup." .. M.bracket.name,
  background = popup.ROW,
  icon = { drawing = false },
  label = { string = "专注时长", color = colors.grey, font = { size = 11.0 }, padding_left = popup.INSET },
  width = popup_width,
})

-- Work duration options（选中态跟 shared config 对齐）
local work_times = { 15, 25, 30, 45, 60 }
for _, mins in ipairs(work_times) do
  local is_selected = (mins * 60 == work_duration)
  local item = sbar.add("item", "widgets.pomodoro.work." .. mins, {
    position = "popup." .. M.bracket.name,
    background = popup.ROW,
    icon = {
      string = is_selected and "●" or "○",
      color = colors.blue,
      font = { size = 9.0 },
      padding_left = popup.INSET,
      padding_right = 0,
    },
    label = {
      string = mins .. " 分钟",
      font = { size = 13.0 },
      color = is_selected and colors.white or colors.grey,
      padding_left = 4,
    },
    width = popup_width,
  })
  item:subscribe("mouse.clicked", function()
    work_duration = mins * 60
    save_config()
    if not state.is_running and not state.is_break then
      state.remaining_seconds = work_duration
      state.total_seconds = work_duration
    end
    for _, m in ipairs(work_times) do
      sbar.set("widgets.pomodoro.work." .. m, {
        icon = { string = m == mins and "●" or "○" },
        label = { color = m == mins and colors.white or colors.grey },
      })
    end
    update_display()
    M.bracket:set({ popup = { drawing = false } })
  end)
end

popup.divider(M.bracket.name, popup_width)
sbar.add("item", {
  position = "popup." .. M.bracket.name,
  background = popup.ROW,
  icon = { drawing = false },
  label = { string = "休息时长", color = colors.grey, font = { size = 11.0 }, padding_left = popup.INSET },
  width = popup_width,
})

-- Break duration options
local break_times = { 5, 10, 15, 20 }
for _, mins in ipairs(break_times) do
  local is_selected = (mins * 60 == break_duration)
  local item = sbar.add("item", "widgets.pomodoro.break." .. mins, {
    position = "popup." .. M.bracket.name,
    background = popup.ROW,
    icon = {
      string = is_selected and "●" or "○",
      color = colors.green,
      font = { size = 9.0 },
      padding_left = popup.INSET,
      padding_right = 0,
    },
    label = {
      string = mins .. " 分钟",
      font = { size = 13.0 },
      color = is_selected and colors.white or colors.grey,
      padding_left = 4,
    },
    width = popup_width,
  })
  item:subscribe("mouse.clicked", function()
    break_duration = mins * 60
    save_config()
    if not state.is_running and state.is_break then
      state.remaining_seconds = break_duration
      state.total_seconds = break_duration
    end
    for _, m in ipairs(break_times) do
      sbar.set("widgets.pomodoro.break." .. m, {
        icon = { string = m == mins and "●" or "○" },
        label = { color = m == mins and colors.white or colors.grey },
      })
    end
    update_display()
    M.bracket:set({ popup = { drawing = false } })
  end)
end

popup.divider(M.bracket.name, popup_width)
-- Skip option (jumps to next phase immediately)
sbar.add("item", "widgets.pomodoro.skip", {
  position = "popup." .. M.bracket.name,
  background = popup.ROW,
  icon = { drawing = false },
  label = {
    string = "跳过",
    color = colors.white,
    font = { size = 13.0 },
    padding_left = popup.INSET,
  },
  width = popup_width,
}):subscribe("mouse.clicked", function()
  -- 任务 / 正念：结算并结束；番茄：直接进入下一段
  ctl("phase-complete")
  M.bracket:set({ popup = { drawing = false } })
end)

-- 结束：结算并写日记（同 Home 看板的「结束」）
sbar.add("item", "widgets.pomodoro.reset", {
  position = "popup." .. M.bracket.name,
  background = popup.ROW,
  icon = { drawing = false },
  label = {
    string = "结束",
    color = colors.red,
    font = { size = 13.0 },
    padding_left = popup.INSET,
  },
  width = popup_width,
}):subscribe("mouse.clicked", function()
  ctl("stop --reason complete")
  M.bracket:set({ popup = { drawing = false } })
end)

popup.gap(M.bracket.name)

-- Build the session dots string: "●●●○" with `done` filled out of N.
local function session_dots()
  local done = state.completed_sessions % SESSIONS_PER_LONG_BREAK
  -- If we just finished a multiple of N, treat as a fresh cycle (all empty).
  if done == 0 and state.completed_sessions > 0 and state.is_long_break then
    done = SESSIONS_PER_LONG_BREAK
  end
  local dots = ""
  for i = 1, SESSIONS_PER_LONG_BREAK do
    dots = dots .. (i <= done and "●" or "○")
  end
  return dots
end

-- Click handler shared by icon, cells, and time
local function handle_click(env)
  if env.BUTTON == "right" then
    -- 状态行颜色和 bar 上的数字一致
    local status = state.mode == "idle" and "空闲"
      or not state.is_running and "已暂停"
      or state.is_long_break and "长休息"
      or state.is_break and "休息中"
      or state.mode == "mindfulness" and "正念中"
      or "专注中"
    local icon = state.is_break and icons.pomodoro["break"]
      or state.is_running and icons.pomodoro.work
      or icons.pomodoro.paused
    local color = last_color or colors.grey
    M.status:set({
      icon = { string = icon, color = color },
      label = {
        -- 轮次圆点只对纯番茄有意义
        string = status .. (state.mode == "pomodoro" and "  " .. session_dots() or ""),
        color = color,
      },
    })
    M.bracket:set({ popup = { drawing = "toggle" } })
  elseif state.mode == "idle" then
    ctl("start --mode pomodoro")
  else
    ctl(state.is_running and "pause" or "resume")
  end
end

M.pomodoro:subscribe("mouse.clicked", handle_click)
M.time:subscribe("mouse.clicked", handle_click)
M.ring:subscribe("mouse.clicked", handle_click)

-- Close popup when mouse exits
local function close_popup()
  M.bracket:set({ popup = { drawing = false } })
end
M.pomodoro:subscribe("mouse.exited.global", close_popup)
M.time:subscribe("mouse.exited.global", close_popup)
M.ring:subscribe("mouse.exited.global", close_popup)

-- 启动只认 focus-state.json。SketchyBar 没在跑期间到点的，第一次 tick 会交给 focus_ctl 结算。
pull_focus_state()
sync_dnd()
update_display()

return M
