local theme = require("hyprland.theme")
local PLUGIN_PATH = os.getenv("HOME") .. "/code/HyprlandShader/build/libWMPShader.so"

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl plugin load '" .. PLUGIN_PATH .. "' && hyprctl reload")
end)

if not hl.plugin.wmp_shader then
    return
end

hl.config({
    plugin = {
        wmp_shader = {
            enabled        = true,
            workspace      = "special:magic",
            lock_enabled   = true,
            lock_wallpaper = "~/dotfiles/wallpapers/ignored/puffy-stars.jpg",

            -- Core visual parameters
            blur        = 0.36,
            strength    = 0.071,
            speed       = 0.92,
            scale       = 6.50,
            chromatic   = 1.00,
            sheen       = 0.34,
            dim         = 0.22,

            -- Prism Oil sheen & fractal geometry
            sheen_hue   = 0.15,
            iridescence = 1.15,
            sheen_sat   = 1.00,
            warp_depth  = 1.52,
            filament    = 0.32,

            -- Continuum fluid-advection physics
            click_force = 0.35,
            drag_gain   = 1.00,
            wave_radius = 0.055,
            wave_speed  = 45.0,
            damping     = 1.55,
            elasticity  = 1.80,

            -- Window & layer physical liquid glass (3D Snell's Law + convex dome)
            window_enabled              = true,
            window_layers               = "qs-launcher-glass",
            window_layer_mask_threshold = 0.015,
            window_blur                 = 0.17,
            window_strength             = 0.060,
            window_speed                = 1.00,
            window_scale                = 5.70,
            window_chromatic            = 1.00,
            window_sheen                = 0.30,
            window_dim                  = 0.00,
            window_tint                 = theme.window_tint,
            window_tint_alpha           = 0.67,
            window_warp_depth           = 0.80,
            window_filament             = 0.22,
            window_ior                  = 1.47,
            window_bevel_radius         = 20.0,
            window_thickness            = 34.0,
            window_elevation            = 14.0,
            window_dispersion           = 0.300,
            window_bevel_power          = 2.8,
            window_dome                 = 0.45,
            window_mask_dome_layers     = "qs-launcher-glass",
            window_mask_dome_radius     = 26.0,
            window_selection_threshold  = 0.12,
            window_selection_lens       = 10.0,
            window_mask_dome_threshold  = 0.004,
            window_mask_dome_opacity_level = 0.08,
        },
    },
})

local WHITELIST_WINDOWS = {
    "kitty",
}

for _, cls in ipairs(WHITELIST_WINDOWS) do
    hl.window_rule({ match = { class = cls }, tag = "+wmp_shader_glass" })
end
