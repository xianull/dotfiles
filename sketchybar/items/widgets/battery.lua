local icons = require("icons")
local colors = require("colors")
local settings = require("settings")
local popup = require("helpers.popup")
local coerce = require("helpers.coerce")

local battery = sbar.add("item", "widgets.battery", {
  position = "right",
  icon = {
    font = {
      size = 19.0,
    }
  },
  label = { font = { family = settings.font.numbers, size = 12.0 } },
  padding_right = 8,
  update_freq = 180,
  popup = { align = "center", height = popup.GAP }
})
popup.gap(battery.name)

local remaining_time = sbar.add("item", {
  position = "popup." .. battery.name,
  background = popup.ROW,
  icon = {
    string = "剩余时间",
    color = colors.grey,
    font = { size = 11.0 },
    width = 80,
    align = "left",
    padding_left = popup.INSET,
  },
  label = {
    string = "...",
    width = 80,
    align = "right",
    font = { size = 11.0 },
    padding_right = popup.INSET,
  },
})
popup.gap(battery.name)


battery:subscribe({"routine", "power_source_change", "system_woke"}, function()
  sbar.exec("pmset -g batt", function(batt_info)
    local icon = "!"
    local label = "?"

    batt_info = coerce.text(batt_info)
    local found, _, charge = batt_info:find("(%d+)%%")
    if found then
      charge = tonumber(charge)
      label = charge .. "%"
    end

    local color = colors.white -- 平时用前景色，电量低才变橙 / 红（和系统岛同一套规则）
    local charging, _, _ = batt_info:find("AC Power")

    if charging then
      icon = icons.battery.charging
    else
      if found and charge > 80 then
        icon = icons.battery._100
      elseif found and charge > 60 then
        icon = icons.battery._75
      elseif found and charge > 40 then
        icon = icons.battery._50
      elseif found and charge > 20 then
        icon = icons.battery._25
        color = colors.orange
      else
        icon = icons.battery._0
        color = colors.red
      end
    end

    local lead = ""
    if found and charge < 10 then
      lead = "0"
    end

    battery:set({
      icon = {
        string = icon,
        color = color
      },
      label = { string = lead .. label },
    })
  end)
end)

-- 弹窗开没开记在 Lua 里：query() 在 sketchybar 忙时可能不带 popup 字段
local popup_open = false
battery:subscribe("mouse.clicked", function(env)
  popup_open = not popup_open
  battery:set({ popup = { drawing = popup_open } })

  if popup_open then
    sbar.exec("pmset -g batt", function(batt_info)
      batt_info = coerce.text(batt_info)
      local found, _, remaining = batt_info:find(" (%d+:%d+) remaining")
      local label = found and remaining or "暂无估算"
      remaining_time:set( { label = label })
    end)
  end
end)

-- Bracket and padding managed by volume.lua (shared volume+battery bracket)
