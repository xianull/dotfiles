-- 加载哪些组件由方案决定（helpers/layout.lua），默认就是下面这份
-- Media last: no capsule; cover stays right, text grows left
for _, mod in ipairs(require("helpers.layout").list("items", {
  "items.apple",
  "items.menus",
  "items.spaces",
  "items.front_app",
  "items.calendar",
  "items.widgets",
  "items.media",
})) do
  require(mod)
end

-- Capsule backgrounds — 左栏统一；日历单独；媒体默认无胶囊
local capsule = require("helpers.capsule")

-- Left: Apple + spaces + menus + stack + front_app
sbar.add("bracket", "bg_left", {
  "apple",
  '/space\\..*/',
  '/menu\\..*/',
  "front_app.stack",
  "front_app",
}, {
  background = capsule("left"),
  padding_right = 0,
})

-- Calendar alone
sbar.add("bracket", "bg_cal", {
  '/calendar.*/', -- 居中时还有一个 calendar.date
}, {
  background = capsule("calendar"),
})

-- 没有底栏的方案要给媒体也垫一块（capsule.media），否则歌名直接压在壁纸上，换个壁纸就可能看不清
if require("settings").capsule.media then
  sbar.add("bracket", "bg_media", {
    "media.padding", "media.lyric", "media.lyric_gap", "media.title", "media.artist", "media.gap", "media.cover",
  }, {
    background = capsule("media"),
  })
end
