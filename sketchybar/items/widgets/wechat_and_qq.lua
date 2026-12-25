local icons = require("icons")
local colors = require("colors")
local settings = require("settings")
local coerce = require("helpers.coerce")

local M = {}

M.qq = sbar.add("item", "widgets.qq", {
	position = "right",
	padding_right = 7,
	icon = {
		string = icons.qq,
		font = { family = settings.font.icons, style = "Bold", size = 16.0 }, -- Nerd 字形：写死字体，别靠系统回退（装了别的 NF 会被换成小图标）
	},
	label = { font = { family = settings.font.numbers }, drawing = false },
})

M.wechat = sbar.add("item", "widgets.wechat", {
	position = "right",
	padding_left = 9,
	icon = {
		string = icons.wechat,
		font = { family = settings.font.icons, style = "Bold", size = 18.0 }, -- 字形比 QQ 矮，大两号看着才一样大
	},
	label = { font = { family = settings.font.numbers }, drawing = false },
	update_freq = 5, -- 微信和 QQ 的角标都在它的 routine 里一起查
})

-- Background around wechat + qq（系统岛）
local cap = settings.capsule or {}
local wechat_qq_bracket = sbar.add("bracket", "widgets.wechat_qq.bracket", {
	M.qq.name,
	M.wechat.name,
}, {
	background = {
		color = colors.with_alpha(colors.bg1, cap.bg_alpha or 0.32),
		border_width = 1,
		border_color = colors.with_alpha(colors.white, cap.border_alpha or 0.08),
		corner_radius = cap.corner_radius or 12,
		height = cap.height or 30,
	},
})

-- Spacing after the group (consistent with other widgets)
sbar.add("item", "widgets.wechat_qq.padding", {
	position = "right",
	width = settings.group_paddings,
})

local function status_label(out)
	local num = coerce.text(out):match('"StatusLabel"=%{ "label"="?(.-)"? %}')
	if num == "" then
		return nil
	end
	return num
end

-- 两个角标一次查完（原来两个组件各自每 5s 起一个 lsappinfo）；角标没变就不 set，不重画
local last = {}
local function show(item, out)
	local num = status_label(out)
	if last[item.name] == (num or false) then
		return
	end
	last[item.name] = num or false
	item:set({ label = { string = num or "", drawing = num ~= nil } })
end

M.wechat:subscribe({ "routine", "power_source_change", "system_woke" }, function()
	sbar.exec(
		"lsappinfo info -only StatusLabel com.tencent.xinWeChat; echo '|'; lsappinfo info -only StatusLabel com.tencent.qq",
		function(out)
			local wechat, qq = coerce.text(out):match("^(.-)|(.*)$")
			show(M.wechat, wechat)
			show(M.qq, qq)
		end
	)
end)

-- Click to focus/launch apps using stable bundle IDs
-- This avoids进程名/本地化名称差异导致的激活失败
M.qq:subscribe("mouse.clicked", function(env)
	sbar.exec([[osascript -e 'tell application id "com.tencent.qq" to activate']])
end)

M.wechat:subscribe("mouse.clicked", function(env)
	-- Use simple `open -a` for WeChat; mru-spaces 已关闭，避免了之前的空间重排问题
	sbar.exec("open -a 'WeChat'")
end)

return M
