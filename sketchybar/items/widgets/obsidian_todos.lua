local icons = require("icons")
local colors = require("colors")
local settings = require("settings")
local popup = require("helpers.popup")
local coerce = require("helpers.coerce")

local M = {}

local HELPERS = os.getenv("HOME") .. "/dotfiles/sketchybar/helpers"
local SCRIPT = HELPERS .. "/obsidian_todos.sh"
local POPUP_WIDTH = 320
local MAX_ITEMS = 10

local popup_open = false

-- Pure Lua resolver — never io.popen during load (pclose blocks sketchybarrc)
local vault_res = require("helpers.obsidian_vault")
local VAULT_NAME = vault_res.name()
local CACHE = vault_res.path() .. "/Settings/cache/today-focus.json"

-- URL 编码在 Lua 里做：命令行是纯 ASCII（不怕中文路径），也不用每次点击起一个 python
local function uri_escape(str)
  return (str:gsub("[^%w%-%._~]", function(c) return string.format("%%%02X", c:byte()) end))
end

local function open_note(path)
  if not path or path == "" then path = "Settings/🏠Home.md" end
  sbar.exec(string.format("open 'obsidian://open?vault=%s&file=%s'", uri_escape(VAULT_NAME), uri_escape(path)))
end

local function fmt_mmss(sec)
  sec = tonumber(sec) or 0
  if sec < 0 then sec = 0 end
  local m = math.floor(sec / 60)
  local s = sec % 60
  return string.format("%02d:%02d", m, s)
end

local popup_items = {}

-- Popup on the ITEM (battery pattern)
M.todo = sbar.add("item", "widgets.obsidian_todos", {
  position = "right",
  icon = {
    string = icons.clipboard or "􀉄",
    font = { size = 14.0 },
    color = colors.blue or colors.white,
    padding_left = 5,
    padding_right = 2,
  },
  label = {
    string = "·",
    font = { family = settings.font.numbers, size = 12.0 },
    color = colors.blue or colors.white,
    padding_left = 2,
    padding_right = 8,
  },
  update_freq = 60,
  popup = {
    align = "center",
    height = popup.GAP,
  },
})

M.bracket = sbar.add("bracket", "widgets.obsidian_todos.bracket", {
  M.todo.name,
}, {
  background = { drawing = false },
})

local POP = "popup." .. M.todo.name
popup.gap(M.todo.name)

-- Current focus session (shown only when active)
local cap = settings.capsule or {}
M.focus_row = sbar.add("item", "widgets.obsidian_todos.focus", {
  position = POP,
  drawing = false,
  icon = {
    string = "▶",
    font = { size = 11.0 },
    color = colors.blue or colors.white,
    padding_left = popup.INSET,
    padding_right = 6,
    width = 18,
  },
  label = {
    string = "",
    font = { family = settings.font.text, size = 12.0 },
    color = colors.blue or colors.white,
    padding_right = popup.INSET,
    max_chars = 40,
  },
  width = POPUP_WIDTH,
  background = {
    color = colors.with_alpha(colors.bg1 or colors.grey, 0.35),
    corner_radius = cap.corner_radius or 12,
    height = 26,
  },
})

M.header = sbar.add("item", "widgets.obsidian_todos.header", {
  position = POP,
  background = popup.ROW,
  icon = { drawing = false },
  label = {
    string = "今日待办",
    font = { family = settings.font.text, size = 11.0 },
    color = colors.grey,
    padding_left = popup.INSET,
    padding_right = popup.INSET,
  },
  width = POPUP_WIDTH,
})

