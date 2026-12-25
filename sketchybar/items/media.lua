local colors = require("colors")
local icons = require("icons")
local settings = require("settings")
local coerce = require("helpers.coerce")

local COVER_W = 26
-- get_artwork.sh 输出 96px；0.28 ≈ 27px，贴进 26 宽的封面槽
local ART_SCALE = 0.28
local MAX_TEXT_W = 260
-- 笔记本屏（1710 宽）上歌名最长时，歌词左边还剩 ~390pt
local MAX_LYRIC_W = 360
-- 放不下先缩一号，再放不下才截断加 …
local LYRIC_SIZES = { 12.0, 11.0 }

-- 歌名 / 艺人来自网络元数据，拼进 shell 命令要用单引号：%q 是双引号，$ 和反引号照样会被 shell 展开
local function sh_quote(s)
	return "'" .. tostring(s or ""):gsub("'", "'\\''") .. "'"
end

local function measure_text(s, size)
	if not s or s == "" then
		return 0
	end
	local w = 0
	local i = 1
	local n = #s
	while i <= n do
		local c = s:byte(i)
		if not c then
			break
		end
		local wide
		if c < 0x80 then
			wide = false
			i = i + 1
		elseif c < 0xE0 then
			wide = false
			i = i + 2
		elseif c < 0xF0 then
			wide = c >= 0xE3
			i = i + 3
		else
			wide = true
			i = i + 4
		end
		-- Maple Mono CN Bold：西文 0.6em，CJK 1.2em（TTF advance 600/1200）
		w = w + (wide and (size * 1.2) or (size * 0.6))
	end
	return math.ceil(w) + 2
end

local function column_width(title, artist)
	local w = math.max(measure_text(title, 11), measure_text(artist, 9))
	if w < 12 then
		w = 12
	end
	if w > MAX_TEXT_W then
		w = MAX_TEXT_W
	end
	return w
end

