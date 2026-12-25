local colors = require("colors")
local icons = require("icons")
local settings = require("settings")
local coerce = require("helpers.coerce")

local SAS = "/opt/homebrew/bin/SwitchAudioSource"
local ENV = [[export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"; ]]
local slider_width = 100
local MAX_OUTPUTS = 8
local MAX_INPUTS = 6
local POPUP_W = 240
local INSET = 6 -- 行高亮离弹窗边缘的距离
local ICON_W = 28
local ACCENT = colors.blue
local SEL_BG = colors.with_alpha(ACCENT, 0.18)
local HOVER_BG = colors.with_alpha(colors.white, 0.07)

-- 设备名拼进 shell 命令：单引号包起来（%q 是双引号，$ 和反引号会被展开）
local function sh_quote(s)
  return "'" .. tostring(s or ""):gsub("'", "'\\''") .. "'"
end

local function get_volume_icon(volume, muted)
  if muted then return icons.volume._0 end
  if volume >= 60 then
    return icons.volume._100
  elseif volume >= 30 then
    return icons.volume._66
  elseif volume >= 10 then
    return icons.volume._33
  elseif volume > 0 then
    return icons.volume._10
  else
    return icons.volume._0
  end
end

local function short_name(name)
  if not name or name == "" then return "扬声器" end
  local s = name
  s = s:gsub("^“(.-)”的麦克风$", "%1")      -- “夏煜的iPhone (2)”的麦克风 → 夏煜的iPhone (2)
  s = s:gsub("^.-的(AirPods.*)$", "%1")     -- xianull的AirPods Max → AirPods Max
  s = s:gsub("^.-的(Beats.*)$", "%1")
  s = s:gsub("^(MacBook %a+)([\128-\255])", "%1 %2") -- MacBook Air扬声器 → MacBook Air 扬声器（只在紧跟中文时加空格）
  return s
end

-- 按名字猜图标：uid 认不出类型时的兜底
local function device_sf_icon(name)
  local n = string.lower(name or "")
  local a = icons.audio or {}
  if n:find("airpods max", 1, true) or n:find("airpodsmax", 1, true) then
    return a.airpods_max or "􀺹"
  end
  if n:find("airpods", 1, true) or n:find("beats", 1, true) then
    return a.airpods_pro or a.airpods or "􀪷"
  end
  if n:find("homepod", 1, true) then
    return a.homepod or "􀄥"
  end
  if n:find("macbook", 1, true) or n:find("扬声器", 1, true) or n:find("speakers", 1, true)
    or n:find("内建", 1, true) or n:find("built%-in", 1, true) then
    return a.macbook or "􀟛"
  end
  if n:find("display", 1, true) or n:find("hdmi", 1, true) or n:find("displayport", 1, true)
    or n:find("monitor", 1, true) then
    return a.display or "􀢹"
  end
  if n:find("apple tv", 1, true) or n:find("appletv", 1, true) then
    return a.appletv or "􀡴"
  end
  if n:find("iphone", 1, true) or n:find("电话", 1, true) then
    return a.iphone or "􀟜"
  end
  if n:find("ipad", 1, true) then
    return a.ipad or "􀟠"
  end
  if n:find("headphone", 1, true) or n:find("headset", 1, true) or n:find("耳机", 1, true) then
    return a.headphones or "􀑈"
  end
  return a.speaker or icons.volume._100 or "􀊠"
end

-- uid 比名字可靠：内置 BuiltIn…，显示器音频是 EDID 拼的 XXXXXXXX-0000-0000-…，蓝牙是 MAC 地址
local function device_icon(name, uid)
  uid = uid or ""
  local a = icons.audio or {}
  if uid:find("^BuiltIn") then
    return a.macbook or "􀟛"
  end
  if uid:match("^%x+%-0000%-0000%-") then
    return a.display or "􀢹"
  end
  if uid:match("^%x%x%-%x%x%-%x%x%-%x%x%-%x%x%-%x%x") then
    local n = string.lower(name or "")
    if n:find("airpods", 1, true) or n:find("beats", 1, true) then
      return device_sf_icon(name)
    end
    return a.headphones or "􀑈"
  end
  return device_sf_icon(name)
end

local function battery_icon(pct, charging)
  local b = icons.battery
  if charging then return b.charging end
  if pct >= 88 then return b._100 end
  if pct >= 63 then return b._75 end
  if pct >= 38 then return b._50 end
  if pct >= 13 then return b._25 end
  return b._0
end

local function battery_color(pct)
  if pct >= 50 then return colors.green end
  if pct >= 20 then return colors.yellow end
  return colors.red
end

-- bt_battery 的一组记录 → 文本, 用来定颜色的电量, 是否在充电
-- AirPods Pro 分左/右/盒三条；AirPods Max 只有 Single 一条
local function battery_text(parts)
  local l, r, c = parts.Left, parts.Right, parts.Case
  if l or r then
    local out, low, chg = {}, 100, false
    for _, p in ipairs({ { "左", l }, { "右", r }, { "盒", c } }) do
      if p[2] then
        out[#out + 1] = p[1] .. " " .. p[2].pct .. "%"
        if p[1] ~= "盒" and p[2].pct < low then low = p[2].pct end
        chg = chg or p[2].chg
      end
    end
    return table.concat(out, " · "), low, chg
  end
  local s = parts.Single or parts[""]
  if not s then
    for _, v in pairs(parts) do s = v break end
  end
  return s.pct .. "%" .. (s.chg and "  充电中" or ""), s.pct, s.chg
end

-- Inline slider (track starts at width 0, expands on volume change)
-- 音量只放主屏（1 号屏，带菜单栏的那块；写 "main" 会算成第 0 位，哪都不显示）：副屏栏只留苹果 / 空间 / 前台应用 / 日期 / 电量
local volume_slider = sbar.add("slider", slider_width, {
  display = 1,
  position = "right",
  padding_left = 0, -- 收起时宽 0：留着默认的 5+5 会在音量和电量之间撑出一截空白
  padding_right = 0,
  slider = {
    highlight_color = colors.blue,
    width = 0,
    background = {
      height = 5,
      corner_radius = 3,
      color = colors.bg2,
    },
    knob = {
      string = "􀀁",
      drawing = false,
    },
  },
  icon = { drawing = false },
  label = { drawing = false },
  click_script = 'osascript -e "set volume output volume $PERCENTAGE"',
})

-- Volume icon + popup host
local volume_icon = sbar.add("item", "widgets.volume_icon", {
  display = 1,
  position = "right",
  padding_left = 7,
  padding_right = 0,
  icon = {
    string = icons.volume._100,
    color = colors.grey,
    width = 0,
    align = "left",
    font = { size = 14.0 },
  },
  label = {
    string = icons.volume._100,
    width = 25,
    align = "left",
    font = { size = 14.0 },
    color = colors.white,
  },
  popup = {
    align = "center",
    -- 格高取 max(这个值, 行自身高度)：压到 8 让分隔线只占 8pt，其余行用透明背景撑高
    height = 8,
  },
})

local POP = "popup." .. volume_icon.name

-- 段标题：「输出 / 输入」放 icon（左），右侧 label 放音量百分比
local function section(name, title)
  return sbar.add("item", name, {
    position = POP,
    width = POPUP_W - 2 * INSET,
    padding_left = INSET,
    padding_right = INSET,
    icon = {
      string = title,
      font = { family = settings.font.text, style = "Bold", size = 10.0 },
      color = colors.grey,
      width = POPUP_W - 2 * INSET - 8 - 52 - 8, -- 行宽减两侧 padding 和右边的数字
      align = "left",
      padding_left = 8,
      padding_right = 0,
    },
    label = {
      string = "",
      font = { family = settings.font.numbers, size = 10.0 },
      color = colors.grey,
      width = 52,
      align = "right",
      padding_left = 0,
      padding_right = 8,
    },
    background = { drawing = true, color = colors.transparent, height = 22 },
  })
end

local function separator(name)
  return sbar.add("item", name, {
    position = POP,
    width = POPUP_W - 2 * INSET,
    padding_left = INSET,
    padding_right = INSET,
    icon = { drawing = false },
    label = { drawing = false },
    background = {
      drawing = true,
      height = 1,
      color = colors.with_alpha(colors.white, 0.08),
    },
  })
end

-- 设备行：整行圆角背景，选中=强调色，悬停=浅白
local function device_row(name)
  local row = { name = nil, selected = false }
  row.item = sbar.add("item", name, {
    position = POP,
    drawing = false,
    width = POPUP_W - 2 * INSET,
    padding_left = INSET,
    padding_right = INSET,
    icon = {
      string = "􀊠",
      font = { style = "Regular", size = 14.0 },
      color = colors.grey,
      width = ICON_W,
      align = "center",
      padding_left = 4,
      padding_right = 4,
    },
    label = {
      string = "",
      font = { family = settings.font.text, size = 12.0 },
      color = colors.white,
      padding_left = 0,
      padding_right = 10,
      max_chars = 22,
      align = "left",
    },
    background = {
      drawing = true,
      color = colors.transparent,
      corner_radius = 7,
      height = 24,
    },
  })
  row.item:subscribe("mouse.entered", function()
    if row.name and not row.selected then
      row.item:set({ background = { color = HOVER_BG } })
    end
  end)
  row.item:subscribe("mouse.exited", function()
    row.item:set({ background = { color = row.selected and SEL_BG or colors.transparent } })
  end)
  return row
end

local refresh

local function bind_switch(row, kind)
  row.item:subscribe("mouse.clicked", function()
    if not row.name or row.selected then return end
    sbar.exec(ENV .. SAS .. " -t " .. kind .. " -s " .. sh_quote(row.name) .. " >/dev/null 2>&1", function()
      refresh()
    end)
  end)
end

local out_header = section("widgets.volume.header", "输出")

-- 弹窗里的音量条：拖动 / 点击调音量；点左侧图标会落在 0% = 静音
local pop_slider = sbar.add("slider", "widgets.volume.pop_slider", POPUP_W - 2 * INSET - ICON_W - 8 - 14, {
  position = POP,
  padding_left = INSET,
  padding_right = INSET,
  icon = {
    string = icons.volume._100,
    font = { style = "Regular", size = 14.0 },
    color = colors.white,
    width = ICON_W,
    align = "center",
    padding_left = 4,
    padding_right = 4,
  },
  label = { drawing = false, padding_right = 14 },
  background = { drawing = true, color = colors.transparent, height = 28 },
  slider = {
    highlight_color = ACCENT,
    percentage = 50,
    background = {
      height = 4,
      corner_radius = 2,
      color = colors.with_alpha(colors.white, 0.12),
    },
    knob = {
      string = "􀀁",
      drawing = true,
      font = { style = "Regular", size = 12.0 },
      color = colors.white,
    },
  },
})

local function show_volume(v, muted)
  out_header:set({ label = { string = muted and "静音" or (v .. "%") } })
  pop_slider:set({
    icon = { string = get_volume_icon(v, muted) },
    slider = { percentage = muted and 0 or v },
  })
end

pop_slider:subscribe("mouse.clicked", function(env)
  local pct = tonumber(env.PERCENTAGE)
  if not pct then return end
  sbar.exec("osascript -e 'set volume output volume " .. pct .. "'")
  show_volume(pct, false)
end)

local outputs, batteries = {}, {}
for i = 1, MAX_OUTPUTS do
  outputs[i] = device_row("widgets.volume.device." .. i)
  bind_switch(outputs[i], "output")
  -- 蓝牙耳机电量：缩进在设备名下面
  batteries[i] = sbar.add("item", "widgets.volume.battery." .. i, {
    position = POP,
    drawing = false,
    width = POPUP_W - 2 * INSET,
    padding_left = INSET,
    padding_right = INSET,
    icon = {
      string = icons.battery._100,
      font = { style = "Regular", size = 11.0 },
      color = colors.green,
      padding_left = 4 + ICON_W + 4,
      padding_right = 6,
    },
    label = {
      string = "",
      font = { family = settings.font.numbers, size = 10.0 },
      color = colors.grey,
      padding_right = 10,
    },
    background = { drawing = true, color = colors.transparent, height = 18 },
  })
end

separator("widgets.volume.sep.1")
section("widgets.volume.in_header", "输入")

local inputs = {}
for i = 1, MAX_INPUTS do
  inputs[i] = device_row("widgets.volume.input." .. i)
  bind_switch(inputs[i], "input")
end

separator("widgets.volume.sep.2")

local footer = device_row("widgets.volume.footer")
footer.name = "settings"
footer.item:set({
  drawing = true,
  icon = { string = "􀍟", font = { size = 12.0 } },
  label = { string = "声音设置 ↗", color = colors.with_alpha(colors.white, 0.78) },
})

-- 弹窗开没开记在 Lua 里：query() 在 sketchybar 忙或弹窗为空时不带 popup 字段，一取就报错
local popup_open = false
local function set_popup(on)
  popup_open = on
  volume_icon:set({ popup = { drawing = on } })
end

local function open_sound_settings()
  sbar.exec("open 'x-apple.systempreferences:com.apple.Sound-Settings.extension' 2>/dev/null || open /System/Library/PreferencePanes/Sound.prefPane")
  set_popup(false)
end
footer.item:subscribe("mouse.clicked", open_sound_settings)

-- SwitchAudioSource -f json 的一行 → name, uid
local function parse_device(line)
  local name = line:match('"name": "(.-)", "type": ')
  local uid = line:match('"uid": "(.*)"}%s*$')
  return name, uid
end

local function paint_rows(rows, devices, current, with_battery)
  for i, row in ipairs(rows) do
    local d = devices[i]
    local bat_item = with_battery and batteries[i]
    if d then
      local selected = d.name == current
      row.name, row.selected = d.name, selected
      row.item:set({
        drawing = true,
        icon = {
          string = device_icon(d.name, d.uid),
          color = selected and ACCENT or colors.grey,
        },
        label = {
          string = short_name(d.name),
          color = selected and colors.white or colors.with_alpha(colors.white, 0.78),
        },
        background = { color = selected and SEL_BG or colors.transparent },
      })
      local parts = bat_item and d.battery
      if parts then
        local text, pct, chg = battery_text(parts)
        bat_item:set({
          drawing = true,
          icon = { string = battery_icon(pct, chg), color = battery_color(pct) },
          label = { string = text },
        })
      elseif bat_item then
        bat_item:set({ drawing = false })
      end
    else
      row.name, row.selected = nil, false
      row.item:set({ drawing = false })
      if bat_item then bat_item:set({ drawing = false }) end
    end
  end
end

refresh = function()
  -- 一次拿全：当前设备、两份设备列表、音量 / 静音、蓝牙电量。行前缀区分，首行不能是 { （会被当 JSON 解码）
  local cmd = ENV .. string.format(
    [[S=%s
[ -x "$S" ] || { echo "ERR|no-switchaudio"; exit 0; }
echo "OCUR|$("$S" -c -t output 2>/dev/null)"
echo "ICUR|$("$S" -c -t input 2>/dev/null)"
"$S" -a -t output -f json 2>/dev/null | sed 's/^/OUT|/'
"$S" -a -t input -f json 2>/dev/null | sed 's/^/IN|/'
echo "VOL|$(osascript -e 'get volume settings' 2>/dev/null)"
"$CONFIG_DIR/helpers/bt_battery/bin/bt_battery" 2>/dev/null
]],
    sh_quote(SAS)
  )
  sbar.exec(cmd, function(raw)
    raw = coerce.text(raw)
    if raw:match("^ERR|") then
      out_header:set({ icon = { string = "未安装 SwitchAudioSource", color = colors.red } })
      return
    end
    local ocur, icur = "", ""
    local outs, ins, bats = {}, {}, {}
    local vol, muted
    for line in (raw .. "\n"):gmatch("(.-)\n") do
      local tag, rest = line:match("^(%u+)|(.*)$")
      if tag == "OCUR" then
        ocur = rest
      elseif tag == "ICUR" then
        icur = rest
      elseif tag == "OUT" or tag == "IN" then
        local name, uid = parse_device(rest)
        if name and name ~= "" then
          local list = tag == "OUT" and outs or ins
          list[#list + 1] = { name = name, uid = uid }
        end
      elseif tag == "VOL" then
        vol = tonumber(rest:match("output volume:(%d+)"))
        muted = rest:match("output muted:true") ~= nil
      elseif tag == "BAT" then
        local name, part, pct, chg = rest:match("^(.*)|(.*)|(%d+)|(%d)$")
        if name then
          bats[name] = bats[name] or {}
          bats[name][part] = { pct = tonumber(pct), chg = chg == "1" }
        end
      end
    end
    for _, d in ipairs(outs) do
      d.battery = bats[d.name]
    end
    if vol then show_volume(vol, muted) end
    paint_rows(outputs, outs, ocur, true)
    paint_rows(inputs, ins, icur, false)
  end)
end

-- Shared bracket: volume + battery（系统岛）
local cap = settings.capsule or {}
sbar.add("bracket", "widgets.volume_battery.bracket", {
  "widgets.battery",
  volume_icon.name,
  volume_slider.name,
}, {
  background = {
    color = colors.with_alpha(colors.bg1, cap.bg_alpha or 0.32),
    border_width = 1,
    border_color = colors.with_alpha(colors.white, cap.border_alpha or 0.08),
    corner_radius = cap.corner_radius or 12,
    height = cap.height or 30,
  },
})

sbar.add("item", "widgets.volume_battery.padding", {
  position = "right",
  width = settings.group_paddings,
})

-- Collapse guard: only the latest timer can collapse the slider
local collapse_id = 0

volume_slider:subscribe("volume_change", function(env)
  local volume = tonumber(env.INFO)
  if not volume then return end

  volume_icon:set({
    label = {
      string = get_volume_icon(volume, false),
      color = colors.white,
    },
  })
  volume_slider:set({ slider = { percentage = volume } })
  show_volume(volume, false)

  -- 弹窗开着时别展开栏上的小滑条：它会把音量图标往左推 100pt，挂在图标上的弹窗跟着跳走
  if popup_open then return end

  sbar.animate("sin", 10, function()
    volume_slider:set({ slider = { width = slider_width } })
  end)

  collapse_id = collapse_id + 1
  local my_id = collapse_id
  sbar.delay(2, function()  -- 原来 sbar.exec("sleep 2")：每次调音量都起一个进程
    if my_id == collapse_id then
      sbar.animate("sin", 10, function()
        volume_slider:set({ slider = { width = 0 } })
      end)
    end
  end)
end)

volume_slider:subscribe("mouse.entered", function()
  volume_slider:set({ slider = { knob = { drawing = true } } })
end)

volume_slider:subscribe("mouse.exited", function()
  volume_slider:set({ slider = { knob = { drawing = false } } })
end)

-- Scroll to adjust volume
local function volume_scroll(env)
  local delta = tonumber((env.INFO or {}).delta) or 0
  local modifier = (env.INFO or {}).modifier

  local step = 2
  if modifier == "ctrl" then
    step = 1
  elseif modifier == "shift" then
    step = 5
  end

  local change = delta * step
  sbar.exec(
    'osascript -e "set volume output volume (output volume of (get volume settings) + '
      .. change
      .. ')"'
  )
end

volume_icon:subscribe("mouse.scrolled", volume_scroll)
volume_slider:subscribe("mouse.scrolled", volume_scroll)

-- 左键：设备弹窗；右键：系统声音；中键：下一个输出设备
volume_icon:subscribe("mouse.clicked", function(env)
  local btn = tostring(env.BUTTON or "left")
  if btn == "right" then
    open_sound_settings()
    return
  end
  if btn == "other" then
    sbar.exec(ENV .. SAS .. " -t output -n >/dev/null 2>&1")
    return
  end
  if popup_open then
    set_popup(false)
  else
    refresh()
    set_popup(true)
  end
end)

volume_icon:subscribe("mouse.exited.global", function()
  set_popup(false)
end)

-- 初始音量图标
sbar.exec(
  'osascript -e "output volume of (get volume settings)"',
  function(out)
    local v = coerce.number(out) or 50
    volume_icon:set({
      label = { string = get_volume_icon(v, false), color = colors.white },
    })
    volume_slider:set({ slider = { percentage = v } })
  end
)
