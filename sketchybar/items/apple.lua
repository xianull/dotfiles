local colors = require("colors")
local icons = require("icons")
local settings = require("settings")
local popup = require("helpers.popup")
local MENU_W = 200
local color_schemes = require("helpers.color_schemes")

-- 重启走 launchd（和 sbar-layout、ai_usage 一样）：原地 --reload 会留下旧的 lua 进程，日志也跟着狂涨
local RESTART = [[launchctl kickstart -k "gui/$(id -u)/sh.brew.sketchybar" 2>/dev/null || /opt/homebrew/bin/sketchybar --reload]]

-- Padding item required because of bracket
sbar.add("item", { width = 5 })

local apple = sbar.add("item", "apple", {
  icon = {
    font = { size = 15.0 },
    string = icons.apple,
    padding_right = 8,
    padding_left = 10,
  },
  label = { drawing = false },
  -- 背景交给 bg_left 统一胶囊，避免双重底
  background = { drawing = false },
  padding_left = 1,
  padding_right = 1,
})

-- Bracket for apple (for popup support)
local apple_bracket = sbar.add("bracket", { apple.name }, {
  background = { color = colors.transparent },
  popup = { align = "left", height = popup.GAP }
})
popup.gap(apple_bracket.name)

-- Padding item required because of bracket
sbar.add("item", { width = 5 })

-- 主题行建着没有：只在弹窗开着时存在（见下面 build_theme_rows）
local theme_rows = false
local function drop_theme_rows()
  if theme_rows then
    theme_rows = false
    sbar.remove("/^theme\\.row\\./")
  end
end

local function close_popup()
  apple_bracket:set({ popup = { drawing = false } })
  drop_theme_rows()
end

-- Get theme lists
local dark_themes, light_themes = color_schemes.get_scheme_names()
local current_scheme = color_schemes.get_current_scheme()
local current_scheme_data = color_schemes.schemes[current_scheme]
local is_light_mode = current_scheme_data and current_scheme_data.light or false

-- Save mode preference
local function save_mode_preference(is_light)
  local file = io.open(os.getenv("HOME") .. "/.config/sketchybar/.theme_mode", "w")
  if file then
    file:write(is_light and "light" or "dark")
    file:close()
  end
end

local function get_mode_preference()
  local file = io.open(os.getenv("HOME") .. "/.config/sketchybar/.theme_mode", "r")
  if file then
    local mode = file:read("*l")
    file:close()
    return mode == "light"
  end
  return is_light_mode
end

-- Current mode state
local show_light_mode = get_mode_preference()

-- 方案（布局）：点一下轮换，等同于命令行 sbar-layout。配色在下面单独切
local layout_row = sbar.add("item", "theme.layout", {
  position = "popup." .. apple_bracket.name,
  background = popup.ROW,
  icon = { string = "布局", color = colors.white, font = { size = 13.0 }, width = MENU_W / 2, align = "left", padding_left = popup.INSET },
  label = {
    string = require("helpers.layout").name .. "  ⇄",
    color = colors.grey,
    font = { size = 11.0 },
    width = MENU_W / 2,
    align = "right",
    padding_right = popup.INSET,
  },
})
layout_row:subscribe("mouse.clicked", function()
  close_popup()
  sbar.exec(os.getenv("HOME") .. "/.config/sketchybar/scripts/sbar-layout")
end)

-- AI 用量：哪些订阅显示在栏上（设置页由 items/widgets/ai_usage.lua 提供，这里只负责打开它）
local ai_usage_row = sbar.add("item", "theme.ai_usage", {
  position = "popup." .. apple_bracket.name,
  background = popup.ROW,
  icon = { string = "AI 用量", color = colors.white, font = { size = 13.0 }, width = MENU_W / 2, align = "left", padding_left = popup.INSET },
  label = {
    string = "设置  ⚙",
    color = colors.grey,
    font = { size = 11.0 },
    width = MENU_W / 2,
    align = "right",
    padding_right = popup.INSET,
  },
})
ai_usage_row:subscribe("mouse.clicked", function()
  close_popup()
  sbar.exec("sketchybar --trigger ai_usage_settings")
end)