-- 歌词 → 显示文本, 字号, 宽度。整句放得下就用大号；否则缩一号；还放不下就截断加 …，
-- 西文退到最近的空格，不切在单词中间。
local function fit_lyric(line)
	for _, size in ipairs(LYRIC_SIZES) do
		local w = measure_text(line, size)
		if w <= MAX_LYRIC_W then
			return line, size, w
		end
	end
	local size = LYRIC_SIZES[#LYRIC_SIZES]
	local out, i = "", 1
	while i <= #line do
		local c = line:byte(i)
		local len = (c < 0x80 and 1) or (c < 0xE0 and 2) or (c < 0xF0 and 3) or 4
		local nxt = out .. line:sub(i, i + len - 1)
		if measure_text(nxt .. "…", size) > MAX_LYRIC_W then
			break
		end
		out, i = nxt, i + len
	end
	local word = out:match("^(.*%S)%s+%S*$")
	if word and #word >= #out * 0.6 then
		out = word
	end
	out = out .. "…"
	return out, size, measure_text(out, size)
end

-- Felix 顺序：position=right 先加的在最右 → [双行字 | 封面]
-- 封面必须走 icon.background.image：item 的 background.image 会在
-- 含 padding 的整块背景里居中，往左盖住标题/艺人。
local media_cover = sbar.add("item", "media.cover", {
	position = "right",
	drawing = false,
	width = COVER_W,
	padding_left = 0,
	padding_right = 5,
	background = {
		drawing = false,
		color = colors.transparent,
		border_width = 0,
		image = { drawing = false },
	},
	icon = {
		string = "􀑪",
		font = { family = settings.font.text, size = 12 },
		color = colors.white,
		drawing = true,
		width = COVER_W,
		align = "center",
		padding_left = 0,
		padding_right = 0,
		background = {
			drawing = true,
			color = colors.transparent,
			height = COVER_W,
			corner_radius = 6,
			image = {
				string = "",
				scale = ART_SCALE,
				corner_radius = 6,
				drawing = false,
			},
		},
	},
	label = { drawing = false, padding_left = 0, padding_right = 0 },
	updates = true,
	popup = {
		align = "center",
		horizontal = true,
		height = 28,
	},
})

-- 封面和字之间的固定空隙。不能写在 title.padding_right 上：
-- 艺人 width=0 会跟着封面左缘走，右 padding 会把艺人整列往右推进封面。
-- 原来 width=8 实测只剩约 1pt，长标题被截断的末字贴着封面；13 时可视约 5pt。
local media_gap = sbar.add("item", "media.gap", {
	position = "right",
	drawing = false,
	width = 13,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	label = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	background = { drawing = false },
})

-- position=right：封面已钉在最右。艺人 width=0 贴在封面左缘，
-- 标签往左画；标题随后加，和艺人落在同一列，变长只往左伸。
local media_artist = sbar.add("item", "media.artist", {
	position = "right",
	drawing = false,
	width = 0,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	label = {
		string = "",
		font = { family = settings.font.text, style = "Bold", size = 9.0 },
		color = colors.with_alpha(colors.white, 0.5),
		width = 12,
		align = "left",
		padding_left = 0,
		padding_right = 0,
		y_offset = 6,
	},
	scroll_texts = true,
})

local media_title = sbar.add("item", "media.title", {
	position = "right",
	drawing = false,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	label = {
		string = "",
		font = { family = settings.font.text, style = "Bold", size = 11.0 },
		color = colors.white,
		width = 12,
		align = "left",
		padding_left = 0,
		padding_right = 0,
		y_offset = -5,
	},
	scroll_texts = true,
})

-- 频谱锚点：歌词区的右缘。波形不画在栏里（栏每次更新都要重画组件窗口，30fps 时 sketchybar +18%），
-- 由 helpers/viz_overlay 开一块透明小窗，从这里往左铺一条波形带，垫在歌词文字下面。
-- 宽 0，不占位置，本身从不刷新。
local media_viz = sbar.add("item", "media.viz", {
	position = "right",
	drawing = false,
	width = 0,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	label = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	background = { drawing = false },
})

-- 歌词换句 / 封面换图时戳一下 viz_overlay（USR1），让它马上重查歌词宽度和封面颜色，不等下一轮轮询
local viz_on = false
local function viz_poke()
	if viz_on then
		sbar.exec("killall -USR1 viz_overlay 2>/dev/null")
	end
end

-- 歌词在标题左侧再加，封面和双行都不会被挤走。
local media_lyric_gap = sbar.add("item", "media.lyric_gap", {
	position = "right",
	drawing = false,
	width = 14,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	label = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	background = { drawing = false },
})

local media_lyric = sbar.add("item", "media.lyric", {
	position = "right",
	drawing = false,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false, width = 0, padding_left = 0, padding_right = 0 },
	label = {
		string = "",
		font = { family = settings.font.text, style = "SemiBold", size = LYRIC_SIZES[1] },
		color = colors.with_alpha(colors.white, 0.78),
		width = 12,
		align = "left",
		padding_left = 0,
		padding_right = 0,
		y_offset = 0,
	},
	scroll_texts = true,
})

sbar.add("item", "media.padding", {
	position = "right",
	width = settings.group_paddings,
})

local function popup_btn(name, icon)
	return sbar.add("item", name, {
		position = "popup.media.cover",
		icon = {
			string = icon,
			font = { family = settings.font.text, size = 14 },
			color = colors.white,
			padding_left = 10,
			padding_right = 10,
		},
		label = { drawing = false },
	})
end

local popup_prev = popup_btn("media.popup.prev", icons.media.back)
local popup_toggle = popup_btn("media.popup.toggle", icons.media.play_pause)
local popup_next = popup_btn("media.popup.next", icons.media.forward)

local last_key = ""
local last_track = ""
local visible = false
local art_inflight = false
local art_queued = nil
local art_tries = 0
local cur_app = ""
local cur_title = ""
local cur_title_shown = ""
local cur_artist = ""
local cur_playing = false
local lyric_line = ""
local lyric_on = false
local text_w_track = 12
local lyric_inflight = false
local lyric_rows = {}
local lyric_state = "idle" -- idle | loading | ready | miss
local lyric_gen = 0
local lyric_sync = 0
local lyric_retries = 0
local tick_id = 0
local tick_lyric
local kick_lyric -- 立刻对一次时间并重排定时器（切歌 / 歌词到手 / 恢复播放时用）