for i = 1, MAX_ITEMS do
  local item = sbar.add("item", "widgets.obsidian_todos.item." .. i, {
    position = POP,
    background = popup.ROW,
    drawing = false,
    -- status glyph only (time goes into label to avoid overlap)
    icon = {
      string = "•",
      font = { size = 10.0 },
      color = colors.grey,
      padding_left = popup.INSET,
      padding_right = 8,
      width = 16,
      align = "center",
    },
    label = {
      string = "",
      font = { family = settings.font.text, size = 12.0 },
      color = colors.white,
      padding_left = 0,
      padding_right = popup.INSET,
      max_chars = 42,
      align = "left",
    },
    width = POPUP_WIDTH,
  })
  popup_items[i] = item
  item:subscribe("mouse.clicked", function()
    open_note(item._obs_path)
    popup_open = false
    M.todo:set({ popup = { drawing = false } })
  end)
end

popup.divider(M.todo.name, POPUP_WIDTH)
M.footer = sbar.add("item", "widgets.obsidian_todos.footer", {
  position = POP,
  background = popup.ROW,
  icon = { drawing = false },
  label = {
    string = "打开主页 ↗",
    font = { family = settings.font.text, size = 12.0 },
    color = colors.blue or colors.grey,
    padding_left = popup.INSET,
    padding_right = popup.INSET,
  },
  width = POPUP_WIDTH,
})
popup.gap(M.todo.name)
M.footer:subscribe("mouse.clicked", function()
  open_note(nil)
  popup_open = false
  M.todo:set({ popup = { drawing = false } })
end)

local function set_empty_popup(msg)
  M.focus_row:set({ drawing = false })
  M.header:set({
    label = {
      string = msg or "今天没有待办",
      color = colors.grey,
    },
  })
  for i = 1, MAX_ITEMS do
    popup_items[i]:set({ drawing = false })
    popup_items[i]._obs_path = nil
  end
end

local function apply_lines(raw)
  raw = coerce.text(raw)
  if raw == "" then
    set_empty_popup("还没有数据，先打开一次主页")
    return 0
  end

  local today, overdue = 0, 0
  local i = 1
  local has_focus = false

  for line in (raw .. "\n"):gmatch("(.-)\n") do
    if line == "" then goto continue end

    if line:match("^META\t") then
      today = tonumber(line:match("^META\t(%d+)")) or 0
      overdue = tonumber(line:match("^META\t%d+\t(%d+)")) or 0
      M.header:set({
        label = {
          string = string.format("今日 %d · 过期 %d", today, overdue),
          color = overdue > 0 and colors.red or colors.grey,
        },
      })
    elseif line:match("^FOCUS\t") then
      -- FOCUS\tmode\trunning\trem\tlabel   (mode: task | mindfulness | pomodoro | break)
      local mode, running, rem, label =
        line:match("^FOCUS\t(.-)\t(.-)\t(.-)\t(.*)$")
      if mode and mode ~= "idle" then
        has_focus = true
        local kind = mode == "mindfulness" and "正念" or (mode == "break" and "休息" or "专注")
        -- 纯番茄没有标题、正念的标题就是「正念」：不再显示成「专注 · pomodoro」「正念 · 正念」
        local text = kind .. " · " .. fmt_mmss(rem)
        if label ~= "" and label ~= kind then
          text = string.format("%s · %s · %s", kind, label, fmt_mmss(rem))
        end
        M.focus_row:set({
          drawing = true,
          icon = {
            string = running == "1" and "▶" or "⏸",
            -- 和 bar 上番茄钟同色：休息绿，其余蓝
            color = mode == "break" and colors.green or colors.blue,
          },
          label = { string = text, color = colors.white },
        })
      end
    elseif line:match("^ITEM\t") and i <= MAX_ITEMS then
      -- ITEM\tkind\tfocus\tpath\trange\ttext
      local kind, focus, path, rng, text =
        line:match("^ITEM\t(.-)\t(.-)\t(.-)\t(.-)\t(.*)$")
      if kind and text then
        local is_focus = focus == "1"
        local icon, icolor = "•", colors.grey
        if kind == "overdue" then
          icon, icolor = "!", colors.red
        elseif is_focus then
          icon, icolor = "▶", colors.blue or colors.white
        elseif kind == "today" then
          icon, icolor = "•", colors.blue or colors.white
        end

        -- Single-line layout: "22:30–23:00  更新 evergreen" (no icon/label collision)
        local display = text or ""
        if rng and rng ~= "" then
          display = string.format("%s  %s", rng, display)
        end

        popup_items[i]:set({
          drawing = true,
          icon = {
            string = icon,
            color = icolor,
            width = 16,
            font = { size = 10.0 },
          },
          label = {
            string = display,
            color = is_focus and (colors.orange or colors.white) or colors.white,
            max_chars = 42,
          },
        })
        popup_items[i]._obs_path = path
        i = i + 1
      end
    end
    ::continue::
  end

  if not has_focus then
    M.focus_row:set({ drawing = false })
  end

  local count = i - 1
  while i <= MAX_ITEMS do
    popup_items[i]:set({ drawing = false })
    popup_items[i]._obs_path = nil
    i = i + 1
  end
  if count == 0 and not has_focus then
    set_empty_popup((today == 0 and overdue == 0) and "今天没有待办" or "列表是空的，打开主页看看")
  end
  return count
