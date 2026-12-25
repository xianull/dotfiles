-- 弹窗共用的行样式：行高、上下留白、分隔线都从这里来，别在组件里各写各的。
-- sketchybar 的格高 = max(popup.height, 行自身高度)：把 popup.height 压到 GAP，普通行靠透明背景撑到 ROW_H，
-- 留白和分隔线就只占 GAP 那么高。
local colors = require("colors")

-- INSET 7：default.lua 给每行两侧还有 5pt padding，加起来文字离弹窗边 12pt
local M = { GAP = 8, INSET = 7 }
M.ROW = { drawing = true, color = colors.transparent, height = 24 }

function M.gap(host, name)
  local props = { position = "popup." .. host, icon = { drawing = false }, label = { drawing = false }, background = { drawing = false } }
  if name then return sbar.add("item", name, props) end
  return sbar.add("item", props)
end

function M.divider(host, width)
  return sbar.add("item", {
    position = "popup." .. host,
    width = width,
    icon = { drawing = false },
    label = { drawing = false },
    background = { drawing = true, color = colors.with_alpha(colors.white, 0.1), height = 1 },
  })
end

return M
