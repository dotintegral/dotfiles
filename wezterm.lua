local wezterm = require("wezterm")

local config = wezterm.config_builder()
local wallpaper = (os.getenv("HOME") or "") .. "/style/wallpapers/terminal-background.png"

config.font = wezterm.font("Fira Code")

config.font_size = 11.5

config.initial_cols = 160
config.initial_rows = 64

local everforest_colors = {
	foreground = "#d3c6aa",
	background = "#252d34",
	ansi = {
		"#475258", -- color0
		"#e67e80", -- color1
		"#a7c080", -- color2
		"#dbbc7f", -- color3
		"#7fbbb3", -- color4
		"#d699b6", -- color5
		"#83c092", -- color6
		"#d3c6aa", -- color7
	},
	brights = {
		"#a7afa1", -- color8
		"#e56058", -- color9
		"#90a030", -- color10
		"#d5a236", -- color11
		"#5392c0", -- color12
		"#d06fb6", -- color13
		"#58a47e", -- color14
		"#eeebde", -- color15
	},
}

config.color_scheme = "Catppuccin Mocha"

config.window_background_opacity = 1.0
config.text_background_opacity = 1.0
config.background = {
	-- Wallpaper layer, darkened but not transparent
	{
		source = { File = wallpaper },
		width = "Cover",
		height = "Cover",
		horizontal_align = "Center",
		vertical_align = "Middle",
		repeat_x = "NoRepeat",
		repeat_y = "NoRepeat",
		opacity = 1.0,
		hsb = { brightness = 1, saturation = 1, hue = 1 },
	},
	-- Top tint to dim the wallpaper while keeping the window opaque
	{
		source = { Color = "#1c1615" },
		width = "100%",
		height = "100%",
		opacity = 0.78,
	},
}

config.use_ime = true

config.default_prog = { "/bin/zsh", "-l", "-c", "/opt/homebrew/bin/tmux new-session -A -s main; exec /bin/zsh -l" }

config.enable_tab_bar = false
config.freetype_load_target = "HorizontalLcd"

config.font_rules = {
	{
		italic = false,
		intensity = "Bold",
		font = wezterm.font({
			family = "Fira Code",
			weight = "Bold",
		}),
	},
	{
		italic = false,
		intensity = "Normal",
		font = wezterm.font({
			family = "Fira Code",
			weight = "DemiBold",
		}),
	},
}

local function runs(info, name)
	if not info then
		return false
	end
	if (info.executable or ""):find(name) then
		return true
	end
	for _, child in pairs(info.children or {}) do
		if runs(child, name) then
			return true
		end
	end
	return false
end

local function newline_in_claude(window, pane)
	local info = pane:get_foreground_process_info()
	if runs(info, "claude") then
		window:perform_action(wezterm.action.SendString("\x1b\r"), pane)
	elseif runs(info, "tmux") then
		window:perform_action(wezterm.action.SendString("\x1b[13;5u"), pane)
	else
		window:perform_action(wezterm.action.SendKey({ key = "Enter" }), pane)
	end
end

config.keys = {
	{ key = "Enter", mods = "CTRL", action = wezterm.action_callback(newline_in_claude) },
	{ key = "Enter", mods = "CMD", action = wezterm.action_callback(newline_in_claude) },
	{
		key = "r",
		mods = "CMD|SHIFT",
		action = wezterm.action.ReloadConfiguration,
	},
	{
		key = "s",
		mods = "CMD",
		action = wezterm.action.SendKey({ key = "s", mods = "CTRL" }),
	},
}

return config