local function show_icon_fallback()
	media_cover:set({
		background = { image = { drawing = false } },
		icon = {
			string = "􀑪",
			drawing = true,
			background = { image = { drawing = false } },
		},
	})
	viz_poke()
end

local function show_artwork(path)
	media_cover:set({
		background = { image = { drawing = false } },
		icon = {
			string = " ",
			drawing = true,
			background = {
				image = {
					string = path,
					drawing = true,
					scale = ART_SCALE,
					corner_radius = 6,
				},
			},
		},
	})
	viz_poke()
end

local function refresh_artwork(app, title)
	app = app or "Media"
	title = title or ""
	if art_inflight then
		art_queued = { app, title }
		return
	end
	art_inflight = true
	local req = app .. "|" .. title
	-- 带上标题：nowplaying-cli 的封面只在标题对得上时才用（防止拿到别的 App 的封面）
	sbar.exec("$CONFIG_DIR/helpers/get_artwork.sh " .. sh_quote(app) .. " " .. sh_quote(title), function(output)
		art_inflight = false
		local path = coerce.text(output):match("([^\r\n]+)") or "NONE"
		local ok = path and path ~= "NONE" and path ~= ""
		if ok then
			show_artwork(path)
			art_tries = 0
		else
			show_icon_fallback()
			art_tries = art_tries + 1
		end
		if art_queued then
			local queued = art_queued
			art_queued = nil
			if (queued[1] .. "|" .. queued[2]) ~= req then
				refresh_artwork(queued[1], queued[2])
				return
			end
		end
		if not ok and art_tries < 2 and last_track == req then
			sbar.delay(1.5, function()
				if last_track == req and not art_inflight then
					refresh_artwork(app, title)
				end
			end)
		end
	end)
end

local function trim(s)
	return ((s or ""):match("^%s*(.-)%s*$")) or ""
end

-- 只在播放时跑 viz_overlay（它拉起 cava，tap 抓系统输出；sketchybar 要在「仅系统录音」里允许）
local VIZ = "$CONFIG_DIR/helpers/viz_overlay"
-- 背景带要压得住歌词：线和填充都淡（封面取不到颜色时用主题蓝）；
-- 窗口宽 = 歌词最长 + 歌词与标题的空隙 + 左边渐隐留白，可见范围由 viz_overlay 贴着歌词伸缩
local VIZ_ARGS = string.format(
	"0x%08x 0x%08x %d media.lyric media.cover",
	colors.with_alpha(colors.blue, 0.35),
	colors.with_alpha(colors.blue, 0.28),
	MAX_LYRIC_W + 14 + 16
)
local VIZ_CMD = VIZ .. "/bin/viz_overlay media.viz " .. VIZ .. "/cava.conf " .. VIZ_ARGS .. " >/dev/null 2>&1 &"
sbar.exec("killall viz_overlay 2>/dev/null") -- reload 前留下的
local heal_tries = 0 -- 连续补了几次（见 update 里的自愈）

local function set_viz(on)
	if on == viz_on then
		return
	end
	viz_on = on
	heal_tries = 0
	media_viz:set({ drawing = on })
	if on then
		sbar.exec("killall viz_overlay 2>/dev/null; " .. VIZ_CMD)
	else
		sbar.exec("killall viz_overlay 2>/dev/null")
	end
end

local function set_visible(show)
	if visible == show then
		return
	end
	visible = show
	media_cover:set({ drawing = show })
	media_gap:set({ drawing = show })
	media_title:set({ drawing = show })
	media_artist:set({ drawing = show })
	if not show then
		media_lyric:set({ drawing = false })
		media_lyric_gap:set({ drawing = false })
		lyric_on = false
	end
end

