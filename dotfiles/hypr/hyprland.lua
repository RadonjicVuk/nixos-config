-- ================================================================
--  SLAB — brutalist monochrome Hyprland config (Hyprland 0.57, Lua)
--  Square corners, 1px rules, 4px gaps, no shadows,
--  short snappy animations. Colour only for focus and alerts.
-- ================================================================


-----------------
---- PALETTE ----
-----------------

local P = {
    bg       = "0f0e12",  -- near-black canvas
    surface  = "18171c",
    rule     = "2a2930",  -- inactive borders, separators
    muted    = "8a8a8f",  -- secondary text
    fg       = "f1f2f2",  -- text, active border
    accent   = "ff5f1f",  -- focus/alert only
}
local function rgb(hex) return "rgb(" .. hex .. ")" end


------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,        -- 1:1 pixels (was "auto" = 1.5). Back to 1.5 if too small.
})


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "nautilus"
local menu        = "fuzzel"


-------------------
---- AUTOSTART ----
-------------------
-- waybar, mako and cliphist are started by home-manager (systemd user services)

hl.on("hyprland.start", function ()
    hl.exec_cmd("hyprpaper")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Electron apps can't detect the GNOME keyring on Hyprland; tell Claude desktop to use it
hl.env("CLAUDE_PASSWORD_STORE", "gnome-libsecret")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 2,   -- 4px between windows (2px from each side)
        gaps_out    = 4,   -- 4px to the screen edge / bar
        border_size = 1,

        col = {
            active_border   = rgb(P.fg),
            inactive_border = rgb(P.rule),
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding = 0,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = { enabled = false },

        blur = { enabled = false },
    },

    animations = {
        enabled = true,
    },
})


--------------------
---- ANIMATIONS ----
--------------------
-- Short and snappy: things move into place and stop, no bounce.

hl.curve("snap",   { type = "bezier", points = { {0.20, 1.00}, {0.30, 1.00} } })
hl.curve("linear", { type = "bezier", points = { {0, 0},       {1, 1}       } })

hl.animation({ leaf = "global",      enabled = true, speed = 3,   bezier = "snap" })
hl.animation({ leaf = "border",      enabled = true, speed = 2,   bezier = "linear" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 2.5, bezier = "snap",   style = "popin 92%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 1.5, bezier = "linear", style = "popin 92%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.5, bezier = "snap" })
hl.animation({ leaf = "fade",        enabled = true, speed = 2,   bezier = "snap" })
hl.animation({ leaf = "layers",      enabled = true, speed = 2,   bezier = "snap",   style = "fade" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 2.5, bezier = "snap",   style = "slide" })
-- Scratchpads drop down from the top
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.5, bezier = "snap", style = "slidevert" })

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },
})

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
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
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


-----------------------------------
---- SCRATCHPADS (special ws)  ----
-----------------------------------
-- Pressing the key opens the special workspace; if it's empty, the program
-- is started on it, floating and centred. Press again to hide it.

local scratch_rules = {
    float  = true,
    center = true,
    size   = { "monitor_w * 0.6", "monitor_h * 0.55" },
}

local scratchpads = {
    ["special:term"]   = "kitty --class scratch-term",
    ["special:calc"]   = "kitty --class scratch-calc qalc",
    ["special:notes"]  = "kitty --class scratch-notes sh -c 'mkdir -p ~/notes; exec vim ~/notes/inbox.md'",
    ["special:serial"] = "kitty --class scratch-serial tio /dev/ttyACM0",
}

hl.on("workspace.created", function(ws)
    if not ws.is_empty then return end

    local cmd = scratchpads[ws.addressable_name]
    if not cmd then return end

    local rules = {}
    for k, v in pairs(scratch_rules) do rules[k] = v end
    rules.workspace = ws.addressable_name .. " silent"

    hl.exec_cmd(cmd, rules)
end)


-----------------------------
---- FOCUS MODE + TIMERS ----
-----------------------------

-- Bar visibility (waybar toggles on SIGUSR1)
local barHidden = false
local function setBarHidden(hidden)
    if hidden ~= barHidden then
        hl.exec_cmd("pkill -SIGUSR1 waybar")
        barHidden = hidden
    end
end

-- Focus mode: hide the bar and silence notifications (critical ones still show)
local focus = false
local function toggleFocus()
    focus = not focus
    if focus then
        hl.exec_cmd("makoctl mode -a do-not-disturb")
    else
        hl.exec_cmd("makoctl mode -r do-not-disturb")
    end
    setBarHidden(focus)
end

-- Pomodoro: one 25-minute block; press again to cancel
local pomo = nil
local function togglePomodoro()
    if pomo then
        pomo:set_enabled(false)
        pomo = nil
        hl.exec_cmd("notify-send 'POMODORO' 'Stopped'")
        return
    end
    hl.exec_cmd("notify-send 'POMODORO' '25:00 started'")
    pomo = hl.timer(function()
        pomo = nil
        hl.exec_cmd("notify-send -u critical 'BREAK' '25 minutes done. Take 5.'")
    end, { timeout = 25 * 60 * 1000, type = "oneshot" })
end


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "ALT"

-- Apps and windows (unchanged from before)
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- Focus with arrows
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- General scratchpad (send any window there with SHIFT)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Tool scratchpads
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("term"))    -- ALT + `
hl.bind(mainMod .. " + equal", hl.dsp.workspace.toggle_special("calc"))    -- ALT + =
hl.bind(mainMod .. " + N",     hl.dsp.workspace.toggle_special("notes"))
hl.bind(mainMod .. " + U",     hl.dsp.workspace.toggle_special("serial"))  -- UART

-- Focus, bar, pomodoro
hl.bind(mainMod .. " + F12", toggleFocus)
hl.bind(mainMod .. " + B",   function() setBarHidden(not barHidden) end)
hl.bind(mainMod .. " + F11", togglePomodoro)

-- Clipboard history
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu --prompt 'clip > ' | cliphist decode | wl-copy"))

-- Screenshots: region to clipboard / whole screen to ~/Pictures (with a notification)
-- Cancelling the region selection (Esc) exits quietly.
local shotRegion = [[g=$(slurp -b 0f0e1288 -c f1f2f2ff -w 1) || exit 0; grim -g "$g" - | wl-copy && notify-send -t 2500 'SCREENSHOT' 'Region copied to clipboard']]
local shotFull   = [[mkdir -p ~/Pictures; f=~/Pictures/$(date +%F_%H-%M-%S).png; grim "$f" && notify-send -t 2500 'SCREENSHOT' "Saved $(basename "$f")"]]
hl.bind("Print",         hl.dsp.exec_cmd(shotRegion))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(shotFull))

-- Workspaces with scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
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

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

-- Context routing: PDFs/datasheets always open on workspace 4
hl.window_rule({
    name      = "pdfs-to-docs",
    match     = { class = "^org.pwmt.zathura$" },
    workspace = "4",
})

-- Scratchpad windows: accent border so you always know you're in an overlay
hl.window_rule({
    name         = "scratch-border",
    match        = { class = "^scratch-.*" },
    border_color = rgb(P.accent),
})
