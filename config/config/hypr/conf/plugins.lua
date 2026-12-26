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

-- hyprtasking: the workspace overview on SUPER+Tab (binds.lua). No options
-- set, so it has the plugin's stock look and touchpad gestures.
hl.plugin.load(plugin_dir() .. "/libhyprtasking.so")
