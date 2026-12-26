-- Keybindings
-----------------------------------------------

local workspaces = require("conf.workspaces")
local mainMod    = "SUPER"
local nograb = { dont_inhibit = true }

-- Layout-specific keys live in the active layout's conf/layouts/<name>.lua
local layout = require("conf.layout")

-- The descriptions feed hyprctl binds, which is what scripts/cheatsheet.sh
-- renders
local function d(text, opts)
	local t = {}
	if opts then
		for k, v in pairs(opts) do
			t[k] = v
		end
	end
	t.description = text
	return t
end


-- System
-----------------------------------------------
local media = { locked = true, repeating = true, dont_inhibit = true }

-- lid: the laptop panel goes dark while closed. Internal panels (eDP-*) only.
local function lid(action)
	return function()
		for _, m in ipairs(hl.get_monitors()) do
			if m.name:match("^eDP") then
				hl.dispatch(hl.dsp.dpms({ action = action, monitor = m.name }))
			end
		end
	end
end

local lid_opts = { locked = true, submap_universal = true, dont_inhibit = true }
hl.bind("switch:on:Lid Switch", lid("off"), lid_opts)
hl.bind("switch:off:Lid Switch", lid("on"), lid_opts)

-- shell surfaces
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), d("launcher", nograb))
hl.bind(mainMod .. " + grave", hl.dsp.exec_cmd("noctalia msg panel-toggle session"), d("session menu", nograb))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("noctalia msg panel-toggle control-center"), d("control center", nograb))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("noctalia msg panel-toggle clipboard"), d("clipboard history", nograb))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("noctalia msg bar-toggle"), d("toggle the bar"))

hl.bind("ALT + SPACE", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), d("launcher", nograb))
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("noctalia msg panel-toggle jetblack0/quick:menu"), d("quick settings", nograb))

-- Alt+C / Alt+V copy and paste in every window. Hyprland catches the key
-- and sends the focused window the shortcut that app understands instead.
local terminals = { kitty = true }

-- Press and release the key right away.
local function tap(mods, key)
	hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
	hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
end

local function clip(key)
	return function()
		local w = hl.get_active_window()
		local mods = (w and terminals[w.class]) and "CTRL SHIFT" or "CTRL"
		tap(mods, key)
	end
end

hl.bind("ALT + C", clip("c"), d("copy"))
hl.bind("ALT + V", clip("v"), d("paste"))

-- More mac keys.
local function mac(key, shift)
	local extra = shift and " SHIFT" or ""
	return function()
		local w = hl.get_active_window()
		local mods = (w and terminals[w.class]) and "ALT" or "CTRL"
		tap(mods .. extra, key)
	end
end

hl.bind("ALT + A", mac("a"), d("select all"))
hl.bind("ALT + Z", mac("z"), d("undo"))
hl.bind("ALT + SHIFT + Z", mac("z", true), d("redo"))
hl.bind("ALT + X", mac("x"), d("cut"))
hl.bind("ALT + S", mac("s"), d("save"))
hl.bind("ALT + F", mac("f"), d("find"))
hl.bind("ALT + G", mac("g"), d("find next"))
hl.bind("ALT + SHIFT + G", mac("g", true), d("find previous"))
hl.bind("ALT + R", mac("r"), d("reload"))

-- workspace overview (hyprtasking, plugins.lua): every workspace in a grid.
-- Left-drag moves a window to another workspace, right-click enters one,
-- the same key closes it.
hl.bind(mainMod .. " + Tab", function()
	hl.plugin.hyprtasking.toggle("cursor")
end, d("workspace overview", nograb))

-- session. lock is the only one bound directly; the rest live in the session
-- panel above
hl.bind(mainMod .. " + escape", hl.dsp.exec_cmd("noctalia msg session lock"), d("lock the session"))

-- notifications
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("noctalia msg notification-clear-active"), d("dismiss notifications", nograb))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("noctalia msg notification-invoke-latest"), d("act on the latest notification", nograb))
-- do-not-disturb toggle
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("noctalia msg notification-dnd-toggle"), d("do not disturb", nograb))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("noctalia msg panel-toggle control-center notifications"), d("notification history", nograb))

hl.bind("Print", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh full"), d("screenshot the screen", nograb))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh region"), d("screenshot a region", nograb))
hl.bind(mainMod .. " + SHIFT + S",
	hl.dsp.exec_cmd("f=$(mktemp) && $HOME/.config/hypr/scripts/region-grab.sh >\"$f\" && wl-copy <\"$f\" && notify-send Screenshot \"Copied to clipboard\"; rm -f \"$f\""),
	d("copy a region screenshot", nograb))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh edit"), d("edit a region screenshot", nograb))

