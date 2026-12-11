local terminal    = "kitty"
local menu        = "rofi -show drun -no-history -matching fuzzy -drun-match-fields name -no-tokenize"
-- Keep kiosk apps in their own profile so normal LibreWolf stays in browser mode.
local webapps     = "librewolf -P webapps --name librewolf-webapps --kiosk --new-window"
local mainMod = "SUPER" -- Sets "Windows" key as main modifier
local function librewolfApp(name, url)
  local windows = hl.get_windows({})

  for _, w in ipairs(windows) do
    local title = (w.title)
    local class = (w.class)

    if class:lower() == "librewolf-webapps" then
      title = title:match("^(.-)%s*— LibreWolf") or title
      if title:lower():find("%f[%w]" .. name .. "%f[%W]") then
        hl.dispatch(hl.dsp.focus({ workspace = w.workspace }))
        hl.dispatch(hl.dsp.focus({ window = w }))
        hl.dispatch(hl.dsp.window.bring_to_top())
        return
      end
    end
  end

  hl.dispatch(hl.dsp.exec_cmd(webapps .. " " .. url))
end

local function focusOrSwap(name, cmd)
  local windows = hl.get_windows({})

  for _, w in ipairs(windows) do
    local class = (w.initial_class)

    if class:lower() == name then
      hl.dispatch(hl.dsp.focus({ workspace = w.workspace }))
      hl.dispatch(hl.dsp.focus({ window = w }))
      hl.dispatch(hl.dsp.window.bring_to_top())
      return
    end
  end

  hl.dispatch(hl.dsp.exec_cmd(cmd))
end
hl.bind(mainMod .. " + B", function ()
  focusOrSwap("zen", "zen-browser")
end)
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("nautilus"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + I", function ()
  librewolfApp("whatsapp", "web.whatsapp.com")
end)
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("librewolf"))
hl.bind(mainMod .. " + O", function ()
  librewolfApp("discord", "discord.com/channels/@me")
end)
hl.bind(mainMod .. " + P", function ()
  librewolfApp("instagram", "instagram.com/direct/inbox")
end)
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("~/dotfiles/scripts/screenshot.sh"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + W", function ()
  hl.dispatch(hl.dsp.exec_cmd(terminal, { workspace = "special:magic", float = true }))
  local activeSpecial = hl.get_active_special_workspace()
  if not activeSpecial or activeSpecial.name ~= "special:magic" then
    hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
  end
end)
hl.bind(mainMod .. " + X", function ()
  librewolfApp("x", "x.com")
end)
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J",     hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.swap({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + H",     hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J",     hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.window.swap({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + L",     hl.dsp.window.swap({ direction = "right" }))

local function workspaceFocus(i)
  local currentWorkspace = hl.get_active_workspace().id
  if currentWorkspace == i then
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
  else
    hl.dispatch(hl.dsp.focus({ workspace = i}))
  end
end
-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             function()
      workspaceFocus(i)
    end)
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + mouse:274", hl.dsp.window.float({ action = "toggle" }), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
