local settings = require("settings")
local colors = require("colors")

local cap = settings.capsule or {}
local r = cap.corner_radius or 12

-- Equivalent to the --default domain
sbar.default({
  updates = "when_shown",
  icon = {
    font = {
      family = settings.font.text,
      style = "SemiBold", -- 不写就是 sketchybar 默认的 Bold，小字号糊成一片
      size = 14.0
    },
    color = colors.white,
    padding_left = settings.paddings,
    padding_right = settings.paddings,
    background = { image = { corner_radius = r } },
  },
  label = {
    font = {
      family = settings.font.text,
      style = "SemiBold",
      size = 13.0
    },
    color = colors.white,
    padding_left = settings.paddings,
    padding_right = settings.paddings,
  },
  background = {
    height = 26,
    corner_radius = r,
    border_width = 0,
    border_color = colors.transparent,
    image = {
      corner_radius = 8,
      border_color = colors.grey,
      border_width = 0,
    }
  },
  -- 所有弹窗同一套外观，组件里不要再单独写 background
  popup = {
    background = {
      border_width = 1,
      border_color = colors.with_alpha(colors.white, 0.08),
      corner_radius = 12,
      color = colors.popup.bg,
      shadow = { drawing = true },
    },
    blur_radius = 50,
    y_offset = (settings.popup or {}).y_offset or 6,
  },
  padding_left = 5,
  padding_right = 5,
  scroll_texts = true,
})
