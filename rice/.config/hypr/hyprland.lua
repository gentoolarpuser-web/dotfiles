-- 1. Monitor setup (100Hz external + laptop)
hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@100", position = "1920x0", scale = 1 })

-- 2. Autostart core rice daemons
hl.on("hyprland.start", function()
  hl.exec_cmd("waybar")
  hl.exec_cmd("awww-daemon")
  hl.exec_cmd("swaync")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-- 3. Visuals, gaps, borders & blur
hl.config({
  general = {
    gaps_in = 6,
    gaps_out = 12,
    border_size = 2,
    col = {
      active_border = { colors = { "rgba(cba6f7ee)", "rgba(89b4faee)" }, angle = 45 },
      inactive_border = "rgba(313244aa)",
    },
    layout = "dwindle",
  },

  decoration = {
    rounding = 12,
    active_opacity = 0.96,
    inactive_opacity = 0.88,
    blur = {
      enabled = true,
      size = 6,
      passes = 3,
    },
  },

  animations = {
    enabled = true,
  },

  input = {
    kb_layout = "us",
    follow_mouse = 1,
  },
})

-- 4. Curves & Animations
hl.curve("snappy", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "snappy", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "snappy", style = "slide" })

-- 5. Hyprland Default Keybindings
local mod = "SUPER"

-- Core defaults
hl.bind(mod .. " + Q", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(mod .. " + E", hl.dsp.exec_cmd("dolphin"))
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + R", hl.dsp.exec_cmd("/home/nyq/.local/bin/qwall"))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))

-- Move focus with SUPER + arrow keys
hl.bind(mod .. " + left", hl.dsp.focus({ direction = "l" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "r" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "u" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "d" }))

-- Switch workspaces with SUPER + [0-9]
for i = 1, 9 do
  hl.bind(mod .. " + " .. tostring(i), hl.dsp.focus({ workspace = i }))
  hl.bind(mod .. " + SHIFT + " .. tostring(i), hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + 0", hl.dsp.focus({ workspace = 10 }))
hl.bind(mod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

-- Scroll through workspaces with SUPER + mouse wheel
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with SUPER + Left/Right mouse button
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Pin workspaces to monitors
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "3", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "4", monitor = "HDMI-A-1", default = true })
hl.workspace_rule({ workspace = "5", monitor = "HDMI-A-1" })

-- Keep single tiled windows neatly sized, but allow full resizing when 2+ windows open
hl.window_rule({
  match = { class = "^(kitty)$", workspace = "w[tv1]" },
  pseudo = true,
  size = "960 620",
})

-- PipeWire hardware volume & mute keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { repeat_key = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeat_key = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))

-- PipeWire hardware volume & mute keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { repeat_key = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeat_key = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))

hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/qsounds")


-- Performance tuning for AMD Vega iGPU

-- Custom Q-Suite & Launcher Keybinds
hl.bind(mod .. " + A", hl.dsp.exec_cmd("/home/nyq/.local/bin/qpanel"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd("/home/nyq/.local/bin/qcava"))
hl.bind(mod .. " + M", hl.dsp.exec_cmd("/home/nyq/.local/bin/qlyrics"))
hl.bind(mod .. " + R", hl.dsp.exec_cmd("/home/nyq/.local/bin/qwall"))
hl.bind(mod .. " + T", hl.dsp.exec_cmd("/home/nyq/.local/bin/rice -menu"))

-- Custom Q-Suite, Rice & Launcher Keybinds
hl.bind(mod .. " + A", hl.dsp.exec_cmd("/home/nyq/.local/bin/qpanel"))
hl.bind(mod .. " + T", hl.dsp.exec_cmd("/home/nyq/.local/bin/rice -menu"))
hl.bind(mod .. " + B", hl.dsp.exec_cmd("/home/nyq/.local/bin/qcava"))
hl.bind(mod .. " + M", hl.dsp.exec_cmd("/home/nyq/.local/bin/qlyrics"))
hl.bind(mod .. " + D", hl.dsp.exec_cmd("rofi -show drun -theme /home/nyq/.config/rofi/dmenu.rasi"))
hl.dsp.exec_cmd("/home/nyq/.local/bin/qsounds")
