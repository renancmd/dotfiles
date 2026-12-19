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
        gaps_in  = 6,
        gaps_out = 14,

        border_size = 2,

        col = {
            -- Gradiente frio (azul -> lilás), bordas inativas quase invisíveis
            active_border   = { colors = { "rgba(89B4FAEE)", "rgba(CBA6F7EE)" }, angle = 45 },
            inactive_border = "rgba(CDD6F41A)",
        },

        resize_on_border = true,
        extend_border_grab_area = 12,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 14,
        rounding_power = 3, -- cantos "squircle", mais suaves

        active_opacity   = 0.94,
        inactive_opacity = 0.86,

        dim_inactive = true,
        dim_strength = 0.06,

        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            offset       = "0 6",
            color          = 0x661E1E2E,
            color_inactive = 0x331E1E2E,
        },

        blur = {
            enabled           = true,
            size              = 7,
            passes            = 3,
            noise             = 0.02,
            contrast          = 0.95,
            brightness        = 0.85,
            vibrancy          = 0.2,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = false,
            popups            = true,
            special           = true,
        },
    },

    animations = {
        enabled = true,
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
        preserve_split = true,
        smart_split    = false,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        animate_manual_resizes  = true,
    },
})
