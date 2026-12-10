-- ============================================================================
-- WehttamSnaps — Hyprland User Configuration (Niri Layout & Keybind Parity)
-- Loaded LAST by hyprland.lua; survives Ryoku updates and Settings saves.
-- ============================================================================

local mod = "SUPER"
local home = os.getenv("HOME") or ""
local ws_helper = home .. "/.config/hypr/scripts/ryoku-workspace"

-- ── 1. Environment Cleanup (override Niri value imported into settings.lua) ──
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("AMD_VULKAN_DRIVER", "radv")
hl.env("LIBVA_DRIVER_NAME", "radeonsi")
hl.env("VDPAU_DRIVER", "radeonsi")
hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")
hl.env("__GL_SHADER_DISK_CACHE_SKIP_CLEANUP", "1")

-- ── 2. Visual, Border & Input Parity (from Niri 10-input & 20-layout) ───────
hl.config({
    general = {
        gaps_in = 12,
        gaps_out = 25,
        border_size = 4,
        ["col.active_border"] = "rgba(0a84ffff)",
          ["col.inactive_border"] = "rgba(f69900ff)",
    },
    decoration = {
        rounding = 12,
        shadow = { color = "rgba(00000077)" },
    },
    input = {
        kb_layout = "us",
        numlock_by_default = true,
        repeat_rate = 50,
        repeat_delay = 250,
        accel_profile = "flat",
    },
    cursor = {
        hide_on_key_press = true,
    },
})

