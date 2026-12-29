local webapps     = require("hyprland.webapps")
local terminal    = "kitty"
local menu        = "qs ipc call launcher toggle"
local mainMod = "SUPER" -- Sets "Windows" key as main modifier
local function focusOrSwap(name, cmd)
  local windows = hl.get_windows({})

  for _, w in ipairs(windows) do
    local class = w.initial_class

    if class:lower() == name then
      if w.workspace then
        if w.workspace.special then
          local activeSpecial = hl.get_active_special_workspace()
          if not activeSpecial or activeSpecial.name ~= w.workspace.name then
            hl.dispatch(hl.dsp.workspace.toggle_special(w.workspace.name:gsub("^special:", "")))
          end
        else
          hl.dispatch(hl.dsp.focus({ workspace = w.workspace }))
        end
      end
      hl.dispatch(hl.dsp.focus({ window = w }))
      hl.dispatch(hl.dsp.window.bring_to_top())
      return
    end
  end

  hl.dispatch(hl.dsp.exec_cmd(cmd))
end
for _, app in ipairs(webapps) do
  hl.bind(mainMod .. " + " .. app.key, function ()
    focusOrSwap(app.class, app.cmd)
  end)
end
hl.bind(mainMod .. " + B", function ()
  focusOrSwap("zen", "zen-browser")
end)
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("nautilus"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("librewolf"))
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("~/dotfiles/scripts/screenshot.sh"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + W", function ()
  local rules = { workspace = "special:magic", float = true, center = true }
  local mon = hl.get_active_monitor()
  if mon then
    local scale = (mon.scale and mon.scale > 0) and mon.scale or 1
    local res = mon.reserved or {}
    local rotated = ((mon.transform or 0) % 2) == 1
    local rawW = rotated and mon.height or mon.width
    local rawH = rotated and mon.width or mon.height
    local usableW = (rawW / scale) - (res[1] or 0) - (res[3] or 0)
    local usableH = (rawH / scale) - (res[2] or 0) - (res[4] or 0)
    rules.size = math.floor(usableW * 0.88) .. " " .. math.floor(usableH * 0.88)
  else
    rules.size = "(monitor_w*0.88) (monitor_h*0.88)"
  end

  hl.dispatch(hl.dsp.exec_cmd(terminal, rules))
  local activeSpecial = hl.get_active_special_workspace()
  if not activeSpecial or activeSpecial.name ~= "special:magic" then
    hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
  end
end)
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J",     hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.swap({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + H",     hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J",     hl.dsp.window.swap({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + L",     hl.dsp.window.swap({ direction = "right" }))

local function workspaceFocus(i)
  local ws = hl.get_active_workspace()
  if ws and ws.id == i then
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
  else
    hl.dispatch(hl.dsp.focus({ workspace = i }))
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
hl.bind(mainMod .. " + mouse:274", hl.dsp.window.float({ action = "toggle" }))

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
