local icons = require("icons")
local colors = require("colors")
local settings = require("settings")
local popup = require("helpers.popup")
local island = require("items.widgets.sys_island")
local sysmon = require("helpers.sysmon")

local popup_width = 220

local wifi_up = sbar.add("item", "widgets.wifi1", {
  position = "right",
  drawing = island.expanded,
  padding_left = -5,
  width = 0,
  icon = {
    padding_right = 0,
    font = {
      size = 9.0,
    },
    string = icons.wifi.upload,
  },
  label = {
    font = {
      family = settings.font.numbers,
      size = 9.0,
    },
    color = colors.grey,
    string = "??? Bps",
    -- 定宽右对齐：去掉前导 0 后字数会变，不定宽的话整组胶囊会跟着网速左右抖。
    -- 44 = 7 个字 × 5.4pt + 左右 padding 各 3，和原来三位数时的自然宽度一样
    width = 44,
    align = "right",
  },
  y_offset = 4,
})

local wifi_down = sbar.add("item", "widgets.wifi2", {
  position = "right",
  drawing = island.expanded,
  padding_left = -5,
  icon = {
    padding_right = 0,
    font = {
      size = 9.0,
    },
    string = icons.wifi.download,
  },
  label = {
    font = {
      family = settings.font.numbers,
      size = 9.0,
    },
    color = colors.grey,
    string = "??? Bps",
    width = 44,
    align = "right",
  },
  y_offset = -4,
})

local wifi = sbar.add("item", "widgets.wifi.padding", {
  position = "right",
  drawing = island.expanded,
  label = { drawing = false },
})

local toggle = sbar.add("item", "widgets.sys_toggle", {
  position = "right",
  icon = {
    string = island.expanded and icons.chevron.right or icons.chevron.left,
    font = { size = 12.0 },
    color = colors.grey,
    padding_left = 4,
    padding_right = 8,
  },
  label = { drawing = false },
})
island.toggle = toggle

-- Shared bracket: cpu_temp + cpu + memory + gpu + wifi + toggle（系统岛）
local cap = settings.capsule or {}
local wifi_bracket = sbar.add("bracket", "widgets.cpu_wifi.bracket", {
  "widgets.cpu_temp",
  "widgets.cpu",
  "widgets.memory",
  "widgets.gpu",
  wifi.name,
  wifi_up.name,
  wifi_down.name,
  toggle.name,
}, {
  background = {
    color = colors.with_alpha(colors.bg1, cap.bg_alpha or 0.32),
    border_width = 1,
    border_color = colors.with_alpha(colors.white, cap.border_alpha or 0.08),
    corner_radius = cap.corner_radius or 12,
    height = cap.height or 30,
  },
  popup = { align = "center", height = popup.GAP }
})
popup.gap(wifi_bracket.name)

local ssid = sbar.add("item", {
  position = "popup." .. wifi_bracket.name,
  background = popup.ROW,
  icon = {
    font = { size = 14 },
    string = icons.wifi.router,
    padding_left = popup.INSET,
  },
  width = popup_width,
  label = {
    font = { size = 13 },
    max_chars = 18,
    string = "...",
    padding_right = popup.INSET,
  },
})

local hostname = sbar.add("item", {
  position = "popup." .. wifi_bracket.name,
  background = popup.ROW,
  icon = {
    align = "left",
    string = "主机名",
    color = colors.grey,
    font = { size = 11.0 },
    width = popup_width / 2,
    padding_left = popup.INSET,
  },
  label = {
    max_chars = 20,
    string = "...",
    width = popup_width / 2,
    align = "right",
    font = { size = 11.0 },
    padding_right = popup.INSET,
  },
})

local ip = sbar.add("item", {
  position = "popup." .. wifi_bracket.name,
  background = popup.ROW,
  icon = {
    align = "left",
    string = "IP",
    color = colors.grey,
    font = { size = 11.0 },
    width = popup_width / 2,
    padding_left = popup.INSET,
  },
  label = {
    string = "...",
    width = popup_width / 2,
    align = "right",
    font = { size = 11.0 },
    padding_right = popup.INSET,
  },
})

local mask = sbar.add("item", {
  position = "popup." .. wifi_bracket.name,
  background = popup.ROW,
  icon = {
    align = "left",
    string = "子网掩码",
    color = colors.grey,
    font = { size = 11.0 },
    width = popup_width / 2,
    padding_left = popup.INSET,
  },
  label = {
    string = "...",
    width = popup_width / 2,
    align = "right",
    font = { size = 11.0 },
    padding_right = popup.INSET,
  },
})