-- Mode toggle button
local mode_toggle = sbar.add("item", "theme.mode_toggle", {
  position = "popup." .. apple_bracket.name,
  background = popup.ROW,
  icon = {
    string = "主题",
    color = colors.white,
    font = { size = 13.0 },
    width = MENU_W / 2, align = "left", padding_left = popup.INSET,
  },
  label = {
    string = (show_light_mode and "浅色" or "深色") .. "  ⇄",
    color = colors.grey,
    font = { size = 11.0 },
    width = MENU_W / 2,
    align = "right",
    padding_right = popup.INSET,
  },
})

popup.divider(apple_bracket.name, MENU_W)

-- Wallpaper：跟壁纸顶部取色（深浅也跟壁纸走，所以亮 / 暗模式下都显示）
local wallpaper_row = sbar.add("item", "theme.wallpaper", {
  position = "popup." .. apple_bracket.name,
  background = popup.ROW,
  icon = {
    string = current_scheme == "wallpaper" and "●" or "○",
    color = colors.yellow,
    font = { size = 9.0 },
    padding_left = popup.INSET,
    padding_right = 0,
  },
  label = {
    string = "跟随壁纸",
    color = current_scheme == "wallpaper" and colors.white or colors.grey,
    font = { size = 13.0 },
    padding_left = 4,
  },
})
wallpaper_row:subscribe("mouse.clicked", function()
  color_schemes.save_current_scheme("wallpaper")
  close_popup()
  sbar.exec(RESTART)
end)

-- 选了 Wallpaper 才盯着壁纸：路径或修改时间变了就重载，重新取色（--key 不解码图片，很便宜）
if current_scheme == "wallpaper" and colors.wallpaper_key then
  local watcher = sbar.add("item", "theme.wallpaper_watch", { drawing = false, updates = true, update_freq = 30 })
  -- 不订 space_change：换壁纸不会跟着切空间发生，30 秒一次够了
  watcher:subscribe({ "routine", "system_woke" }, function()
    sbar.exec(color_schemes.WALLPAPER_HELPER .. " --key", function(key)
      key = tostring(key or ""):gsub("%s+$", "")
      if key ~= "" and key ~= colors.wallpaper_key then
        sbar.exec(RESTART)
      end
    end)
  end)
end

-- 主题行：右键打开时才建、只建当前明 / 暗那一组，关掉就删。
-- 以前 45 个常驻：sketchybar 2.24 每个组件一个窗口，重载时都要重建
local function create_theme_item(key, current)
  local scheme = color_schemes.schemes[key]
  local is_selected = (key == current)
  local item = sbar.add("item", "theme.row." .. key, {
    position = "popup." .. apple_bracket.name,
    background = popup.ROW,
    icon = {
      string = is_selected and "●" or "○",
      color = scheme.light and scheme.orange or scheme.blue,
      font = { size = 9.0 },
      padding_left = popup.INSET,
      padding_right = 0,
    },
    label = {
      string = scheme.name,
      color = is_selected and colors.white or colors.grey,
      font = { size = 13.0 },
      padding_left = 4,
    },
  })
  item:subscribe("mouse.clicked", function()
    color_schemes.save_current_scheme(key)
    close_popup()
    sbar.exec(RESTART)
  end)
end

local function build_theme_rows()
  drop_theme_rows()
  theme_rows = true
  local current = color_schemes.get_current_scheme()
  for _, key in ipairs(show_light_mode and light_themes or dark_themes) do
    create_theme_item(key, current)
  end
  popup.gap(apple_bracket.name, "theme.row.gap") -- 主题行是后加的，底部留白跟着它们一起建、一起删
end

-- Mode toggle click handler：弹窗开着就换成另一组
mode_toggle:subscribe("mouse.clicked", function()
  show_light_mode = not show_light_mode
  save_mode_preference(show_light_mode)

  mode_toggle:set({
    label = { string = (show_light_mode and "浅色" or "深色") .. "  ⇄" },
  })

  if theme_rows then
    build_theme_rows()
  end
end)

-- 左键：Apple 菜单；右键：主题弹窗（开着再点就关）
apple:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" then
    if theme_rows then
      close_popup()
      return
    end
    local new_current = color_schemes.get_current_scheme()
    wallpaper_row:set({
      icon = { string = new_current == "wallpaper" and "●" or "○" },
      label = { color = new_current == "wallpaper" and colors.white or colors.grey },
    })
    build_theme_rows()
    apple_bracket:set({ popup = { drawing = true } })
  else
    sbar.exec("$CONFIG_DIR/helpers/menus/bin/menus -s 0")
  end
end)

-- Close popup when mouse exits
apple:subscribe("mouse.exited.global", close_popup)
