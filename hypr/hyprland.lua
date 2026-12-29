-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")
require("hyprland.animations")
require("hyprland.binds")
require("hyprland.environmentVariables")
require("hyprland.shader")

-- Theme colors from palette/TEMPLATE.md.
local theme = require("hyprland.theme")

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

local mode  = "3200x2000@165"
local scale = "1.666667"
local ok, saved = pcall(dofile, os.getenv("HOME") .. "/.local/state/quickshell/display.lua")
if ok and type(saved) == "table" then
    if type(saved.mode) == "string" and saved.mode ~= "" then mode = saved.mode end
    if type(saved.scale) == "string" and saved.scale ~= "" then scale = saved.scale end
end
hl.monitor({
    output   = "eDP-2",
    mode     = mode,
    position = "0x0",
    scale    = scale,
})
hl.monitor({
    output   = "eDP-1",
    mode     = mode,
    position = "0x0",
    scale    = scale,
})

hl.config({
  xwayland = {
    force_zero_scaling = true;
  }
})
-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function ()
  hl.exec_cmd("hyprpaper")
  hl.exec_cmd("quickshell")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("wl-clip-persist --clipboard regular --selection-size-limit 52428800")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 0,
        gaps_out = 0,

        border_size = 2,

        col = {
            active_border   = theme.active_border,
            inactive_border = theme.inactive_border,
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 2,
        rounding_power = 3,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = false,
        },

        blur = {
            enabled   = false,
            size      = 2,
            passes    = 4,
            contrast  = 1,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
    master = {
        new_status = "master",
    },
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "ctrl:nocaps",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
        numlock_by_default = true,

        touchpad = {
            natural_scroll = true,
            scroll_factor  = 0.2
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

local sens = -0.6
local LOGITECH_MICE = {
    "logitech-usb-receiver",
    "logitech-pro-x-2",
    "logitech-pro-x-2-1",
    "logitech-pro-x-2-2",
}
for _, dev in ipairs(LOGITECH_MICE) do
    hl.device({
        name          = dev,
        sensitivity   = sens,
        accel_profile = "flat",
    })
end
hl.device({
    name        = "elan06fa:00-04f3:3280-touchpad",
    sensitivity = 1.0,
    accel_profile = "flat",
})

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.on("workspace.created", function(ws)
    if ws.id == 2 and ws.is_empty then
        for _, w in ipairs(hl.get_windows({})) do
            if w.initial_class:lower() == "zen" then
                return
            end
        end
        hl.exec_cmd("zen-browser", { workspace = 2 })
    end
end)

hl.window_rule({
  match = { class = "^librewolf$" },
  workspace = "3 silent"
})

hl.window_rule({
    match  = { class = "kitty" },
    opacity = "1.0 0.8",
})

hl.window_rule({
  border_size = 0,
  match = {
    float = false,
    workspace = "w[tv1]"
  },
})

local FLOAT_CLASSES = { "feh", "mpv", "org.gnome.Nautilus" }
for _, class in ipairs(FLOAT_CLASSES) do
    hl.window_rule({ name = "float-" .. class, match = { class = class }, float = true })
end

hl.window_rule({
    name = "float-blueman-manager",
    match = { class = "^(org[.]blueman[.]Manager|[Bb]lueman-manager)$" },
    float = true,
})

hl.layer_rule({
  match = { namespace = "selection" },
  no_anim = true
})

hl.layer_rule({
  match = { namespace = "^(qs-launcher|qs-launcher-glass|qs-card)$" },
  no_anim = true
})

hl.window_rule({
    name = "gamescope",
    match = { class = "^(gamescope)$" },
    fullscreen = true,
    no_anim = true,
    border_size = 0,
})