-- wallpapers
hl.bind(mainMod .. " + minus",
	hl.dsp.exec_cmd("noctalia msg plugin noctalia/mpvpaper:service all clear-all && noctalia msg wallpaper-random"),
	d("random wallpaper", nograb))
hl.bind(mainMod .. " + equal", hl.dsp.exec_cmd("noctalia msg panel-toggle wallpaper"), d("wallpaper picker", nograb))
hl.bind(mainMod .. " + SHIFT + equal", hl.dsp.exec_cmd("noctalia msg panel-toggle noctalia/mpvpaper:picker"),
	d("video wallpaper picker", nograb))

-- pass: the launcher's /pass dmenu entry lists the store, selection copies
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("noctalia msg panel-open launcher \"/pass \""), d("password store", nograb))

-- screen pickers, both end up in the clipboard. X for "extract text";
-- O belongs to window.pin below
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("hyprpicker -a"), d("color picker", nograb))
hl.bind(mainMod .. " + X",
	hl.dsp.exec_cmd("f=$(mktemp) && $HOME/.config/hypr/scripts/region-grab.sh >\"$f\" && tesseract \"$f\" stdout | wl-copy && notify-send OCR \"Copied to clipboard\"; rm -f \"$f\""),
	d("ocr a region to the clipboard", nograb))

-- cycle the hyprland animation set / layout
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/animation-switcher.sh --notify --next"), d("cycle the animation set", nograb))
hl.bind(mainMod .. " + SHIFT + SPACE", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/layout-switcher.sh --notify --next"), d("cycle the layout", nograb))

-- this list, searchable in the launcher
hl.bind(mainMod .. " + SHIFT + slash", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/cheatsheet.sh"), d("keybind cheatsheet", nograb))

-- night light toggle
hl.bind(mainMod .. " + SHIFT + Prior", hl.dsp.exec_cmd("noctalia msg nightlight-toggle"), d("night light", nograb))

-- trackpad on/off.
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/trackpad-toggle.sh"), d("toggle the trackpad", nograb))
hl.bind("XF86TouchpadToggle", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/trackpad-toggle.sh"), d("toggle the trackpad", { locked = true, dont_inhibit = true }))

-- volume and brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up"), d("volume up", media))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down"), d("volume down", media))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("noctalia msg volume-mute"), d("mute", { locked = true, dont_inhibit = true }))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("noctalia msg mic-mute"), d("mute the mic", { locked = true, dont_inhibit = true }))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("noctalia msg brightness-up"), d("brightness up", media))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"), d("brightness down", media))
hl.bind(mainMod .. " + End", hl.dsp.exec_cmd("noctalia msg volume-up"), d("volume up", nograb))
hl.bind(mainMod .. " + Delete", hl.dsp.exec_cmd("noctalia msg volume-down"), d("volume down", nograb))
hl.bind(mainMod .. " + Home", hl.dsp.exec_cmd("noctalia msg volume-mute"), d("mute", nograb))

-- media playback, whatever is playing (mpris), focused or not
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("noctalia msg media toggle"), d("play or pause", { locked = true, dont_inhibit = true }))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("noctalia msg media toggle"), d("play or pause", { locked = true, dont_inhibit = true }))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("noctalia msg media next"), d("next track", { locked = true, dont_inhibit = true }))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("noctalia msg media previous"), d("previous track", { locked = true, dont_inhibit = true }))
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("noctalia msg media stop"), d("stop playback", { locked = true, dont_inhibit = true }))

-- dedicated lock and search keys. The lock key (XF86ScreenSaver) never
-- matches by name, so it binds by keycode: KEY_SCREENLOCK 152 + 8.
hl.bind("code:160", hl.dsp.exec_cmd("noctalia msg session lock"), d("lock the session", nograb))
hl.bind("XF86Search", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), d("launcher", nograb))