local function paint_text()
	local shown = cur_title_shown
	local w = column_width(shown, cur_artist)
	if w > text_w_track then
		text_w_track = w
	end
	local title_c = cur_playing and colors.white or colors.with_alpha(colors.white, 0.7)
	local artist_c = cur_playing and colors.with_alpha(colors.white, 0.65) or colors.with_alpha(colors.white, 0.5)
	media_title:set({
		label = { string = shown, color = title_c, width = text_w_track },
	})
	media_artist:set({
		label = { string = cur_artist, color = artist_c, width = text_w_track },
	})
end

local function lyric_color()
	return cur_playing and colors.with_alpha(colors.white, 0.78) or colors.with_alpha(colors.white, 0.55)
end

local function paint_lyric(line)
	if line == lyric_line and (line ~= "") == lyric_on then
		if lyric_on then
			media_lyric:set({ label = { color = lyric_color() } })
		end
		return
	end
	lyric_line = line
	local show = visible and line ~= ""
	lyric_on = show
	if not show then
		media_lyric:set({ drawing = false, label = { string = "" } })
		media_lyric_gap:set({ drawing = false })
		viz_poke()
		return
	end
	local text, size, w = fit_lyric(line)
	media_lyric_gap:set({ drawing = true })
	-- 新句从 25% 透明度、沉 3pt 起步，~130ms 内上浮到位；起点不是全透明，否则肉眼上又晚了一拍。
	-- 宽度不参与动画：逐帧改宽会让右侧整排组件逐帧重排，怀疑和 sketchybar 的 double-free 崩溃有关（未证实），先不冒险
	media_lyric:set({
		drawing = true,
		label = {
			string = text,
			width = math.max(w, 12),
			font = { size = size },
			color = colors.with_alpha(colors.white, 0.25),
			y_offset = -3,
		},
	})
	viz_poke()
	sbar.animate("tanh", 8, function()
		media_lyric:set({ label = { color = lyric_color(), y_offset = 0 } })
	end)
end

