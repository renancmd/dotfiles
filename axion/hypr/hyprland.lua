require("./modules/monitors.lua")
require("./modules/keybinds.lua")

-- Autostart
hl.on("hyprland.start", function()
  hl.exec_cmd("qs")
  hl.exec_cmd("awww-daemon")
end)

-- Enviroment Variables - Cursor
hl.env("XCURSOR_THEME", "macOS")
hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_THEME", "macOS")

-- Enviroment Variables - Hyprshot
hl.env("HYPRSHOT_DIR", os.getenv("HOME") .. "/Pictures/Screenshots/")

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 1,

        col = {
            active_border   = "rgba(F7DCDE39)",
            inactive_border = "rgba(A58A8D30)",
        },

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

      },

       input = {
        kb_layout  = "us",
        kb_variant = "altgr-intl",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
      },

    dwindle = {
      preserve_split = true
    }
})

