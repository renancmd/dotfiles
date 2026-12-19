-- Recriado a partir do backup do antigo keybinds.conf (30/11)

local terminal = "kitty"
local fileManager = "thunar"
local webBrowser = "firefox"

local mainMod = "SUPER"

-- Quickshell
hl.bind(mainMod .. " + 0", hl.dsp.exec_cmd("quickshell"))
hl.bind(mainMod .. " + 9", hl.dsp.exec_cmd("pkill quickshell"))

-- Launchers
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal)) -- Open the terminal
hl.bind(mainMod .. " + Q", hl.dsp.window.close()) -- Close selected window
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(webBrowser)) -- Open web browser
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager)) -- Open file manager
hl.bind(mainMod .. " + tab", hl.dsp.exec_cmd("kitty -e nvim")) -- Open Neovim
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("kitty -e btop")) -- Open btop

-- Windows flow
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true }) -- Move windows using mouse
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- Resize windows using the mouse

-- Hyprshot
hl.bind(mainMod .. " + Shift + S", hl.dsp.exec_cmd("hyprshot -m region")) -- Selectable area
hl.bind(mainMod .. " + Shift + W", hl.dsp.exec_cmd("hyprshot -m window")) -- Window
hl.bind(mainMod .. " + Shift + O", hl.dsp.exec_cmd("hyprshot -m output")) -- Whole monitor

-- Media keys / keyboard knob 
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true })

-- Workspaces
for i = 1, 5 do
    hl.bind(mainMod .. " + " .. i,             hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + Shift + " .. i,     hl.dsp.window.move({ workspace = i }))
end

-- Hyprctl
hl.bind(mainMod .. " + Shift + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