local router = sbar.add("item", {
  position = "popup." .. wifi_bracket.name,
  background = popup.ROW,
  icon = {
    align = "left",
    string = "路由器",
    color = colors.grey,
    font = { size = 11.0 },
    width = popup_width / 2,
    padding_left = popup.INSET,
  },
  label = {
    string = "...",
    width = popup_width / 2,
    align = "right",
    font = { size = 11.0 },
    padding_right = popup.INSET,
  },
})

popup.gap(wifi_bracket.name)

sbar.add("item", "widgets.cpu_wifi.padding", { position = "right", width = settings.group_paddings })

-- provider 输出补零定宽的 "001MBps"：去掉前导 0（"1MBps"），宽度由上面的定宽右对齐兜住。
-- 换成空格不行：SketchyBar 量宽度时不算前导空白，末字会被裁掉
local function unpad(s)
  return ((s or ""):gsub("^0+(%d)", "%1"))
end

-- en0 的网速和 cpu / 内存同一拍从 sys_load 来（见 helpers/sysmon.lua）
sysmon.watch(wifi_up, function(env)
  -- 有流量用前景色，空闲变暗（方向看箭头，不再靠红 / 蓝区分）
  local up_color = (env.upload == "000 Bps") and colors.grey or colors.white
  local down_color = (env.download == "000 Bps") and colors.grey or colors.white
  wifi_up:set({
    icon = { color = up_color },
    label = {
      string = unpad(env.upload),
      color = up_color
    }
  })
  wifi_down:set({
    icon = { color = down_color },
    label = {
      string = unpad(env.download),
      color = down_color
    }
  })
end)

-- wifi_change 在网络配置抖动时一秒能来好几次（实测 30s 43 次），每次都起一个 ipconfig：
-- 合并成 2s 内最多查一次，状态没变就不 set（不重画）
local wifi_pending, wifi_connected = false, nil
wifi:subscribe({"wifi_change", "system_woke"}, function(env)
  if wifi_pending then return end
  wifi_pending = true
  sbar.delay(2, function()
    wifi_pending = false  -- 在查之前清：查的途中再来的事件要另排一次，不然会丢掉这次之后的变化
    sbar.exec("ipconfig getifaddr en0", function(ip)
      local connected = not (ip == "")
      if connected == wifi_connected then return end
      wifi_connected = connected
      wifi:set({
        icon = {
          string = connected and icons.wifi.connected or icons.wifi.disconnected,
          color = connected and colors.white or colors.red,
        },
      })
    end)
  end)
end)

local function hide_details()
  wifi_bracket:set({ popup = { drawing = false } })
end

local function toggle_details()
  local should_draw = wifi_bracket:query().popup.drawing == "off"
  if should_draw then
    wifi_bracket:set({ popup = { drawing = true }})
    sbar.exec("networksetup -getcomputername", function(result)
      hostname:set({ label = result })
    end)
    sbar.exec("ipconfig getifaddr en0", function(result)
      ip:set({ label = result })
    end)
    sbar.exec("ipconfig getsummary en0 | awk -F ' SSID : '  '/ SSID : / {print $2}'", function(result)
      ssid:set({ label = result })
    end)
    sbar.exec("networksetup -getinfo Wi-Fi | awk -F 'Subnet mask: ' '/^Subnet mask: / {print $2}'", function(result)
      mask:set({ label = result })
    end)
    sbar.exec("networksetup -getinfo Wi-Fi | awk -F 'Router: ' '/^Router: / {print $2}'", function(result)
      router:set({ label = result })
    end)
  else
    hide_details()
  end
end

wifi_up:subscribe("mouse.clicked", toggle_details)
wifi_down:subscribe("mouse.clicked", toggle_details)
wifi:subscribe("mouse.clicked", toggle_details)
wifi:subscribe("mouse.exited.global", hide_details)

toggle:subscribe("mouse.clicked", function()
  hide_details()
  island.toggle_expanded()
end)

local function copy_label_to_clipboard(env)
  local label = sbar.query(env.NAME).label.value
  sbar.exec("echo \"" .. label .. "\" | pbcopy")
  sbar.set(env.NAME, { label = { string = icons.clipboard, align="center" } })
  sbar.delay(1, function()
    sbar.set(env.NAME, { label = { string = label, align = "right" } })
  end)
end

ssid:subscribe("mouse.clicked", copy_label_to_clipboard)
hostname:subscribe("mouse.clicked", copy_label_to_clipboard)
ip:subscribe("mouse.clicked", copy_label_to_clipboard)
mask:subscribe("mouse.clicked", copy_label_to_clipboard)
router:subscribe("mouse.clicked", copy_label_to_clipboard)
