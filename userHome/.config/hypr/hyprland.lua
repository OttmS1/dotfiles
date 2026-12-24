hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1.1,
})

hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1.5,
})
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "preferred",
    position = "auto",
    scale    = 2.0,
})

-- Set programs that you use
local terminal = "alacritty"
local fileManager = "thunar"
local menu = "rofi -show run"

hl.on("hyprland.start", function () 
  hl.exec_cmd("hyprpaper")
  -- The official Spotify app, started on a hidden special workspace. quickshell is its
  -- everyday interface (SUPER + N, S); SUPER + N, SHIFT + S shows the app itself.
  -- (spotify_player can't play audio: librespot's audio keys are refused, librespot #1649.)
  hl.exec_cmd("spotify-launcher", { workspace = "special:spotify silent" })
  hl.exec_cmd("qs")
 end)


-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- ~/.local/bin (themeux, rice, tmux-rofi, ...) for everything Hyprland starts: rofi's
-- launcher, quickshell and its theme transition. The login PATH doesn't have it; only
-- .zshrc adds it, for shells. Checked first so config reloads don't add it again.
do
    local bin  = os.getenv("HOME") .. "/.local/bin"
    local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
    if not (":" .. path .. ":"):find(":" .. bin .. ":", 1, true) then
        hl.env("PATH", bin .. ":" .. path)
    end
end



-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 4,

        border_size = 1,

        col = {
            active_border   = { colors = {"{{hyprland.active_border}}", "{{hyprland.active_border_2}}"}, angle = 45},
            inactive_border = "{{hyprland.inactive_border}}",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding       = 5,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 10,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        -- On only for layers that ask for it (the rofi rule below): every window
        -- gets no_blur, so transparent windows look as they did with blur off
        blur = {
            enabled   = true,
            size      = 4,
            passes    = 2,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

-- Quick & smooth: short durations (speed = units of 100ms), ease-out curves so motion decelerates gently
hl.animation({ leaf = "global",        enabled = true,  speed = 3,    bezier = "easeOutQuint" })
hl.animation({ leaf = "border",        enabled = true,  speed = 3,    bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 2.5,  bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 2.5,  bezier = "easeOutQuint", style = "popin 90%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.5,  bezier = "easeOutQuint", style = "popin 90%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.5,  bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.2,  bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 2,    bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 2.5,  bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 2.5,  bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.2,  bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.5,  bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.2,  bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 2.5,  bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 2.5,  bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 2.5,  bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 3,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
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
        -- No default wallpaper or logo: before hyprpaper has drawn (e.g. at login)
        -- Hyprland shows a plain background in the theme's color instead.
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        background_color        = "{{hyprland.background}}",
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

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
        repeat_delay = 200,
        repeat_rate  = 35,
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
local closeWindowBind = hl.bind(mainMod .. " + Q", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("zen-browser"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region -f screenshot.png -o ~/screenshots/"))

hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("bash ~/.config/themeux/autoScript.sh"))


-- Toggle pseudotiling (window keeps its own size inside its dwindle tile)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
-- Pick a tmux session in rofi and open a terminal attached to it (~/.local/bin/tmux-rofi)
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("bash \"$HOME/.local/bin/tmux-rofi\""))
-- Set the desktop up for a screenshot (~/.local/bin/rice: btop, cbonsai and cava
-- terminals). Through bash: themeux renders the script without the executable bit.
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("bash \"$HOME/.local/bin/rice\""))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + h",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Send the current workspace to the other monitor with mainMod + SHIFT + P
hl.bind(mainMod .. " + SHIFT + P", function()
    local current = hl.get_active_monitor()
    if not current then return end
    for _, mon in ipairs(hl.get_monitors()) do
        if mon.name ~= current.name then
            hl.dispatch(hl.dsp.workspace.move({ monitor = mon.name }))
            return
        end
    end
end)

-- Move the window in a direction (vim keys + arrows)
for key, dir in pairs({ h = "l", j = "d", k = "u", l = "r",
                        left = "l", down = "d", up = "u", right = "r" }) do
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- Enter resize mode
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
    local function rs(key, x, y)
        hl.bind(key, hl.dsp.window.resize({ x = x, y = y, relative = true }),
                { repeating = true })
    end

    -- vim keys
    rs("l",  20,   0)
    rs("h", -20,   0)
    rs("k",   0, -20)
    rs("j",   0,  20)

    -- Exit
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("return", hl.dsp.submap("reset"))
end)

-- Focus keys: SUPER + N, then a letter, toggles a quickshell space
-- (see ~/.config/quickshell/Focus.qml). Any other key leaves without doing anything.
hl.bind(mainMod .. " + N", hl.dsp.submap("focus"))

hl.define_submap("focus", function()
    -- Toggle the space before leaving the submap, so the bar (shown while the submap
    -- is active, see Focus.qml) never sees "no submap, no space" and slides out in between.
    local function space(key, name)
        hl.bind(key, hl.dsp.exec_cmd(
            "qs ipc call focus toggle " .. name .. "; hyprctl dispatch 'hl.dsp.submap(\"reset\")'"))
    end

    space("c", "clock")
    space("v", "volume")
    space("m", "sysmon")
    space("s", "spotify")
    space("b", "bluetooth")
    space("i", "wifi")
    space("w", "themeux")
    space("t", "terminal")    -- temporary terminal in a divot of the bar (quickshell Term.qml)

    -- SHIFT + S: show / hide the Spotify app itself (its hidden special workspace)
    hl.bind("SHIFT + s", hl.dsp.exec_cmd(
        "hyprctl dispatch 'hl.dsp.submap(\"reset\")'; hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"spotify\")'"))

    -- N (or SUPER + N, if SUPER is still held): pin / unpin the bar on screen
    local pin = hl.dsp.exec_cmd(
        "qs ipc call focus pin; hyprctl dispatch 'hl.dsp.submap(\"reset\")'")
    hl.bind("n", pin)
    hl.bind(mainMod .. " + N", pin)

    hl.bind("catchall", hl.dsp.submap("reset"))
end)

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


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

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

-- quickshell's theme-change transition (quickshell/transition/shell.qml): a frozen
-- screenshot over everything. A fade in or out would show the screen changing under it.
hl.layer_rule({
    name  = "themeux-transition",
    match = { namespace = "^themeux-transition$" },
    no_anim = true,
})

-- Blur is enabled (decoration.blur) only for rofi: no window is blurred
hl.window_rule({
    name    = "no-blur",
    match   = { class = ".*" },
    no_blur = true,
})

-- rofi covers the screen with a transparent window and its menu in the middle
-- (rofi/config.rasi): blur everything behind it
hl.layer_rule({
    name  = "rofi-blur",
    match = { namespace = "^rofi$" },
    blur  = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