end

local function paint_label(today, overdue)
  -- 有过期：今日·过期（红）；仅今日：数字（蓝）；空：·（灰）
  local label, color = "·", colors.grey
  if overdue > 0 then
    label, color = today .. "·" .. overdue, colors.red
  elseif today > 0 then
    label, color = tostring(today), colors.blue
  end
  M.todo:set({
    label = { string = label, color = color, max_chars = 8 },
    icon = { color = color },
  })
end

-- 平时直接读 Home 导出的 today-focus.json（纯 Lua，不起进程；原来每分钟 bash + 两个 python）。
-- 不是今天的（跨天、Home 还没开过）才跑脚本：它会全库扫一遍并把今天的缓存写好，下一次又走快路径
local function refresh_label()
  local f = io.open(CACHE, "r")
  local raw = f and f:read("*a") or ""
  if f then f:close() end
  if raw:match('"date"%s*:%s*"([%d%-]+)"') == os.date("%Y-%m-%d") then
    -- 只认数字值："kind": "today" 这种字符串值后面跟的是逗号，匹配不上
    return paint_label(
      tonumber(raw:match('"today"%s*:%s*(%d+)')) or 0,
      tonumber(raw:match('"overdue"%s*:%s*(%d+)')) or 0
    )
  end
  sbar.exec(string.format("%q json 0", SCRIPT), function(t)
    if type(t) ~= "table" then t = {} end -- sbar.exec 把 JSON 输出解成 table
    paint_label(tonumber(t.today) or 0, tonumber(t.overdue) or 0)
  end)
end

local function close_popup()
  popup_open = false
  M.todo:set({ popup = { drawing = false } })
end

local function show_today_popup()
  refresh_label()
  sbar.exec(string.format("%q lines %d", SCRIPT, MAX_ITEMS), function(raw)
    apply_lines(raw or "")
    popup_open = true
    M.todo:set({ popup = { drawing = true } })
  end)
end

local function toggle_popup()
  if popup_open then
    close_popup()
  else
    show_today_popup()
  end
end

local function refresh()
  refresh_label()
  -- if popup open, keep list fresh (e.g. focus remaining)
  if popup_open then
    sbar.exec(string.format("%q lines %d", SCRIPT, MAX_ITEMS), function(raw)
      apply_lines(raw or "")
    end)
  end
end

M.todo:subscribe({ "routine", "system_woke", "forced", "focus_sync" }, refresh)

M.todo:subscribe("mouse.clicked", function(env)
  local btn = tostring(env.BUTTON or "left")
  if btn == "right" or env.MODIFIER == "ctrl" then
    toggle_popup()
  else
    open_note(nil)
    close_popup()
  end
end)

refresh()

return M