local function parse_idx(out)
	local rows = {}
	for line in (out or ""):gmatch("[^\r\n]+") do
		if line == "MISS" or line == "EMPTY" then
			return nil
		end
		local t, s = line:match("^([%d%.]+)\t(.*)$")
		t = tonumber(t)
		if t and s then
			rows[#rows + 1] = { t, s }
		end
	end
	if #rows == 0 then
		return nil
	end
	return rows
end

-- 取到的 pos 已经是 ~0.1s 前的；加上提前量，歌词才不会比人声慢半拍（嫌早就调小）
local LYRIC_LEAD = 0.45
-- 每隔这么久重新对一次时间（主要纠正拖进度条；暂停 / 继续有通知事件）；期间的换句靠本地定时器，不再每句都问 osascript
local LYRIC_RESYNC = 7

-- 当前句的行号（0 = 还没唱到第一句）
local function lyric_index(t)
	local cur = 0
	for i = 1, #lyric_rows do
		if lyric_rows[i][1] > t then
			break
		end
		cur = i
	end
	return cur
end

local LYRIC_RETRY = 20

local function load_lyrics()
	if cur_title == "" and cur_artist == "" then
		lyric_state = "miss"
		return
	end
	lyric_state = "loading"
	local gen = lyric_gen
	sbar.exec(
		"$CONFIG_DIR/helpers/get_lyrics.sh dump " .. sh_quote(cur_title) .. " " .. sh_quote(cur_artist) .. " " .. sh_quote(cur_app),
		function(out)
			if gen ~= lyric_gen then
				return
			end
			if coerce.text(out):match("^BUSY") then
				-- 别处正在抓 / 网络出错：不是真没有，隔一会儿再来一次
				lyric_state = "miss"
				if lyric_retries < 3 then -- 网易云被限流时每首歌最多多试 3 次，别一直敲它
					lyric_retries = lyric_retries + 1
					sbar.delay(LYRIC_RETRY, function()
						if gen == lyric_gen then
							load_lyrics()
						end
					end)
				end
				return
			end
			local rows = parse_idx(out)
			if rows then
				lyric_rows = rows
				lyric_state = "ready"
				kick_lyric()
			else
				lyric_rows = {}
				lyric_state = "miss"
			end
		end
	)
end

-- pos：get_media.sh 顺手带回的播放位置（秒），有就直接拿来对歌词，省一次 osascript
local function apply(state, app, title, artist, pos)
	state = trim(state)
	title = trim(title)
	artist = trim(artist)
	if title == "null" then
		title = ""
	end
	if artist == "null" then
		artist = ""
	end

	if not state or state == "stopped" or (title == "" and artist == "") then
		set_visible(false)
		set_viz(false)
		last_key = ""
		last_track = ""
		cur_title = ""
		lyric_line = ""
		lyric_rows = {}
		lyric_state = "idle"
		lyric_gen = lyric_gen + 1
		text_w_track = 12
		return
	end

	local playing = (state == "playing")
	local key = state .. "|" .. (app or "") .. "|" .. title .. "|" .. artist
	if key == last_key then
		if pos and playing and lyric_state == "ready" then
			kick_lyric(pos)
		end
		return
	end
	last_key = key

	set_visible(true)
	local resumed = playing and not cur_playing
	cur_app = app or "Media"
	cur_title = title
	cur_title_shown = title ~= "" and title or "正在播放"
	cur_artist = artist
	cur_playing = playing
	set_viz(playing)

	local track = (app or "") .. "|" .. title
	if track ~= last_track then
		last_track = track
		lyric_line = ""
		lyric_rows = {}
		lyric_state = "idle"
		lyric_gen = lyric_gen + 1
		lyric_retries = 0
		text_w_track = 12
		art_tries = 0
		refresh_artwork(app, title)
		paint_lyric("")
		load_lyrics()
	end

	paint_text()
	if lyric_on then
		paint_lyric(lyric_line)
	end
	popup_toggle:set({
		icon = { color = playing and colors.white or colors.grey },
	})
	if playing and lyric_state == "ready" and (resumed or pos) then
		kick_lyric(pos)
	end
end

local function apply_env(env)
	local info = env and env.INFO
	if type(info) ~= "table" then
		return false
	end
	apply(info.state, info.app, info.title, info.artist)
	return true
end

local function parse(out)
	out = coerce.text(out)
	if out == "" then
		return nil
	end
	local state, app, title, artist, ms = out:match("^([^|]*)|([^|]*)|([^|]*)|([^|\r\n]*)|?(%d*)")
	ms = tonumber(ms)
	return state, app, title, artist, ms and ms / 1000
end

local inflight = false
local pending = false
-- 播放 / 暂停 / 切歌靠下面的通知事件；轮询只是兜底（浏览器等只有 nowplaying-cli 看得到的来源、漏掉的通知）
local WATCHDOG = 45
local watch_id = 0 -- 只认最后一次排的兜底：事件触发的 update 不会叠出好几条轮询链

local function update()
	if inflight then
		pending = true
		return
	end
	inflight = true
	sbar.exec("$CONFIG_DIR/helpers/get_media.sh", function(out)
		inflight = false
		local was_on = viz_on
		if coerce.text(out):match("%S") then
			apply(parse(out))
		end
		-- cava 的 tap 在睡眠唤醒 / 换输出设备后可能断掉，viz_overlay 跟着退出：还在放就补一个。
		-- 这一轮刚 set_viz 起的不补（那个 shell 还没把它拉起来，pgrep 看不到会补出第二个）；
		-- 连补 3 次都没活下来（多半没有录音权限）就不再试，下次播放 / 暂停时 set_viz 清零
		if was_on and viz_on and heal_tries < 3 then
			sbar.exec("pgrep -x viz_overlay >/dev/null && echo up || { " .. VIZ_CMD .. " echo healed; }", function(r)
				if coerce.text(r):match("healed") then
					heal_tries = heal_tries + 1
				else
					heal_tries = 0
				end
			end)
		end
		if pending then
			pending = false
			update()
		else
			watch_id = watch_id + 1
			local id = watch_id
			sbar.delay(WATCHDOG, function()
				if id == watch_id then
					update()
				end
			end)
		end
	end)
end

media_cover:subscribe("media_change", function(env)
	apply_env(env)
end)

-- Music / Spotify 播放、暂停、切歌时会发分布式通知：sketchybar 自己就能订（--add event 名字 通知名），不用另起监听进程。
-- 唤醒后也查一次：cava 的 tap 睡眠后会断，靠 update 里的自愈补 viz_overlay
sbar.add("event", "music_change", "com.apple.Music.playerInfo")
sbar.add("event", "spotify_change", "com.spotify.client.PlaybackStateChanged")
media_cover:subscribe({ "music_change", "spotify_change", "system_woke" }, function()
	update()
end)

function tick_lyric(pos)
	local id = tick_id
	local function later(d)
		sbar.delay(d, function()
			if id == tick_id then
				tick_lyric()
			end
		end)
	end
	if not visible or cur_title == "" then
		later(2)
		return
	end
	if lyric_state == "miss" then
		later(8)
		return
	end
	if lyric_state ~= "ready" then
		if lyric_state ~= "loading" then
			load_lyrics()
		end
		later(1)
		return
	end
	if not cur_playing then
		if lyric_on then
			paint_lyric(lyric_line)
		end
		later(2)
		return
	end
	local gen = lyric_gen
	local function sync_to(p)
		local t = p + LYRIC_LEAD
		local i = lyric_index(t)
		paint_lyric(i > 0 and lyric_rows[i][2] or "")
		-- 本窗口内的后续换句：相对这次对时的偏移各挂一个定时器，没有累计误差
		lyric_sync = lyric_sync + 1
		local sync = lyric_sync
		for j = i + 1, #lyric_rows do
			local d = lyric_rows[j][1] - t
			if d >= LYRIC_RESYNC then
				break
			end
			local text = lyric_rows[j][2]
			sbar.delay(d, function()
				if sync == lyric_sync and gen == lyric_gen and cur_playing then
					paint_lyric(text)
				end
			end)
		end
		later(LYRIC_RESYNC)
	end
	if pos then
		sync_to(pos)
		return
	end
	if lyric_inflight then
		later(0.4)
		return
	end
	lyric_inflight = true
	sbar.exec(
		"$CONFIG_DIR/helpers/get_lyrics.sh pos " .. sh_quote(cur_app ~= "" and cur_app or "Media"),
		function(out)
			lyric_inflight = false
			if gen ~= lyric_gen then
				later(0.4)
				return
			end
			local p = tonumber(trim(coerce.text(out)))
			if not p then
				later(1.5)
				return
			end
			sync_to(p)
		end
	)
end

function kick_lyric(pos)
	tick_id = tick_id + 1
	tick_lyric(pos)
end

update()
tick_lyric()

local function click_exec(cmd)
	sbar.exec("$CONFIG_DIR/helpers/media_ctrl.sh " .. cmd, function()
		sbar.delay(0.2, update)
	end)
end

local function on_click(env)
	if env.BUTTON == "right" then
		media_cover:set({ popup = { drawing = "toggle" } })
	else
		click_exec("toggle")
	end
end

media_cover:subscribe("mouse.clicked", on_click)
media_title:subscribe("mouse.clicked", on_click)
media_artist:subscribe("mouse.clicked", on_click)
media_lyric:subscribe("mouse.clicked", on_click)

popup_prev:subscribe("mouse.clicked", function()
	click_exec("prev")
	media_cover:set({ popup = { drawing = false } })
end)
popup_toggle:subscribe("mouse.clicked", function()
	click_exec("toggle")
	media_cover:set({ popup = { drawing = false } })
end)
popup_next:subscribe("mouse.clicked", function()
	click_exec("next")
	media_cover:set({ popup = { drawing = false } })
end)

media_cover:subscribe("mouse.exited.global", function()
	media_cover:set({ popup = { drawing = false } })
end)

-- 歌曲相关只放主屏（1 号屏，带菜单栏的那块；写 "main" 会算成第 0 位，哪都不显示）：副屏栏只留苹果 / 空间 / 前台应用 / 日期 / 电量
sbar.set("/^media\\./", { display = 1 })

-- 给 helpers/test_media_lyric.lua 用
return { fit_lyric = fit_lyric, measure_text = measure_text, MAX_LYRIC_W = MAX_LYRIC_W }
