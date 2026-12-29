local PROFILES = os.getenv("HOME") .. "/.local/share/librewolf-webapps/"

local TILED = { workspace = "4 silent", fullscreen_state = "0 2" }

local PORTRAIT = {
    float             = true,
    center            = true,
    size              = "monitor_h*0.50625 monitor_h*0.9",
    keep_aspect_ratio = true,
    fullscreen_state  = "0 2",
}

local APPS = {
    { id = "whatsapp",  key = "I", url = "https://web.whatsapp.com" },
    { id = "discord",   key = "O", url = "https://discord.com/channels/@me" },
    { id = "instagram", key = "P", url = "https://www.instagram.com/direct/inbox/" },
    { id = "x",         key = "X", url = "https://x.com",                      rules = PORTRAIT, workspace = "special:magic" },
    { id = "reels",     key = "R", url = "https://www.instagram.com/reels/",   rules = PORTRAIT, workspace = "special:magic" },
}

for _, app in ipairs(APPS) do
    app.class = "webapp-" .. app.id
    local profile = PROFILES .. app.id
    app.cmd = "mkdir -p '" .. profile
        .. "' && librewolf --new-instance --profile '" .. profile
        .. "' --name " .. app.class
        .. " --kiosk '" .. app.url .. "'"

    local rule = { name = app.class, match = { initial_class = "^" .. app.class .. "$" } }
    for k, v in pairs(app.rules or TILED) do rule[k] = v end
    rule.workspace = app.workspace or rule.workspace
    hl.window_rule(rule)
end

return APPS