-- Layout
-----------------------------------------------
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), d("close the window", nograb))
hl.bind("ALT + Q", hl.dsp.window.close(), d("close the window", nograb))
hl.bind(mainMod .. " + slash", hl.dsp.window.float(), d("toggle floating", nograb))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(), d("fullscreen", nograb))
hl.bind(mainMod .. " + O", hl.dsp.window.pin(), d("pin the window", nograb))
hl.bind(mainMod .. " + M", workspaces.hide(), d("hide the window", nograb))
hl.bind(mainMod .. " + SHIFT + M", workspaces.restore(), d("bring back the hidden windows", nograb))
-- When in peek mode, Super+M to bring back the focused window. Super+Shift+M
-- while peeking brings everything back and closes it too. The peek stays open
-- while anything is left. When the last one comes back, the peek closes by itself.
hl.bind(mainMod .. " + CTRL + M", workspaces.peek(), d("peek at the hidden windows", nograb))

if layout.binds then
	layout.binds({ mod = mainMod, nograb = nograb, d = d })
end

hl.bind(mainMod .. " + G", hl.dsp.group.toggle(), d("toggle grouping", nograb))
-- cycle the group's windows
hl.bind(mainMod .. " + bracketright", hl.dsp.group.next(), d("next window in the group", nograb))
hl.bind(mainMod .. " + bracketleft", hl.dsp.group.prev(), d("previous window in the group", nograb))

local notify_tag = "$HOME/.config/hypr/scripts/notify-tag.sh"
local function submode(name, hint)
	return function()
		hl.dispatch(hl.dsp.submap(name))
		hl.exec_cmd(string.format("%s submode show -t 0 '%s submode' '%s'", notify_tag, name, hint))
	end
end
local function submode_leave()
	hl.dispatch(hl.dsp.submap("reset"))
	hl.exec_cmd(notify_tag .. " submode close")
end

-- resize submode
hl.bind(mainMod .. " + R", submode("resize", "hjkl resizes, esc leaves"), d("resize submode"))
hl.define_submap("resize", function()
	hl.bind("l", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), d("wider", { repeating = true }))
	hl.bind("h", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), d("narrower", { repeating = true }))
	hl.bind("k", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), d("taller", { repeating = true }))
	hl.bind("j", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), d("shorter", { repeating = true }))
	hl.bind("escape", submode_leave, d("leave the submode"))
end)

-- directional-swap submode
hl.bind(mainMod .. " + A", submode("swap", "hjkl throws the window, esc leaves"), d("swap submode"))
hl.define_submap("swap", function()
	hl.bind("h", hl.dsp.window.swap({ direction = "l" }), d("throw the window left"))
	hl.bind("j", hl.dsp.window.swap({ direction = "d" }), d("throw the window down"))
	hl.bind("k", hl.dsp.window.swap({ direction = "u" }), d("throw the window up"))
	hl.bind("l", hl.dsp.window.swap({ direction = "r" }), d("throw the window right"))
	hl.bind("escape", submode_leave, d("leave the submode"))
end)


-- Workspaces
-----------------------------------------------
for n = 1, 10 do
	local key = n % 10
	hl.bind(mainMod .. " + " .. key, workspaces.focus(n), nograb)
	hl.bind(mainMod .. " + SHIFT + " .. key, workspaces.move(n, true), nograb)
	hl.bind(mainMod .. " + CTRL + SHIFT + " .. key, workspaces.move(n, false), nograb)
end

-- relative moves
hl.bind(mainMod .. " + SHIFT + H", workspaces.focus_relative(-1), d("previous workspace", nograb))
hl.bind(mainMod .. " + SHIFT + L", workspaces.focus_relative(1), d("next workspace", nograb))
hl.bind(mainMod .. " + CTRL + H", workspaces.move_relative(-1, true), d("take the window a workspace left", nograb))
hl.bind(mainMod .. " + CTRL + L", workspaces.move_relative(1, true), d("take the window a workspace right", nograb))
hl.bind(mainMod .. " + CTRL + SHIFT + H", workspaces.move_relative(-1, false), d("send the window a workspace left", nograb))
hl.bind(mainMod .. " + CTRL + SHIFT + L", workspaces.move_relative(1, false), d("send the window a workspace right", nograb))

-- move/resize windows by dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), d("drag the window", { mouse = true, dont_inhibit = true }))
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), d("drag-resize the window", { mouse = true, dont_inhibit = true }))

-- multi-monitor
hl.bind(mainMod .. " + CTRL + J", hl.dsp.focus({ monitor = "+1" }), d("focus the next monitor", nograb))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.focus({ monitor = "-1" }), d("focus the previous monitor", nograb))
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.window.move({ monitor = "+1", follow = true }),
	d("send window to the next monitor"))


-- Programs
-----------------------------------------------
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("kitty"), d("terminal"))
