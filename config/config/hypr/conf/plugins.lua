-- Plugins
-----------------------------------------------
-- A plugin loads only on the exact Hyprland it was built for. The deploy
-- puts it in $XDG_DATA_HOME/hypr/plugins: ansible builds it there
-- (roles/hyprtasking), nix links the store path (modules/desktop.nix).
-- permissions.lua allows the load.

local function plugin_dir()
	local dir = os.getenv("XDG_DATA_HOME")
	if dir == nil or dir == "" then
		dir = (os.getenv("HOME") or "") .. "/.local/share"
	end
	return dir .. "/hypr/plugins"
end

-- hyprtasking: the workspace overview on SUPER+Tab (binds.lua). Stock look
-- and touchpad gestures, apart from the gap below.
hl.plugin.load(plugin_dir() .. "/libhyprtasking.so")

-- The gap between tiles shows the plugin's background, a solid blue. Make
-- it as wide as the tile border (border_size, 4), in proportion to the
-- screen, so the borders cover all of it.
hl.config({
	plugin = {
		hyprtasking = {
			gap_size = 4,
			grid = { gaps_use_aspect_ratio = true },
		},
	},
})