-- ── 3. Monitor-Pinned Workspaces (Niri 10-input-and-cursor.kdl layout) ──────
local ws_pins = {
    { "1",  "DP-1", true  },
    { "2",  "DP-1", false },
    { "3",  "DP-1", false },
    { "5",  "DP-1", false },
    { "6",  "DP-1", false },
    { "4",  "DP-2", true  },
    { "7",  "DP-2", false },
    { "8",  "DP-2", false },
    { "9",  "DP-2", false },
    { "10", "DP-2", false },
}
for _, w in ipairs(ws_pins) do
    local id, mon, is_def = w[1], w[2], w[3]
    if type(hl.workspace_rule) == "function" then
        hl.workspace_rule({ workspace = id, monitor = mon, default = is_def })
        elseif type(hl.keyword) == "function" then
            hl.keyword("workspace", id .. ", monitor:" .. mon .. (is_def and ", default:true" or ""))
            end
            end

            -- ── 4. Window Rules (Niri 30-window-rules.kdl parity) ───────────────────────
            -- Workspace 1: Browsers
            hl.window_rule({ name = "ws-browsers", match = { class = "^(firefox|brave-browser|Vivaldi-stable|chromium|zen-alpha|google-chrome)$" }, workspace = "1" })

            -- Workspace 2: Terminals, Editors & GitHub Webapp
            hl.window_rule({ name = "ws-terminals", match = { class = "^(com\\.mitchellh\\.ghostty|kitty|Alacritty|foot)$" }, workspace = "2" })
            hl.window_rule({ name = "ws-editors",   match = { class = "^(org\\.kde\\.kate|code|neovide|github-webapp)$" }, workspace = "2" })

            -- Workspace 3: Games (Fullscreen, Zero Rounding/Border) & Launchers
            hl.window_rule({
                name = "ws-games-surface",
                match = {
                    class = "^(gamescope|steam_app_\\d+|dota2|minecraft|wine|wine64)$",
                           title = "^(Tom Clancy's The Division( 2)?|Cyberpunk 2077|Fallout 4|FarCry 5|Far Cry 6|Ghost Recon Breakpoint|Marvel's Avengers|Need for Speed Payback|(Rise|Shadow) of the Tomb Raider|The First Descendant|Warframe|Watch Dogs( 2|: Legion)?|Call of Duty|Horizon.*|UNCHARTED.*)$",
                },
                workspace = "3",
                fullscreen = true,
                rounding = 0,
                border_size = 0,
                opacity = 1.0,
            })
            hl.window_rule({ name = "ws-game-launchers", match = { class = "^(net\\.lutris\\.Lutris|lutris|heroic|com\\.heroicgameslauncher\\.hgl|org\\.prismlauncher\\.PrismLauncher|bottles)$" }, workspace = "3" })

            -- Workspace 4: OBS & Streaming (float all popups/dialogs, keep main window tiled)
            hl.window_rule({
                name = "ws-obs-dialogs",
                match = { class = "^com\\.obsproject\\.Studio$" },
                workspace = "4",
                float = true,
                center = true,
            })
            hl.window_rule({
                name = "ws-obs-main",
                match = {
                    class = "^com\\.obsproject\\.Studio$",
                    title = "^OBS .*",
                },
                workspace = "4",
                float = false,
            })


            -- Workspace 5: Photography & Graphics
            hl.window_rule({ name = "ws-photo", match = { class = "^(gimp.*|org\\.gimp\\.GIMP|darktable|rawtherapee|digikam|org\\.inkscape\\.Inkscape|krita)$" }, workspace = "5" })

            -- Workspace 6: Media & Video Editing
            hl.window_rule({ name = "ws-media-edit", match = { class = "^(kdenlive|org\\.openshot.*|blender)$" }, workspace = "6" })
            hl.window_rule({ name = "ws-media-play", match = { class = "^(mpv|vlc|celluloid)$" }, workspace = "6" })

            -- Workspace 7: Communication & Streaming Webapps
            hl.window_rule({ name = "ws-comms", match = { class = "^(discord|vesktop|Signal|telegram.*|Slack|teams.*|qpwgraph|youtube-webapp|twitch-webapp|discord-webapp|gmail-webapp)$" }, workspace = "7" })

            -- Workspace 8: Music & Audio Production
            hl.window_rule({ name = "ws-music", match = { class = "^(spotify|com\\.spotify\\.Client|cava|ardour.*|lmms|spotify-webapp)$" }, workspace = "8" })

            -- Workspace 9: File Managers & Amethyst
            hl.window_rule({ name = "ws-files", match = { class = "^(thunar|org\\.gnome\\.Nautilus|dolphin|dev\\.noctalia\\.luciole|nemo)$" }, workspace = "9" })
            hl.window_rule({ name = "ws-amethyst", match = { class = "^amethyst$" }, float = true, workspace = "9" })

            -- Workspace 10: Floating Steam Dialogs & Modding Managers
            hl.window_rule({ name = "ws-steam-dialogs", match = { class = "^steam$", title = "^(Special Offers|Friends List|Steam Settings|Screenshot Manager|Servers|Screenshots|News|Game Servers|Remote Play)$" }, float = true, workspace = "10" })
            hl.window_rule({ name = "ws-mod-tools", match = { title = "^(Vortex|Mod Organizer.*|Wabbajack.*|SteamTinkerLaunch.*|LOOT.*|xEdit|TESVEdit|FO4Edit|SSEEdit|Creation Kit|BodySlide|Outfit Studio|FNIS|Nemesis)$" }, float = true, workspace = "10" })

            -- Floating Utilities & QuickShell Overlays
            hl.window_rule({ name = "ws-qs-float", match = { class = "^(qs|quickshell)$" }, float = true })
            hl.window_rule({ name = "ws-utils-float", match = { class = "^(gnome-calculator|galculator|blueman-manager|pavucontrol|nm-connection-editor|helvum|nwg-look|nwg-displays|lxappearance)$" }, float = true })
            hl.window_rule({ name = "ws-pip-float", match = { title = "^Picture-in-Picture$" }, float = true })

            -- Unbind Ryoku defaults that overlap with WehttamSnaps keybinds
            local unbinds = {
                mod .. " + SHIFT + R",
                mod .. " + SHIFT + E",
                mod .. " + CTRL + SHIFT + L",
                mod .. " + H",
                mod .. " + L",
                mod .. " + K",
                mod .. " + J",
                mod .. " + 1",
                mod .. " + 2",
                mod .. " + 3",
                mod .. " + Return",
                mod .. " + SHIFT + Return",
                mod .. " + ALT + B",
                mod .. " + E",
                mod .. " + SHIFT + T",
                mod .. " + O",
                mod .. " + P",
                mod .. " + SHIFT + S",
                mod .. " + SHIFT + N",
                mod .. " + SHIFT + B",
            }
            for _, chord in ipairs(unbinds) do
                hl.unbind(chord)
                end

                -- ── 5. Keybindings (Niri 70-binds.kdl parity) ───────────────────────────────
                -- Session & Compositor
                hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
                hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("ryoku-shell logout"))
                hl.bind(mod .. " + CTRL + SHIFT + L", hl.dsp.exec_cmd("ryoku-shell lock"))

                -- Multi-Monitor Focus & Window Movement (Streamer Left-Hand Controls)
                hl.bind(mod .. " + ALT + H",         hl.dsp.focus({ monitor = "l" }))
                hl.bind(mod .. " + ALT + L",         hl.dsp.focus({ monitor = "r" }))
                hl.bind(mod .. " + ALT + SHIFT + H", hl.dsp.window.move({ monitor = "l" }))
                hl.bind(mod .. " + ALT + SHIFT + L", hl.dsp.window.move({ monitor = "r" }))

                -- Directional Window Focus (Vim HJKL + Arrows)
                hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
                hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
                hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
                hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))

                -- Move Windows to Workspaces 1-10 with Mod+Ctrl+1..0 (in addition to Ryoku's Mod+Alt+1..0)
                for i = 1, 10 do
                    local key = i % 10
                    hl.bind(mod .. " + CTRL + " .. key, hl.dsp.exec_cmd(ws_helper .. " move " .. i))
                    end

                    -- Workspace 1-3 Sound-System Hooks (matches Niri Mod+1/2/3 sound feedback)
                    hl.bind(mod .. " + 1", hl.dsp.exec_cmd("sh -c '" .. ws_helper .. " focus 1 && sound-system workspace Browser'"))
                    hl.bind(mod .. " + 2", hl.dsp.exec_cmd("sh -c '" .. ws_helper .. " focus 2 && sound-system workspace Term'"))
                    hl.bind(mod .. " + 3", hl.dsp.exec_cmd("sh -c '" .. ws_helper .. " focus 3 && sound-system workspace Gaming'"))

                    -- Core Applications & Sound-System Hooks
                    hl.bind(mod .. " + Return",         hl.dsp.exec_cmd("sh -c 'sound-system open-terminal && ghostty'"))
                    hl.bind(mod .. " + SHIFT + Return", hl.dsp.exec_cmd("kitty"))
                    hl.bind(mod .. " + ALT + B",        hl.dsp.exec_cmd("sh -c 'sound-system launch-firefox && firefox'"))
                    hl.bind(mod .. " + E",              hl.dsp.exec_cmd("kitty -e yazi"))
                    hl.bind(mod .. " + SHIFT + E",      hl.dsp.exec_cmd("sh -c 'sound-system open-files && luciole'"))
                    hl.bind(mod .. " + SHIFT + T",      hl.dsp.exec_cmd("kate"))
                    hl.bind(mod .. " + O",              hl.dsp.exec_cmd("flatpak run com.obsproject.Studio"))
                    hl.bind(mod .. " + P",              hl.dsp.exec_cmd("spotify-launcher"))
                    hl.bind(mod .. " + ALT + S",        hl.dsp.exec_cmd("sh -c 'sound-system steam-launch && steam'"))
                    hl.bind(mod .. " + ALT + C",        hl.dsp.exec_cmd("ws-control-center"))

                    -- Standalone QuickShell Game Launcher (strip Ryoku's QML_IMPORT_PATH)
                    hl.bind(mod .. " + ALT + G", hl.dsp.exec_cmd(
                        "env -u QML_IMPORT_PATH -u QML2_IMPORT_PATH /run/current-system/sw/bin/qs -c ws-games"
                    ))

                    -- Webapps (Mod+Ctrl+T/Y/S/D)
                    hl.bind(mod .. " + CTRL + T", hl.dsp.exec_cmd("sh -c '~/.config/niri/scripts/webapp-launcher.sh twitch'"))
                    hl.bind(mod .. " + CTRL + Y", hl.dsp.exec_cmd("sh -c '~/.config/niri/scripts/webapp-launcher.sh youtube'"))
                    hl.bind(mod .. " + CTRL + S", hl.dsp.exec_cmd("sh -c '~/.config/niri/scripts/webapp-launcher.sh spotify'"))
                    hl.bind(mod .. " + CTRL + D", hl.dsp.exec_cmd("sh -c '~/.config/niri/scripts/webapp-launcher.sh discord'"))

                    -- MangoHUD On-The-Fly Controls
                    hl.bind(mod .. " + ALT + M",   hl.dsp.exec_cmd("sh -c 'pkill -USR1 mangohud'"))
                    hl.bind(mod .. " + ALT + F12", hl.dsp.exec_cmd("sh -c 'pkill -USR2 mangohud'"))

                    -- J.A.R.V.I.S. & SNAPS-OS Custom Scripts
                    hl.bind(mod .. " + ALT + A",     hl.dsp.exec_cmd("jarvis-menu apps"))
                    hl.bind(mod .. " + ALT + Slash", hl.dsp.exec_cmd("jarvis-menu command"))
                    hl.bind(mod .. " + ALT + J",     hl.dsp.exec_cmd("konsole -e jarvis interactive"))
                    hl.bind(mod .. " + Y",           hl.dsp.exec_cmd("shelly-ui"))
                    hl.bind(mod .. " + SHIFT + Y",   hl.dsp.exec_cmd("ghostty -e unipkg launch-tui"))
                    hl.bind(mod .. " + CTRL + G",    hl.dsp.exec_cmd("/usr/bin/glyphs --dictionary"))
                    hl.bind(mod .. " + ALT + W",     hl.dsp.exec_cmd("sh -c 'pkill -f \"[p]ython3 /usr/bin/glyphs\"'"))
                    hl.bind(mod .. " + SHIFT + Tab", hl.dsp.exec_cmd("ghostty -e ~/.config/snapsos/tuis/project-select.sh"))

                    -- Media & Audio Shortcuts
                    hl.bind(mod .. " + ALT + N",   hl.dsp.exec_cmd("playerctl next"))
                    hl.bind(mod .. " + ALT + P",   hl.dsp.exec_cmd("playerctl previous"))
                    hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("playerctl next"))
                    hl.bind(mod .. " + SHIFT + B", hl.dsp.exec_cmd("playerctl previous"))

                    -- Screenshots -> ws-screenshot (auto-save + clipboard + sound + Open/Delete toast)
                    -- Ryoku binds Ryoshot on SUPER+SHIFT+S and (per rebinds.lua) a "Print" bind that
                    -- Settings moved onto that same chord. hl.bind never replaces an existing bind,
-- it adds another, so clear every chord first or both tools fire together.
local shot = "ws-screenshot" -- must be on the compositor's PATH (or use an absolute path)
for _, chord in ipairs({
    "Print", "SHIFT + Print", "ALT + Print", "CTRL + Print",
    "SUPER + Print", "SUPER + SHIFT + Print",
    "SUPER + SHIFT + S",
}) do
hl.unbind(chord)
end

hl.bind("Print",              hl.dsp.exec_cmd(shot .. " fullscreen"))
hl.bind("SHIFT + Print",      hl.dsp.exec_cmd(shot .. " monitor"))
hl.bind("ALT + Print",        hl.dsp.exec_cmd(shot .. " window"))
hl.bind("CTRL + Print",       hl.dsp.exec_cmd(shot .. " annotate"))
hl.unbind("SUPER + SHIFT + S")
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd(shot .. " region"))

