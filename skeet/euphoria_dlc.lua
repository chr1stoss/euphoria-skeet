-- Euphoria DLC Native RazeClub Lua build.
-- Build: main-dlc-split-v1 (temporary UI registration diagnostics enabled)
-- Required Notice: Copyright 2026 chr1stoss (https://github.com/chr1stoss; https://t.me/chr1stoss)
-- Based on the upstream project under PolyForm Noncommercial License 1.0.0:
-- https://polyformproject.org/licenses/noncommercial/1.0.0
-- This modified build uses controls created by ui.create() and attached once to existing RazeClub groups. Conditional controls are shown/hidden with ui.set_visible(); no ImGui window or script-owned NL group is created.

local SB = {} -- namespaced helpers; keeps the chunk below the LuaJIT local-register limit

-- CONSTANTS
-- Port target: RazeClub native NL menu / Lua API
local DLL_PATH   = "native/namechanger.dll"

-- All protected execution uses the official RazeClub guard directly.
-- api.protect returns (ok, error, ...results), unlike Lua pcall.


local DD_MAX_H = 280
local dd_scroll = {}
local dd_scroll_drag = nil

local PICKER_SQ, PICKER_STRIPE, PICKER_GAP = 140, 14, 6
local PICKER_Y_OFFSET = 8
local picker_open = nil
local picker_positions = {}
local picker_data = {}

local active_tab = 1
local dragging_slider = nil
local is_collapsed = false
local current_w = 660

local open_dropdown = nil
local dd_rect = nil
local dd_items = nil
local dd_is_multi = false
local dd_exclusive = nil

local focused_text = nil
local cursor_blink_t = 0
local CURSOR_PERIOD = 1.0

local anims = { checkboxes = {}, sliders = {},
                slider_arrows = {}, slider_minus = {}, slider_plus = {},
                roll_hover = 0, roll_disabled = 100 }
local dd_anim_height = 0
local closing_dd = nil

local tab_icons = {nil, nil, nil, nil, nil, nil, nil}
local icons_loaded = false

local scroll = {
    awall = 0, v_ragebot_osaa = 0,
    aa_stand = 0, aa_crouch = 0, aa_move = 0, aa_air = 0,
    v_ch = 0, v_misc_dt = 0,
    v_bt = 0, v_ea = 0, v_trail = 0, v_misc_blur = 0, v_wm = 0,
    autobuy = 0, v_misc_msgs = 0, namechanger = 0,
    author = 0, build = 0,
}
local last_max_scroll = {
    awall = 0, v_ragebot_osaa = 0,
    aa_stand = 0, aa_crouch = 0, aa_move = 0, aa_air = 0,
    v_ch = 0, v_misc_dt = 0,
    v_bt = 0, v_ea = 0, v_trail = 0, v_misc_blur = 0, v_wm = 0,
    autobuy = 0, v_misc_msgs = 0, namechanger = 0,
    author = 0, build = 0,
}
local dragging_scrollbar = nil
local scroll_drag_off    = {}

-- active scrollable clip (used by is_hover to suppress clicks outside visible area)
local _clip = nil

local state = {
    aa_active_profile = 1,
    cb_autobuy = false, cb_weapons = false, cb_utility = false,
    -- v3 adds an explicit None option to primary and secondary selectors.
    -- Defaults preserve the previous choices: SSG 08 and R8 Revolver.
    combo_primary = 4, combo_primary_schema = 3, combo_secondary = 2,
    combo_armor = 2,
    -- Multi-select schema v2: arrays contain only real options (no exclusive None item).
    multi_utility   = {false, false, false, false},
    multi_another   = {false, false},
    autobuy_multi_schema = 2,

    aw_truth = false, aw_visual = false,
    aw_col_through = {r = 0,   g = 255, b = 100, a = 255},
    aw_col_blocked = {r = 255, g = 50,  b = 50,  a = 255},
    aw_sq_size = 9, aw_smooth = 0.7, aw_hold = 0.25,

    nc_on = false, nc_name = "tvoi papa 200",
    nc_type = 1,            -- 1=Default, 2=Stealer
    nc_steal_mode = 1,      -- 1=Certain, 2=Several
    nc_steal_single = 1,
    nc_steal_multi = {},
    nc_steal_delay = 1.0,
    nc_tag_on = false, nc_tag = "velocity",
    nc_tag_source = 4,
    nc_tag_single = 1,
    nc_tag_wrap_enabled = false,
    nc_tag_anim_enabled = false,
    nc_tag_wrap = 1,
    nc_tag_mode = 1,
    nc_selector_wrap = 1,
    nc_tag_pos = 1, nc_tag_spd = 0.15,
    nc_cursor = 1,

    -- Anti-Aim per state (all OFF)
    euphoria_enabled = false, -- existing gameplay AA master; kept separate
    euphoria_hub_enabled = false, -- Main Euphoria UI manager (not config data)
    euphoria_hub_feature = 1,
    euphoria_dlc_hub_enabled = false, -- DLC manager (not config data)
    euphoria_dlc_hub_feature = 1,

    aa_stand_enabled = false, aa_stand_at_target = false,
    aa_stand_aa_types = 1,
    aa_stand_flick_enabled = false,
    aa_stand_flick_axes = {false, false},
    aa_stand_flick_yaw_enabled = false, aa_stand_flick_pitch_enabled = false,
    aa_stand_flick_flags_migrated = false,
    aa_stand_extra_yaw_enabled = false,
    aa_stand_flick_yaw_delay = 1.0,
    aa_stand_flick_pitch_delay = 1.0,
    aa_stand_yaw = 1, aa_stand_yaw_custom = 0,
    aa_stand_pitch = 1, aa_stand_pitch_custom = 0,
    aa_stand_type = 1, aa_stand_spin_dir = 1, aa_stand_spin_speed = 30,
    aa_stand_jitter_mode = 1, aa_stand_jitter_degree = 30, aa_stand_jitter_speed = 0.1,

    aa_crouch_enabled = false, aa_crouch_at_target = false,
    aa_crouch_aa_types = 1,
    aa_crouch_flick_enabled = false,
    aa_crouch_flick_axes = {false, false},
    aa_crouch_flick_yaw_enabled = false, aa_crouch_flick_pitch_enabled = false,
    aa_crouch_flick_flags_migrated = false,
    aa_crouch_extra_yaw_enabled = false,
    aa_crouch_flick_yaw_delay = 1.0,
    aa_crouch_flick_pitch_delay = 1.0,
    aa_crouch_yaw = 1, aa_crouch_yaw_custom = 0,
    aa_crouch_pitch = 1, aa_crouch_pitch_custom = 0,
    aa_crouch_type = 1, aa_crouch_spin_dir = 1, aa_crouch_spin_speed = 30,
    aa_crouch_jitter_mode = 1, aa_crouch_jitter_degree = 30, aa_crouch_jitter_speed = 0.1,

    aa_move_enabled = false, aa_move_at_target = false,
    aa_move_aa_types = 1,
    aa_move_flick_enabled = false,
    aa_move_flick_axes = {false, false},
    aa_move_flick_yaw_enabled = false, aa_move_flick_pitch_enabled = false,
    aa_move_flick_flags_migrated = false,
    aa_move_extra_yaw_enabled = false,
    aa_move_flick_yaw_delay = 1.0,
    aa_move_flick_pitch_delay = 1.0,
    aa_move_yaw = 1, aa_move_yaw_custom = 0,
    aa_move_pitch = 1, aa_move_pitch_custom = 0,
    aa_move_type = 1, aa_move_spin_dir = 1, aa_move_spin_speed = 30,
    aa_move_jitter_mode = 1, aa_move_jitter_degree = 30, aa_move_jitter_speed = 0.1,

    aa_air_enabled = false, aa_air_at_target = false,
    aa_air_aa_types = 1,
    aa_air_flick_enabled = false,
    aa_air_flick_axes = {false, false},
    aa_air_flick_yaw_enabled = false, aa_air_flick_pitch_enabled = false,
    aa_air_flick_flags_migrated = false,
    aa_air_extra_yaw_enabled = false,
    aa_air_flick_yaw_delay = 1.0,
    aa_air_flick_pitch_delay = 1.0,
    aa_air_yaw = 1, aa_air_yaw_custom = 0,
    aa_air_pitch = 1, aa_air_pitch_custom = 0,
    aa_air_type = 1, aa_air_spin_dir = 1, aa_air_spin_speed = 30,
    aa_air_jitter_mode = 1, aa_air_jitter_degree = 30, aa_air_jitter_speed = 0.1,
    aa_air_only_space = false,
    aa_air_space_threshold = 0.5,
    aa_air_duck = false,

    -- Backtrack
    bt_enabled = false, bt_mode = 1,
    bt_targets_mode = 1,      -- 1=Target, 2=All, 3=Custom
    bt_history = 1,           -- 1=Show, 2=Clear
    bt_age = 200, bt_hc = 60, bt_fov = 180,
    bt_targets = 2, bt_records = 8, bt_queries = 24,
    bt_col_ok = {r = 90,  g = 220, b = 130, a = 255},
    bt_col_bad = {r = 255, g = 80,  b = 80,  a = 255},
    bt_info_col = {r = 255, g = 255, b = 255, a = 255},
    bt_info = false, bt_mult_all = 0.15, bt_mult_one = 1.00,

    -- Crosshair / penetration
    ch_enabled = false, ch_type = 3, ch_outline = false,
    ch_col_norm = {r = 255, g = 255, b = 255, a = 255},
    ch_col_pen = {r = 0,   g = 255, b = 100, a = 255},
    ch_col_enemy = {r = 255, g = 255, b = 255, a = 255},

    -- Trail
    tr_enabled = false, tr_height = 0, tr_len = 30, tr_life = 0.8, tr_width = 6,
    tr_rainbow = false, tr_color = {r = 110, g = 200, b = 255, a = 220}, tr_fade = false,

    -- Local player halo (3D world-space ring)
    halo_enabled = false,
    halo_style = 1, -- 1=Halo, 2=Holy
    halo_size = 12,
    halo_bloom = 5,
    halo_color = {r = 255, g = 255, b = 255, a = 255},
    halo_height = 8,
    halo_rotation = 1200,

    -- Enemy arrows
    ea_enabled = false, ea_offscreen = false, ea_radius = 140, ea_size = 11,
    ea_limit = 8, ea_dist = 3000, ea_eye = 64, ea_hp = false, ea_name = false,
    ea_fade = false, ea_by_health = false, ea_outline = false,
    ea_color = {r = 255, g = 120, b = 90,  a = 235},
    ea_hp_high = {r = 120, g = 220, b = 120, a = 255},
    ea_hp_low = {r = 255, g = 80,  b = 80,  a = 255},
    ea_outline_color = {r = 0, g = 0, b = 0, a = 160},
    ea_text_color = {r = 235, g = 240, b = 250, a = 255},
    ea_debug = false, ea_style = 1, ea_neon = false, ea_glow = 4,

    -- Watermark
    wm_enabled = false, wm_pos = 6, wm_size = 2, wm_pad = 3, wm_radius = 4, wm_bg_en = false,

    -- Chat spammer
    cs_enabled = false, cs_message = "euphoria p100 res",
    cs_interval = 5, cs_team_only = false,

    -- TrashTalk
    tt_enabled = false,
    tt_situations = {false, false},   -- [kill, death]
    tt_phrases_mode = 1,              -- 1=All, 2=Custom
    tt_lang = 1,
    tt_sel_kill_en = {}, tt_sel_kill_ru = {},
    tt_sel_death_en = {}, tt_sel_death_ru = {},

    -- Background blur
    menu_background_enabled = false,
    blur_enabled = false, blur_opacity = 0.55, blur_speed = 8, blur_mode = 2,
    blur_particles_enabled = false, blur_particles = 1,
    particles_speed = 8, particles_move_speed = 1.0,

    -- Autobuy delay
    buy_delay_enabled = false, buy_delay_value = 0.5,

    -- DoubleTap Indicator
    dt_ind_enabled = false,
    dt_ind_based_on = 1,           -- 1=Scope, 2=Screen
    dt_ind_type = 1,               -- 1=Circle, 2=Square, 3=Line (Scope)
    dt_ind_line_pos = 1,           -- 1=Above, 2=Below, 3=Left, 4=Right (Scope)
    dt_ind_line_offset = 60,
    dt_ind_size = 40,
    dt_ind_thickness = 2,
    dt_ind_color = {r = 255, g = 255, b = 255, a = 255},
    dt_ind_takes = 1,              -- 1=Full, 2=Above, 3=Below, 4=Left, 5=Right (Screen)
    dt_ind_screen_thickness = 4,
    dt_ind_screen_color = {r = 255, g = 255, b = 255, a = 255},

    -- On-Shot Anti-Aim profile editor (stored independently from normal AA states)
    osaa_enabled = false,
    osaa_editor_component = 1, -- Component currently edited in the OSAA builder
    osaa_offset = 0.20,
    osaa_yaw_enabled = false, osaa_yaw = 1, osaa_yaw_custom = 0,
    osaa_pitch_enabled = false, osaa_pitch = 1, osaa_pitch_custom = 0,
    osaa_type_enabled = false, osaa_type = 1, -- 1=Spin, 2=Jitter
    osaa_spin_dir = 1, osaa_spin_speed = 30,
    osaa_jitter_mode = 1, osaa_jitter_degree = 30, osaa_jitter_speed = 0.10,
    osaa_enemy_enabled = false,
    osaa_enemy_offset = 0,
    osaa_enemy_pitch = 1, osaa_enemy_pitch_custom = 0,

    user_collapsed = false,
}

-- Fresh session defaults: never hydrate controls from the cheat's saved menu state.
-- Every boolean feature switch starts OFF, and user-entered text starts empty.
for key, value in pairs(state) do
    if type(value) == "boolean" then state[key] = false end
end
state.nc_on = false
state.nc_name = ""
state.nc_type = 1
state.nc_steal_mode = 1
state.nc_steal_single = 1
state.nc_steal_multi = {}
state.nc_steal_delay = 1.0
state.nc_tag_on = false
state.nc_tag = ""
state.nc_tag_source = 4
state.nc_tag_single = 1
state.nc_tag_wrap_enabled = false
state.nc_tag_anim_enabled = false
state.nc_tag_wrap = 1
state.nc_tag_mode = 1
state.nc_selector_wrap = 1
state.nc_tag_pos = 1
state.nc_tag_spd = 0.15
state.nc_cursor = 1
state.nc_swap_delay = 1.0
state.cs_message = ""

local CURSOR_CHARS = {"|", "/", "\\", "_"}
local NC_TAG_PRESETS = {
    { name = "skeet",       postfixes = {"None", ".cc"} },
    { name = "gamesense",   postfixes = {"None", ".pub"} },
    { name = "neverlose",   postfixes = {"None", ".cc", ".crack"} },
    { name = "newerwin",    postfixes = {"None", ".crack"} },
    { name = "neverpuzo",   postfixes = {"None", ".hui"} },
    { name = "onetap",      postfixes = {"None", ".com", ".crack"} },
    { name = "fatality",    postfixes = {"None", ".win", ".swin", ".miss"} },
    { name = "nixware",     postfixes = {"None", ".cc"} },
    { name = "aimware",     postfixes = {"None", ".net", ".crack"} },
    { name = "neverfair",   postfixes = nil },
    { name = "enigma",      postfixes = nil },
    { name = "velocity",    postfixes = nil },
    { name = "primordial",  postfixes = nil },
    { name = "NAIM FREE",   postfixes = nil },
    { name = "Shark Hack",  postfixes = nil },
}

for i = 1, #NC_TAG_PRESETS do
    state["nc_pfx_" .. i] = 1
end
state.nc_pfx_single = 1

local author_btn_hov    = {}

SB.lerp_col = function(c1, c2, t)
    if t < 0 then t = 0 end
    if t > 1 then t = 1 end
    return {
        math.floor(c1[1] + (c2[1] - c1[1]) * t + 0.5),
        math.floor(c1[2] + (c2[2] - c1[2]) * t + 0.5),
        math.floor(c1[3] + (c2[3] - c1[3]) * t + 0.5),
        math.floor((c1[4] or 255) + ((c2[4] or 255) - (c1[4] or 255)) * t + 0.5),
    }
end

local url_show = nil

-- Config snapshots live inside a native text control in the cheat's regular config.
-- No script storage API or direct filesystem persistence is used.

local AUTHOR_INFO = {
    nick    = "euphoria",
    tagline = "Euphoria  Skeet Multi",
    socials = {
        {key = "Discord",    url = "https://discord.com/users/chr1stxss"},
        {key = "Telegram",   url = "https://t.me/chr1stxss"},
        {key = "TG Channel", url = "https://t.me/chr1stoss_hub"},
        {key = "GitHub",     url = "https://github.com/chr1stoss"},
        {key = "YouTube",    url = "https://youtube.com/@chr1stxss"},
    },
}

local BUILD_INFO = {
    version  = "1.3.3.7",
    channel  = "stable",
    date     = "2026-11-23",
    filename = "euphoria.lua",
}

local author_avatar_tex = nil

-- Settings are restored through native controls and the ordinary cheat config.
-- No script-side persistence API or direct filesystem writes are used.
-- Treat startup defaults as canonical; do not restore stale native widget values.
SB.config_blob_loaded = true

-- Clamp the component selector and enemy defensive pitch values at startup.
do
    state.osaa_editor_component = math.max(1, math.min(3, math.floor(tonumber(state.osaa_editor_component) or 1)))
    state.osaa_enemy_offset = math.max(-89, math.min(89, tonumber(state.osaa_enemy_offset) or 0))
    state.osaa_enemy_pitch = math.max(1, math.min(5, math.floor(tonumber(state.osaa_enemy_pitch) or 1)))
    state.osaa_enemy_pitch_custom = math.max(-89, math.min(89, tonumber(state.osaa_enemy_pitch_custom) or 0))
end

is_collapsed = state.user_collapsed
current_w    = is_collapsed and 75 or 660

-- Settings are persisted by the native controls attached to the cheat menu.
-- No script storage, sidecar JSON, or per-frame serialized snapshot is used.

SB.api_safe = function(fn)
    return api.protect(fn)
end

-- Chat helpers
SB.cs_sanitize = function(s)
    s = tostring(s or ""):gsub('[%c"\\;]', "")
    if #s > 200 then s = s:sub(1, 200) end
    return s
end

SB.cs_say = function(text, team_only)
    text = SB.cs_sanitize(text)
    if text == "" then return false end
    if console and type(console.say) == "function" then
        console.say(text, team_only and true or false); return true
    end
    if console and type(console.exec) == "function" then
        console.exec((team_only and "say_team " or "say ") .. text); return true
    end
    return false
end

-- Chat spammer
local cs_next_send = nil
events.on("paint", function()
    if not state.cs_enabled then
        if cs_next_send and console and type(console.clear_pending) == "function" then
            console.clear_pending()
        end
        cs_next_send = nil
        return
    end
    local me = entity.local_player()
    if not me then
        cs_next_send = nil
        if console and type(console.clear_pending) == "function" then
            console.clear_pending()
        end
        return
    end
    local now = client.time()
    if not cs_next_send then cs_next_send = now + state.cs_interval; return end
    if now < cs_next_send then return end
    cs_next_send = now + state.cs_interval
    SB.api_safe(function() SB.cs_say(state.cs_message, state.cs_team_only) end)
end)

-- Trashtalk
local TT_KILL = {
    EN = {
        "ez", "1nndog", "1", "nice aa dog", "better resolver", "enigma on top", "cry",
        "1kiddo", "get good", "bot_kick", "nixware?", "xone?", "gamesense.pub", "your aa is trash",
        "next", "free", "gg", "sit", {"your", "resolver", "is", "trash"}, {"gamesense", "on", "top"},
        {"1", "nn", "dog"}, {"1", "1", "1"}, {"sit", "down"}, {"that's", "a", "free"}
    },
    RU = {
        "ez", "1nndog", "1", "  ", " ", "  ", "1kiddo", " ",
        "bot_kick", "nixware?", "xone?", "gamesense.pub", "   ", "", "free", "gg", "",
        {"", "", "", ""}, {"skeet", "skeet", "number 1", "cheat"}, {"1", "nn", "dog"},
        {"1", "1", "1"}, {"", " ", ""}, {"", "", "so free"}
    }
}
local TT_DEATH = {
    EN = {
        "lag", "luck", "resolver-lucky-v1", "nl moment", "lagcomp", "desync", "fake", "kiddo", "you got lucky",
        {"your", "cheat", "is", "carrying", "you"}, {"this guy", "doesn't understand", "he just got", "lucky"},
        {"imagine", "dying", "to", "lucky"}, {"lag", "comp", "moment"}
    },
    RU = {
        "", "", "--v1", "nl moment", "", "", "", "", "   ",
        {"", "", "", ""}, {" ", " ", "  ", ""},
        {"", "", "", ""}, {"", "", ""}
    }
}
local TT_PART_DELAY = 0.35
local tt_queue = {}
SB.tt_pick = function(list) return list[math.random(1, #list)] end
SB.tt_send = function(phrase)
    if type(phrase) == "string" then SB.cs_say(phrase, false); return end
    if type(phrase) ~= "table" or #phrase == 0 then return end
    for i, part in ipairs(phrase) do
        local when = (i - 1) * TT_PART_DELAY
        if when <= 0 then SB.cs_say(part, false)
        else tt_queue[#tt_queue + 1] = { time = client.time() + when, text = part } end
    end
end
events.on("paint", function()
    if not state.tt_enabled then
        tt_queue = {}
        return
    end
    if #tt_queue == 0 then return end
    local now = client.time()
    local i = 1
    while i <= #tt_queue do
        if now >= tt_queue[i].time then
            local txt = tt_queue[i].text
            SB.api_safe(function() SB.cs_say(txt, false) end)
            tt_queue[i] = tt_queue[#tt_queue]
            tt_queue[#tt_queue] = nil
        else i = i + 1 end
    end
end)
SB.tt_get_pool = function(situation, lang)
    local base_pool = (situation == "kill") and TT_KILL[lang] or TT_DEATH[lang]
    if type(base_pool) ~= "table" or #base_pool == 0 then return {} end

    local mode_key = "tt_" .. situation .. "_phrases_mode"
    local legacy_mode = tonumber(state.tt_phrases_mode) or 1
    local mode = math.floor(tonumber(state[mode_key]) or (legacy_mode == 2 and 3 or 1))

    -- All: choose randomly from the full language-specific phrase pool.
    if mode == 1 then return base_pool end

    local lang_lc = tostring(lang or "EN"):lower()
    if mode == 2 then
        -- Certain: the selected phrase is the only candidate, so it is deterministic.
        local certain_key = "tt_certain_" .. situation .. "_" .. lang_lc
        local index = math.floor(tonumber(state[certain_key]) or 1)
        local phrase = base_pool[index]
        return phrase ~= nil and {phrase} or {}
    end

    -- Several: randomly choose from the subset enabled in the per-condition builder.
    local sel_key = "tt_sel_" .. situation .. "_" .. lang_lc
    local sel = state[sel_key] or {}
    local filtered = {}
    for i = 1, #base_pool do
        if sel[i] == true then filtered[#filtered + 1] = base_pool[i] end
    end
    return filtered
end

events.on("game_event", function(ev)
    if not state.tt_enabled or not ev or ev.name ~= "player_death" then return end
    local lang = state.tt_lang == 2 and "RU" or "EN"
    local sit = state.tt_situations or {}
    if ev.attacker == 0 and ev.userid ~= 0 and sit[1] then
        local pool = SB.tt_get_pool("kill", lang)
        if #pool > 0 then SB.api_safe(function() SB.tt_send(SB.tt_pick(pool)) end) end
    elseif ev.userid == 0 and ev.attacker ~= 0 and sit[2] then
        local pool = SB.tt_get_pool("death", lang)
        if #pool > 0 then SB.api_safe(function() SB.tt_send(SB.tt_pick(pool)) end) end
    end
end)
events.on("shutdown", function()
    tt_queue = {}
    if console and type(console.clear_pending) == "function" then
        console.clear_pending()
    end
end)

-- Background blur + particles
local blur_fade = 0
local particles_fade = 0
local blur_particles_state = nil

SB.init_blur_particles = function(sw, sh)
    local ps = { sw = sw, sh = sh, stars = {}, snow = {}, orbs = {} }
    for i = 1, 60 do
        ps.stars[i] = { x = math.random() * sw, y = math.random() * sh,
            size = 0.6 + math.random() * 1.8, phase = math.random() * 6.28,
            speed = 0.8 + math.random() * 1.5, base_a = 90 + math.random(0, 140),
            blink_start = nil, blink_end = nil,
            blink_next = math.random() * 3.0 }
    end
    for i = 1, 110 do
        ps.snow[i] = { x = math.random() * sw, y = math.random() * sh,
            size = 0.9 + math.random() * 2.2, vy = 20 + math.random() * 45,
            drift_phase = math.random() * 6.28, drift_amp = 0.6 + math.random() * 1.6 }
    end
    for i = 1, 35 do
        ps.orbs[i] = { x = math.random() * sw, y = math.random() * sh,
            size = 2 + math.random() * 7,
            vx = (math.random() - 0.5) * 70, vy = (math.random() - 0.5) * 70 }
    end
    blur_particles_state = ps
end

SB.draw_blur_particles = function(idx, sw, sh, fade, dt, now)
    if idx < 1 or idx > 3 then return end
    if not blur_particles_state or blur_particles_state.sw ~= sw
       or blur_particles_state.sh ~= sh then
        SB.init_blur_particles(sw, sh)
    end
    local ps = blur_particles_state
    local mspd = state.particles_move_speed or 1.0
    if idx == 1 then
        for i = 1, #ps.stars do
            local s = ps.stars[i]

            if s.blink_end and now >= s.blink_end then
                s.blink_start = nil; s.blink_end = nil
                s.blink_next = now + 1.2 + math.random() * 3.5
            end
            if not s.blink_start and now >= (s.blink_next or 0) then
                s.blink_start = now
                s.blink_end = now + 0.25 + math.random() * 0.6
            end

            local blink_k = 1.0
            if s.blink_start and s.blink_end then
                local t_in  = math.min(1, (now - s.blink_start) / 0.2)
                local t_out = math.min(1, (s.blink_end - now) / 0.2)
                local t = math.min(t_in, t_out)
                blink_k = 0.12 + 0.88 * (1 - t)
            end

            local twinkle = 0.5 + 0.5 * math.sin(now * s.speed * mspd + s.phase)
            local a = math.floor(s.base_a * twinkle * fade * blink_k)
            if a > 3 then
                render.circle(s.x, s.y, s.size + 1.2, {220, 235, 255, math.floor(a * 0.35)}, true)
                render.circle(s.x, s.y, s.size, {245, 250, 255, a}, true)
            end
        end
    elseif idx == 2 then
        for i = 1, #ps.snow do
            local s = ps.snow[i]
            s.y = s.y + s.vy * mspd * dt
            s.x = s.x + math.sin(now * s.drift_amp * mspd + s.drift_phase) * 18 * mspd * dt

            if s.y > sh + 20 then
                s.y = -20
                s.x = math.random() * sw
            end
            if s.x < -20 then s.x = sw + 20
            elseif s.x > sw + 20 then s.x = -20 end

            local edge = 1.0
            if s.y < 20 then edge = math.max(0, s.y / 20)
            elseif s.y > sh - 20 then edge = math.max(0, (sh - s.y) / 20) end

            local a = math.floor(210 * fade * edge)
            if a > 3 then
                render.circle(s.x, s.y, s.size, {240, 245, 255, a}, true)
            end
        end
    elseif idx == 3 then
        local orbs = ps.orbs
        for i = 1, #orbs do
            local o = orbs[i]
            o.x = o.x + o.vx * mspd * dt
            o.y = o.y + o.vy * mspd * dt
            if o.x < -o.size then o.x = sw + o.size
            elseif o.x > sw + o.size then o.x = -o.size end
            if o.y < -o.size then o.y = sh + o.size
            elseif o.y > sh + o.size then o.y = -o.size end
            o.vx = o.vx + (math.random() - 0.5) * 40 * dt
            o.vy = o.vy + (math.random() - 0.5) * 40 * dt
            if math.abs(o.vx) > 90 then o.vx = o.vx > 0 and 90 or -90 end
            if math.abs(o.vy) > 90 then o.vy = o.vy > 0 and 90 or -90 end
        end
        local LINK = 180
        for i = 1, #orbs - 1 do
            for j = i + 1, #orbs do
                local dx, dy = orbs[i].x - orbs[j].x, orbs[i].y - orbs[j].y
                local d2 = dx*dx + dy*dy
                if d2 < LINK * LINK then
                    local d = math.sqrt(d2)
                    local a = math.floor((1 - d / LINK) * 130 * fade)
                    if a > 3 then
                        render.line(orbs[i].x, orbs[i].y, orbs[j].x, orbs[j].y,
                            {150, 190, 255, math.floor(a * 0.30)}, 4)
                        render.line(orbs[i].x, orbs[i].y, orbs[j].x, orbs[j].y,
                            {200, 220, 255, a}, 1)
                    end
                end
            end
        end
        for i = 1, #orbs do
            local o = orbs[i]
            local a = math.floor(160 * fade)
            if a > 3 then
                render.circle(o.x, o.y, o.size * 3.0, {140, 180, 255, math.floor(a * 0.06)}, true)
                render.circle(o.x, o.y, o.size * 2.0, {160, 200, 255, math.floor(a * 0.14)}, true)
                render.circle(o.x, o.y, o.size * 1.4, {190, 215, 255, math.floor(a * 0.30)}, true)
                render.circle(o.x, o.y, o.size, {230, 240, 255, a}, true)
            end
        end
    end
end


-- Menu Background overlay. Register this before later paint overlays (notably
-- Watermark) so the host's reverse paint dispatch composites it last/on top.
events.on("paint", function()
    local dt = render.frame_time()
    local menu_open = ui.is_menu_opened()

    local bt = (state.blur_enabled and menu_open) and 1 or 0
    local bspd = math.max(1, tonumber(state.blur_speed) or 8)
    blur_fade = blur_fade + (bt - blur_fade) * (1 - math.exp(-bspd * dt))
    if blur_fade < 0.005 then blur_fade = 0 end

    local pt = (state.blur_particles_enabled and menu_open) and 1 or 0
    local pspd = math.max(1, tonumber(state.particles_speed) or 8)
    particles_fade = particles_fade + (pt - particles_fade) * (1 - math.exp(-pspd * dt))
    if particles_fade < 0.005 then particles_fade = 0 end

    local sw, sh = render.screen_size()
    if not sw or not sh then return end
    if blur_fade > 0.005 then
        local opacity = math.max(0, math.min(1, (tonumber(state.blur_opacity) or 0.55) * blur_fade))
        local alpha = math.floor(230 * opacity)
        local white = state.blur_mode == 1
        local cr, cg, cb = 8, 8, 8
        if white then cr, cg, cb = 240, 240, 240 end
        if alpha > 2 then
            render.rect(0, 0, sw, sh, {cr, cg, cb, alpha}, true)
            local secondary_alpha = math.floor(alpha * 0.12)
            if secondary_alpha > 2 then
                if white then
                    render.rect(0, 0, sw, sh, {220, 220, 220, secondary_alpha}, true)
                else
                    render.rect(0, 0, sw, sh, {24, 24, 24, secondary_alpha}, true)
                end
            end
            local vignette_h = sh * 0.35
            local vignette_alpha = math.floor(alpha * 0.35)
            if vignette_alpha > 2 then
                render.rect_filled_fade(0, 0, sw, vignette_h,
                    {0, 0, 0, vignette_alpha}, {0, 0, 0, vignette_alpha},
                    {0, 0, 0, 0}, {0, 0, 0, 0})
                render.rect_filled_fade(0, sh - vignette_h, sw, vignette_h,
                    {0, 0, 0, 0}, {0, 0, 0, 0},
                    {0, 0, 0, vignette_alpha}, {0, 0, 0, vignette_alpha})
            end
        end
    end

    if particles_fade > 0.005 then
        local particle_index = math.max(1, math.min(3, tonumber(state.blur_particles) or 1))
        SB.draw_blur_particles(particle_index, sw, sh, particles_fade, dt, client.time())
    end
end)

-- Autobuy
-- Purchase order is intentional: primary -> selected armor -> secondary ->
-- defuse kit -> utility -> Zeus. The engine executes buy commands in order,
-- so available money is reserved for primary + armor before secondary purchases.
SB.do_buy = function()
    if not state.cb_autobuy then return false, "autobuy_disabled" end

    local me = entity.local_player()
    if not me or not me.alive then return false, "local_player_unavailable" end

    local cmds = {}
    local function add(command)
        if command and command ~= "" then cmds[#cmds + 1] = command end
    end

    if state.cb_weapons then
        local prim = math.floor(tonumber(state.combo_primary) or 1)
        -- 1=None, 2=G3SG1/SCAR-20, 3=AWP, 4=SSG 08, 5=AK-47,
        -- 6=M4A1-S, 7=M4A1, 8=Negev.
        if prim == 2 then
            if me.team == 2 then add("buy g3sg1")
            elseif me.team == 3 then add("buy scar20") end
        elseif prim == 3 then add("buy awp")
        elseif prim == 4 then add("buy ssg08")
        elseif prim == 5 then add("buy ak47")
        elseif prim == 6 then add("buy m4a1_silencer")
        elseif prim == 7 then add("buy m4a1")
        elseif prim == 8 then add("buy negev") end

        -- Armor intentionally precedes the secondary: if cash covers the
        -- chosen primary + armor, that pair wins over a secondary purchase.
        local armor = math.floor(tonumber(state.combo_armor) or 1)
        if armor == 2 then add("buy vest")
        elseif armor == 3 then add("buy vesthelm") end

        -- 1=None, 2=R8 Revolver, 3=Desert Eagle.
        local secondary = math.floor(tonumber(state.combo_secondary) or 1)
        if secondary == 2 then add("buy revolver")
        elseif secondary == 3 then add("buy deagle") end
    end

    local extras = type(state.multi_another) == "table" and state.multi_another or {}
    -- Another is independent from Utility. Defuse Kit remains before grenades.
    if state.cb_another and extras[2] and me.team == 3 then add("buy defuser") end

    if state.cb_utility then
        local u = type(state.multi_utility) == "table" and state.multi_utility or {}
        -- Incendiary and Molotov are team-specific equivalents.
        if u[1] then
            if me.team == 2 then add("buy molotov")
            elseif me.team == 3 then add("buy incgrenade") end
        end
        if u[2] then add("buy hegrenade") end
        if u[3] then add("buy smokegrenade") end
        if u[4] then add("buy flashbang") end
    end

    -- Zeus is also controlled by Another, but follows Utility in buy priority.
    if state.cb_another and extras[1] then add("buy taser") end

    if #cmds == 0 then return false, "nothing_selected" end
    if not console or type(console.exec) ~= "function" then
        return false, "console_unavailable"
    end

    local accepted, reason = console.exec(table.concat(cmds, "; "))
    return accepted == true, reason, table.concat(cmds, "; ")
end

local buy_pending = false
local buy_time = 0
local buy_attempts = 0
local BUY_RETRY_INTERVAL = 0.25
local BUY_MAX_ATTEMPTS = 12

events.on("game_event", function(e)
    if not e or e.name ~= "round_start" then return end
    if not state.cb_autobuy then
        buy_pending = false
        return
    end
    buy_pending = true
    buy_attempts = 0
    buy_time = client.time()
    if state.buy_delay_enabled then
        buy_time = buy_time + (state.buy_delay_value or 0.5)
    end
end)

events.on("paint", function()
    if not buy_pending then return end
    -- Turning the master switch off cancels an already queued round purchase.
    if not state.cb_autobuy then buy_pending = false; return end

    local now = client.time()
    if now < buy_time then return end

    local me = entity.local_player()
    if not me or not me.alive then
        buy_attempts = buy_attempts + 1
        if buy_attempts < BUY_MAX_ATTEMPTS then
            buy_time = now + BUY_RETRY_INTERVAL
        else
            buy_pending = false
        end
        return
    end

    local safe, err, accepted, reason = api.protect(SB.do_buy)
    if safe and accepted == true then
        -- One accepted command batch per round; do not repeat purchases on
        -- subsequent paint frames (retries can buy duplicates or replace gear).
        buy_pending = false
        return
    end

    if safe and (reason == "nothing_selected" or reason == "autobuy_disabled") then
        buy_pending = false
        return
    end

    buy_attempts = buy_attempts + 1
    if buy_attempts < BUY_MAX_ATTEMPTS then
        buy_time = now + BUY_RETRY_INTERVAL
    else
        buy_pending = false
    end
end)

-- AutoWall
local aw_target, aw_is_pen, aw_init = nil, false, false
local aw_pos = {x=0, y=0, z=0}
local aw_expires = 0
SB.aw_reset = function() aw_target = nil; aw_is_pen = false; aw_init = false end
events.on("shutdown", SB.aw_reset)
events.on("pre_rage", function()
    if not (state.aw_truth and state.aw_visual) then SB.aw_reset(); return end
    local me = entity.local_player()
    if not me or not me.alive then SB.aw_reset(); return end
    local best, best_s = nil, -math.huge
    for _, pl in ipairs(entity.players(true)) do
        if pl.alive then
            local dx, dy, dz = pl.origin.x - me.origin.x, pl.origin.y - me.origin.y, pl.origin.z - me.origin.z
            if dx*dx + dy*dy + dz*dz < 4000*4000 then
                local hb = combat.hitboxes(pl.id)
                if hb then
                    for _, h2 in ipairs(hb.hitboxes) do
                        local d = combat.damage(pl.id, h2.center, hb.tick)
                        if d then
                            local sc = d.damage
                            if d.penetrated then sc = sc + 20 end
                            if d.hitgroup == 1 then sc = sc + 40 end
                            if sc > best_s then
                                best = {pos = h2.center, pen = d.penetrated}
                                best_s = sc
                            end
                        end
                    end
                end
            end
        end
    end
    if best then
        aw_target = {x = best.pos.x, y = best.pos.y, z = best.pos.z}
        aw_is_pen = best.pen
        aw_expires = client.time() + state.aw_hold
    else SB.aw_reset() end
end)
events.on("paint", function()
    if not (state.aw_truth and state.aw_visual) then SB.aw_reset(); return end
    if client.time() > aw_expires then SB.aw_reset(); return end
    if not aw_target then return end
    if not aw_init then
        aw_pos.x, aw_pos.y, aw_pos.z = aw_target.x, aw_target.y, aw_target.z
        aw_init = true
    else
        local k = 1 - math.exp(-state.aw_smooth * 20 * render.frame_time())
        aw_pos.x = aw_pos.x + (aw_target.x - aw_pos.x) * k
        aw_pos.y = aw_pos.y + (aw_target.y - aw_pos.y) * k
        aw_pos.z = aw_pos.z + (aw_target.z - aw_pos.z) * k
    end
    local sx, sy, on = render.world_to_screen(aw_pos)
    if not sx or not on then return end
    local sz, half = state.aw_sq_size, state.aw_sq_size * 0.5
    local b = aw_is_pen and state.aw_col_through or state.aw_col_blocked
    render.rect(sx - half, sy - half, sz, sz, {b.r, b.g, b.b, 255}, false)
    render.rect(sx - half + 1, sy - half + 1, sz - 2, sz - 2, {b.r, b.g, b.b, 80}, true)
end)

-- NAMECHANGER
local nc_data = nil

-- status: "init" | "ok" | "no_ffi" | "no_dll" | "dll_init_failed"
local NC_STATUS = "init"

SB.nc_init = function()
    -- 1. ffi
    local ffi_mod = rawget(_G, "ffi")
    if not ffi_mod then
        local rok, _, r = api.protect(function() return require("ffi") end)
        if rok and r then ffi_mod = r end
    end
    if not ffi_mod then
        NC_STATUS = "no_ffi"
        return
    end

    -- 2. cdefs (kernel32 helpers)
    api.protect(function() ffi_mod.cdef([[
        void* __stdcall LoadLibraryA(const char*);
        unsigned int __stdcall GetCurrentDirectoryA(unsigned int, char*);
        unsigned int __stdcall GetModuleFileNameA(void*, char*, unsigned int);
        unsigned int __stdcall ExpandEnvironmentStringsA(const char*, char*, unsigned int);
        int  nc_init(void);
        int  nc_set(const char*);
        int  nc_set_clantag(const char*, const char*);
        int  nc_disable(void);
        int  nc_tick(void);
    ]]) end)

    local k32_ok, _, k32 = api.protect(function() return ffi_mod.load("kernel32") end)
    if not k32_ok or not k32 then
        NC_STATUS = "no_dll"
        return
    end

    -- 3. CWD via GetCurrentDirectoryA
    local cwd = nil
    api.protect(function()
        local buf = ffi_mod.new("char[1024]")
        local len = k32.GetCurrentDirectoryA(1024, buf)
        if len > 0 and len < 1024 then
            cwd = ffi_mod.string(buf, len)
        end
    end)

    -- 4. process exe dir via GetModuleFileNameA
    local exe_dir = nil
    api.protect(function()
        local buf = ffi_mod.new("char[1024]")
        local len = k32.GetModuleFileNameA(nil, buf, 1024)
        if len > 0 and len < 1024 then
            local full = ffi_mod.string(buf, len)
            exe_dir = full:match("^(.*)[/\\][^/\\]+$")
        end
    end)

    -- 5. env expansion via ExpandEnvironmentStringsA
    local function expand(env_str)
        local result = nil
        api.protect(function()
            local buf = ffi_mod.new("char[1024]")
            local len = k32.ExpandEnvironmentStringsA(env_str, buf, 1024)
            if len > 0 and len < 1024 then
                result = ffi_mod.string(buf, len - 1)  -- drop trailing \0
            end
        end)
        return result
    end

    local localappdata = expand("%LOCALAPPDATA%")
    local appdata      = expand("%APPDATA%")
    local userprofile  = expand("%USERPROFILE%")

    -- 6. build candidate list
    local candidates = {}
    local seen = {}
    local function add(p)
        if p and p ~= "" and not seen[p] then
            seen[p] = true
            candidates[#candidates+1] = p
        end
    end

    -- 6b. LOCALAPPDATA\skeet\native\
    if localappdata then
        add(localappdata .. "\\skeet\\native\\namechanger.dll")
        add(localappdata .. "/skeet/native/namechanger.dll")
        add(localappdata .. "\\skeet\\namechanger.dll")
    end

    -- 6c. APPDATA\skeet\native\
    if appdata then
        add(appdata .. "\\skeet\\native\\namechanger.dll")
        add(appdata .. "/skeet/native/namechanger.dll")
    end

    -- 6d. USERPROFILE\AppData\Local\skeet\native\
    if userprofile then
        add(userprofile .. "\\AppData\\Local\\skeet\\native\\namechanger.dll")
        add(userprofile .. "/AppData/Local/skeet/native/namechanger.dll")
    end

    -- 6e. CWD-relative
    if cwd then
        add(cwd .. "\\native\\namechanger.dll")
        add(cwd .. "/native/namechanger.dll")
        add(cwd .. "\\namechanger.dll")
        add(cwd .. "/namechanger.dll")
    end

    -- 6f. exe-relative
    if exe_dir then
        add(exe_dir .. "\\namechanger.dll")
        add(exe_dir .. "/namechanger.dll")
    end

    -- 6g. last resort
    add(DLL_PATH)
    add("namechanger.dll")

    -- GetFileAttributesA (fast stat, no DLL loading)
    api.protect(function() ffi_mod.cdef("unsigned int __stdcall GetFileAttributesA(const char*);") end)

    local INVALID_ATTRS = 0xFFFFFFFF

    local lib = nil
    for i, path in ipairs(candidates) do

        local attrs = INVALID_ATTRS
        api.protect(function()
            local a = k32.GetFileAttributesA(path)
            attrs = tonumber(a) or INVALID_ATTRS
        end)

        if attrs ~= INVALID_ATTRS and attrs ~= 4294967295 then
            api.protect(function() return k32.LoadLibraryA(path) end)
            local lok, _, l = api.protect(function() return ffi_mod.load(path) end)
            if lok and l then
                lib = l
                break
            end
        end
    end

    if not lib then
        NC_STATUS = "no_dll"
        return
    end

    -- 8. init
    local init_ok = api.protect(function() return lib.nc_init() end)
    if not init_ok then
        NC_STATUS = "dll_init_failed"
        return
    end

    -- 9. nc_data
    nc_data = {
        ffi = ffi_mod, lib = lib,
        buf_nick  = ffi_mod.new("char[256]"),
        buf_empty = ffi_mod.new("char[1]", ""),
        buf_sep   = ffi_mod.new("char[2]", " "),
        cached_base = nil, cached_frames = nil, cached_mode = nil,
        cached_wrap = nil, cached_cursor = nil, cached_selector = nil,
        last_combined = nil, last_ui_poll = 0,
        cached_ui = { nc_on = false, last_n = "", last_t = "", last_pos = 1, nc_cursor = 1 },
        alive = true,
    }
    NC_STATUS = "ok"
end
-- Initialize the native module through the official RazeClub API guard.
SB.api_safe(function() SB.nc_init() end)

-- On-Shot Anti-Aim settings are edited in the Ragebot panel.
-- This UI-only profile is kept separate from the live Stand/Crouch/Move/Air AA logic.

local LOOKALIKE = {
    e="3", i="1", s={"$", "5"}, g="9", a="@", o="0", t="7", l="|", b="8", z="2",
    w="\\/\\/", v="\\/", N="/\\/", m="rn", M="/\\/\\",
}

SB.nc_wrap = function(t, w)
    if w == 1 then return "[" .. t .. "]"
    elseif w == 2 then return "{" .. t .. "}"
    elseif w == 3 then return "<" .. t .. ">"
    elseif w == 4 then return "= " .. t .. " =" end
    return t
end

SB.nc_typing = function(t, w, cursor_idx)
    local cur = CURSOR_CHARS[cursor_idx or 1] or "|"
    local pre, suf = "", ""
    if w == 1 then pre, suf = "[", "]"
    elseif w == 2 then pre, suf = "{", "}"
    elseif w == 3 then pre, suf = "<", ">"
    elseif w == 4 then pre, suf = "= ", " =" end
    local f = {pre .. cur .. suf, pre .. suf}
    for i = 1, #t do
        local p = pre .. t:sub(1, i) .. cur .. suf
        f[#f+1] = p
        if i==2 or i==4 or i==5 or i==7 or i==8 then
            f[#f+1] = pre .. t:sub(1, i) .. suf; f[#f+1] = p
        end
    end
    f[#f+1] = pre .. t .. suf; f[#f+1] = pre .. t .. cur .. suf; f[#f+1] = pre .. t .. suf
    for i = #t-1, 1, -1 do
        local p = pre .. t:sub(1, i) .. cur .. suf
        f[#f+1] = pre .. t:sub(1, i) .. suf; f[#f+1] = p
        if i==4 or i==2 then f[#f+1] = pre .. t:sub(1, i) .. suf; f[#f+1] = p end
    end
    f[#f+1] = pre .. suf; f[#f+1] = pre .. cur .. suf
    return f
end

SB.nc_jitter = function(t, w)
    t = SB.nc_wrap(t, w)
    local f = {t}
    for _ = 1, 6 do
        local c = {}
        for i = 1, #t do c[i] = t:sub(i, i) end
        for _ = 1, math.min(2, #t) do
            local p = math.random(1, #t); local r = LOOKALIKE[c[p]]
            if type(r) == "table" then r = r[math.random(1, #r)] end
            if r then c[p] = r end
        end
        f[#f+1] = table.concat(c); f[#f+1] = t
    end
    return f
end

SB.nc_slide = function(t, w)
    t = SB.nc_wrap(t, w)
    local f = {}
    local p = t .. "    " .. t
    for i = 1, #p - 4 do f[#f+1] = p:sub(i, i+4) end
    return f
end

-- Selector:      -,   .
SB.nc_selector = function(t, selector_idx)
    local wrappers = {
        {"[", "]"}, {"{", "}"}, {"|", "|"}, {"<", ">"},
    }
    local pair = wrappers[selector_idx or 1] or wrappers[1]
    local chars = {}
    --  UTF-8  ,     .
    for ch in t:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        chars[#chars + 1] = ch
    end
    if #chars == 0 then return {""} end
    local frames = {}
    for i = 1, #chars do
        local frame = {}
        for j = 1, #chars do
            if i == j then
                frame[#frame + 1] = pair[1] .. chars[j] .. pair[2]
            else
                frame[#frame + 1] = chars[j]
            end
        end
        frames[#frames + 1] = table.concat(frame)
    end
    return frames
end

SB.nc_sync = function(now)
    if not nc_data or not nc_data.alive then return end
    local cu, lib = nc_data.cached_ui, nc_data.lib
    if not cu.nc_on then
        if nc_data.last_combined ~= nil then
            lib.nc_set_clantag(nc_data.buf_empty, nc_data.buf_sep)
            lib.nc_disable(); nc_data.last_combined = nil
        end
        return
    end
    local n = ""
    if cu.nc_type == 2 then
        local names = cu.nc_valid_names or {}
        local selected = {}
        if cu.nc_steal_mode == 1 then
            local idx = cu.nc_steal_single or 1
            if names[idx] then selected[1] = names[idx] end
        elseif cu.nc_steal_mode == 2 then
            for i = 1, #names do
                if cu.nc_steal_multi[i] then selected[#selected+1] = names[i] end
            end
        end

        if #selected > 0 then
            if cu.nc_steal_mode == 1 then
                n = selected[1]
            else
                local delay = cu.nc_steal_delay or 1.0
                n = selected[math.floor(now / delay) % #selected + 1]
            end
        end
    else
        n = cu.nc_name or ""
    end
    if n == "" then n = " " end
    local t = ""
    local mode = cu.tag_anim_enabled and (cu.tag_mode or 1) or 0
    local selector_wrap = cu.selector_wrap or 1
    -- Selector supplies its own framing; regular Tag Wrapper is ignored in that mode.
    local wrap = (mode == 4) and 0
        or (cu.tag_wrap_enabled and (cu.tag_wrap or 1) or 0)
    local cursor = cu.nc_cursor or 1
    if cu.tag_on then
        local base = ""
        if cu.tag_source == 1 then
            -- Script: fixed Euphoria tag, animated by the shared pipeline.
            base = "euphoria"
        elseif cu.tag_source == 2 then
            local idx = cu.tag_single or 1
            local preset = NC_TAG_PRESETS[idx]
            if preset then
                local pfx = ""
                if preset.postfixes then
                    local si = cu.nc_pfx_single or 1
                    if si > 1 then pfx = preset.postfixes[si] or "" end
                end
                base = preset.name .. pfx
            end
        elseif cu.tag_source == 3 then
            local selected = {}
            for i = 1, #NC_TAG_PRESETS do
                if cu.tag_presets and cu.tag_presets[i] then
                    local preset = NC_TAG_PRESETS[i]
                    local pfx = ""
                    if preset.postfixes then
                        local pi = cu.tag_pfx and cu.tag_pfx[i] or 1
                        if pi > 1 then pfx = preset.postfixes[pi] or "" end
                    end
                    selected[#selected + 1] = preset.name .. pfx
                end
            end
            if #selected > 0 then
                local delay = cu.swap_delay or 1.0
                base = selected[math.floor(now / delay) % #selected + 1]
            end
        else
            base = cu.tag_txt or ""
        end

        if base ~= "" then
            if nc_data.cached_base ~= base or nc_data.cached_mode ~= mode
               or nc_data.cached_wrap ~= wrap or nc_data.cached_cursor ~= cursor
               or nc_data.cached_selector ~= selector_wrap then
                nc_data.cached_base, nc_data.cached_mode, nc_data.cached_wrap, nc_data.cached_cursor,
                    nc_data.cached_selector = base, mode, wrap, cursor, selector_wrap
                if mode == 1 then nc_data.cached_frames = SB.nc_typing(base, wrap, cursor)
                elseif mode == 2 then nc_data.cached_frames = SB.nc_jitter(base, wrap)
                elseif mode == 3 then nc_data.cached_frames = SB.nc_slide(base, wrap)
                elseif mode == 4 then
                    nc_data.cached_frames = SB.nc_selector(base, selector_wrap)
                    -- Selector       .
                    --        
                    --    nc_set   .
                    nc_data.selector_index = 1
                    nc_data.selector_last_sent = nil
                else nc_data.cached_frames = {SB.nc_wrap(base, wrap)} end
            end
            if mode == 4 and #nc_data.cached_frames > 1 then
                --      :  
                --     nc_set.   /
                --   ,     .
                local sp = math.max(0.01, (cu.tag_speed or 0.15) * 0.3)
                nc_data.selector_index = nc_data.selector_index or 1
                if nc_data.selector_last_sent
                   and now - nc_data.selector_last_sent >= sp then
                    nc_data.selector_index = (nc_data.selector_index % #nc_data.cached_frames) + 1
                    nc_data.selector_last_sent = nil
                end
                t = nc_data.cached_frames[nc_data.selector_index]
            elseif mode >= 1 and #nc_data.cached_frames > 1 then
                local sp = math.max(0.01, (cu.tag_speed or 0.15) * 0.3)
                t = nc_data.cached_frames[math.floor(now / sp) % #nc_data.cached_frames + 1]
            else
                t = nc_data.cached_frames[1]
            end
        end
    end
    --       .
    --      cached_ui: nc_set  ,
    --          paint.
    do
        cu.last_n, cu.last_t, cu.last_pos = n, t, cu.tag_pos
        local comb = n
        if t ~= "" then
            if cu.tag_pos == 2 then comb = n .. " " .. t else comb = t .. " " .. n end
        end
        if #comb > 127 then comb = comb:sub(1, 127) end
        if comb ~= nc_data.last_combined then
            lib.nc_set_clantag(nc_data.buf_empty, nc_data.buf_sep)
            nc_data.ffi.copy(nc_data.buf_nick, comb)
            nc_data.buf_nick[#comb] = 0
            if lib.nc_set(nc_data.buf_nick) == 0 then
                nc_data.last_combined = comb
                --       .
                if mode == 4 and t ~= "" then
                    nc_data.selector_last_sent = now
                end
            end
        end
    end
end

SB.nc_sanitize_nick = function(s)
    s = tostring(s or ""):gsub('[%c"\\;]', "")
    if #s > 64 then s = s:sub(1, 64) end
    return s
end

--   controller ID  
local nc_local_real_id = nil

SB.nc_find_local_real_id = function(players)
    local me = entity.local_player()
    if not me then return nil end

    --  :   ?
    if nc_local_real_id then
        for _, pl in ipairs(players) do
            if pl.id == nc_local_real_id then return nc_local_real_id end
        end
        nc_local_real_id = nil
    end

    --  ID,  API    0
    if me.id and me.id ~= 0 then
        nc_local_real_id = me.id
        return me.id
    end

    --  : match  origin ( )
    if me.origin and me.origin.x then
        local best_pl, best_d2 = nil, math.huge
        for _, pl in ipairs(players) do
            if pl.origin and pl.origin.x then
                local dx = pl.origin.x - me.origin.x
                local dy = pl.origin.y - me.origin.y
                local dz = pl.origin.z - me.origin.z
                local d2 = dx*dx + dy*dy + dz*dz
                if d2 < best_d2 then
                    best_d2, best_pl = d2, pl
                end
            end
        end
        if best_pl and best_d2 < 100 * 100 then
            nc_local_real_id = best_pl.id
            return best_pl.id
        end
    end

    -- Fallback:    (,   )
    if me.name then
        for _, pl in ipairs(players) do
            if pl.name == me.name then
                nc_local_real_id = pl.id
                return pl.id
            end
        end
    end

    return nil
end

SB.nc_get_valid_names = function()
    local players = entity.players()
    if not players or #players == 0 then return {} end

    local my_real_id = SB.nc_find_local_real_id(players)

    local names, seen = {}, {}
    for _, pl in ipairs(players) do
        local skip = (pl.id == 0) or (my_real_id ~= nil and pl.id == my_real_id)
        if not skip then
            local sname = SB.nc_sanitize_nick(pl.name)
            if #sname > 0 and not seen[sname] then
                seen[sname] = true
                names[#names+1] = sname
            end
        end
    end
    table.sort(names)
    return names
end

SB.nc_tick_paint = function()
    if not nc_data or not nc_data.alive then return end
    local now = client.time()
    if now - nc_data.last_ui_poll > 0.1 then
        nc_data.last_ui_poll = now
        local cu = nc_data.cached_ui
        cu.nc_on = state.nc_on
        if cu.nc_on then
            cu.nc_type = state.nc_type
            cu.nc_name = state.nc_name:sub(1, 64)
            cu.nc_steal_mode = state.nc_steal_mode
            cu.nc_steal_single = state.nc_steal_single
            cu.nc_steal_multi = state.nc_steal_multi or {}
            cu.nc_steal_delay = state.nc_steal_delay or 1.0
            if state.nc_type == 2 then
                cu.nc_valid_names = SB.nc_get_valid_names()
            end
            cu.tag_txt = state.nc_tag:sub(1, 64)
            cu.tag_on, cu.tag_wrap, cu.tag_mode, cu.tag_pos =
                state.nc_tag_on, state.nc_tag_wrap, state.nc_tag_mode, state.nc_tag_pos
            cu.tag_speed = state.nc_tag_spd
            cu.nc_cursor = state.nc_cursor or 1
            cu.tag_source = state.nc_tag_source or 1
            cu.tag_single = state.nc_tag_single or 1
            cu.tag_presets = state.nc_tag_presets or {}
            cu.swap_delay = state.nc_swap_delay or 1.0
            -- Certain keeps its preset-specific postfix control. Script uses
            -- the fixed Euphoria base and does not read a preset.
            local single_preset_index = math.floor(tonumber(state.nc_tag_single) or 1)
            local single_preset_key = "nc_pfx_" .. tostring(single_preset_index)
            cu.nc_pfx_single = state[single_preset_key] or 1
            state.nc_pfx_single = cu.nc_pfx_single -- legacy alias for v1 configs
            cu.tag_wrap_enabled = state.nc_tag_wrap_enabled == true
            cu.tag_anim_enabled = state.nc_tag_anim_enabled == true
            cu.selector_wrap = state.nc_selector_wrap or 1
            local pfx = {}
            for i = 1, #NC_TAG_PRESETS do
                pfx[i] = state["nc_pfx_" .. i] or 1
            end
            cu.tag_pfx = pfx
        end
    end
    SB.nc_sync(now)
end
events.on("paint", function() SB.api_safe(SB.nc_tick_paint) end)
events.on("frame_stage", function()
    if not nc_data or not nc_data.alive then return end
    if nc_data.cached_ui.nc_on then
        SB.api_safe(function() nc_data.lib.nc_tick() end)
    end
end)
events.on("shutdown", function()
    if not nc_data then return end
    nc_data.alive = false
    SB.api_safe(function()
        nc_data.lib.nc_set_clantag(nc_data.buf_empty, nc_data.buf_sep)
        nc_data.lib.nc_disable()
    end)
end)

-- ANTI-AIM
local aa_rt = {
    spin_angle     = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0, osaa=0 },
    spin_last      = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0, osaa=0 },
    jit_phase      = { aa_stand=false, aa_crouch=false, aa_move=false, aa_air=false, osaa=false },
    jit_last       = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0, osaa=0 },
    jit_rand       = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0, osaa=0 },
    jit_idx        = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0, osaa=0 },
    flick_yaw_last = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0 },
    flick_yaw_val  = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0 },
    flick_yaw_active = { aa_stand=false, aa_crouch=false, aa_move=false, aa_air=false },
    flick_pit_last = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0 },
    flick_pit_val  = { aa_stand=0, aa_crouch=0, aa_move=0, aa_air=0 },
    flick_pit_active = { aa_stand=false, aa_crouch=false, aa_move=false, aa_air=false },
    manual_arrows_checked_at = -1,
    manual_arrows_cached = false,
    script_spin_active = false,
    native_rotation_reset_pending = false,
    native_rotation_reset_attempts = 0,
}
-- Order: Off(1), Camera(2), Up(3), Down(4), Custom(5). Off/Camera release our
-- pitch override; Up/Down/Custom use temporary settings.override calls (never settings.set).
-- The host may display their effective override while active, but the user's
-- saved native Pitch selection is not written or permanently changed.
local AA_PITCH_MAP = { [1] = 3, [2] = 0, [3] = 2, [4] = 1, [5] = 3 }

local AA_RESERVED = {
    ["anti aim"] = true, ["anti-aim"] = true,
    ["rotation"] = true, ["pitch mode"] = true, ["custom pitch"] = true,
    ["pitch"] = true, ["yaw"] = true, ["yaw mode"] = true,
    ["yaw offset"] = true, ["pitch offset"] = true,
    ["at target"] = true,
}
local AA_MODIFIERS = {}
local AA_ROTATION_FIELD = nil
SB.aa_manual_settings = {}
do
    -- Use the exact writable native descriptor exposed by settings.list().
    -- The native UI control is AA-Rotation: category "anti aim", name "rotation".
    local ok, err, list = api.protect(function() return settings.list() end)
    if ok and type(list) == "table" then
        local seen = {}
        local function compact_name(value)
            return tostring(value or ""):lower():gsub("[^%w]", "")
        end
        for _, f in ipairs(list) do
            if type(f) == "table" then
                local real_cat = tostring(f.category or "")
                local real_name = tostring(f.name or "")
                local nc = compact_name(real_name)
                local cat_compact = compact_name(real_cat)
                local is_aa_cat = cat_compact:find("antiaim", 1, true) ~= nil
                    or cat_compact == "aa" or cat_compact:match("^aa[%w_]*") ~= nil
                local type_name = tostring(f.type or ""):lower()
                local key = real_cat .. "/" .. nc

                if is_aa_cat and nc == "rotation" then
                    AA_ROTATION_FIELD = {
                        cat = real_cat, name = real_name,
                        type = type_name, writable = f.writable,
                    }
                    client.log_level("info", "[Euphoria AA] AA-Rotation descriptor: ",
                        real_cat, "/", real_name,
                        " type=", type_name,
                        " writable=", tostring(f.writable),
                        " bindable=", tostring(f.bindable))
                elseif is_aa_cat and (nc:find("yaw", 1, true) or nc:find("rotation", 1, true)) then
                    client.log_level("info", "[Euphoria AA] native descriptor: ",
                        real_cat, "/", real_name,
                        " type=", type_name,
                        " writable=", tostring(f.writable),
                        " bindable=", tostring(f.bindable))
                end

                if is_aa_cat and not seen[key] then
                    seen[key] = true
                    local is_primary_angle = AA_RESERVED[nc]
                        or nc:find("pitch", 1, true) ~= nil
                        or nc:find("yaw", 1, true) ~= nil
                        or nc:find("rotation", 1, true) ~= nil
                    local is_manual_arrow = nc:find("manual", 1, true) ~= nil
                        or nc:find("arrow", 1, true) ~= nil
                    if is_manual_arrow then
                        SB.aa_manual_settings[#SB.aa_manual_settings + 1] = {
                            cat = real_cat, name = real_name, type = type_name
                        }
                    end
                    if not is_primary_angle and not is_manual_arrow then
                        local neutral = nil
                        if type_name == "boolean" or type_name == "bool" or type_name == "checkbox" or type_name == "switch" then neutral = false
                        elseif type_name == "number" or type_name == "slider" or type_name == "float" or type_name == "int" or type_name == "integer" or type_name == "combo" or type_name == "list" or type_name == "select" then neutral = 0 end
                        if neutral ~= nil then
                            AA_MODIFIERS[#AA_MODIFIERS + 1] = {
                                cat = real_cat, name = real_name, value = neutral,
                                type = type_name, writable = f.writable,
                            }
                        end
                    end
                end
            end
        end
    elseif not ok then
        client.log_level("warning", "[Euphoria AA] settings.list() failed while locating AA-Rotation: ", tostring(err))
    end

    if not AA_ROTATION_FIELD then
        client.log_level("warning", "[Euphoria AA] AA-Rotation was not exposed by settings.list(); rotation reset is unavailable.")
    elseif AA_ROTATION_FIELD.writable ~= true then
        client.log_level("warning", "[Euphoria AA] AA-Rotation is exposed but not writable; the script will not try to change it.")
    end
end

-- Detect an active built-in Manual Arrows bind. In that case the native
-- feature owns the yaw rotation and the Lua profile must yield for this tick.
-- settings.binds() is the documented source for active native field binds.
SB.aa_manual_arrows_active = function(now)
    now = tonumber(now) or client.time()
    if (aa_rt.manual_arrows_checked_at or -1) >= now - 0.025 then
        return aa_rt.manual_arrows_cached == true
    end

    local active = false
    if settings and type(settings.binds) == "function" then
        local ok, _, binds = api.protect(function() return settings.binds() end)
        if ok and type(binds) == "table" then
            for _, bind in ipairs(binds) do
                if type(bind) == "table" and bind.active == true then
                    local name = tostring(bind.name or ""):lower()
                    local category = tostring(bind.category or ""):lower()
                    local combined = category .. " " .. name
                    local manual_label = combined:find("manual", 1, true) ~= nil
                        or combined:find("arrow", 1, true) ~= nil
                    local category_is_aa = category:find("anti", 1, true) ~= nil
                        or category:find("aa", 1, true) ~= nil
                    local bare_direction = name == "left" or name == "right"
                        or name == "back" or name == "forward"
                    if manual_label or (category_is_aa and bare_direction) then
                        active = true
                        break
                    end
                end
            end
        end
    end

    -- Some builds expose manual arrows as boolean AA fields instead of field
    -- binds. Read those fields without ever writing/overriding them.
    if not active then
        for _, descriptor in ipairs(SB.aa_manual_settings) do
            if descriptor.type == "boolean" or descriptor.type == "bool" or descriptor.type == "checkbox" then
                local ok, _, value = api.protect(function()
                    return settings.get(descriptor.cat, descriptor.name)
                end)
                if ok and value == true then
                    active = true
                    break
                end
            end
        end
    end

    aa_rt.manual_arrows_checked_at = now
    aa_rt.manual_arrows_cached = active
    return active
end

SB.aa_suppress_modifiers = function()
    for _, m in ipairs(AA_MODIFIERS) do
        if m.writable ~= false then
            api.protect(function() settings.override(m.cat, m.name, m.value) end)
        end
    end
end
SB.aa_release_modifiers = function()
    for _, m in ipairs(AA_MODIFIERS) do
        if m.writable ~= false then
            api.protect(function() settings.override(m.cat, m.name, nil) end)
        end
    end
end
SB.aa_reset_native_rotation = function()
    local field = AA_ROTATION_FIELD
    if not field or field.writable ~= true then return false end
    local field_type = tostring(field.type or ""):lower()
    if field_type ~= "number" and field_type ~= "float" and field_type ~= "int" and field_type ~= "integer" and field_type ~= "slider" then
        return false
    end

    -- Persist zero to the actual native AA-Rotation control. This is not a
    -- guessed setting and is separate from the per-tick rotation override.
    local set_ok, set_err, set_result = api.protect(function()
        return settings.set(field.cat, field.name, 0)
    end)
    if not set_ok or set_result == false then
        if aa_rt.native_rotation_reset_attempts <= 1 then
            client.log_level("warning", "[Euphoria AA] AA-Rotation reset failed: ",
                tostring(field.cat), "/", tostring(field.name),
                " writable=", tostring(field.writable),
                " set=", tostring(set_err))
        end
        return false
    end

    local read_ok, read_err, current = api.protect(function()
        return settings.get(field.cat, field.name)
    end)
    if not read_ok or tonumber(current) ~= 0 then
        -- A temporary settings.override may be reflected by get() until the
        -- next command tick. A successful set() is still considered applied.
        if aa_rt.native_rotation_reset_attempts <= 1 then
            client.log_level("info", "[Euphoria AA] AA-Rotation set to 0; readback=",
                tostring(current), " read=", tostring(read_err))
        end
    end
    return true
end

SB.aa_update_spin_state = function(active)
    active = active == true
    if active then
        aa_rt.native_rotation_reset_pending = false
        aa_rt.native_rotation_reset_attempts = 0
    elseif aa_rt.script_spin_active then
        aa_rt.native_rotation_reset_pending = true
        aa_rt.native_rotation_reset_attempts = 0
    end
    aa_rt.script_spin_active = active
end

SB.aa_finish_spin_reset = function()
    if not aa_rt.native_rotation_reset_pending or aa_rt.script_spin_active then return end
    aa_rt.native_rotation_reset_attempts = aa_rt.native_rotation_reset_attempts + 1
    local reset_ok = SB.aa_reset_native_rotation()
    if reset_ok or aa_rt.native_rotation_reset_attempts >= 8 then
        aa_rt.native_rotation_reset_pending = false
    end
end

events.on("post_move", function() SB.aa_finish_spin_reset() end)
events.on("post_rage", function() SB.aa_finish_spin_reset() end)
events.on("post_legit", function() SB.aa_finish_spin_reset() end)

SB.aa_release = function()
    SB.aa_update_spin_state(false)
    settings.override("anti aim", "rotation", nil)
    settings.override("anti aim", "pitch mode", nil)
    settings.override("anti aim", "custom pitch", nil)
    SB.aa_release_modifiers()
end
-- An inactive Lua profile must not force a zero rotation/pitch mode. Releasing
-- our temporary overrides lets the native anti-aim configuration and view yaw
-- remain authoritative (Yaw = Off means no Lua yaw override).
SB.aa_neutralize_for_state = function()
    SB.aa_update_spin_state(false)
    settings.override("anti aim", "rotation", nil)
    settings.override("anti aim", "pitch mode", nil)
    settings.override("anti aim", "custom pitch", nil)
    SB.aa_release_modifiers()
end
SB.aa_get_state = function(me)
    if (me.flags & 1) == 0 then return "aa_air" end
    if (me.flags & 2) ~= 0 then return "aa_crouch" end
    local v = me.velocity
    if math.sqrt(v.x*v.x + v.y*v.y) > 20 then return "aa_move" end
    return "aa_stand"
end

-- OSAA is armed by the local weapon_fire event. The main OSAA checkbox is the
-- only enable switch; its configured Yaw, Pitch and AA-type settings are applied together.
aa_rt.osaa_until = 0
aa_rt.osaa_enemy_until = 0
aa_rt.osaa_enemy_shots = {}
aa_rt.osaa_enemy_impacts = {}

SB.aa_vec_copy = function(v)
    if not v then return nil end
    local x, y, z = tonumber(v.x), tonumber(v.y), tonumber(v.z)
    if not x or not y or not z then return nil end
    return { x = x, y = y, z = z }
end

-- Minimum distance between two finite 3D segments. The second segment is the
-- local head hitbox capsule axis; the first is the enemy bullet's observed path.
SB.aa_segment_distance = function(a0, a1, b0, b1)
    local ux, uy, uz = a1.x-a0.x, a1.y-a0.y, a1.z-a0.z
    local vx, vy, vz = b1.x-b0.x, b1.y-b0.y, b1.z-b0.z
    local wx, wy, wz = a0.x-b0.x, a0.y-b0.y, a0.z-b0.z
    local aa = ux*ux + uy*uy + uz*uz
    local bb = ux*vx + uy*vy + uz*vz
    local cc = vx*vx + vy*vy + vz*vz
    local dd = ux*wx + uy*wy + uz*wz
    local ee = vx*wx + vy*wy + vz*wz
    local denom = aa*cc - bb*bb
    local sn, sd, tn, td

    if aa < 1e-8 then
        if cc < 1e-8 then
            local dx, dy, dz = a0.x-b0.x, a0.y-b0.y, a0.z-b0.z
            return math.sqrt(dx*dx + dy*dy + dz*dz)
        end
        local t = math.max(0, math.min(1, ee / cc))
        local dx, dy, dz = a0.x-(b0.x+t*vx), a0.y-(b0.y+t*vy), a0.z-(b0.z+t*vz)
        return math.sqrt(dx*dx + dy*dy + dz*dz)
    elseif cc < 1e-8 then
        local t = math.max(0, math.min(1, -dd / aa))
        local dx, dy, dz = (a0.x+t*ux)-b0.x, (a0.y+t*uy)-b0.y, (a0.z+t*uz)-b0.z
        return math.sqrt(dx*dx + dy*dy + dz*dz)
    else
        if denom < 1e-8 then
            sn, sd, tn, td = 0, 1, ee, cc
        else
            sn, sd = bb*ee-cc*dd, denom
            tn, td = aa*ee-bb*dd, denom
        end
        if sn < 0 then
            sn = 0
            tn, td = ee, cc
        elseif sn > sd then
            sn = sd
            tn, td = ee+bb, cc
        end
    end

    if tn < 0 then
        tn = 0
        if -dd < 0 then sn = 0
        elseif -dd > aa then sn = sd
        else sn, sd = -dd, aa end
    elseif tn > td then
        tn = td
        local v = -dd + bb
        if v < 0 then sn = 0
        elseif v > aa then sn = sd
        else sn, sd = v, aa end
    end

    local sc = math.abs(sn) < 1e-8 and 0 or sn / math.max(sd, 1e-8)
    local tc = math.abs(tn) < 1e-8 and 0 or tn / math.max(td, 1e-8)
    local dx = wx + sc*ux - tc*vx
    local dy = wy + sc*uy - tc*vy
    local dz = wz + sc*uz - tc*vz
    return math.sqrt(dx*dx + dy*dy + dz*dz)
end

SB.aa_top_hitbox = function(player_id)
    local ok, _, geo = api.protect(function() return combat.hitboxes(player_id) end)
    if not ok or type(geo) ~= "table" or type(geo.hitboxes) ~= "table" then return nil end
    local best, best_z = nil, -math.huge
    for _, hb in ipairs(geo.hitboxes) do
        local center = SB.aa_vec_copy(hb.center)
        if center and center.z > best_z then
            best, best_z = hb, center.z
        end
    end
    return best
end

SB.aa_osaa_enemy_check = function(me, now)
    if not state.osaa_enemy_enabled then
        aa_rt.osaa_enemy_until = 0
        aa_rt.osaa_enemy_shots = {}
        aa_rt.osaa_enemy_impacts = {}
        return false
    end

    for id, shots in pairs(aa_rt.osaa_enemy_shots) do
        local kept = {}
        for i = 1, #shots do
            if now - shots[i] <= 0.55 then kept[#kept+1] = shots[i] end
        end
        if #kept > 0 then aa_rt.osaa_enemy_shots[id] = kept
        else aa_rt.osaa_enemy_shots[id] = nil end
    end

    local impacts = aa_rt.osaa_enemy_impacts
    if #impacts == 0 then return now < (aa_rt.osaa_enemy_until or 0) end

    local local_head = SB.aa_top_hitbox(0)
    local head_a, head_b, head_radius
    if local_head then
        head_a = SB.aa_vec_copy(local_head.capsule_a) or SB.aa_vec_copy(local_head.center)
        head_b = SB.aa_vec_copy(local_head.capsule_b) or SB.aa_vec_copy(local_head.center)
        head_radius = tonumber(local_head.radius) or 0
    end
    if not head_a or not head_b then
        local zoff = ((me.flags or 0) & 2) ~= 0 and 46 or 64
        head_a = { x=me.origin.x, y=me.origin.y, z=me.origin.z+zoff }
        head_b = { x=head_a.x, y=head_a.y, z=head_a.z }
        head_radius = 4
    end

    local triggered = false
    for _, impact in ipairs(impacts) do
        local shots = aa_rt.osaa_enemy_shots[impact.id]
        local shot_recent = false
        if shots then
            for i = #shots, 1, -1 do
                local fired_at = shots[i]
                if impact.time >= fired_at - 0.04 and impact.time - fired_at <= 0.45 then
                    shot_recent = true
                    break
                end
            end
        end

        if shot_recent and now - impact.time <= 0.30 then
            local ok, _, enemy = api.protect(function() return entity.get(impact.id) end)
            if ok and enemy and enemy.alive and enemy.enemy and enemy.origin then
                local enemy_head = SB.aa_top_hitbox(impact.id)
                local start_pos = enemy_head and SB.aa_vec_copy(enemy_head.center) or nil
                if not start_pos then
                    local zoff = ((enemy.flags or 0) & 2) ~= 0 and 46 or 64
                    start_pos = { x=enemy.origin.x, y=enemy.origin.y, z=enemy.origin.z+zoff }
                end

                local distance = SB.aa_segment_distance(start_pos, impact.position, head_a, head_b)
                -- Head capsule radius plus a small tolerance catches near-head shots
                -- even when the server-side impact point is slightly offset by spread.
                if distance <= math.max(7, head_radius + 5) then
                    aa_rt.osaa_enemy_until = now + 0.16
                    triggered = true
                    break
                end
            end
        end
    end

    aa_rt.osaa_enemy_impacts = {}
    return triggered or now < (aa_rt.osaa_enemy_until or 0)
end

events.on("game_event", function(ev)
    if not ev then return end
    local userid = tonumber(ev.userid)
    if not userid or userid == 0 then
        if ev.name == "weapon_fire" and userid == 0 and state.osaa_enabled then
            local offset = tonumber(state.osaa_offset) or 0.20
            if offset < 0.05 then offset = 0.05 elseif offset > 1.0 then offset = 1.0 end
            aa_rt.osaa_until = client.time() + offset
        end
        return
    end
    if not state.osaa_enemy_enabled then return end

    local now = client.time()
    if ev.name == "weapon_fire" then
        local shots = aa_rt.osaa_enemy_shots[userid] or {}
        shots[#shots+1] = now
        while #shots > 8 do table.remove(shots, 1) end
        aa_rt.osaa_enemy_shots[userid] = shots
    elseif ev.name == "bullet_impact" then
        local position = SB.aa_vec_copy(ev.position)
        if position then
            local pending = aa_rt.osaa_enemy_impacts
            pending[#pending+1] = { id=userid, position=position, time=now }
            while #pending > 32 do table.remove(pending, 1) end
        end
    end
end)

local aa_air_space_last_held = -999
local aa_air_duck_owned = false
SB.aa_air_duck_release = function()
    if aa_air_duck_owned then
        console.exec("-duck")
        aa_air_duck_owned = false
    end
end
SB.aa_key_is_down = function(vk)
    if not client or type(client.key_down) ~= "function" then return false end
    local ok, _, res = api.protect(function() return client.key_down(vk) end)
    return ok and (res == true or (type(res) == "number" and res > 0))
end
events.on("create_move", function()
    local native_on = settings.get("anti aim", "anti aim")
    if not native_on then SB.aa_air_duck_release(); SB.aa_release(); return end
    local me = entity.local_player()
    if not me or not me.alive then
        aa_rt.osaa_until = 0
        aa_rt.osaa_enemy_until = 0
        aa_rt.osaa_enemy_shots = {}
        aa_rt.osaa_enemy_impacts = {}
        SB.aa_air_duck_release(); SB.aa_release(); return
    end

    -- Air-Duck is scoped strictly to the Air Anti-Aim profile.
    local airborne = (me.flags & 1) == 0
    local ctrl_held = SB.aa_key_is_down(0x11) or SB.aa_key_is_down(0xA2) or SB.aa_key_is_down(0xA3)
    if state.euphoria_enabled == true and state.aa_air_duck and airborne then
        if not ctrl_held and not aa_air_duck_owned then
            console.exec("+duck")
            aa_air_duck_owned = true
        end
    else
        SB.aa_air_duck_release()
    end
    local sk = SB.aa_get_state(me)
    local interim_stand = false
    local now = client.time()
    local native_manual_arrows_active = SB.aa_manual_arrows_active(now)
    local osaa_enemy_active = SB.aa_osaa_enemy_check(me, now)
    local osaa_active = state.osaa_enabled == true
        and now < (aa_rt.osaa_until or 0)
    -- Edit component selects which settings are displayed in the builder only.
    -- All three configured components are active together when main OSAA is armed.
    local osaa_yaw_active = osaa_active
    local osaa_pitch_active = osaa_active
    local osaa_type_active = osaa_active
    local osaa_enemy_pitch_active = osaa_enemy_active == true

    if state.euphoria_enabled == true and sk == "aa_air" and state.aa_air_only_space then
        local space_down = false
        if client and type(client.key_down) == "function" then
            local ok, _, res = api.protect(function() return client.key_down(0x20) end)  -- VK_SPACE
            if ok and (res == true or (type(res) == "number" and res > 0)) then
                space_down = true
            end
        end
        local now_t = client.time()
        if space_down then
            aa_air_space_last_held = now_t
        end
        local within_threshold = (now_t - aa_air_space_last_held) <= (state.aa_air_space_threshold or 0.5)
        if not space_down and not within_threshold then
            sk = "aa_stand"
            interim_stand = true
        end
    end

    local base_profile_active = state.euphoria_enabled == true
        and (state[sk .. "_enabled"] == true or interim_stand)
    if not base_profile_active and not osaa_active and not osaa_enemy_active then
        SB.aa_neutralize_for_state()
        return
    end

    -- Suppress native auxiliary AA modifiers only while at least one Lua AA
    -- profile is actively driving the command. Do not disturb native AA when
    -- the selected Lua profile is disabled.
    SB.aa_suppress_modifiers()

    local cs = cmd.get()
    local view_yaw = (cs and cs.angles and cs.angles.y) or 0

    local yaw_idx = osaa_yaw_active and state.osaa_yaw or state[sk .. "_yaw"]
    local at_target_used = false
    local base_yaw = nil
    if not osaa_yaw_active and base_profile_active and state[sk .. "_at_target"] and cs and cs.angles then
        local look = math.angle_vectors(cs.angles)
        local best_enemy, best_fov = nil, math.huge
        for _, pl in ipairs(entity.players(true)) do
            if pl.alive then
                local to = math.angle_vectors(math.calc_angle(me.origin, pl.origin))
                local fov = math.calc_fov(look, to)
                if fov < best_fov then best_enemy, best_fov = pl, fov end
            end
        end
        if best_enemy then
            local to_enemy = math.calc_angle(me.origin, best_enemy.origin)
            base_yaw = math.normalize_angle(to_enemy.y - view_yaw)
            at_target_used = true
        end
    end
    if base_yaw == nil then
        -- In RazeClub's rotation convention, 0 is the Back direction.
        -- Off therefore needs a forward-facing 180-degree offset; mapping it
        -- to 0 made Off visually identical to Back.
        if     yaw_idx == 1 then base_yaw = 180
        elseif yaw_idx == 2 then base_yaw = -90
        elseif yaw_idx == 3 then base_yaw = 90
        elseif yaw_idx == 4 then base_yaw = 0
        elseif osaa_yaw_active then base_yaw = state.osaa_yaw_custom
        else                      base_yaw = state[sk .. "_yaw_custom"] end
    end

    -- OSAA can independently replace yaw direction, pitch or the Spin/Jitter type.
    -- Unselected axes continue using the current Stand/Crouch/Move/Air profile.
    local aa_type = osaa_type_active and (state.osaa_type or 1) or (state[sk .. "_aa_types"] or 1)
    local yaw_aa_on = osaa_type_active or (base_profile_active and state[sk .. "_extra_yaw_enabled"] == true)
    local spin_on = yaw_aa_on and (aa_type == 1)
    local jitter_on = yaw_aa_on and (aa_type == 2)
    SB.aa_update_spin_state(spin_on)
    local flick_enabled = base_profile_active and state[sk .. "_flick_enabled"] == true
    local flick_axes_legacy = state[sk .. "_flick_axes"] or {false, false}
    local flick_yaw_selected = state[sk .. "_flick_yaw_enabled"]
    local flick_pitch_selected = state[sk .. "_flick_pitch_enabled"]
    if flick_yaw_selected == nil then flick_yaw_selected = flick_axes_legacy[1] == true end
    if flick_pitch_selected == nil then flick_pitch_selected = flick_axes_legacy[2] == true end
    local flick_yaw_on = not (osaa_yaw_active or osaa_type_active)
        and flick_enabled and flick_yaw_selected == true and not spin_on
    local flick_pit_on = not (osaa_pitch_active or osaa_enemy_pitch_active)
        and flick_enabled and flick_pitch_selected == true
    local type_prefix = osaa_type_active and "osaa" or sk
    local rt_key = osaa_type_active and "osaa" or sk

    local off = 0
    if spin_on then
        local dt_spin = now - (aa_rt.spin_last[rt_key] or now)
        aa_rt.spin_last[rt_key] = now
        if dt_spin > 0.5 then dt_spin = 0 end
        -- RazeClub rotation sign is opposite to the UI direction labels: Left must advance positively.
        local dir = state[type_prefix .. "_spin_dir"] == 1 and 1 or -1
        local spd = state[type_prefix .. "_spin_speed"] * 20
        aa_rt.spin_angle[rt_key] = (aa_rt.spin_angle[rt_key] + spd * dir * dt_spin) % 360
        off = aa_rt.spin_angle[rt_key]
    elseif jitter_on then
        local mode = state[type_prefix .. "_jitter_mode"]
        local deg  = state[type_prefix .. "_jitter_degree"]
        local spd  = state[type_prefix .. "_jitter_speed"]
        if mode == 3 then
            if now - aa_rt.jit_last[rt_key] >= spd then
                aa_rt.jit_last[rt_key] = now
                aa_rt.jit_rand[rt_key] = (math.random() * 2 - 1) * deg
            end
            off = aa_rt.jit_rand[rt_key]
        elseif mode == 4 then
            if now - aa_rt.jit_last[rt_key] >= spd then
                aa_rt.jit_last[rt_key] = now
                aa_rt.jit_idx[rt_key] = (aa_rt.jit_idx[rt_key] + 1) % 3
            end
            off = ({ -deg, 0, deg })[aa_rt.jit_idx[rt_key] + 1]
        else
            if now - aa_rt.jit_last[rt_key] >= spd then
                aa_rt.jit_last[rt_key] = now
                aa_rt.jit_phase[rt_key] = not aa_rt.jit_phase[rt_key]
            end
            if mode == 1 then off = aa_rt.jit_phase[rt_key] and deg or -deg
            else off = aa_rt.jit_phase[rt_key] and deg or 0 end
        end
    end

    -- Random Flick (yaw)
    local flick_yaw = 0
    if flick_yaw_on then
        local delay = state[sk .. "_flick_yaw_delay"] or 1.0
        if now - (aa_rt.flick_yaw_last[sk] or 0) >= delay then
            aa_rt.flick_yaw_last[sk] = now
            aa_rt.flick_yaw_active[sk] = true
        end
        if aa_rt.flick_yaw_active[sk] then
            flick_yaw = 180
            aa_rt.flick_yaw_active[sk] = false
        end
    end

    local enemy_yaw_offset = osaa_enemy_active and (tonumber(state.osaa_enemy_offset) or 0) or 0
    -- Off is still an explicit Lua yaw mode: it means face the current view
    -- direction (180 in the host's rotation convention), not inherit Back.
    local selected_yaw_active = (yaw_idx ~= nil)
    local profile_yaw_active = base_profile_active and (selected_yaw_active or at_target_used)
    local apply_yaw_override = profile_yaw_active or osaa_yaw_active and selected_yaw_active
        or spin_on or jitter_on or flick_yaw_on or osaa_enemy_active
    if native_manual_arrows_active then
        -- Yield to the native manual direction. This keeps both the built-in
        -- arrow binds and their rotation modes fully authoritative.
        settings.override("anti aim", "rotation", nil)
    elseif apply_yaw_override then
        settings.override("anti aim", "rotation",
            math.normalize_angle(base_yaw + off + flick_yaw + enemy_yaw_offset))
    else
        -- No active Lua yaw mode: release only this script's temporary override.
        settings.override("anti aim", "rotation", nil)
    end

    -- Pitch (base + flick)
    -- Pitch options: 1=Off, 2=Camera, 3=Up, 4=Down, 5=Custom
    local pitch_idx = osaa_pitch_active and state.osaa_pitch
        or osaa_enemy_pitch_active and state.osaa_enemy_pitch
        or state[sk .. "_pitch"]
    local native_mode = AA_PITCH_MAP[pitch_idx] or 3
    local pitch_custom_source = osaa_pitch_active and state.osaa_pitch_custom
        or osaa_enemy_pitch_active and state.osaa_enemy_pitch_custom
        or state[sk .. "_pitch_custom"]
    local pitch_custom = math.floor((pitch_custom_source or 0) + 0.5)

    local flick_pit = 0
    if flick_pit_on then
        local delay = state[sk .. "_flick_pitch_delay"] or 1.0
        if now - (aa_rt.flick_pit_last[sk] or 0) >= delay then
            aa_rt.flick_pit_last[sk] = now
            aa_rt.flick_pit_active[sk] = true
        end
        if aa_rt.flick_pit_active[sk] then
            flick_pit = 1  -- marker: "this is flick tick"
            aa_rt.flick_pit_active[sk] = false
        end
    end

    -- Compute base_pitch (only needed to determine flick direction)
    local vp = (cs and cs.angles and cs.angles.x) or 0
    local base_pitch = nil
    if pitch_idx == 1 then
        base_pitch = 0                                   -- Off
    elseif pitch_idx == 2 then
        base_pitch = math.floor(vp + 0.5)                -- Camera
    elseif pitch_idx == 3 then
        base_pitch = 89                                  -- Up
    elseif pitch_idx == 4 then
        base_pitch = -89                                 -- Down
    elseif pitch_idx == 5 then
        base_pitch = pitch_custom                        -- Custom
    end

    if not base_profile_active and not osaa_pitch_active and not osaa_enemy_pitch_active then
        settings.override("anti aim", "pitch mode", nil)
        settings.override("anti aim", "custom pitch", nil)
    elseif flick_pit ~= 0 and base_pitch ~= nil then
        -- Flick is a temporary command-time override. The selected Lua pitch
        -- and the user's saved native Pitch setting are restored next tick.
        if base_pitch > 0 then
            settings.override("anti aim", "pitch mode", 1)  -- Down
        else
            settings.override("anti aim", "pitch mode", 2)  -- Up
        end
        settings.override("anti aim", "custom pitch", nil)
    elseif pitch_idx == 1 or pitch_idx == 2 then
        -- Off/Camera do not write into the native pitch selection. Camera is
        -- already the unmodified command view; Off releases the Lua override.
        settings.override("anti aim", "pitch mode", nil)
        settings.override("anti aim", "custom pitch", nil)
    elseif pitch_idx == 5 then
        -- Temporary RazeClub override; it does not persist via settings.set().
        settings.override("anti aim", "pitch mode", 3)
        settings.override("anti aim", "custom pitch", pitch_custom)
    else
        settings.override("anti aim", "pitch mode", native_mode)
        settings.override("anti aim", "custom pitch", nil)
    end
end)
events.on("shutdown", function()
    SB.aa_air_duck_release()
    SB.aa_release()
    SB.aa_finish_spin_reset()
    if aa_rt.script_spin_active or aa_rt.native_rotation_reset_pending then
        SB.aa_reset_native_rotation()
    end
end)

-- VISUALS - BACKTRACK / CROSSHAIR / TRAIL / ARROWS
SB.as_arr = function(c) return {c.r, c.g, c.b, c.a} end

local bt_scan, bt_chosen, bt_eye = {}, nil, nil
SB.bt_lerp = function(bad, good, t)
    return {
        math.floor(bad[1] + (good[1] - bad[1]) * t),
        math.floor(bad[2] + (good[2] - bad[2]) * t),
        math.floor(bad[3] + (good[3] - bad[3]) * t),
        math.floor(bad[4] + (good[4] - bad[4]) * t),
    }
end
SB.bt_scale_alpha = function(c, k) return math.floor(math.min(255, math.max(0, c[4] * k))) end
SB.bt_fov = function(look, point, from)
    local to = math.angle_vectors(math.calc_angle(from, point))
    return math.calc_fov(look, to)
end
SB.bt_usable = function(recs, now)
    local out = {}
    for i = 1, #recs do
        local r = recs[i]
        local age = (now - r.time) * 1000
        if not r.future and age >= 0 and age <= state.bt_age then
            out[#out+1] = { rec = r, age = age }
        end
    end
    table.sort(out, function(a,b) return a.age > b.age end)
    while #out > state.bt_records do out[#out] = nil end
    return out
end

local bt_death_snap = nil

SB.bt_scan_tick = function()
    local ctx = combat.context()
    if not ctx or not ctx.valid or not ctx.eye then return end
    bt_scan, bt_chosen = {}, nil
    bt_eye = ctx.eye
    local snap = cmd.get()
    if not snap or not snap.angles then return end
    local look = math.angle_vectors(snap.angles)
    local enemies = entity.players(true)
    local q, q_limit = 0, state.bt_queries
    local mode = state.bt_targets_mode or 1

    local candidates = {}
    for _, e in ipairs(enemies) do
        if e.alive and e.enemy then
            local recs = combat.records(e.id)
            if recs and #recs > 0 then
                local to = math.angle_vectors(math.calc_angle(ctx.eye, e.origin))
                local fov = math.calc_fov(look, to)
                candidates[#candidates+1] = { e = e, fov = fov }
            end
        end
    end
    table.sort(candidates, function(a, b) return a.fov < b.fov end)

    local target_limit
    if mode == 1 then target_limit = 1
    elseif mode == 2 then target_limit = #candidates
    else target_limit = state.bt_targets or 1 end

    local scanned = 0
    for i = 1, #candidates do
        if scanned >= target_limit then break end
        local e = candidates[i].e
        local recs = combat.records(e.id)
        if recs and #recs > 0 then
            local list = SB.bt_usable(recs, ctx.time)
            if state.bt_mode == 2 and #list > 0 then list = { list[1] } end
            if #list > 0 then scanned = scanned + 1 end
            for k = 1, #list do
                if q >= q_limit then break end
                local r = list[k].rec
                local geo = combat.hitboxes(e.id, r.tick)
                if geo and geo.hitboxes and #geo.hitboxes > 0 then
                    local best_box, best_h = nil, -math.huge
                    for _, b in ipairs(geo.hitboxes) do
                        local h = b.center.z - r.origin.z
                        if h > best_h then best_h = h; best_box = b end
                    end
                    if best_box then
                        local fov = SB.bt_fov(look, best_box.center, ctx.eye)
                        if fov <= state.bt_fov then
                            local hc = combat.hitchance(e.id, best_box.center, best_box.index, r.tick)
                            q = q + 1
                            if hc and hc > 0 then
                                if hc >= state.bt_hc and
                                   (not bt_chosen or hc > bt_chosen.hc
                                    or (hc == bt_chosen.hc and fov < bt_chosen.fov)) then
                                    bt_chosen = { hc=hc, age=list[k].age, fov=fov,
                                                  id=e.id, tick=r.tick, point=best_box.center }
                                end
                                bt_scan[#bt_scan+1] = { hitboxes = geo.hitboxes, hc = hc,
                                                        age = list[k].age, id = e.id, tick = r.tick }
                            end
                        end
                    end
                end
            end
        end
    end
end
events.on("pre_rage", function()
    if not state.bt_enabled then bt_scan, bt_chosen = {}, nil; return end

    local me = entity.local_player()
    if not me or not me.alive then return end

    -- Live scan (used while alive and drawn in paint when alive)
    SB.bt_scan_tick()

    -- Snapshot newest records for "Last pos" (used when dead)
    local full = {}
    for _, e in ipairs(entity.players(true)) do
        if e.alive and e.enemy then
            local recs = combat.records(e.id)
            if recs and #recs > 0 then
                local newest = nil
                for _, r in ipairs(recs) do
                    if not r.future then newest = r; break end
                end
                if newest then
                    local geo = combat.hitboxes(e.id, newest.tick)
                    if geo and geo.hitboxes then
                        full[#full+1] = {
                            hitboxes = geo.hitboxes, hc = 0, age = 0,
                            id = e.id, tick = newest.tick,
                        }
                    end
                end
            end
        end
    end
    bt_death_snap = full
end)
events.on("shutdown", function() bt_scan, bt_chosen, bt_death_snap = {}, nil, nil end)
SB.bt_draw_capsule = function(hb, fill, outline)
    local ax, ay = render.world_to_screen(hb.capsule_a)
    local bx, by = render.world_to_screen(hb.capsule_b)
    if not ax or not ay or not bx or not by then return end
    local dx, dy, dz = hb.capsule_b.x - hb.capsule_a.x, hb.capsule_b.y - hb.capsule_a.y, hb.capsule_b.z - hb.capsule_a.z
    local wd = math.sqrt(dx*dx + dy*dy + dz*dz)
    local sd = math.sqrt((bx-ax)^2 + (by-ay)^2)
    local sr = (wd > 1) and hb.radius * (sd / wd) or hb.radius
    if sr < 1 then sr = 1 end
    if fill[4] > 0 then
        render.line(ax, ay, bx, by, fill, math.max(1, sr * 2))
        render.circle(ax, ay, sr, fill, true); render.circle(bx, by, sr, fill, true)
    end
    if outline[4] > 0 then
        render.circle(ax, ay, sr, outline, false, 1)
        render.circle(bx, by, sr, outline, false, 1)
        if sd > 0.1 then
            local ang = math.atan(by - ay, bx - ax)
            local nx, ny = math.cos(ang + math.pi/2), math.sin(ang + math.pi/2)
            render.line(ax+nx*sr, ay+ny*sr, bx+nx*sr, by+ny*sr, outline, 1)
            render.line(ax-nx*sr, ay-ny*sr, bx-nx*sr, by-ny*sr, outline, 1)
        end
    end
end
events.on("paint", function()
    if not state.bt_enabled then return end

    local me = entity.local_player()
    local alive = me and me.alive

    local to_draw, is_death_view
    if alive then
        to_draw = bt_scan
        is_death_view = false
    else
        if state.bt_history == 1 then
            -- Last pos: snapshot of death tick
            to_draw = bt_death_snap or {}
            is_death_view = true
        else
            -- Clear
            to_draw = {}
            is_death_view = false
        end
    end
    if #to_draw == 0 then return end

    local good, bad = SB.as_arr(state.bt_col_ok), SB.as_arr(state.bt_col_bad)
    local info_col = SB.as_arr(state.bt_info_col)
    local m_all, m_one = state.bt_mult_all, state.bt_mult_one

    for i = 1, #to_draw do
        local rec = to_draw[i]
        local c, fill, outline
        if is_death_view then
            c = info_col
            fill    = {c[1], c[2], c[3], math.floor(c[4] * 0.12 * m_all)}
            outline = {c[1], c[2], c[3], math.floor(c[4] * m_all)}
        else
            local is_chosen = bt_chosen and (rec.tick == bt_chosen.tick and rec.id == bt_chosen.id)
            local t = math.max(0, math.min(1, rec.hc / 100))
            c = SB.bt_lerp(bad, good, t)
            if is_chosen then
                fill    = {c[1], c[2], c[3], SB.bt_scale_alpha(c, 0.15 * m_one)}
                outline = {c[1], c[2], c[3], SB.bt_scale_alpha(c, m_one)}
            else
                fill    = {c[1], c[2], c[3], 0}
                outline = {c[1], c[2], c[3], SB.bt_scale_alpha(c, m_all)}
            end
        end
        for _, hb in ipairs(rec.hitboxes) do SB.bt_draw_capsule(hb, fill, outline) end
    end

    -- Info label: only for live scan (not death view, not Last pos, not Clear)
    if not is_death_view and bt_chosen and bt_eye and state.bt_info then
        local tx, ty = render.world_to_screen(bt_chosen.point)
        if tx and ty then
            local label = string.format("bt %dms  hc %d%%",
                math.floor(bt_chosen.age + 0.5), math.floor(bt_chosen.hc + 0.5))
            render.text(tx + 10, ty - 14, label, info_col)
        end
    end
end)

-- Crosshair / penetration
local CH = {
    NORMAL = 0, PEN = 1, ENEMY = 2,
    INTERVAL = 0.05, HOLD = 0.15, MAXD = 4096, PAD = 4,
}
local ch_state, ch_expires, ch_next = CH.NORMAL, 0, 0
local ch_last_cmd = 0

SB.ch_pt_seg = function(px,py,pz, ax,ay,az, bx,by,bz)
    local abx, aby, abz = bx-ax, by-ay, bz-az
    local apx, apy, apz = px-ax, py-ay, pz-az
    local ab2 = abx*abx + aby*aby + abz*abz
    local t = 0
    if ab2 > 1e-6 then
        t = (apx*abx + apy*aby + apz*abz) / ab2
        if t < 0 then t = 0 elseif t > 1 then t = 1 end
    end
    local dx, dy, dz = px - (ax + t*abx), py - (ay + t*aby), pz - (az + t*abz)
    return math.sqrt(dx*dx + dy*dy + dz*dz)
end
SB.ch_ray_hit = function(eye, fwd, hb)
    local cx, cy, cz = hb.center.x-eye.x, hb.center.y-eye.y, hb.center.z-eye.z
    local t = cx*fwd.x + cy*fwd.y + cz*fwd.z
    if t < 0 or t > CH.MAXD then return false, 0 end
    local d = SB.ch_pt_seg(eye.x + fwd.x*t, eye.y + fwd.y*t, eye.z + fwd.z*t,
        hb.capsule_a.x, hb.capsule_a.y, hb.capsule_a.z,
        hb.capsule_b.x, hb.capsule_b.y, hb.capsule_b.z)
    return d < (hb.radius + CH.PAD), t
end
SB.ch_try_hb = function(pid, hb, hb_data, eye, fwd)
    local hit, t = SB.ch_ray_hit(eye, fwd, hb)
    if not hit then return nil, 0 end
    local d = combat.damage(pid, hb.center, hb_data.tick)
    if d then return d, t end
    d = combat.damage(pid, hb.capsule_a, hb_data.tick); if d then return d, t end
    d = combat.damage(pid, hb.capsule_b, hb_data.tick); if d then return d, t end
    return nil, 0
end
SB.ch_scan = function()
    local ctx, c = combat.context(), cmd.get()
    if not ctx or not ctx.valid or not c then return CH.NORMAL end
    local eye, fwd = ctx.eye, math.angle_vectors(c.angles)
    local closest_t, best_pen = math.huge, false
    for _, player in ipairs(entity.players(true)) do
        if player.alive then
            local dx, dy, dz = player.origin.x-eye.x, player.origin.y-eye.y, player.origin.z-eye.z
            if dx*dx+dy*dy+dz*dz < CH.MAXD*CH.MAXD then
                local hb_data = combat.hitboxes(player.id)
                if hb_data then
                    for _, hb in ipairs(hb_data.hitboxes) do
                        local d, t = SB.ch_try_hb(player.id, hb, hb_data, eye, fwd)
                        if d and t < closest_t then closest_t, best_pen = t, d.penetrated end
                    end
                end
            end
        end
    end
    if closest_t < math.huge then return best_pen and CH.PEN or CH.ENEMY end
    return CH.NORMAL
end
local ch_has_run = false

events.on("pre_rage", function()
    ch_last_cmd = client.time()
    if not state.ch_enabled then ch_state = CH.NORMAL; return end
    local now = client.time()
    if now < ch_next then return end
    ch_next = now + CH.INTERVAL
    ch_state = SB.ch_scan()
    ch_expires = now + CH.HOLD
end)

-- Crosshair indicator: the original chr1stoss.lua geometry and live-game gating.
events.on("paint", function()
    if not state.ch_enabled or not ch_has_run then return end

    -- Only render during an active live command while the local player is alive.
    local me = entity.local_player()
    if not me or not me.alive then return end
    if client.time() - ch_last_cmd > 0.5 then return end
    if ui and type(ui.is_menu_opened) == "function" and ui.is_menu_opened() then return end

    local sw, sh = render.screen_size()
    if not sw or not sh then return end
    local cx, cy = sw * 0.5, sh * 0.5
    local size = math.max(0, math.min(2, math.floor(tonumber(state.ch_type) or 3) - 1))

    local color = state.ch_col_norm
    if ch_state == CH.PEN then color = state.ch_col_pen
    elseif ch_state == CH.ENEMY then color = state.ch_col_enemy end
    local r = math.max(0, math.min(255, math.floor(tonumber(color and color.r) or 255)))
    local g = math.max(0, math.min(255, math.floor(tonumber(color and color.g) or 255)))
    local b = math.max(0, math.min(255, math.floor(tonumber(color and color.b) or 255)))
    local a = math.max(0, math.min(255, math.floor(tonumber(color and color.a) or 255)))
    local foreground = {r, g, b, a}

    -- Build the entire 1px cross as one pixel mask, then calculate one exterior
    -- contour from that mask. This avoids separate outlines around each arm.
    local pixels = {}
    local function add(px, py)
        pixels[tostring(px) .. ":" .. tostring(py)] = {px, py}
    end
    for offset = -size, size do
        add(cx + offset, cy)
        add(cx, cy + offset)
    end

    if state.ch_outline == true then
        local border = {}
        for _, pixel in pairs(pixels) do
            for ox = -1, 1 do
                for oy = -1, 1 do
                    if ox ~= 0 or oy ~= 0 then
                        local px, py = pixel[1] + ox, pixel[2] + oy
                        local key = tostring(px) .. ":" .. tostring(py)
                        if not pixels[key] then border[key] = {px, py} end
                    end
                end
            end
        end
        for _, pixel in pairs(border) do
            render.rect(pixel[1], pixel[2], 1, 1, {0, 0, 0, a}, true)
        end
    end
    for _, pixel in pairs(pixels) do
        render.rect(pixel[1], pixel[2], 1, 1, foreground, true)
    end
end)
-- Local Trail is always available in VISUALS -> Colored models.

-- Trail
local tr_points = {}
local tr_lx, tr_ly, tr_lz = 0, 0, 0
local tr_mind2 = 25
SB.tr_clamp = function(v)
    v = math.floor(tonumber(v) or 0)
    return v < 0 and 0 or (v > 255 and 255 or v)
end
SB.tr_rainbow = function(t, alpha)
    local phase = t * 2
    local function c(sh) return math.floor(127.5 + 127.5 * math.sin(phase + sh)) end
    return {c(0), c(2.0944), c(4.1888), SB.tr_clamp(alpha or 255)}
end
events.on("pre_rage", function()
    ch_has_run = true
    ch_last_cmd = client.time()
    if not state.tr_enabled then tr_points = {}; return end
    local lp = entity.local_player()
    if not lp or not lp.alive then tr_points = {}; return end
    local now = client.time()
    local ox = lp.origin.x; local oy = lp.origin.y
    local oz = lp.origin.z + state.tr_height
    local dx, dy, dz = ox-tr_lx, oy-tr_ly, oz-tr_lz
    if dx*dx + dy*dy + dz*dz >= tr_mind2 then
        tr_points[#tr_points+1] = {x=ox, y=oy, z=oz, t=now}
        tr_lx, tr_ly, tr_lz = ox, oy, oz
        local maxn = math.floor(state.tr_len)
        while #tr_points > maxn do table.remove(tr_points, 1) end
    end
    local lf = state.tr_life
    for i = #tr_points, 1, -1 do
        if now - tr_points[i].t > lf then table.remove(tr_points, i) else break end
    end
end)
events.on("paint", function()
    if not state.tr_enabled or #tr_points < 2 then return end
    local now = client.time()
    local lf = state.tr_life
    local w = state.tr_width
    local fade_on = state.tr_fade
    local base = state.tr_color
    for i = 1, #tr_points - 1 do
        local a, b = tr_points[i], tr_points[i+1]
        local fa = 1 - math.min(1, (now - a.t) / lf)
        local fb = 1 - math.min(1, (now - b.t) / lf)
        local aa = fade_on and (fa * 255) or 255
        local ab = fade_on and (fb * 255) or 255
        local ca, cb
        if state.tr_rainbow then
            ca, cb = SB.tr_rainbow(a.t, aa), SB.tr_rainbow(b.t, ab)
        else
            ca = {base.r, base.g, base.b, SB.tr_clamp(aa)}
            cb = {base.r, base.g, base.b, SB.tr_clamp(ab)}
        end
        local ax, ay, av = render.world_to_screen(a)
        local bx, by, bv = render.world_to_screen(b)
        if ax and ay and av and bx and by and bv then
            local uw = math.max(1, ((w*fa) + (w*fb)) / 2)
            render.line(ax, ay, bx, by, {ca[1], ca[2], ca[3], SB.tr_clamp((aa+ab)/2)}, uw)
            render.line(ax, ay, bx, by, {255, 255, 255, SB.tr_clamp((aa+ab)/4)}, math.max(1, uw*0.4))
        end
    end
end)
events.on("shutdown", function() tr_points = {} end)

-- Headwear: Halo / Holy cross.
-- Head-bone sampling stays in create_move; paint combines the cached bone offset
-- with the freshest origin so the headwear follows Anti-Aim head displacement
-- and high-speed player movement without doing skeleton lookups in paint.
local halo_head_position = nil
local halo_head_offset = nil
local halo_head_bone_index = nil
local halo_head_player_id = 0
local halo_view_yaw = 0

local function halo_clamp(value, lo, hi)
    value = tonumber(value) or lo
    return math.max(lo, math.min(hi, value))
end

local function halo_with_alpha(color, alpha)
    return {
        math.floor(halo_clamp(color[1], 0, 255)),
        math.floor(halo_clamp(color[2], 0, 255)),
        math.floor(halo_clamp(color[3], 0, 255)),
        math.floor(halo_clamp(alpha, 0, 255)),
    }
end

local function halo_color_to_array(color)
    if type(color) ~= "table" then return {255, 255, 255, 255} end
    return {
        tonumber(color.r or color[1]) or 255,
        tonumber(color.g or color[2]) or 255,
        tonumber(color.b or color[3]) or 255,
        tonumber(color.a or color[4]) or 255,
    }
end

local function halo_shade(color, factor, alpha)
    return {
        math.floor(halo_clamp(color[1] * factor, 0, 255)),
        math.floor(halo_clamp(color[2] * factor, 0, 255)),
        math.floor(halo_clamp(color[3] * factor, 0, 255)),
        math.floor(halo_clamp(alpha == nil and color[4] or alpha, 0, 255)),
    }
end

-- Find the uppermost bone in the head/neck range and cache its index.
local function halo_find_head_bone(player_id)
    local best_index, best_z = nil, nil
    for bone_index = 4, 14 do
        local point = entity.bone(player_id, bone_index)
        local z = point and tonumber(point.z) or nil
        if z and (best_z == nil or z > best_z) then
            best_z = z
            best_index = bone_index
        end
    end
    return best_index
end

-- Camera/player yaw in degrees, cached in the command phase.
local function halo_read_yaw(event)
    local angles = event and event.angles or nil
    if not (type(angles) == "table" and (angles.x ~= nil or angles.y ~= nil or angles.yaw ~= nil)) then
        local snapshot = cmd and cmd.get and cmd.get() or nil
        angles = snapshot and snapshot.angles or nil
    end
    if type(angles) == "table" then
        local yaw = tonumber(angles.y or angles.yaw or angles[2])
        if yaw then halo_view_yaw = yaw end
    end
end

events.on("create_move", function(event)
    halo_read_yaw(event)
    if not state.halo_enabled then
        halo_head_position = nil
        halo_head_offset = nil
        return
    end

    local ok, err = api.protect(function()
        local me = entity.get(0) or entity.local_player()
        if not me or not me.alive then
            -- Death invalidates the entire head cache; respawn must resolve a fresh bone.
            halo_head_position = nil
            halo_head_offset = nil
            halo_head_bone_index = nil
            halo_head_player_id = 0
            return
        end

        local player_id = tonumber(me.id) or 0
        if halo_head_player_id ~= player_id then
            halo_head_player_id = player_id
            halo_head_bone_index = nil
        end

        if not halo_head_bone_index then
            halo_head_bone_index = halo_find_head_bone(player_id)
        end

        local head = halo_head_bone_index and entity.bone(player_id, halo_head_bone_index) or nil
        if not head then
            halo_head_bone_index = halo_find_head_bone(player_id)
            head = halo_head_bone_index and entity.bone(player_id, halo_head_bone_index) or nil
        end

        local hx = head and tonumber(head.x) or nil
        local hy = head and tonumber(head.y) or nil
        local hz = head and tonumber(head.z) or nil
        if not (hx and hy and hz) then
            halo_head_position = nil
            halo_head_offset = nil
            return
        end

        halo_head_position = {x = hx, y = hy, z = hz}
        local origin = me.origin
        local ox = origin and tonumber(origin.x) or nil
        local oy = origin and tonumber(origin.y) or nil
        local oz = origin and tonumber(origin.z) or nil
        if ox and oy and oz then
            halo_head_offset = {x = hx - ox, y = hy - oy, z = hz - oz}
        else
            halo_head_offset = nil
        end
    end, {instructions = 100000, time_ms = 5})
end)

-- Convert head-local coordinates (X=right, Y=forward, Z=up) into world space.
local function halo_local_point(center, x, y, z, yaw_degrees)
    local yaw = (tonumber(yaw_degrees) or 0) * math.pi / 180
    local sy, cy = math.sin(yaw), math.cos(yaw)
    return {
        x = center.x - x * sy + y * cy,
        y = center.y + x * cy + y * sy,
        z = center.z + z,
    }
end

local function halo_projected_face(points, color)
    local screen_points = {}
    for i = 1, #points do
        local sx, sy = render.world_to_screen(points[i])
        if sx == nil or sy == nil then return end
        screen_points[#screen_points + 1] = {x = sx, y = sy}
    end
    if #screen_points >= 3 then
        render.polygon(screen_points, color)
    end
end

-- Draw a flat-colored rectangular 3D prism from six projected quad faces.
local function halo_box_corners(center, half_x, half_y, half_z, yaw)
    local c = {}
    local coords = {
        {-half_x, -half_y, -half_z}, { half_x, -half_y, -half_z},
        { half_x,  half_y, -half_z}, {-half_x,  half_y, -half_z},
        {-half_x, -half_y,  half_z}, { half_x, -half_y,  half_z},
        { half_x,  half_y,  half_z}, {-half_x,  half_y,  half_z},
    }
    for i = 1, 8 do
        c[i] = halo_local_point(center, coords[i][1], coords[i][2], coords[i][3], yaw)
    end
    return c
end

local function halo_draw_box(center, half_x, half_y, half_z, yaw, color)
    local c = halo_box_corners(center, half_x, half_y, half_z, yaw)

    -- Flat/unlit material: every face keeps the exact picker RGBA.
    -- This prevents lower-facing faces from turning grey when viewed from below.
    halo_projected_face({c[4], c[3], c[7], c[8]}, color)
    halo_projected_face({c[1], c[4], c[8], c[5]}, color)
    halo_projected_face({c[2], c[3], c[7], c[6]}, color)
    halo_projected_face({c[1], c[2], c[3], c[4]}, color)
    halo_projected_face({c[5], c[6], c[7], c[8]}, color)
    halo_projected_face({c[1], c[2], c[6], c[5]}, color)
end

-- Screen-space soft glow around every face/edge of a 3D prism. Unlike the
-- old horizontal fade-disc, this remains visible from above, below and sides.
local function halo_draw_box_bloom(center, half_x, half_y, half_z, yaw, color, bloom)
    local bloom_factor = halo_clamp(bloom, 0, 10) / 10
    if bloom_factor <= 0 then return end

    local c = halo_box_corners(center, half_x, half_y, half_z, yaw)
    local faces = {
        {4, 3, 7, 8}, {1, 4, 8, 5}, {2, 3, 7, 6},
        {1, 2, 3, 4}, {5, 6, 7, 8}, {1, 2, 6, 5},
    }
    -- Four broad-to-tight translucent outlines form a soft, camera-facing halo
    -- around the complete 3D cross, including its lower and side faces.
    local widths = {14, 10, 6, 3}
    local strengths = {0.045, 0.075, 0.12, 0.18}
    for layer = 1, #widths do
        local alpha = color[4] * bloom_factor * strengths[layer]
        if alpha >= 1 then
            local glow_color = halo_with_alpha(color, alpha)
            for face_index = 1, #faces do
                local face = faces[face_index]
                local projected = {}
                local visible = true
                for point_index = 1, 4 do
                    local sx, sy = render.world_to_screen(c[face[point_index]])
                    if sx == nil or sy == nil then
                        visible = false
                        break
                    end
                    projected[#projected + 1] = {x = sx, y = sy}
                end
                if visible then
                    projected[#projected + 1] = {x = projected[1].x, y = projected[1].y}
                    render.poly_line(projected, glow_color, widths[layer], false)
                end
            end
        end
    end
end

local function halo_draw_torus(center, major_radius, tube_radius, color, bloom, rotation_rpm)
    -- Performance-bounded volumetric torus with user-adjustable rotational phase.
    local segments = 64
    local two_pi = math.pi * 2
    local bloom_factor = halo_clamp(bloom, 0, 10) / 10
    local core_alpha = color[4]
    local slices = {}
    local now = (client and type(client.time) == "function") and client.time() or 0
    local rpm = halo_clamp(rotation_rpm, 0, 3600)
    local rotation = (now * rpm * two_pi / 60) % two_pi

    for i = 0, segments - 1 do
        local angle = (i / segments) * two_pi + rotation
        local ca, sa = math.cos(angle), math.sin(angle)
        slices[i + 1] = {
            center = {
                x = center.x + ca * major_radius,
                y = center.y + sa * major_radius,
                z = center.z,
            },
            normal = {x = -sa, y = ca, z = 0},
        }
    end

    if bloom_factor > 0 then
        local glow_radius = tube_radius + 0.35 + bloom_factor * 1.25
        local glow_alpha = core_alpha * (0.06 + 0.12 * bloom_factor)
        local glow_color = halo_with_alpha(color, glow_alpha)
        local transparent_color = halo_with_alpha(color, 0)
        for i = 1, segments, 4 do
            local slice = slices[i]
            render.circle_fade_3d(slice.center, glow_radius, glow_color, transparent_color, slice.normal)
        end

        local glow_tube_radius = math.max(tube_radius + 0.25,
            tube_radius * (0.85 + 1.75 * bloom_factor))
        local glow_steps = 7
        local vertical_normal = {x = 0, y = 0, z = 1}
        for step = -glow_steps, glow_steps do
            local height_t = step / glow_steps
            local z_offset = height_t * glow_tube_radius
            local cross_radius_sq = glow_tube_radius * glow_tube_radius - z_offset * z_offset
            local cross_radius = math.sqrt(math.max(0, cross_radius_sq))
            local falloff = (1 - math.abs(height_t)) * (1 - math.abs(height_t))
            local alpha = core_alpha * bloom_factor * (0.035 + 0.24 * falloff)
            if alpha > 0.5 and cross_radius > 0.001 then
                local glow_color_at_level = halo_with_alpha(color, alpha)
                local ring_center = {x = center.x, y = center.y, z = center.z + z_offset}
                local outer_radius = major_radius + cross_radius
                local inner_radius = major_radius - cross_radius
                if outer_radius > 0 then
                    render.circle_3d(ring_center, outer_radius, glow_color_at_level, vertical_normal)
                end
                if inner_radius > 0 then
                    render.circle_3d(ring_center, inner_radius, glow_color_at_level, vertical_normal)
                end
            end
        end
    end

    local main_ring_steps = 20
    local vertical_normal = {x = 0, y = 0, z = 1}
    for step = -main_ring_steps, main_ring_steps do
        local height_t = step / main_ring_steps
        local z_offset = height_t * tube_radius
        local cross_radius_sq = tube_radius * tube_radius - z_offset * z_offset
        local cross_radius = math.sqrt(math.max(0, cross_radius_sq))
        if cross_radius > 0.001 then
            local ring_center = {x = center.x, y = center.y, z = center.z + z_offset}
            local outer_radius = major_radius + cross_radius
            local inner_radius = major_radius - cross_radius
            if outer_radius > 0 then render.circle_3d(ring_center, outer_radius, color, vertical_normal) end
            if inner_radius > 0 then render.circle_3d(ring_center, inner_radius, color, vertical_normal) end
        end
    end

    for i = 1, segments do
        local slice = slices[i]
        render.circle_3d(slice.center, tube_radius, color, slice.normal)
    end

    -- Two restrained moving highlights make the RPM slider visibly meaningful
    -- without adding another dense layer of expensive geometry.
    if rpm > 0 then
        local marker_count = 2
        for marker = 0, marker_count - 1 do
            local angle = rotation + marker * math.pi
            local marker_position = {
                x = center.x + math.cos(angle) * major_radius,
                y = center.y + math.sin(angle) * major_radius,
                z = center.z,
            }
            render.circle_filled_3d(marker_position, math.max(0.35, tube_radius * 0.28),
                halo_shade(color, 1.45), {x = 0, y = 0, z = 1})
        end
    end
end


local function halo_draw_holy(head, size, height, yaw, color, bloom)
    local base = {x = head.x, y = head.y, z = head.z + height}
    local stem_x, stem_y, stem_z = size * 0.13, size * 0.105, size * 0.69
    local crossbar = {x = base.x, y = base.y, z = base.z + size * 0.24}
    local bar_x, bar_y, bar_z = size * 0.48, size * 0.105, size * 0.12

    -- Bloom is drawn around BOTH rectangular prisms, across all six faces;
    -- there is no flat horizontal disc that can collapse to a one-pixel line.
    halo_draw_box_bloom(base, stem_x, stem_y, stem_z, yaw, color, bloom)
    halo_draw_box_bloom(crossbar, bar_x, bar_y, bar_z, yaw, color, bloom)

    -- Solid cross is drawn last so the glow never washes out its white fill.
    halo_draw_box(base, stem_x, stem_y, stem_z, yaw, color)
    halo_draw_box(crossbar, bar_x, bar_y, bar_z, yaw, color)
end


events.on("paint", function()
    if not state.halo_enabled or not halo_head_position then return end
    local local_player = entity.get(0) or entity.local_player()
    if not local_player or not local_player.alive then
        halo_head_position, halo_head_offset = nil, nil
        halo_head_bone_index, halo_head_player_id = nil, 0
        return
    end

    local ok, err = api.protect(function()
        local head = halo_head_position
        if halo_head_offset then
            local me = entity.get(0) or entity.local_player()
            local origin = me and me.alive and me.origin or nil
            local ox = origin and tonumber(origin.x) or nil
            local oy = origin and tonumber(origin.y) or nil
            local oz = origin and tonumber(origin.z) or nil
            if ox and oy and oz then
                head = {
                    x = ox + halo_head_offset.x,
                    y = oy + halo_head_offset.y,
                    z = oz + halo_head_offset.z,
                }
            end
        end

        local style = math.floor(halo_clamp(state.halo_style, 1, 2))
        local size = halo_clamp(state.halo_size, 3, 32)
        local bloom = halo_clamp(state.halo_bloom, 0, 10)
        local height = halo_clamp(state.halo_height, 0, 50)
        local color = halo_color_to_array(state.halo_color)
        local yaw = halo_view_yaw

        if style == 1 then
            local position = {x = head.x, y = head.y, z = head.z + height}
            local tube_radius = halo_clamp(size * 0.09, 1.1, 3.2)
            halo_draw_torus(position, size, tube_radius, color, bloom, state.halo_rotation)
        elseif style == 2 then
            halo_draw_holy(head, size, height, yaw, color, bloom)
        end
    end)
end)

events.on("shutdown", function()
    halo_head_position = nil
    halo_head_offset = nil
    halo_head_bone_index = nil
end)

-- Enemy arrows
local ea_has_concave = render.concave_polygon ~= nil
local ea_has_circle_fade = render.circle_fade ~= nil
local ea_has_poly_line = render.poly_line ~= nil
local ea_vangles = nil
SB.ea_lerp = function(a, b, t) return a + (b - a) * t end
SB.ea_mix = function(c1, c2, t)
    return {
        math.floor(SB.ea_lerp(c1[1], c2[1], t)), math.floor(SB.ea_lerp(c1[2], c2[2], t)),
        math.floor(SB.ea_lerp(c1[3], c2[3], t)), math.floor(SB.ea_lerp(c1[4], c2[4], t)),
    }
end
SB.ea_scale = function(c, k) return {c[1], c[2], c[3], math.floor(math.max(0, math.min(255, c[4] * k)))} end
SB.ea_with_alpha = function(c, a) return {c[1], c[2], c[3], math.floor(math.max(0, math.min(255, c[4] * a)))} end
SB.ea_lighten = function(c, t) return {
    math.floor(c[1] + (255 - c[1]) * t), math.floor(c[2] + (255 - c[2]) * t),
    math.floor(c[3] + (255 - c[3]) * t), c[4] } end
SB.ea_mk = function(x, y, ux, uy, lp)
    local px, py = -uy, ux
    local out = {}
    for i = 1, #lp do
        local lf, lp_ = lp[i][1], lp[i][2]
        out[i] = {x = x + ux*lf + px*lp_, y = y + uy*lf + py*lp_}
    end
    return out
end
SB.ea_chevron = function(x, y, ux, uy, s)
    return SB.ea_mk(x, y, ux, uy, {{s,0}, {-s*0.5, s*0.82}, {-s*0.1,0}, {-s*0.5, -s*0.82}})
end
local EA_STYLES = {
    function(x, y, ux, uy, s) return {{pts = SB.ea_chevron(x, y, ux, uy, s), concave = true}} end,
    function(x, y, ux, uy, s) return {{pts = SB.ea_mk(x, y, ux, uy, {{s*1.2,0},{-s*0.85,s*0.36},{-s*0.85,-s*0.36}})}} end,
    function(x, y, ux, uy, s)
        return {
            {pts = SB.ea_chevron(x, y, ux, uy, s), concave = true},
            {pts = SB.ea_chevron(x + ux*s*0.55, y + uy*s*0.55, ux, uy, s*0.5), concave = true},
        }
    end,
    function(x, y, ux, uy, s) return {{pts = SB.ea_mk(x, y, ux, uy, {{s,0},{0,s*0.78},{-s,0},{0,-s*0.78}})}} end,
}
SB.ea_scaled = function(pts, cx, cy, k)
    local out = {}
    for i = 1, #pts do out[i] = {x = cx + (pts[i].x - cx)*k, y = cy + (pts[i].y - cy)*k} end
    return out
end
SB.ea_draw_part = function(pts, concave, col)
    if concave and ea_has_concave then render.concave_polygon(pts, col)
    else render.polygon(pts, col) end
end
SB.ea_vec_ok = function(v) return type(v) == "table" and v.x and (v.x*v.x + v.y*v.y + v.z*v.z > 0.5) end
SB.ea_cam = function(angles)
    if not math.angle_vectors then return nil, nil end
    local a, b = math.angle_vectors(angles)
    local f, r
    if SB.ea_vec_ok(a) then f, r = a, b
    elseif type(a) == "table" then
        if SB.ea_vec_ok(a.forward) then f, r = a.forward, a.right
        elseif SB.ea_vec_ok(a.f) then f, r = a.f, a.r
        elseif type(a[1]) == "table" then f, r = a[1], a[2] end
    end
    if not f then return nil, nil end
    if not SB.ea_vec_ok(r) then r = {x = f.z, y = 0, z = -f.x} end
    return f, r
end
events.on("create_move", function(e)
    local a = e and e.angles
    if not (a and a.x) and cmd.get then
        local snap = cmd.get(); a = snap and snap.angles
    end
    if a and a.x and SB.ea_cam(a) then ea_vangles = a end
end)
events.on("paint", function()
    if not state.ea_enabled then return end
    local sw, sh = client.screen_size()
    local cx, cy = sw/2, sh/2
    local ring, s, h_off, dist_limit = state.ea_radius, state.ea_size, state.ea_eye, state.ea_dist
    local arrow_color = SB.as_arr(state.ea_color)
    local hi = SB.as_arr(state.ea_hp_high)
    local lo = SB.as_arr(state.ea_hp_low)
    local line_color = SB.as_arr(state.ea_outline_color)
    local txt = SB.as_arr(state.ea_text_color)
    local me = entity.local_player()
    if not me then return end
    local eye = me.eye or me.origin
    local fwd, rgt
    if ea_vangles then fwd, rgt = SB.ea_cam(ea_vangles) end
    if eye and not eye.x then eye = nil end
    local enemies = entity.players(true)
    if #enemies == 0 then return end
    local marks = {}
    for i = 1, #enemies do
        local e = enemies[i]
        if e.alive and e.enemy then
            local dxw = e.origin.x - me.origin.x
            local dyw = e.origin.y - me.origin.y
            local dzw = e.origin.z - me.origin.z
            local range = math.sqrt(dxw*dxw + dyw*dyw + dzw*dzw)
            if range <= dist_limit then
                local head = {x = e.origin.x, y = e.origin.y + h_off, z = e.origin.z}
                local dx, dy, px, py, shown = 0, -1, nil, nil, false
                if fwd and rgt and eye then
                    local ddx, ddy, ddz = head.x-eye.x, head.y-eye.y, head.z-eye.z
                    local along  = ddx*fwd.x + ddy*fwd.y + ddz*fwd.z
                    local across = ddx*rgt.x + ddy*rgt.y + ddz*rgt.z
                    if along > 0 then
                        px, py = render.world_to_screen(head)
                        if px and py then
                            dx, dy = px-cx, py-cy
                            if px >= 0 and px <= sw and py >= 0 and py <= sh then shown = true end
                        else dx, dy = across, -along end
                    else dx, dy = across, -along end
                else
                    px, py = render.world_to_screen(head)
                    if px and py then
                        dx, dy = px-cx, py-cy
                        if px >= 0 and px <= sw and py >= 0 and py <= sh then shown = true end
                    end
                end
                if not shown or not state.ea_offscreen then
                    local l = math.sqrt(dx*dx + dy*dy)
                    if l < 0.0001 then dx, dy, l = 0, -1, 1 end
                    local ux, uy = dx/l, dy/l
                    if shown then
                        marks[#marks+1] = {x=px, y=py, ux=ux, uy=uy, e=e, len=l, range=range, off=false}
                    else
                        local k = ring/l
                        marks[#marks+1] = {x=cx+dx*k, y=cy+dy*k, ux=ux, uy=uy, e=e, len=ring, range=range, off=true}
                    end
                end
            end
        end
    end
    table.sort(marks, function(a,b) return a.range < b.range end)
    for i = 1, math.min(#marks, state.ea_limit) do
        local m, e = marks[i], marks[i].e
        local frac = math.max(0, math.min(1, e.health/100))
        local tint = state.ea_by_health and SB.ea_mix(lo, hi, frac) or arrow_color
        if state.ea_fade then
            local k = 1
            if m.off then k = 1 - 0.55 * math.max(0, math.min(1, (m.len-200)/1400)) end
            tint = SB.ea_scale(tint, k)
        end
        local style_idx = math.max(1, math.min(#EA_STYLES, state.ea_style))
        local parts = EA_STYLES[style_idx](m.x, m.y, m.ux, m.uy, s)
        if state.ea_neon then
            if ea_has_circle_fade then
                local hx, hy = m.x + m.ux*s*0.35, m.y + m.uy*s*0.35
                render.circle_fade(hx, hy, s*2.6, SB.ea_with_alpha(tint, 0.55), SB.ea_with_alpha(tint, 0))
            end
            for pi = 1, #parts do
                for g = state.ea_glow, 1, -1 do
                    SB.ea_draw_part(SB.ea_scaled(parts[pi].pts, m.x, m.y, 1+g*0.2),
                        parts[pi].concave, SB.ea_with_alpha(tint, 0.55/g))
                end
            end
        end
        for pi = 1, #parts do
            if state.ea_outline and not state.ea_neon then
                SB.ea_draw_part(SB.ea_scaled(parts[pi].pts, m.x, m.y, 1.22), parts[pi].concave, line_color)
            end
            SB.ea_draw_part(parts[pi].pts, parts[pi].concave,
                state.ea_neon and SB.ea_lighten(tint, 0.35) or tint)
        end
        if state.ea_neon and ea_has_poly_line then
            for pi = 1, #parts do
                render.poly_line(parts[pi].pts, SB.ea_lighten(tint, 0.6), 1, true)
            end
        end
        if state.ea_hp or state.ea_name then
            local label = ""
            if state.ea_name then label = e.name end
            if state.ea_hp then label = label ~= "" and (label .. " " .. e.health) or tostring(e.health) end
            local tw = render.measure_text(label)
            render.text(m.x + m.ux*(s+6) - tw*0.5, m.y + m.uy*(s+6) + 3, label, txt)
        end
    end
end)

-- WATERMARK
local WM_WHITE = {255, 255, 255, 255}
local WM_EXTRA_Y = 1
local wm_rt = {
    fps_frames = 0, fps_time = 0, fps_val = 0,
    jit_samples = {}, jit_max = 30, jit_val = 0,
    speed_val = 0, bg_tex = nil, loaded = false,
}

SB.wm_measure = function()
    wm_rt.fps_frames = wm_rt.fps_frames + 1
    local now = client.time()
    if now - wm_rt.fps_time >= 1.0 then
        wm_rt.fps_val = wm_rt.fps_frames; wm_rt.fps_frames = 0; wm_rt.fps_time = now
    end
    local ft = client.frametime()
    if ft > 0 then
        wm_rt.jit_samples[#wm_rt.jit_samples+1] = ft * 1000
        if #wm_rt.jit_samples > wm_rt.jit_max then table.remove(wm_rt.jit_samples, 1) end
        if #wm_rt.jit_samples >= 3 then
            local s = 0
            for i = 1, #wm_rt.jit_samples do s = s + wm_rt.jit_samples[i] end
            local avg = s / #wm_rt.jit_samples
            local var = 0
            for i = 1, #wm_rt.jit_samples do
                local d = wm_rt.jit_samples[i] - avg
                var = var + d*d
            end
            wm_rt.jit_val = math.floor(math.sqrt(var / #wm_rt.jit_samples))
        end
    end
    local lp = entity.local_player()
    if lp and lp.alive then
        local v = lp.velocity
        wm_rt.speed_val = math.floor(math.sqrt(v.x*v.x + v.y*v.y))
    else wm_rt.speed_val = 0 end
end

SB.wm_time_str = function()
    if os and type(os.date) == "function" then
        local ok, value = api.protect(function() return os.date("%H:%M:%S") end)
        if ok and type(value) == "string" then return value end
    end
    local seconds = math.floor(client.time() % 86400)
    return string.format("%02d:%02d:%02d", math.floor(seconds/3600), math.floor(seconds/60)%60, seconds%60)
end

SB.wm_icon_fps = function(cx, cy, r, col)
    local w, h = r*1.9, r*1.25
    if wm_rt.bg_tex then render.texture(wm_rt.bg_tex, cx-w/2, cy-h/2, w, h, col, math.floor(r*0.25))
    else render.rect(cx-w/2, cy-h/2, w, h, col, true) end
    render.rect(cx - r*0.08, cy + h/2, r*0.16, r*0.35, col, true)
    render.rect(cx - r*0.45, cy + h/2 + r*0.35, r*0.9, r*0.15, col, true)
end
SB.wm_icon_speed = function(cx, cy, r, col)
    render.arc(cx, cy, r, math.pi, 2*math.pi, col, math.max(1.2, r*0.22), 24)
    render.line(cx, cy, cx + r*0.7, cy - r*0.5, col, math.max(1.2, r*0.2))
end
SB.wm_icon_jitter = function(cx, cy, r, col)
    render.poly_line({
        {x=cx-r*0.95,y=cy+r*0.35},{x=cx-r*0.45,y=cy-r*0.45},
        {x=cx+r*0.05,y=cy+r*0.55},{x=cx+r*0.55,y=cy-r*0.55},
        {x=cx+r*0.95,y=cy+r*0.25},
    }, col, math.max(1.2, r*0.28), false)
end
SB.wm_icon_clock = function(cx, cy, r, col)
    render.circle(cx, cy, r, col, false)
    render.line(cx, cy, cx, cy-r*0.6, col, math.max(1.2, r*0.22))
    render.line(cx, cy, cx+r*0.45, cy, col, math.max(1.2, r*0.22))
end
SB.wm_item_w = function(icon_r, gi, gl, pad, label, value)
    local lw = label ~= "" and render.measure_text(label) or 0
    local vw = render.measure_text(value)
    return pad + icon_r*2 + gi + lw + (lw > 0 and gl or 0) + vw + pad
end
SB.wm_draw_item = function(x, y, H, icon_fn, label, value, scale, yoff)
    local pad = math.floor(4 * scale)
    local icon_r = math.floor(4 * scale)
    local gi = math.floor(4 * scale)
    local gl = math.floor(3 * scale)
    local icx = x + pad + icon_r
    local icy = y + H/2 + (yoff or 0)
    icon_fn(icx, icy, icon_r, WM_WHITE)
    local lx = icx + icon_r + gi
    local _, th = render.measure_text(label ~= "" and label or value)
    local ly = y + (H - th) / 2
    if label ~= "" then
        render.text(lx, ly, label, WM_WHITE)
        lx = lx + render.measure_text(label) + gl
    end
    render.text(lx, ly, value, WM_WHITE)
    return SB.wm_item_w(icon_r, gi, gl, pad, label, value)
end

events.on("paint", function()
    local ok, err = api.protect(function()
        -- Use primitive drawing only; no texture allocation is required for the watermark.
        wm_rt.loaded = true
        wm_rt.bg_tex = nil
        SB.wm_measure()
        if not state.wm_enabled then return end
    
        local base_size = state.wm_size == 1 and 10 or (state.wm_size == 2 and 16 or 20)
        local scale = base_size / 10
        local PAD_X = state.wm_pad
    
        -- The watermark always contains every currently supported metric.
        local items = {
            {icon=SB.wm_icon_fps,    label="FPS",     value=tostring(wm_rt.fps_val), icon_y=0},
            {icon=SB.wm_icon_speed,  label="SPEED",   value=tostring(wm_rt.speed_val).." u/s", icon_y=3},
            {icon=SB.wm_icon_jitter, label="JITTER",  value=tostring(wm_rt.jit_val).."ms", icon_y=0},
            {icon=SB.wm_icon_clock,  label="SESSION", value=SB.wm_time_str(), icon_y=0},
        }
    
        local icon_r = math.floor(4*scale); local gi = math.floor(4*scale)
        local gl = math.floor(3*scale);     local pad = math.floor(4*scale)
        local pad_item = math.floor(8*scale); local pad_out = math.floor(6*scale)
        local total_w = pad_out * 2 + PAD_X * 2
        for i = 1, #items do
            total_w = total_w + SB.wm_item_w(icon_r, gi, gl, pad, items[i].label, items[i].value)
            if i < #items then total_w = total_w + pad_item end
        end
        local H = math.floor(14*scale) + PAD_X * 2
        local round = math.max(0, math.floor(tonumber(state.wm_radius) or 4))
        local sw, sh = client.screen_size()
        sw = sw or 1920; sh = sh or 1080
        local m_side = 15; local m_top = 8
        local x, y
        local pos = state.wm_pos
        if     pos == 1 then x = m_side; y = m_top + WM_EXTRA_Y
        elseif pos == 2 then x = m_side; y = sh - H - m_side - WM_EXTRA_Y
        elseif pos == 3 then x = (sw - total_w)/2; y = m_top + WM_EXTRA_Y
        elseif pos == 4 then x = (sw - total_w)/2; y = sh - H - m_side - WM_EXTRA_Y
        elseif pos == 5 then x = sw - total_w - m_side - 35.5; y = m_top + WM_EXTRA_Y
        elseif pos == 6 then x = sw - total_w - m_side; y = sh - H - m_side - WM_EXTRA_Y end
        if state.wm_bg_en then
            local bg = {18, 18, 22, 100}
            -- render.rect has no rounding parameter; render.panel is the native
            -- rounded-panel primitive and applies wm_radius to the real corners.
            render.panel(x, y, total_w, H, bg, round)
        end
        local cx = x + PAD_X + pad_out
        local cy = y + PAD_X
        local ch = H - PAD_X * 2
        for i = 1, #items do
            local w = SB.wm_draw_item(cx, cy, ch, items[i].icon, items[i].label, items[i].value, scale, items[i].icon_y)
            cx = cx + w
            if i < #items then
                cx = cx + pad_item / 2
                render.rect(cx, cy + math.floor(3*scale), 1, ch - math.floor(6*scale), {255,255,255,45}, true)
                cx = cx + pad_item / 2
            end
        end
    end)
end)

-- DoubleTap Indicator render (separate paint handler - draws on game screen)
events.on("paint", function()
    if not state.dt_ind_enabled then return end
    local dts = (combat and combat.double_tap) and combat.double_tap() or nil
    if not dts or not dts.active then return end

    local charge = math.max(0, math.min(1, dts.charge or 0))
    local sw, sh = render.screen_size()

    -- Screen mode
    if state.dt_ind_based_on == 2 then
        local function eff_charge(c)
            if c >= 0.95 then return 1.0 end
            return c
        end

        local c = eff_charge(charge)
        local takes = state.dt_ind_takes or 1
        local th    = math.max(1, state.dt_ind_screen_thickness or 4)
        local base_col = state.dt_ind_screen_color or {r = 255, g = 255, b = 255, a = 255}
        local col = {base_col.r, base_col.g, base_col.b, base_col.a}
        local bg = {60, 60, 60, 180}
        local h_th = th / 2

        local function px(n) return math.min(sw, math.ceil(n + 0.5)) end
        local function py(n) return math.min(sh, math.ceil(n + 0.5)) end

        if takes == 1 then
            -- Full perimeter outline (4 lines at h_th offset - always inside screen)
            if c >= 1.0 then
                render.line(0, h_th, sw, h_th, col, th)
                render.line(sw - h_th, 0, sw - h_th, sh, col, th)
                render.line(0, sh - h_th, sw, sh - h_th, col, th)
                render.line(h_th, 0, h_th, sh, col, th)
            else
                render.line(0, h_th, sw, h_th, bg, th)
                render.line(sw - h_th, 0, sw - h_th, sh, bg, th)
                render.line(0, sh - h_th, sw, sh - h_th, bg, th)
                render.line(h_th, 0, h_th, sh, bg, th)

                local perim    = 2 * (sw + sh)
                local fill_len = perim * c
                local drawn    = 0

                -- top: L -> R
                local seg = math.min(fill_len, sw)
                if seg > 0 then
                    render.line(0, h_th, px(seg), h_th, col, th)
                    drawn = drawn + seg
                end
                -- right: T -> B
                if drawn < fill_len then
                    seg = math.min(fill_len - drawn, sh)
                    render.line(sw - h_th, 0, sw - h_th, py(seg), col, th)
                    drawn = drawn + seg
                end
                -- bottom: R -> L
                if drawn < fill_len then
                    seg = math.min(fill_len - drawn, sw)
                    render.line(sw, sh - h_th, sw - px(seg), sh - h_th, col, th)
                    drawn = drawn + seg
                end
                -- left: B -> T
                if drawn < fill_len then
                    seg = math.min(fill_len - drawn, sh)
                    render.line(h_th, sh, h_th, sh - py(seg), col, th)
                end
            end

        elseif takes == 2 then
            -- Above: top full-width strip, fill L -> R
            if c >= 1.0 then
                render.line(0, h_th, sw, h_th, col, th)
            else
                render.line(0, h_th, sw, h_th, bg, th)
                if c > 0.005 then
                    render.line(0, h_th, px(sw * c), h_th, col, th)
                end
            end

        elseif takes == 3 then
            -- Below: bottom full-width strip, fill L -> R
            if c >= 1.0 then
                render.line(0, sh - h_th, sw, sh - h_th, col, th)
            else
                render.line(0, sh - h_th, sw, sh - h_th, bg, th)
                if c > 0.005 then
                    render.line(0, sh - h_th, px(sw * c), sh - h_th, col, th)
                end
            end

        elseif takes == 4 then
            -- Left: left full-height strip, fill B -> T
            if c >= 1.0 then
                render.line(h_th, sh, h_th, 0, col, th)
            else
                render.line(h_th, 0, h_th, sh, bg, th)
                if c > 0.005 then
                    render.line(h_th, sh, h_th, sh - py(sh * c), col, th)
                end
            end

        else
            -- Right: right full-height strip, fill B -> T
            if c >= 1.0 then
                render.line(sw - h_th, sh, sw - h_th, 0, col, th)
            else
                render.line(sw - h_th, 0, sw - h_th, sh, bg, th)
                if c > 0.005 then
                    render.line(sw - h_th, sh, sw - h_th, sh - py(sh * c), col, th)
                end
            end
        end
        return
    end

    -- Scope mode (existing)
    local cx, cy = sw * 0.5, sh * 0.5

    local base_col = state.dt_ind_color or {r = 255, g = 255, b = 255, a = 255}
    local col = {base_col.r, base_col.g, base_col.b, base_col.a}

    local size = state.dt_ind_size or 40
    local th   = math.max(1, state.dt_ind_thickness or 2)
    local itype = state.dt_ind_type or 1

    if itype == 1 then
        local r = size * 0.5
        render.arc(cx, cy, r, -math.pi/2, math.pi * 1.5, {60, 60, 60, 180}, th, 64)
        if charge >= 0.995 then
            render.circle(cx, cy, r, col, false, th)
        elseif charge > 0.005 then
            local segs = math.max(48, math.floor(r * 4))
            render.arc(cx, cy, r, -math.pi/2, -math.pi/2 + math.pi * 2 * charge, col, th, segs)
        end

    elseif itype == 2 then
        local half = size * 0.5
        local x1, y1 = cx - half, cy - half
        local x2, y2 = cx + half, cy + half
        render.rect(x1, y1, size, size, {60, 60, 60, 180}, false, th)

        if charge >= 0.995 then
            render.rect(x1, y1, size, size, col, false, th)
        elseif charge > 0.005 then
            local perim = size * 4
            local fill_len = perim * charge
            local side = size
            local drawn = 0

            local seg = math.min(fill_len, side)
            if seg > 0 then
                render.line(x1, y1, x1 + seg, y1, col, th)
                drawn = drawn + seg
            end
            if drawn < fill_len then
                seg = math.min(fill_len - drawn, side)
                render.line(x2, y1, x2, y1 + seg, col, th)
                drawn = drawn + seg
            end
            if drawn < fill_len then
                seg = math.min(fill_len - drawn, side)
                render.line(x2, y2, x2 - seg, y2, col, th)
                drawn = drawn + seg
            end
            if drawn < fill_len then
                seg = math.min(fill_len - drawn, side)
                render.line(x1, y2, x1, y2 - seg, col, th)
            end
        end

    elseif itype == 3 then
        local pos = state.dt_ind_line_pos or 1
        local len = size
        local offset = state.dt_ind_line_offset or 60
        local x_start, y_start, x_end, y_end
        if pos == 1 then
            x_start = cx - len/2; y_start = cy - offset
            x_end   = cx + len/2; y_end   = cy - offset
        elseif pos == 2 then
            x_start = cx - len/2; y_start = cy + offset
            x_end   = cx + len/2; y_end   = cy + offset
        elseif pos == 3 then
            x_start = cx - offset; y_start = cy + len/2
            x_end   = cx - offset; y_end   = cy - len/2
        else
            x_start = cx + offset; y_start = cy + len/2
            x_end   = cx + offset; y_end   = cy - len/2
        end

        render.line(x_start, y_start, x_end, y_end, {60, 60, 60, 180}, th)
        if charge > 0.005 then
            local fx = x_start + (x_end - x_start) * charge
            local fy = y_start + (y_end - y_start) * charge
            render.line(x_start, y_start, fx, fy, col, th)
        end
    end
end)

-- UI HELPERS
SB.is_hover = function(m, x, y, w, h)
    if _clip then
        if m.x < _clip.x or m.x > _clip.x + _clip.w
           or m.y < _clip.y or m.y > _clip.y + _clip.h then
            return false
        end
    end
    return m.x >= x and m.x <= x + w and m.y >= y and m.y <= y + h
end
SB.animate = function(c, t, s, dt) return c + (t - c) * (1 - math.exp(-s * dt)) end

local DEAD_MOUSE = {x = -9999, y = -9999, down = false, clicked = false, wheel = 0}

-- Keyboard capture
local key_fn = (client and type(client.key_down) == "function") and client.key_down or nil
local VK = {
    SPACE = 0x20, BACKSPACE = 0x08, ENTER = 0x0D, SHIFT = 0x10,
    CONTROL = 0x11, LCONTROL = 0xA2, RCONTROL = 0xA3, LSHIFT = 0xA0,
    RSHIFT = 0xA1, CAPSLOCK = 0x14, END = 0x23, HOME = 0x24,
    LEFT = 0x25, UP = 0x26, RIGHT = 0x27, DOWN = 0x28,
    DELETE = 0x2E, A = 0x41, C = 0x43, V = 0x56,
}
SB.char_to_vk = function(c)
    if c == " " then return VK.SPACE end
    local b = c:lower():byte()
    if b >= 97 and b <= 122 then return 0x41 + (b - 97) end
    if b >= 48 and b <= 57 then return 0x30 + (b - 48) end
    return nil
end
local keys_prev = {}
SB.just_pressed = function(name, detector)
    local now = detector()
    if now and not keys_prev[name] then keys_prev[name] = true; return true end
    if not now then keys_prev[name] = nil end
    return false
end
SB.is_key_down = function(vk)
    if not key_fn then return false end
    local ok, _, res = api.protect(function() return key_fn(vk) end)
    if ok then
        if res == true then return true end
        if type(res) == "number" and res > 0 then return true end
    end
    if input and type(input.is_key_down) == "function" then
        local ok2, _, res2 = api.protect(function() return input.is_key_down(vk) end)
        if ok2 and res2 then return true end
    end
    return false
end

SB.is_ctrl_down = function()
    return SB.is_key_down(VK.CONTROL)
        or SB.is_key_down(VK.LCONTROL)
        or SB.is_key_down(VK.RCONTROL)
end

SB.is_shift_down = function()
    return SB.is_key_down(VK.SHIFT)
        or SB.is_key_down(VK.LSHIFT)
        or SB.is_key_down(VK.RSHIFT)
end

-- Text input internal state
local TI = {}  -- TI[key] = { cursor, sel_start, sel_end, held = {name -> {t0, t_last}} }

SB.ti_get = function(key)
    if not TI[key] then
        local cur = state[key] and #state[key] or 0
        TI[key] = {
            cursor = cur,
            sel_start = nil, sel_end = nil,
            held = {},
            drag_start = nil, drag_mx = 0,
            drag_moved = false, dragging = false,
        }
    end
    return TI[key]
end

-- single press / auto-repeat gate.
-- returns true only on first press or after 350ms then every 40ms
SB.ti_press = function(key, name, is_down, now, no_repeat)
    local s = SB.ti_get(key)
    local h = s.held[name]
    if is_down then
        if not h then
            s.held[name] = { t0 = now, t_last = now }
            return true
        elseif not no_repeat then
            if now - h.t0 > 0.5 and now - h.t_last > 0.04 then
                h.t_last = now
                return true
            end
        end
        return false
    else
        if h then s.held[name] = nil end
        return false
    end
end

-- measure a substring safely
SB.measure_w = function(str)
    if not str or str == "" then return 0 end
    local w = render.measure_text(str)
    return type(w) == "number" and w or 0
end

-- which cursor index corresponds to local x within text
SB.cursor_at_x = function(s, local_x)
    if local_x <= 0 then return 0 end
    local best = 0
    for i = 0, #s do
        local pw = SB.measure_w(s:sub(1, i))
        if pw > local_x then return math.max(0, i - 1) end
        best = i
    end
    return best
end

-- Native RazeClub UI adapter ---------------------------------------------------
-- Every setting is registered as a native control and attached to a native tab
-- group. No standalone ImGui window or Lua launcher is created.
local NATIVE_API = {}
SB.native_api_ref = NATIVE_API
NATIVE_API.mode = false
NATIVE_API.panels = {}
NATIVE_API.dt_cache = { time = 0, result = nil }
NATIVE_API.ui = {
    controls = {}, groups = {}, seen = {}, initialized = false,
    current_group = nil, group_attempted = false, group_retry_at = 0, button_callbacks = {},
    managed_controls = {}, visible_controls = {},
    snapshots = {}, multi_snapshots = {}, multi_text_snapshots = {},
    multi_picker_indices = {}, multi_toggle_values = {},
    control_count = 0,
    -- TEMPORARY diagnostics: report each successful ui.create() and feature switch.
    diagnostics = {
        enabled = false,
        create_attempts = 0,
        create_failures = 0,
        limit_blocked = 0,
        failed_keys = {},
        limit_keys = {},
        last_report_total = nil,
        last_report_feature = nil,
        last_report_failures = nil,
        last_report_limit_blocked = nil,
    },
    headwear_controls_reserved = false,
    aa_current_profile = nil, aa_last_profile = nil, aa_children_reserved = false,
    aa_loaded_profile = nil,
}
NATIVE_API.fake_mouse = { x = -100000, y = -100000, down = false, clicked = false, wheel = 0 }

-- Resolve targets from existing built-in tabs; no custom NL groups are created.
NATIVE_API.group_defs = {
    -- Built-in destinations only; no custom menu groups are created.
    { key="awall",       tab="RAGE",    hints={"other"}, required=true },
    { key="rage_aimbot", tab="RAGE",    hints={"aimbot", "rage aimbot", "aim"} },
    { key="aa_profiles", tab="AA",      hints={"anti-aimbot angles", "anti aim", "anti-aim"} },

    { key="crosshair",   tab="VISUALS", hints={"other esp", "view", "other", "effects"} },
    { key="dt_ind",      tab="VISUALS", hints={"other esp", "other", "effects", "view"} },
    { key="backtrack",   tab="VISUALS", hints={"player esp", "enemy esp", "other esp", "players"} },
    { key="arrows",      tab="VISUALS", hints={"player esp", "enemy esp", "other esp", "players"} },
    { key="trail",       tab="VISUALS", hints={"colored models", "colored model"}, required=true },
    { key="halo",        tab="SKINS",   hints={"model options"}, required=true },
    { key="blur",        tab="VISUALS", hints={"other esp", "effects", "world", "other"} },
    { key="watermark",   tab="VISUALS", hints={"other esp", "effects", "world", "other"} },

    { key="namechanger", tab="MISC",    hints={"name changer", "namechanger", "misc", "general", "other"} },
    { key="autobuy",     tab="MISC",    hints={"buy", "misc", "general", "other"} },
    { key="messages",    tab="MISC",    hints={"chat", "misc", "general", "other"} },
}

NATIVE_API.color_labels = {
    aw_col_through="Through color", aw_col_blocked="Blocked color",
    bt_col_ok="Good color", bt_col_bad="Bad color", bt_info_col="Info color",
    ch_col_norm="Normal color", ch_col_pen="Penetrable color", ch_col_enemy="Enemy color",
    tr_color="Trail color", ea_color="Arrow color", ea_hp_high="Health high",
    ea_hp_low="Health low", ea_outline_color="Outline color", ea_text_color="Text color",
    dt_ind_color="Indicator color", dt_ind_screen_color="Screen indicator color",
    halo_color="Headwear color",
}

NATIVE_API.hash = function(text)
    local h = 5381
    text = tostring(text or "")
    for i = 1, #text do h = (h * 33 + text:byte(i)) % 2147483647 end
    return tostring(math.floor(h))
end

NATIVE_API.clean_id = function(text)
    return tostring(text or "control"):lower():gsub("[^%w_]", "_"):sub(1, 38)
end

NATIVE_API.control_id = function(key)
    local text = tostring(key)
    return "chr1_dlc_" .. NATIVE_API.clean_id(text) .. "_" .. NATIVE_API.hash(text)
end

-- Temporary registration diagnostics. This observes registration and reuse;
-- it does not change control creation, attachment, visibility or gameplay.
NATIVE_API.diag_log = function(level, message)
    local diagnostics = NATIVE_API.ui and NATIVE_API.ui.diagnostics
    if not diagnostics or diagnostics.enabled ~= true then return end
    if client and type(client.log_level) == "function" then
        api.protect(function()
            client.log_level(level or "info", "[Euphoria UI] " .. tostring(message))
        end)
    elseif client and type(client.log) == "function" then
        api.protect(function()
            client.log("[Euphoria UI] " .. tostring(message))
        end)
    end
end

NATIVE_API.diag_feature_name = function()
    if state.euphoria_dlc_hub_enabled ~= true then return "DLC hub disabled" end
    local labels = NATIVE_API.hub_feature_labels or {}
    local index = math.max(1, math.min(math.max(1, #labels),
        math.floor(tonumber(state.euphoria_dlc_hub_feature) or 1)))
    return tostring(labels[index] or ("Feature " .. tostring(index)))
end

NATIVE_API.diag_log_created = function(kind, key, label, ctrl)
    local diagnostics = NATIVE_API.ui.diagnostics
    if not diagnostics or diagnostics.enabled ~= true then return end
    NATIVE_API.diag_log("info", string.format(
        "CREATE #%d/128 | type=%s | feature=%s | group=%s/%s | key=%s | label=%q | id=%s",
        tonumber(NATIVE_API.ui.control_count) or 0,
        tostring(kind), NATIVE_API.diag_feature_name(), tostring(ctrl.target_tab or "?"),
        tostring(ctrl.target_group or "?"), tostring(key), tostring(label or ""), tostring(ctrl.id)
    ))
end

NATIVE_API.diag_log_summary = function()
    local diagnostics = NATIVE_API.ui.diagnostics
    if not diagnostics or diagnostics.enabled ~= true then return end

    local total = tonumber(NATIVE_API.ui.control_count) or 0
    local feature = NATIVE_API.diag_feature_name()
    local failures = tonumber(diagnostics.create_failures) or 0
    local blocked = tonumber(diagnostics.limit_blocked) or 0
    if diagnostics.last_report_total == total
        and diagnostics.last_report_feature == feature
        and diagnostics.last_report_failures == failures
        and diagnostics.last_report_limit_blocked == blocked then
        return
    end

    local visible, hidden, unknown = 0, 0, 0
    local attached, unattached = 0, 0
    local by_type, by_group = {}, {}
    for _, ctrl in pairs(NATIVE_API.ui.controls) do
        local kind = tostring(ctrl.kind or "unknown")
        by_type[kind] = (by_type[kind] or 0) + 1
        local group_name = tostring(ctrl.target_tab or "?") .. "/" .. tostring(ctrl.target_group or "?")
        by_group[group_name] = (by_group[group_name] or 0) + 1
        if ctrl.attached_target then attached = attached + 1 else unattached = unattached + 1 end
        if ctrl.visible == true then visible = visible + 1
        elseif ctrl.visible == false then hidden = hidden + 1
        else unknown = unknown + 1 end
    end

    local function format_counts(counts)
        local keys = {}
        for key in pairs(counts) do keys[#keys + 1] = key end
        table.sort(keys)
        local parts = {}
        for _, key in ipairs(keys) do
            parts[#parts + 1] = key .. "=" .. tostring(counts[key])
        end
        return #parts > 0 and table.concat(parts, ", ") or "none"
    end

    local previous_total = tonumber(diagnostics.last_report_total) or 0
    NATIVE_API.diag_log("info", string.format(
        "SUMMARY | feature=%s | registered=%d/128 | new_since_last=%d | visible=%d | hidden=%d | visibility_unknown=%d | attached=%d | unattached=%d | create_attempts=%d | create_failures=%d | limit_blocked_unique=%d | types=[%s] | groups=[%s]",
        feature, total, math.max(0, total - previous_total), visible, hidden, unknown,
        attached, unattached, tonumber(diagnostics.create_attempts) or 0, failures, blocked,
        format_counts(by_type), format_counts(by_group)
    ))

    diagnostics.last_report_total = total
    diagnostics.last_report_feature = feature
    diagnostics.last_report_failures = failures
    diagnostics.last_report_limit_blocked = blocked
end

NATIVE_API.manage_control_visibility = function(key, visible)
    key = tostring(key)
    NATIVE_API.ui.managed_controls[key] = true
    NATIVE_API.ui.visible_controls[key] = visible == true
end

-- Change only the visibility flag of an owned native control. This preserves
-- its value, bind and original position in the destination group.
NATIVE_API.set_control_visible = function(ctrl, visible)
    if type(ctrl) ~= "table" or type(ctrl.id) ~= "string" then return false end
    visible = visible == true
    if ctrl.visible == visible then return true end

    local ok = api.protect(function()
        ui.set_visible(ctrl.id, visible)
    end)
    if ok then
        ctrl.visible = visible
        return true
    end
    return false
end

NATIVE_API.items_signature = function(items)
    if type(items) ~= "table" then return "" end
    local parts = {}
    for i = 1, #items do parts[i] = tostring(items[i]) end
    return table.concat(parts, "\31")
end

NATIVE_API.color_to_array = function(color)
    if type(color) ~= "table" then return {255,255,255,255} end
    return {
        tonumber(color.r or color[1]) or 255,
        tonumber(color.g or color[2]) or 255,
        tonumber(color.b or color[3]) or 255,
        tonumber(color.a or color[4]) or 255,
    }
end

NATIVE_API.color_from_value = function(value, fallback)
    if type(value) ~= "table" then return fallback end
    local r = tonumber(value[1] or value.r)
    local g = tonumber(value[2] or value.g)
    local b = tonumber(value[3] or value.b)
    local a = tonumber(value[4] or value.a)
    if not r or not g or not b then return fallback end
    return { r=r, g=g, b=b, a=a or 255 }
end

NATIVE_API.resolve_menu_destinations = function()
    local now = client and type(client.time) == "function" and client.time() or 0
    if NATIVE_API.ui.group_attempted and NATIVE_API.ui.groups.trail and NATIVE_API.ui.groups.halo then
        return NATIVE_API.ui.initialized
    end
    if NATIVE_API.ui.group_attempted and now < (NATIVE_API.ui.group_retry_at or 0) then
        return NATIVE_API.ui.initialized
    end
    NATIVE_API.ui.group_attempted = true
    local ok, _, available = api.protect(function()
        return ui.get_menu_groups()
    end)
    if not ok or type(available) ~= "table" then
        NATIVE_API.ui.group_retry_at = now + 1.0
        return false
    end

    local function lower(value)
        return tostring(value or ""):lower():gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    end

    local routed = 0
    local listed = {}
    for _, item in ipairs(available) do
        if type(item) == "table" then
            listed[#listed + 1] = tostring(item.tab) .. "/" .. tostring(item.group)
        end
    end
    table.sort(listed)
    for _, def in ipairs(NATIVE_API.group_defs) do
        local candidates = {}
        for _, item in ipairs(available) do
            if type(item) == "table" and type(item.group) == "string"
                and (def.match_any_tab or lower(item.tab) == lower(def.tab)) then
                candidates[#candidates + 1] = item
            end
        end

        local best, best_score = nil, -1
        for _, candidate in ipairs(candidates) do
            local name = lower(candidate.group)
            local visible_name = name:gsub("##.*$", "")
            local compact_name = visible_name:gsub("[^%w]", "")
            local score = 0
            if def.key == "trail" then
                -- Never let an EXTENSIONS/default Lua group win. Use only the
                -- exact existing VISUALS group requested for Player Trail.
                if compact_name == "coloredmodels" then score = 1000 end
            end
            for hint_index, hint in ipairs(def.hints or {}) do
                if def.key == "trail" then break end
                local token = lower(hint)
                local compact_token = token:gsub("[^%w]", "")
                if name == token or compact_name == compact_token then
                    score = math.max(score, 1000 - hint_index)
                elseif (token ~= "" and name:find(token, 1, true))
                    or (compact_token ~= "" and compact_name:find(compact_token, 1, true)) then
                    score = math.max(score, 500 - hint_index)
                end
            end
            -- Prefer the expected tab when multiple tabs expose a similarly named group.
            if score > 0 and tostring(candidate.tab) == def.tab then score = score + 25 end
            -- A zero-score candidate is not a match. This matters for required
            -- destinations such as Colored models: never route Trail into the
            -- first arbitrary group merely because it was enumerated first.
            if score > 0 and score > best_score then
                best, best_score = candidate, score
            end
        end

        -- Trail must live specifically in VISUALS / Colored models. If the
        -- attach-menu group list is temporarily incomplete, inspect the native
        -- control catalog for the exact existing group before using the visible
        -- host group name as a final attempt. Never route it to EXTENSIONS.
        if not best and def.key == "trail" then
            -- This is the exact visible destination named by the user.
            -- get_menu_groups() may temporarily omit a built-in group during
            -- early menu initialization; try the visible destination directly.
            -- If the host rejects it, attach_menu reports the failure and the
            -- control remains unattached instead of appearing in EXTENSIONS.
            best = { tab = "VISUALS", group = "Colored models" }
        elseif not best and def.key == "halo" then
            -- The visible Skinchanger page is exposed as SKINS by the API.
            -- Never fall back to another tab/group such as EXTENSIONS.
            best = { tab = "SKINS", group = "Model options" }
        end

        -- Other optional panels may retain their historical fallback. Trail
        -- deliberately has no fallback outside its one required group.
        if not best and not def.required and #candidates > 0 then
            best = candidates[1]
        end

        if best then
            NATIVE_API.ui.groups[def.key] = { tab = best.tab, group = best.group }
            routed = routed + 1
        else
            NATIVE_API.ui.groups[def.key] = nil
            local names = {}
            for _, item in ipairs(candidates) do names[#names + 1] = tostring(item.group) end
        end
    end

    NATIVE_API.ui.initialized = routed > 0
    if NATIVE_API.ui.groups.trail and NATIVE_API.ui.groups.halo then
        NATIVE_API.ui.group_retry_at = math.huge
    else
        NATIVE_API.ui.group_retry_at = now + 1.0
        if not NATIVE_API.ui.groups.trail then
        end
        if not NATIVE_API.ui.groups.halo then
        end
    end
    return NATIVE_API.ui.initialized
end

NATIVE_API.copy_value = function(value)
    if type(value) ~= "table" then return value end
    local out = {}
    for key, item in pairs(value) do out[key] = NATIVE_API.copy_value(item) end
    return out
end

NATIVE_API.same_value = function(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for key, value in pairs(a) do
        if not NATIVE_API.same_value(value, b[key]) then return false end
    end
    for key in pairs(b) do
        if a[key] == nil then return false end
    end
    return true
end

NATIVE_API.from_native_value = function(kind, value, fallback)
    if value == nil then return fallback end
    if kind == "color" then return NATIVE_API.color_from_value(value, fallback) end
    if kind == "checkbox" then return value == true end
    if kind == "text" then return tostring(value) end
    if kind == "slider" or kind == "combo" then return tonumber(value) or fallback end
    return value
end

NATIVE_API.to_native_value = function(kind, value)
    if kind == "color" then return NATIVE_API.color_to_array(value) end
    if kind == "checkbox" then return value == true end
    if kind == "text" then return tostring(value or "") end
    return value
end

NATIVE_API.pull_native_values = function()
    -- Read all attached native widgets, including hidden ones, before panel
    -- logic runs. This preserves state while controls are switched by visibility.
    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        if ctrl.attached_target and ctrl.kind ~= "button" then
            local value = ui.get(ctrl.id)
            if value ~= nil then
                state[key] = NATIVE_API.from_native_value(ctrl.kind, value, state[key])
            end
            NATIVE_API.ui.snapshots[key] = NATIVE_API.copy_value(state[key])
        end
    end
end

NATIVE_API.push_native_values = function()
    -- If panel logic changed a value after pull_native_values (for example,
    -- clamping a combo when the available player list shrinks), reflect it
    -- back into the native widget.
    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        if ctrl.attached_target and ctrl.kind ~= "button" and NATIVE_API.ui.seen[key] then
            local current = state[key]
            local previous = NATIVE_API.ui.snapshots[key]
            if previous ~= nil and not NATIVE_API.same_value(current, previous) then
                ui.set(ctrl.id, NATIVE_API.to_native_value(ctrl.kind, current))
                NATIVE_API.ui.snapshots[key] = NATIVE_API.copy_value(current)
            end
        end
    end
end

NATIVE_API.default_for = function(key, fallback, kind)
    local value = state[key]
    if value == nil then value = fallback end
    if kind == "color" then return NATIVE_API.color_to_array(value) end
    if kind == "checkbox" then return value == true end
    if kind == "button" then return false end
    if kind == "text" then return tostring(value or "") end
    if kind == "slider" or kind == "combo" then return tonumber(value) or 1 end
    return value
end

NATIVE_API.ensure_control = function(kind, key, label, fallback, arg1, arg2, callback, reserve_only)
    if not NATIVE_API.mode then return nil end
    local group_key = NATIVE_API.ui.current_group
    local destination = group_key and NATIVE_API.ui.groups[group_key]
    if type(destination) ~= "table" or not destination.tab or not destination.group then return nil end
    local target_id = tostring(destination.tab) .. "\31" .. tostring(destination.group)

    key = tostring(key)
    local ctrl = NATIVE_API.ui.controls[key]
    local default = NATIVE_API.default_for(key, fallback, kind)
    local signature = nil
    if kind == "combo" then
        signature = NATIVE_API.items_signature(arg1)
        local count = type(arg1) == "table" and #arg1 or 0
        if count > 0 then
            default = math.max(1, math.min(count, math.floor(tonumber(default) or 1)))
            state[key] = default
        end
    elseif kind == "slider" then
        local lo, hi = tonumber(arg1) or 0, tonumber(arg2) or 100
        local number = tonumber(default) or lo
        default = math.max(math.min(lo, hi), math.min(math.max(lo, hi), number))
        state[key] = default
    end
    if key == "nc_tag_mode" and tonumber(state[key]) == 5 then
        state[key] = 1
        local old_mode_ctrl = NATIVE_API.ui.controls["nc_tag_mode"]
        if old_mode_ctrl and old_mode_ctrl.id then
            api.protect(function() ui.set(old_mode_ctrl.id, 1) end)
        end
    end
    if state[key] == nil then state[key] = default end

    if not ctrl then
        -- RazeClub enforces a hard limit of 128 ui.create controls per Lua script.
        -- Hidden controls still consume a slot; visibility does not destroy them.
        if (NATIVE_API.ui.control_count or 0) >= 128 then
            local diagnostics = NATIVE_API.ui.diagnostics
            if diagnostics and diagnostics.enabled == true and not diagnostics.limit_keys[key] then
                diagnostics.limit_keys[key] = true
                diagnostics.limit_blocked = (diagnostics.limit_blocked or 0) + 1
                NATIVE_API.diag_log("warning", string.format(
                    "LIMIT BLOCKED | registered=%d/128 | feature=%s | group=%s/%s | type=%s | key=%s | label=%q",
                    tonumber(NATIVE_API.ui.control_count) or 0, NATIVE_API.diag_feature_name(),
                    tostring(destination.tab), tostring(destination.group), tostring(kind), tostring(key), tostring(label or "")
                ))
            end
            return nil
        end
        local id = NATIVE_API.control_id(key)
        local diagnostics = NATIVE_API.ui.diagnostics
        if diagnostics then diagnostics.create_attempts = (diagnostics.create_attempts or 0) + 1 end
        local create_ok, create_error, result = api.protect(function()
            if kind == "slider" then
                return ui.create("slider", id, tostring(label), default, tonumber(arg1) or 0, tonumber(arg2) or 100)
            elseif kind == "combo" then
                return ui.create("combo", id, tostring(label), default, type(arg1) == "table" and arg1 or {})
            elseif kind == "color" then
                return ui.create("color", id, tostring(label), default)
            elseif kind == "text" then
                return ui.create("text", id, tostring(label), default)
            elseif kind == "button" then
                return ui.create("button", id, tostring(label), false)
            else
                return ui.create("checkbox", id, tostring(label), default)
            end
        end)
        if not create_ok or type(result) ~= "string" or result == "" then
            if diagnostics and not diagnostics.failed_keys[key] then
                diagnostics.failed_keys[key] = true
                diagnostics.create_failures = (diagnostics.create_failures or 0) + 1
                NATIVE_API.diag_log("error", string.format(
                    "CREATE FAILED | feature=%s | group=%s/%s | type=%s | key=%s | error=%s",
                    NATIVE_API.diag_feature_name(), tostring(destination.tab), tostring(destination.group),
                    tostring(kind), tostring(key), tostring(create_error or "ui.create returned no valid ID")
                ))
            end
            return nil
        end
        ctrl = {
            id=result, kind=kind, signature=signature, attached_target=nil, visible=nil,
            options = (kind == "combo" and type(arg1) == "table") and NATIVE_API.copy_value(arg1) or nil,
            minimum = kind == "slider" and (tonumber(arg1) or 0) or nil,
            maximum = kind == "slider" and (tonumber(arg2) or 100) or nil,
        }
        -- Visibility is applied after attachment at scan end. Do not set it
        -- before attach_menu: the host does not document whether attachment
        -- preserves a pre-existing visibility flag.
        NATIVE_API.ui.controls[key] = ctrl
        NATIVE_API.ui.control_count = (NATIVE_API.ui.control_count or 0) + 1
        NATIVE_API.ui.snapshots[key] = NATIVE_API.copy_value(state[key])
        ctrl.created_seq = NATIVE_API.ui.control_count
    elseif ctrl.kind ~= kind then
        return nil
    end

    ctrl.target_id = target_id
    ctrl.target_tab = destination.tab
    ctrl.target_group = destination.group
    if ctrl.created_seq then
        NATIVE_API.diag_log_created(kind, key, label, ctrl)
        ctrl.created_seq = nil
    end

    -- reserve_only creates the widget in its final position immediately but
    -- keeps it hidden until the corresponding parent / mode becomes active.
    if reserve_only then
        ctrl.reserved_only = true
    else
        ctrl.reserved_only = nil
        NATIVE_API.ui.seen[key] = true
    end

    -- Do not toggle visibility here: a reserve_only call may be followed by
    -- the normal draw call for the same control in this very scan. Visibility
    -- is applied once at scan end from the final seen/managed state.

    -- A control is attached to its native group exactly once. Moving an already
    -- attached widget would append it to the bottom, so a target mismatch is
    -- treated as a routing error instead of detaching and reattaching it.
    if ctrl.attached_target and ctrl.attached_target ~= target_id then
        NATIVE_API.set_control_visible(ctrl, false)
        return nil
    end

    local newly_attached = false
    if not ctrl.attached_target then
        local attached, _, attach_result = api.protect(function()
            return ui.attach_menu(ctrl.id, destination.tab, destination.group)
        end)
        if not attached or attach_result == false then
            -- Keep a failed/unattached widget off the default script page.
            NATIVE_API.set_control_visible(ctrl, false)
            return nil
        end
        ctrl.attached_target = target_id
        newly_attached = true
    end

    -- Read persisted native values on first attachment, including controls
    -- reserved while hidden. Hidden controls remain attached and keep syncing.
    if newly_attached and kind ~= "button" then
        if key:sub(1, 3) == "nc_" or SB.config_blob_loaded then
            -- Name Changer is deliberately session-only; ignore host-persisted values.
            ui.set(ctrl.id, NATIVE_API.to_native_value(kind, state[key]))
        else
            local persisted = ui.get(ctrl.id)
            if persisted ~= nil then
                state[key] = NATIVE_API.from_native_value(kind, persisted, state[key])
            else
                ui.set(ctrl.id, NATIVE_API.to_native_value(kind, state[key]))
            end
        end
        NATIVE_API.ui.snapshots[key] = NATIVE_API.copy_value(state[key])
    end

    if reserve_only then
        return ctrl.id, state[key]
    end

    if kind == "button" then
        if type(callback) == "function" then NATIVE_API.ui.button_callbacks[key] = callback end
        return ctrl.id, false
    end

    return ctrl.id, state[key]
end

NATIVE_API.checkbox = function(key, label, fallback)
    return NATIVE_API.ensure_control("checkbox", key, label, fallback)
end

NATIVE_API.button = function(key, label, callback)
    NATIVE_API.ensure_control("button", key, label, false, nil, nil, callback)
end

NATIVE_API.multi_encode = function(values, item_count)
    local out = {}
    for i = 1, item_count do
        if values[i] == true then out[#out + 1] = tostring(i) end
    end
    return table.concat(out, ",")
end

NATIVE_API.multi_decode = function(input, item_count)
    local out = {}
    for i = 1, item_count do out[i] = false end
    -- Native text controls are ASCII-only while typing; numeric indices avoid
    -- issues with localized labels and large/dynamic option lists.
    for token in tostring(input or ""):gmatch("%d+") do
        local index = tonumber(token)
        if index and index >= 1 and index <= item_count then out[index] = true end
    end
    return out
end

NATIVE_API.multicombo = function(key, label, items, exclusive_index)
    if not NATIVE_API.mode then return end
    key = tostring(key)
    items = type(items) == "table" and items or {}
    if #items == 0 then return end

    -- RazeClub currently exposes combo/checkbox but no native multiselect widget.
    -- Keep every selected bit in the original boolean array. The user selects an
    -- option in the dropdown and toggles that option with the adjacent checkbox.
    local values = type(state[key]) == "table" and state[key] or {}
    local picker_key = key .. "__native_picker"
    local toggle_key = key .. "__native_toggle"
    local old_index = NATIVE_API.ui.multi_picker_indices[key]
    local old_toggle = NATIVE_API.ui.multi_toggle_values[key]

    local selected_index = 1
    for i = 1, #items do
        if values[i] == true then selected_index = i; break end
    end
    if state[picker_key] == nil then state[picker_key] = selected_index end

    NATIVE_API.ensure_control("combo", picker_key, (key == "tt_situations" and tostring(label) or (tostring(label) .. " | option")), state[picker_key], items)
    local current_index = math.floor(tonumber(state[picker_key]) or selected_index)
    current_index = math.max(1, math.min(#items, current_index))
    state[picker_key] = current_index

    if old_index ~= current_index or state[toggle_key] == nil then
        state[toggle_key] = values[current_index] == true
        local toggle_ctrl = NATIVE_API.ui.controls[toggle_key]
        if toggle_ctrl then
            ui.set(toggle_ctrl.id, state[toggle_key])
            NATIVE_API.ui.snapshots[toggle_key] = state[toggle_key]
        end
    end
    NATIVE_API.ensure_control("checkbox", toggle_key, "Selected", state[toggle_key] == true)
    local toggle_value = state[toggle_key] == true

    if old_index == current_index and old_toggle ~= nil and toggle_value ~= old_toggle then
        values[current_index] = toggle_value
        if exclusive_index and toggle_value then
            if current_index == exclusive_index then
                for i = 1, #items do if i ~= exclusive_index then values[i] = false end end
            else
                values[exclusive_index] = false
            end
        end
    elseif old_index ~= current_index then
        -- Changing the dropdown only changes which entry is being edited.
        -- It does not modify the selection of any other entry.
    end

    for i = 1, #items do if values[i] == nil then values[i] = false end end
    if exclusive_index and values[exclusive_index] then
        for i = 1, #items do if i ~= exclusive_index then values[i] = false end end
    end
    state[key] = values
    state[toggle_key] = values[current_index] == true
    NATIVE_API.ui.multi_picker_indices[key] = current_index
    NATIVE_API.ui.multi_toggle_values[key] = state[toggle_key]

    local toggle_ctrl = NATIVE_API.ui.controls[toggle_key]
    if toggle_ctrl and ui.get(toggle_ctrl.id) ~= state[toggle_key] then
        ui.set(toggle_ctrl.id, state[toggle_key])
        NATIVE_API.ui.snapshots[toggle_key] = state[toggle_key]
    end
end

-- Reuse one native control set for all four AA movement profiles. The values
-- remain separate in the original state table (aa_stand_*, aa_crouch_*, etc.).
NATIVE_API.reserve_multicombo = function(key, label, items)
    if not NATIVE_API.mode then return end
    key = tostring(key)
    items = type(items) == "table" and items or {}
    if #items == 0 then return end

    local values = type(state[key]) == "table" and state[key] or {}
    state[key] = values
    local selected_index = 1
    for i = 1, #items do
        if values[i] == true then selected_index = i; break end
    end

    local picker_key = key .. "__native_picker"
    local toggle_key = key .. "__native_toggle"
    local current_index = math.floor(tonumber(state[picker_key]) or selected_index)
    current_index = math.max(1, math.min(#items, current_index))
    state[picker_key] = current_index
    if state[toggle_key] == nil then
        state[toggle_key] = values[current_index] == true
    end

    NATIVE_API.ensure_control("combo", picker_key, (key == "tt_situations" and tostring(label) or ((key == "tt_situations" and tostring(label) or (tostring(label) .. " | option")))),
        current_index, items, nil, nil, true)
    NATIVE_API.ensure_control("checkbox", toggle_key, "Selected",
        state[toggle_key] == true, nil, nil, nil, true)
end

NATIVE_API.aa_profile_suffixes = {
    "enabled", "at_target", "yaw", "yaw_custom", "pitch", "pitch_custom",
    "extra_yaw_enabled", "aa_types", "spin_dir", "spin_speed",
    "jitter_mode", "jitter_degree", "jitter_speed", "flick_enabled",
    "flick_axes", "flick_yaw_enabled", "flick_pitch_enabled", "flick_flags_migrated",
    "flick_yaw_delay", "flick_pitch_delay",
    "only_space", "space_threshold", "duck",
}

NATIVE_API.resolve_profile_key = function(key)
    return tostring(key)
end

NATIVE_API.load_aa_profile = function(profile)
    -- Migrate legacy Random Flick axes before copying the selected profile.
    if state[profile .. "_flick_flags_migrated"] ~= true then
        local legacy = state[profile .. "_flick_axes"] or {false, false}
        state[profile .. "_flick_yaw_enabled"] = legacy[1] == true
        state[profile .. "_flick_pitch_enabled"] = legacy[2] == true
        state[profile .. "_flick_flags_migrated"] = true
    end

    for _, suffix in ipairs(NATIVE_API.aa_profile_suffixes) do
        local source_key = profile .. "_" .. suffix
        local slot_key = "aa_slot_" .. suffix
        state[slot_key] = state[source_key] ~= nil and NATIVE_API.copy_value(state[source_key]) or nil
    end

    -- These options exist only on the Air profile. Reset their shared widgets
    -- when switching away from Air instead of leaking Air values into others.
    if profile ~= "aa_air" then
        state.aa_slot_only_space = false
        state.aa_slot_space_threshold = 0.5
        state.aa_slot_duck = false
    end

    state["aa_slot_flick_yaw_enabled"] = state[profile .. "_flick_yaw_enabled"] == true
    state["aa_slot_flick_pitch_enabled"] = state[profile .. "_flick_pitch_enabled"] == true
    state["aa_slot_flick_flags_migrated"] = true

    for _, suffix in ipairs(NATIVE_API.aa_profile_suffixes) do
        local slot_key = "aa_slot_" .. suffix
        local ctrl = NATIVE_API.ui.controls[slot_key]
        if ctrl and state[slot_key] ~= nil then
            api.protect(function()
                ui.set(ctrl.id, NATIVE_API.to_native_value(ctrl.kind, state[slot_key]))
            end)
            NATIVE_API.ui.snapshots[slot_key] = NATIVE_API.copy_value(state[slot_key])
        end
    end
end

NATIVE_API.save_aa_profile = function(profile)
    for _, suffix in ipairs(NATIVE_API.aa_profile_suffixes) do
        local slot_key = "aa_slot_" .. suffix
        local target_key = profile .. "_" .. suffix
        local air_only = suffix == "only_space" or suffix == "space_threshold" or suffix == "duck"
        if air_only then
            if profile == "aa_air" and state[slot_key] ~= nil then
                state[target_key] = NATIVE_API.copy_value(state[slot_key])
            end
        elseif state[slot_key] ~= nil then
            state[target_key] = NATIVE_API.copy_value(state[slot_key])
        end
    end
    state[profile .. "_flick_axes"] = {
        state[profile .. "_flick_yaw_enabled"] == true,
        state[profile .. "_flick_pitch_enabled"] == true,
    }
    state[profile .. "_flick_flags_migrated"] = true
end

-- In-memory Base64(JSON) codec. JSON is embedded in a native cheat text control;
-- this does not create or write a .json file.
SB.json_escape = function(s)
    return '"' .. tostring(s):gsub('\\', '\\\\'):gsub('"', '\\"')
        :gsub('\b', '\\b'):gsub('\f', '\\f'):gsub('\n', '\\n')
        :gsub('\r', '\\r'):gsub('\t', '\\t'):gsub('[%z\1-\31]', function(c)
            return string.format('\\u%04x', c:byte())
        end) .. '"'
end
SB.json_encode = function(value, depth)
    depth = depth or 0
    if depth > 32 then error("config nesting too deep") end
    local kind = type(value)
    if kind == "nil" then return "null" end
    if kind == "boolean" then return value and "true" or "false" end
    if kind == "number" then
        if value ~= value or value == math.huge or value == -math.huge then error("non-finite number") end
        return tostring(value)
    end
    if kind == "string" then return SB.json_escape(value) end
    if kind ~= "table" then error("unsupported config value: " .. kind) end
    local max_index, count, array = 0, 0, true
    for k in pairs(value) do
        count = count + 1
        if type(k) ~= "number" or k < 1 or k % 1 ~= 0 then array = false
        elseif k > max_index then max_index = k end
    end
    array = array and max_index == count
    local out = {}
    if array then
        for i = 1, max_index do out[#out + 1] = SB.json_encode(value[i], depth + 1) end
        return "[" .. table.concat(out, ",") .. "]"
    end
    local keys = {}
    for k in pairs(value) do
        if type(k) ~= "string" then error("config object keys must be strings") end
        keys[#keys + 1] = k
    end
    table.sort(keys)
    for _, k in ipairs(keys) do
        out[#out + 1] = SB.json_escape(k) .. ":" .. SB.json_encode(value[k], depth + 1)
    end
    return "{" .. table.concat(out, ",") .. "}"
end
SB.json_decode = function(text)
    local pos, len = 1, #text
    local function ws() while pos <= len and text:sub(pos,pos):match("%s") do pos = pos + 1 end end
    local function parse_string()
        pos = pos + 1
        local out = {}
        while pos <= len do
            local c = text:sub(pos,pos); pos = pos + 1
            if c == '"' then return table.concat(out) end
            if c == "\\" then
                local e = text:sub(pos,pos); pos = pos + 1
                local map = {['"']='"', ['\\']='\\', ['/']='/', b='\b', f='\f', n='\n', r='\r', t='\t'}
                if map[e] then out[#out+1] = map[e]
                elseif e == "u" then
                    local hex = text:sub(pos,pos+3); pos = pos + 4
                    local cp = tonumber(hex,16); if not cp then error("bad unicode escape") end
                    if cp < 128 then out[#out+1] = string.char(cp)
                    elseif cp < 2048 then out[#out+1] = string.char(192+math.floor(cp/64),128+(cp%64))
                    else out[#out+1] = string.char(224+math.floor(cp/4096),128+(math.floor(cp/64)%64),128+(cp%64)) end
                else error("bad string escape") end
            else out[#out+1] = c end
        end
        error("unterminated string")
    end
    local parse_value
    parse_value = function(depth)
        if depth > 32 then error("config nesting too deep") end
        ws(); local c = text:sub(pos,pos)
        if c == '"' then return parse_string() end
        if c == "{" then
            pos = pos + 1; ws(); local obj = {}
            if text:sub(pos,pos) == "}" then pos = pos + 1; return obj end
            while true do
                ws(); if text:sub(pos,pos) ~= '"' then error("expected object key") end
                local k = parse_string(); ws(); if text:sub(pos,pos) ~= ":" then error("expected colon") end
                pos = pos + 1; obj[k] = parse_value(depth + 1); ws()
                local sep = text:sub(pos,pos); pos = pos + 1
                if sep == "}" then break elseif sep ~= "," then error("expected comma") end
            end
            return obj
        elseif c == "[" then
            pos = pos + 1; ws(); local arr = {}
            if text:sub(pos,pos) == "]" then pos = pos + 1; return arr end
            while true do
                arr[#arr+1] = parse_value(depth + 1); ws()
                local sep = text:sub(pos,pos); pos = pos + 1
                if sep == "]" then break elseif sep ~= "," then error("expected comma") end
            end
            return arr
        elseif text:sub(pos,pos+3) == "true" then pos=pos+4; return true
        elseif text:sub(pos,pos+4) == "false" then pos=pos+5; return false
        elseif text:sub(pos,pos+3) == "null" then pos=pos+4; return nil
        else
            local token = text:sub(pos):match('^-?%d+%.?%d*[eE]?[+-]?%d*')
            if not token or token == "" then error("invalid JSON value") end
            pos = pos + #token; local n = tonumber(token); if not n then error("invalid number") end; return n
        end
    end
    local result = parse_value(0); ws(); if pos <= len then error("trailing JSON data") end
    return result
end
SB.base64_encode = function(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local out = {}
    for i=1,#data,3 do
        local a,b,c = data:byte(i,i+2); b=b or 0; c=c or 0
        local n = a*65536+b*256+c
        local c1 = math.floor(n/262144)%64+1
        local c2 = math.floor(n/4096)%64+1
        local c3 = math.floor(n/64)%64+1
        local c4 = n%64+1
        out[#out+1] = chars:sub(c1,c1) .. chars:sub(c2,c2)
            .. (i+1 <= #data and chars:sub(c3,c3) or "=")
            .. (i+2 <= #data and chars:sub(c4,c4) or "=")
    end
    return table.concat(out)
end
SB.base64_decode = function(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    data = tostring(data or ""):gsub("%s", "")
    if #data == 0 or #data % 4 ~= 0 or data:find("[^A-Za-z0-9+/=]") then error("invalid Base64") end
    local map = {}; for i=1,#chars do map[chars:sub(i,i)] = i-1 end
    local out = {}
    for i=1,#data,4 do
        local a,b,c,d = data:sub(i,i),data:sub(i+1,i+1),data:sub(i+2,i+2),data:sub(i+3,i+3)
        if not map[a] or not map[b] then error("invalid Base64 padding") end
        local n = map[a]*262144 + map[b]*4096 + (map[c] or 0)*64 + (map[d] or 0)
        out[#out+1] = string.char(math.floor(n/65536)%256)
        if c ~= "=" then out[#out+1] = string.char(math.floor(n/256)%256) end
        if d ~= "=" then out[#out+1] = string.char(n%256) end
    end
    return table.concat(out)
end
-- Windows system clipboard ----------------------------------------------------
-- RazeClub does not expose a documented clipboard function in the supplied
-- Lua API reference. FFI is documented and available, so use the Win32
-- CF_UNICODETEXT clipboard contract. The exported payload is Base64 (ASCII),
-- which makes the UTF-16 conversion deterministic and avoids codepage issues.
SB.clipboard_init = function()
    if SB.clipboard_ffi and SB.clipboard_kernel32 and SB.clipboard_user32 then
        return true
    end

    local ffi_mod = rawget(_G, "ffi")
    if not ffi_mod then
        local require_ok, _, loaded = api.protect(function() return require("ffi") end)
        if require_ok and loaded then ffi_mod = loaded end
    end
    if not ffi_mod then return false, "LuaJIT FFI is unavailable" end
    if ffi_mod.os ~= "Windows" then return false, "Windows clipboard is only available on Windows" end

    if not SB.clipboard_cdef_ready then
        local cdef_ok, cdef_err = api.protect(function()
            ffi_mod.cdef([[
                void* __stdcall GlobalAlloc(unsigned int uFlags, size_t dwBytes);
                void* __stdcall GlobalLock(void* hMem);
                int __stdcall GlobalUnlock(void* hMem);
                void* __stdcall GlobalFree(void* hMem);
                size_t __stdcall GlobalSize(void* hMem);
                int __stdcall OpenClipboard(void* hWndNewOwner);
                int __stdcall CloseClipboard(void);
                int __stdcall EmptyClipboard(void);
                int __stdcall IsClipboardFormatAvailable(unsigned int format);
                void* __stdcall GetClipboardData(unsigned int format);
                void* __stdcall SetClipboardData(unsigned int format, void* hMem);
            ]])
        end)
        -- A script reload may keep the LuaJIT FFI namespace alive. In that case
        -- declarations can already exist; continue and verify library loading.
        if not cdef_ok and not tostring(cdef_err):lower():find("redef", 1, true) then
            return false, "FFI declarations failed: " .. tostring(cdef_err)
        end
        SB.clipboard_cdef_ready = true
    end

    local kernel_ok, kernel_err, kernel = api.protect(function() return ffi_mod.load("kernel32") end)
    if not kernel_ok or not kernel then return false, "kernel32 load failed: " .. tostring(kernel_err) end
    local user_ok, user_err, user = api.protect(function() return ffi_mod.load("user32") end)
    if not user_ok or not user then return false, "user32 load failed: " .. tostring(user_err) end

    SB.clipboard_ffi = ffi_mod
    SB.clipboard_kernel32 = kernel
    SB.clipboard_user32 = user
    return true
end

SB.clipboard_set = function(text)
    if type(text) ~= "string" or text == "" then return false, "empty clipboard payload" end
    if #text > 1048576 then return false, "clipboard payload is too large" end
    -- Config payloads are Base64 and must be ASCII. Reject unexpected bytes.
    for i = 1, #text do
        if text:byte(i) > 127 then return false, "payload is not ASCII Base64" end
    end

    local initialized, init_error = SB.clipboard_init()
    if not initialized then return false, init_error end

    local ffi_mod = SB.clipboard_ffi
    local kernel = SB.clipboard_kernel32
    local user = SB.clipboard_user32
    local protected, protect_error, copied, reason = api.protect(function()
        if user.OpenClipboard(nil) == 0 then return false, "OpenClipboard failed" end

        if user.EmptyClipboard() == 0 then
            user.CloseClipboard()
            return false, "EmptyClipboard failed"
        end

        -- GMEM_MOVEABLE = 0x0002; ownership passes to Windows on success.
        local memory = kernel.GlobalAlloc(0x0002, (#text + 1) * 2)
        if memory == nil then
            user.CloseClipboard()
            return false, "GlobalAlloc failed"
        end

        local ptr = kernel.GlobalLock(memory)
        if ptr == nil then
            kernel.GlobalFree(memory)
            user.CloseClipboard()
            return false, "GlobalLock failed"
        end

        local wide = ffi_mod.cast("unsigned short*", ptr)
        for i = 1, #text do wide[i - 1] = text:byte(i) end
        wide[#text] = 0
        kernel.GlobalUnlock(memory)

        -- CF_UNICODETEXT = 13
        local transferred = user.SetClipboardData(13, memory)
        if transferred == nil then
            kernel.GlobalFree(memory)
            user.CloseClipboard()
            return false, "SetClipboardData(CF_UNICODETEXT) failed"
        end

        user.CloseClipboard()
        return true, "CF_UNICODETEXT"
    end)

    if not protected then return false, "Clipboard write raised an error: " .. tostring(protect_error) end
    if copied ~= true then return false, tostring(reason or "Windows rejected clipboard data") end
    return true, reason or "Windows clipboard"
end

SB.clipboard_get = function()
    local initialized, init_error = SB.clipboard_init()
    if not initialized then return nil, init_error end

    local ffi_mod = SB.clipboard_ffi
    local kernel = SB.clipboard_kernel32
    local user = SB.clipboard_user32
    local protected, protect_error, payload, reason = api.protect(function()
        if user.OpenClipboard(nil) == 0 then return nil, "OpenClipboard failed" end

        -- CF_UNICODETEXT = 13
        if user.IsClipboardFormatAvailable(13) == 0 then
            user.CloseClipboard()
            return nil, "clipboard does not contain Unicode text"
        end

        local memory = user.GetClipboardData(13)
        if memory == nil then
            user.CloseClipboard()
            return nil, "GetClipboardData failed"
        end

        local byte_count = tonumber(kernel.GlobalSize(memory)) or 0
        if byte_count < 2 or byte_count > 2097152 then
            user.CloseClipboard()
            return nil, "clipboard text size is invalid"
        end

        local ptr = kernel.GlobalLock(memory)
        if ptr == nil then
            user.CloseClipboard()
            return nil, "GlobalLock clipboard data failed"
        end

        local wide = ffi_mod.cast("unsigned short*", ptr)
        local units = math.floor(byte_count / 2)
        local out = {}
        local failure = nil
        local ended = false
        for i = 0, units - 1 do
            local code = tonumber(wide[i])
            if code == 0 then ended = true; break end
            if code == 0xFEFF and i == 0 then
                -- Ignore an optional UTF-16 BOM from external text editors.
            elseif code > 127 then
                failure = "clipboard data is not ASCII Base64 text"
                break
            else
                out[#out + 1] = string.char(code)
            end
        end
        kernel.GlobalUnlock(memory)
        user.CloseClipboard()

        if failure then return nil, failure end
        if not ended then return nil, "clipboard text has no terminator or exceeds the size limit" end
        return table.concat(out), "CF_UNICODETEXT"
    end)

    if not protected then return nil, "Clipboard read raised an error: " .. tostring(protect_error) end
    if type(payload) ~= "string" then return nil, tostring(reason or "clipboard is empty") end
    return payload
end


-- Each split script exports/imports only the keys belonging to its own feature set.
local EUPHORIA_CONFIG_SCOPE = "dlc"
local function EUPHORIA_CONFIG_OWNS_KEY(key)
    if type(key) ~= "string" then return false end
    if key:sub(1, 7) == "config_" or key:sub(1, 3) == "kb_"
        or key:sub(1, 8) == "aa_slot_" or key:find("__native_", 1, true)
        or key == "combo_primary_v3" or key == "combo_secondary_v3"
        or key:sub(1, 9) == "ab_multi_" then return false end
    if EUPHORIA_CONFIG_SCOPE == "main" then
        return key:sub(1, 3) == "aa_" or key:sub(1, 5) == "osaa_"
            or key == "euphoria_enabled"
            or key:sub(1, 3) == "aw_" or key:sub(1, 5) == "halo_"
            or key:sub(1, 3) == "nc_" or key:sub(1, 3) == "cs_"
            or key:sub(1, 3) == "tt_" or key == "menu_background_enabled"
            or key:sub(1, 5) == "blur_" or key:sub(1, 10) == "particles_"
    else
        return key:sub(1, 3) == "bt_" or key:sub(1, 3) == "ch_"
            or key:sub(1, 3) == "tr_" or key:sub(1, 3) == "ea_"
            or key:sub(1, 7) == "dt_ind_" or key:sub(1, 3) == "wm_"
            or key:sub(1, 3) == "cb_" or key:sub(1, 6) == "combo_"
            or key:sub(1, 6) == "multi_" or key:sub(1, 8) == "autobuy_"
            or key:sub(1, 10) == "buy_delay_"
    end
end

-- Current configuration format only: euphoria:3 with keyed settings.

SB.config_key_list = function()
    local keys = {}
    for key in pairs(state) do
        if EUPHORIA_CONFIG_OWNS_KEY(key) and type(key) == "string" and key:sub(1, 7) ~= "config_"
            and key:sub(1, 3) ~= "kb_" and key:sub(1, 8) ~= "aa_slot_"
            and not key:find("__native_", 1, true)
            and key ~= "combo_primary_v3" and key ~= "combo_secondary_v3"
            and key:sub(1, 9) ~= "ab_multi_" then
            keys[#keys + 1] = key
        end
    end
    table.sort(keys)
    return keys
end

SB.config_schema = function(keys)
    -- Stable checksum of sorted field names; this prevents applying values to
    -- the wrong setting order after a future script schema change.
    local hash = 5381
    for _, key in ipairs(keys) do
        local item = key .. "\0"
        for i = 1, #item do
            hash = (hash * 33 + item:byte(i)) % 2147483647
        end
    end
    return tostring(hash)
end

SB.config_snapshot = function()
    local keys = SB.config_key_list()
    local values = {}
    for i, key in ipairs(keys) do
        values[i] = NATIVE_API.copy_value(state[key])
    end
    return values, SB.config_schema(keys)
end

SB.config_prefix = "euphoria.dlc:"
SB.config_export = function()
    local keys = SB.config_key_list()
    local settings = {}
    for _, key in ipairs(keys) do
        settings[key] = NATIVE_API.copy_value(state[key])
    end
    local envelope = {format="euphoria.dlc", version=3, schema=SB.config_schema(keys), settings=settings}
    return SB.config_prefix .. SB.base64_encode(SB.json_encode(envelope))
end
SB.config_import = function(encoded)
    -- Strict scope check happens before Base64 decoding or any setting mutation.
    if type(encoded) ~= "string" or encoded:sub(1, #SB.config_prefix) ~= SB.config_prefix then
        error("wrong configuration prefix; expected " .. SB.config_prefix)
    end
    local encoded_json = encoded:sub(#SB.config_prefix + 1)
    if encoded_json == "" then error("clipboard config payload is empty") end
    local decoded = SB.base64_decode(encoded_json)
    if type(decoded) ~= "string" or decoded == "" then error("clipboard config is invalid Base64") end

    local count = 0
    local autobuy_multi_schema_seen = false

    local function apply_setting(key, value)
        if not EUPHORIA_CONFIG_OWNS_KEY(key) then return end
        if type(key) == "string" and key:sub(1, 8) == "aa_slot_" then
            local profiles = {"aa_stand", "aa_crouch", "aa_move", "aa_air"}
            local index = math.max(1, math.min(4, math.floor(tonumber(state.aa_active_profile) or 1)))
            local target_key = profiles[index] .. "_" .. key:sub(9)
            if state[target_key] ~= nil and type(value) == type(state[target_key]) then
                state[target_key] = NATIVE_API.copy_value(value)
                count = count + 1
            end
            return
        end
        if key == "osaa_options" and type(value) == "table" then
            local selected = 1
            for i = 1, 3 do if value[i] == true then selected = i; break end end
            state.osaa_editor_component = selected
            count = count + 1
            return
        end
        if key == "multi_utility" and type(value) == "table" then
            local out = {}
            for i = 1, 4 do out[i] = value[i] == true end
            value = out
        end
        if type(key) == "string" and state[key] ~= nil and type(value) == type(state[key])
            and key:sub(1, 7) ~= "config_" and key:sub(1, 3) ~= "kb_" then
            state[key] = NATIVE_API.copy_value(value)
            count = count + 1
            if key == "autobuy_multi_schema" then autobuy_multi_schema_seen = true end
        end
    end

    local payload = SB.json_decode(decoded)
    if type(payload) ~= "table" or payload.format ~= "euphoria.dlc"
        or payload.version ~= 3 or type(payload.settings) ~= "table" then
        error("unsupported euphoria.dlc config format/version")
    end

    for key, value in pairs(payload.settings) do
        apply_setting(key, value)
    end

    -- Convert older Random Flick arrays if their independent checkbox state is absent.
    for _, profile in ipairs({"aa_stand", "aa_crouch", "aa_move", "aa_air"}) do
        if state[profile .. "_flick_flags_migrated"] ~= true then
            local legacy = state[profile .. "_flick_axes"] or {false, false}
            state[profile .. "_flick_yaw_enabled"] = legacy[1] == true
            state[profile .. "_flick_pitch_enabled"] = legacy[2] == true
            state[profile .. "_flick_flags_migrated"] = true
        end
    end

    -- Preserve old None-offset migration while trimming the removed Decoy item.
    if not autobuy_multi_schema_seen then
        local old_utility = type(state.multi_utility) == "table" and state.multi_utility or {}
        local old_another = type(state.multi_another) == "table" and state.multi_another or {}
        state.multi_utility = {old_utility[2] == true, old_utility[3] == true, old_utility[4] == true, old_utility[5] == true}
        state.multi_another = {old_another[2] == true, old_another[3] == true}
    end
    state.multi_utility = {state.multi_utility[1] == true, state.multi_utility[2] == true, state.multi_utility[3] == true, state.multi_utility[4] == true}
    state.autobuy_multi_schema = 2

    if (tonumber(state.combo_primary_schema) or 0) < 3 then
        state.combo_primary = math.max(1, math.min(7, math.floor(tonumber(state.combo_primary) or 1))) + 1
        state.combo_secondary = math.max(1, math.min(2, math.floor(tonumber(state.combo_secondary) or 1))) + 1
        state.combo_primary_schema = 3
    end
    -- Versioned Autobuy combos are runtime/native IDs, not exported state keys.
    -- Rebuild them from the canonical values after importing/migrating the config.
    state.combo_primary_v3 = math.max(1, math.min(8, math.floor(tonumber(state.combo_primary) or 1)))
    state.combo_secondary_v3 = math.max(1, math.min(3, math.floor(tonumber(state.combo_secondary) or 1)))

    -- Keep reserved Autobuy checkboxes synchronized with their exported arrays.
    for i = 1, 4 do
        state["ab_multi_v2_multi_utility_" .. tostring(i)] = state.multi_utility[i] == true
    end
    for i = 1, 2 do
        state["ab_multi_v2_multi_another_" .. tostring(i)] = state.multi_another[i] == true
    end

    -- Native multiselects are represented by a picker combo and a Selected
    -- checkbox. Reconcile their transient helper state from the imported arrays.
    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        local suffix = "__native_picker"
        if type(key) == "string" and key:sub(-#suffix) == suffix then
            local base = key:sub(1, #key - #suffix)
            local values = state[base]
            if type(values) == "table" then
                local options_count = #(ctrl.options or {})
                local selected_index = 1
                for i = 1, math.max(options_count, #values) do
                    if values[i] == true then selected_index = i; break end
                end
                if options_count > 0 then
                    selected_index = math.max(1, math.min(options_count, selected_index))
                end
                local picker_index = math.floor(tonumber(state[key]) or selected_index)
                if options_count > 0 then picker_index = math.max(1, math.min(options_count, picker_index)) end
                local toggle_key = base .. "__native_toggle"
                state[key] = picker_index
                state[toggle_key] = values[picker_index] == true
                NATIVE_API.ui.multi_picker_indices[base] = picker_index
                NATIVE_API.ui.multi_toggle_values[base] = state[toggle_key]
            end
        end
    end

    SB.config_blob_loaded = true
    -- The imported profile payload is canonical; refresh the shared AA editor slots on next scan.
    NATIVE_API.ui.aa_loaded_profile = nil

    -- Import runs after the frame's regular native pull/push pass. Update every
    -- attached widget now; hidden controls stay attached and receive the same state.
    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        if ctrl and ctrl.kind ~= "button" and ctrl.attached_target and state[key] ~= nil then
            local push_ok, push_error, push_result = api.protect(function()
                return ui.set(ctrl.id, NATIVE_API.to_native_value(ctrl.kind, state[key]))
            end)
            if push_ok and push_result ~= false then
                NATIVE_API.ui.snapshots[key] = NATIVE_API.copy_value(state[key])
            end
        end
    end
    return count
end
-- Clipboard-only Home actions. Each script accepts and exports only its own prefix.
SB.log = function(level, message)
    local line = (EUPHORIA_CONFIG_SCOPE == "dlc" and "[Euphoria DLC] " or "[Euphoria] ") .. tostring(message)
    if level == "error" and client and type(client.log_level) == "function" then
        api.protect(function() client.log_level("error", line) end)
    elseif client and type(client.log) == "function" then
        api.protect(function() client.log(line) end)
    end
end

SB.begin_import = function()
    local read_ok, read_err, encoded = api.protect(function() return SB.clipboard_get() end)
    if not read_ok or type(encoded) ~= "string" or encoded == "" then
        SB.log("error", "Clipboard read failed: " .. tostring(read_err or "clipboard is empty"))
        return
    end
    -- Deliberately reject another script's config before attempting Base64 decode.
    if encoded:sub(1, #SB.config_prefix) ~= SB.config_prefix then
        SB.log("error", "Wrong config type. Expected prefix: " .. SB.config_prefix)
        return
    end
    local apply_ok, apply_err, count = api.protect(function() return SB.config_import(encoded) end)
    if not apply_ok then
        SB.log("error", "Import failed: " .. tostring(apply_err))
        return
    end
    SB.log("ok", "Imported " .. tostring(count or 0) .. " settings from clipboard.")
end

SB.begin_export = function()
    local build_ok, build_err, encoded, count = api.protect(function()
        local data = SB.config_export()
        return data, #SB.config_key_list()
    end)
    if not build_ok or type(encoded) ~= "string" then
        SB.log("error", "Config serialization failed: " .. tostring(build_err))
        return
    end
    local copy_ok, copy_err, copied, reason = api.protect(function() return SB.clipboard_set(encoded) end)
    if copy_ok and copied == true then
        SB.log("ok", "Exported " .. tostring(count or 0) .. " settings. Prefix: " .. SB.config_prefix)
    else
        SB.log("error", "Clipboard export failed: " .. tostring(copy_err or reason))
    end
end

NATIVE_API.reserve_aa_profile_children = function(profile)
    if NATIVE_API.ui.aa_children_reserved then return end
    local function reserve(kind, suffix, label, default, min_or_options, maximum)
        NATIVE_API.ensure_control(kind, "aa_slot_" .. suffix, label, default,
            min_or_options, maximum, nil, true)
    end

    -- Conditional controls are pre-created in their semantic order, attached
    -- once, and kept hidden until the corresponding parent / mode is enabled.
    reserve("slider", "yaw_custom", "Yaw angle", state[profile .. "_yaw_custom"] or 0, -180, 180)
    reserve("slider", "pitch_custom", "Pitch angle", state[profile .. "_pitch_custom"] or 0, -89, 89)
    reserve("combo", "aa_types", "AA type", state[profile .. "_aa_types"] or 1, {"Spin", "Jitter"})
    reserve("combo", "spin_dir", "Around", state[profile .. "_spin_dir"] or 1, {"Left", "Right"})
    reserve("slider", "spin_speed", "Speed", state[profile .. "_spin_speed"] or 30, 0, 180)
    reserve("combo", "jitter_mode", "Mode", state[profile .. "_jitter_mode"] or 1,
        {"Center", "Offset", "Random", "Three Way"})
    reserve("slider", "jitter_degree", "Degree", state[profile .. "_jitter_degree"] or 30, 1, 90)
    reserve("slider", "jitter_speed", "Speed", state[profile .. "_jitter_speed"] or 0.1, 0.05, 1.0)
    reserve("checkbox", "flick_yaw_enabled", "Flick Yaw", state[profile .. "_flick_yaw_enabled"] == true)
    reserve("slider", "flick_yaw_delay", "Yaw Flick Delay", state[profile .. "_flick_yaw_delay"] or 1.0, 0.5, 10.0)
    reserve("checkbox", "flick_pitch_enabled", "Flick Pitch", state[profile .. "_flick_pitch_enabled"] == true)
    reserve("slider", "flick_pitch_delay", "Pitch Flick Delay", state[profile .. "_flick_pitch_delay"] or 1.0, 0.5, 10.0)

    NATIVE_API.ui.aa_children_reserved = true
end

NATIVE_API.panel_callbacks = {
    namechanger = function(m,x,y,w,dt) NATIVE_API.panels.namechanger(m,x,y,w,dt,false) end,
    awall = function(m,x,y,w,dt) NATIVE_API.panels.awall(m,x,y,w,dt) end,
    rage_aimbot = function(m,x,y,w,dt)
        local defensive_bottom = NATIVE_API.panels.defensive_aa(m, x, y, w, dt, false)
        NATIVE_API.panels.on_shot_aa(m, x, defensive_bottom, w, dt, false)
    end,
    aa_profiles = function(m,x,y,w,dt)
        -- Compatibility route: use the same shared profile editor as the hub.
        NATIVE_API.hub_draw_aa_profiles(m, x, y, w, dt)
    end,
    crosshair = function(m,x,y,w,dt) NATIVE_API.panels.crosshair(m,x,y,w,dt,false) end,
    dt_ind = function(m,x,y,w,dt) NATIVE_API.panels.dt_ind(m,x,y,w,dt,false) end,
    backtrack = function(m,x,y,w,dt) NATIVE_API.panels.backtrack(m,x,y,w,dt,false) end,
    arrows = function(m,x,y,w,dt) NATIVE_API.panels.enemy_arrows(m,x,y,w,dt,false) end,
    trail = function(m,x,y,w,dt) NATIVE_API.panels.trail(m,x,y,w,dt,false) end,
    halo = function(m,x,y,w,dt) NATIVE_API.panels.halo(m,x,y,w,dt,false) end,
    blur = function(m,x,y,w,dt) NATIVE_API.panels.blur(m,x,y,w,dt,false) end,
    watermark = function(m,x,y,w,dt) NATIVE_API.panels.watermark(m,x,y,w,dt,false) end,
    autobuy = function(m,x,y,w,dt) NATIVE_API.panels.autobuy(m,x,y,w,dt,false) end,
    messages = function(m,x,y,w,dt)
        NATIVE_API.panels.messages(m,x,y,w,dt,false)
    end,
}

-- Controls are attached only once. The current panel traversal decides which
-- already-attached controls are visible; hidden controls retain their native
-- values, binds and group position, so parent toggles never reorder the group.
NATIVE_API.sync_scanned_visibility = function()
    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        if ctrl and ctrl.attached_target then
            local visible = NATIVE_API.ui.seen[key] == true
            if NATIVE_API.ui.managed_controls[key]
                and NATIVE_API.ui.visible_controls[key] == false then
                visible = false
            end
            NATIVE_API.set_control_visible(ctrl, visible)
        end
    end
end

NATIVE_API.reserve_headwear_controls = function()
    if NATIVE_API.ui.headwear_controls_reserved or not NATIVE_API.ui.groups.halo then return end

    NATIVE_API.ui.current_group = "halo"
    local master_id = NATIVE_API.checkbox("halo_enabled", "Headwear", state.halo_enabled == true)
    local style_id = NATIVE_API.ensure_control("combo", "halo_style", "Type",
        state.halo_style or 1, {"Halo", "Holy"}, nil, nil, true)
    local size_id = NATIVE_API.ensure_control("slider", "halo_size", "Size",
        state.halo_size or 12, 3, 32, nil, true)
    local bloom_id = NATIVE_API.ensure_control("slider", "halo_bloom", "Bloom",
        state.halo_bloom or 5, 0, 10, nil, true)
    local color_id = NATIVE_API.ensure_control("color", "halo_color", "Headwear color",
        state.halo_color, nil, nil, nil, true)
    local rotation_id = NATIVE_API.ensure_control("slider", "halo_rotation", "Rotation speed (RPM)",
        state.halo_rotation or 1200, 0, 3600, nil, true)
    local height_id = NATIVE_API.ensure_control("slider", "halo_height", "Height above head",
        state.halo_height or 8, 0, 50, nil, true)
    NATIVE_API.ui.current_group = nil

    if master_id and style_id and size_id and bloom_id and color_id and rotation_id and height_id then
        NATIVE_API.ui.headwear_controls_reserved = true
    end
end

NATIVE_API.scan_native_controls = function(dt)
    if not NATIVE_API.ui.initialized then return end
    NATIVE_API.ui.seen = {}
    NATIVE_API.ui.button_callbacks = {}
    NATIVE_API.pull_native_values()
    NATIVE_API.mode = true
    local m = NATIVE_API.fake_mouse

    -- Reserve Headwear first: its conditional controls must exist before the
    -- script-wide 128-control limit can be consumed by other panels.
    NATIVE_API.reserve_headwear_controls()

    -- Register core controls before optional panels consume the native-control budget.
    local priority = {"config", "halo", "rage_aimbot", "aa_profiles", "awall", "namechanger", "autobuy", "messages", "crosshair", "dt_ind", "backtrack", "arrows", "trail", "watermark", "blur"}
    local ordered = {}
    for _, key in ipairs(priority) do
        for _, def in ipairs(NATIVE_API.group_defs) do
            if def.key == key then ordered[#ordered+1] = def; break end
        end
    end
    for _, def in ipairs(ordered) do
        local callback = NATIVE_API.panel_callbacks[def.key]
        if callback and NATIVE_API.ui.groups[def.key] then
            NATIVE_API.ui.current_group = def.key
            local ok, err = api.protect(function()
                callback(m, -100000, -100000, 520, dt)
            end)

        end
    end

    NATIVE_API.mode = false
    NATIVE_API.ui.current_group = nil
    NATIVE_API.push_native_values()

    -- Apply the current panel state. Controls not seen this scan
    -- (conditional children whose parent is disabled) are hidden here.
    NATIVE_API.sync_scanned_visibility()

    -- Native buttons are edge-triggered by ui.get(); process each click once.
    for key, callback in pairs(NATIVE_API.ui.button_callbacks) do
        local ctrl = NATIVE_API.ui.controls[key]
        if ctrl and ctrl.kind == "button" then
            local pressed = ui.get(ctrl.id)
            if pressed == true then
                local ok, err = api.protect(callback)
            end
        end
    end

end

-- Compatibility wrappers for the original panel declarations. Coordinates are
-- deliberately ignored: native RazeClub controls own their layout.
NATIVE_API.panels.defensive_aa = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    cy = SB.draw_checkbox(m, x, cy, "Defensive anti-aim", "osaa_enemy_enabled", dt)

    -- Pre-create conditional children immediately after the Defensive master and
    -- before the On-shot panel registers its master control. They stay hidden
    -- while Defensive AA is off, then SB.draw_* reveals them in place.
    NATIVE_API.ensure_control("slider", "osaa_enemy_offset", "Yaw Offset", state.osaa_enemy_offset or 0,
        -89, 89, nil, true)
    NATIVE_API.ensure_control("combo", "osaa_enemy_pitch", "Pitch", state.osaa_enemy_pitch or 1,
        {"Off", "Camera", "Up", "Down", "Custom"}, nil, nil, true)
    NATIVE_API.ensure_control("slider", "osaa_enemy_pitch_custom", "Pitch angle", state.osaa_enemy_pitch_custom or 0,
        -89, 89, nil, true)

    if state.osaa_enemy_enabled then
        cy = cy + 2
        cy = SB.draw_slider(m, ix, cy, "Yaw Offset", "osaa_enemy_offset", -89, 89, dt,
            function(v)
                local rounded = math.floor(v + 0.5)
                if rounded == 0 then return "0" end
                return string.format("%+d", rounded)
            end, iw)
        cy = SB.draw_combo(m, ix, cy, "Pitch", "osaa_enemy_pitch",
            {"Off", "Camera", "Up", "Down", "Custom"}, jc, iw)
        if state.osaa_enemy_pitch == 5 then
            cy = SB.draw_slider(m, ix, cy, "Pitch angle", "osaa_enemy_pitch_custom", -89, 89, dt,
                function(v) return string.format("%d", math.floor(v + 0.5)) end, iw)
        end
    else
        render.text(ix, cy + 1, "Configure Defensive anti-aim triggered by enemy shots", {145, 145, 145, 255})
        cy = cy + 24
    end
    return cy + 8
end

NATIVE_API.panels.halo = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16

    cy = SB.draw_checkbox(m, x, cy, "Headwear", "halo_enabled", dt)
    -- Reserve the whole child block in its final order. Rotation is conditional
    -- on Type, but must stay before Height when the user switches back to Halo.
    NATIVE_API.ensure_control("combo", "halo_style", "Type", state.halo_style or 1,
        {"Halo", "Holy"}, nil, nil, true)
    NATIVE_API.ensure_control("slider", "halo_size", "Size", state.halo_size or 12,
        3, 32, nil, true)
    NATIVE_API.ensure_control("slider", "halo_bloom", "Bloom", state.halo_bloom or 5,
        0, 10, nil, true)
    NATIVE_API.ensure_control("color", "halo_color", "Headwear color", state.halo_color,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("slider", "halo_rotation", "Rotation speed (RPM)", state.halo_rotation or 1200,
        0, 3600, nil, true)
    NATIVE_API.ensure_control("slider", "halo_height", "Height above head", state.halo_height or 8,
        0, 50, nil, true)
    if not state.halo_enabled then
        picker_positions.halo_color = nil
        return cy
    end

    cy = SB.draw_combo(m, ix, cy, "Type", "halo_style",
        {"Halo", "Holy"}, jc, iw)
    local style = math.floor(halo_clamp(state.halo_style, 1, 2))

    cy = SB.draw_slider(m, ix, cy, "Size", "halo_size", 3, 32, dt,
        function(v) return string.format("%.1f", v) end, iw)
    cy = SB.draw_slider(m, ix, cy, "Bloom", "halo_bloom", 0, 10, dt,
        function(v) return string.format("%.0f", v) end, iw)
    render.text(ix, cy, "Headwear color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "halo_color")
    picker_positions.halo_color = {x = btn_x, y = cy + 12}
    cy = cy + 22

    if style == 1 then
        cy = SB.draw_slider(m, ix, cy, "Rotation speed (RPM)", "halo_rotation", 0, 3600, dt,
            function(v) return string.format("%.0f RPM", v) end, iw)
    end

    cy = SB.draw_slider(m, ix, cy, "Height above head", "halo_height", 0, 50, dt,
        function(v) return string.format("%.0f", v) end, iw)
    return cy
end

-- CONTENT FUNCTIONS

-- Bridge original panel declarations to native RazeClub controls.
SB.draw_checkbox = function(m, x, y, label, key, dt, disabled)
    local control_key = NATIVE_API.resolve_profile_key(key)
    NATIVE_API.checkbox(control_key, label, state[key] == true)
    if control_key ~= key then state[key] = NATIVE_API.copy_value(state[control_key]) end
    return (tonumber(y) or 0) + 28
end

SB.draw_slider = function(m, x, y, label, key, minimum, maximum, dt, formatter, width)
    local control_key = NATIVE_API.resolve_profile_key(key)
    NATIVE_API.ensure_control("slider", control_key, label, state[key], minimum, maximum)
    if control_key ~= key then state[key] = NATIVE_API.copy_value(state[control_key]) end
    return (tonumber(y) or 0) + 34
end

SB.draw_combo = function(m, x, y, label, key, items, jc, width, disabled)
    local control_key = NATIVE_API.resolve_profile_key(key)
    NATIVE_API.ensure_control("combo", control_key, label, state[key] or 1, items)
    if control_key ~= key then state[key] = NATIVE_API.copy_value(state[control_key]) end
    return (tonumber(y) or 0) + 36
end

SB.draw_multicombo = function(m, x, y, label, key, items, jc, exclusive_index, width)
    local control_key = NATIVE_API.resolve_profile_key(key)
    NATIVE_API.multicombo(control_key, label, items, exclusive_index)
    if control_key ~= key then state[key] = NATIVE_API.copy_value(state[control_key]) end
    return (tonumber(y) or 0) + 36
end

SB.draw_text_input = function(m, x, y, label, key, width, dt)
    local control_key = NATIVE_API.resolve_profile_key(key)
    NATIVE_API.ensure_control("text", control_key, label, state[key] or "")
    if control_key ~= key then state[key] = NATIVE_API.copy_value(state[control_key]) end
    return (tonumber(y) or 0) + 36
end

SB.draw_color_button = function(m, x, y, w, h, key)
    local control_key = NATIVE_API.resolve_profile_key(key)
    NATIVE_API.ensure_control("color", control_key, NATIVE_API.color_labels[key] or key, state[key])
    if control_key ~= key then state[key] = NATIVE_API.copy_value(state[control_key]) end
end

-- AutoBuy multi-select uses one independent native checkbox per option.
-- There is deliberately no synthetic "None" option: an empty selection is
-- represented by all checkboxes being off, and any number may be enabled.
SB.draw_autobuy_checkbox_list = function(x, y, key, items)
    local values = type(state[key]) == "table" and state[key] or {}
    state[key] = values
    local cy = tonumber(y) or 0

    for i, item in ipairs(items) do
        local control_key = "ab_multi_v2_" .. key .. "_" .. tostring(i)
        local fallback = values[i] == true
        if state[control_key] == nil then state[control_key] = fallback end
        NATIVE_API.checkbox(control_key, tostring(item), fallback)
        values[i] = state[control_key] == true
        cy = cy + 28
    end

    -- Discard stale array tail values left by old versions that had a None slot.
    for i = #items + 1, #values do values[i] = nil end
    state[key] = values
    return cy + 4
end

-- AutoBuy
NATIVE_API.panels.autobuy = function(m, x, y, cw, dt, jc)
    local cy = y
    -- The master switch is the only visible control while Autobuy is disabled.
    cy = SB.draw_checkbox(m, x, cy, "Autobuy", "cb_autobuy", dt)

    -- Reserve the complete child tree once, in visual order. Later toggling
    -- Weapons / Utility / Another only changes visibility; it never appends
    -- controls after the rest of the Autobuy section.
    NATIVE_API.ensure_control("checkbox", "cb_weapons", "Weapons", state.cb_weapons == true,
        nil, nil, nil, true)
    local primary_key = "combo_primary_v3"
    if state[primary_key] == nil then state[primary_key] = state.combo_primary or 4 end
    NATIVE_API.ensure_control("combo", primary_key, "Primary weapon", state[primary_key],
        {"None", "G3SG1 / SCAR-20", "AWP", "SSG 08", "AK-47", "M4A1-S", "M4A1", "Negev"}, nil, nil, true)
    local secondary_key = "combo_secondary_v3"
    if state[secondary_key] == nil then state[secondary_key] = state.combo_secondary or 2 end
    NATIVE_API.ensure_control("combo", secondary_key, "Secondary", state[secondary_key],
        {"None", "R8 Revolver", "Desert Eagle"}, nil, nil, true)
    NATIVE_API.ensure_control("combo", "combo_armor", "Armor", state.combo_armor or 1,
        {"None", "Armor", "Armor, Helmet"}, nil, nil, true)

    NATIVE_API.ensure_control("checkbox", "cb_utility", "Utility", state.cb_utility == true,
        nil, nil, nil, true)
    local utility_items = {"Molotov / Incendiary", "HE Grenade", "Smoke Grenade", "Flashbang"}
    for i, item in ipairs(utility_items) do
        local item_key = "ab_multi_v2_multi_utility_" .. tostring(i)
        local values = type(state.multi_utility) == "table" and state.multi_utility or {}
        if state[item_key] == nil then state[item_key] = values[i] == true end
        NATIVE_API.ensure_control("checkbox", item_key, tostring(item), state[item_key] == true,
            nil, nil, nil, true)
    end

    if state.cb_another == nil then
        state.cb_another = state.cb_utility == true
    end
    NATIVE_API.ensure_control("checkbox", "cb_another", "Another", state.cb_another == true,
        nil, nil, nil, true)
    local another_items = {"Zeus x27", "Defuse Kit"}
    for i, item in ipairs(another_items) do
        local item_key = "ab_multi_v2_multi_another_" .. tostring(i)
        local values = type(state.multi_another) == "table" and state.multi_another or {}
        if state[item_key] == nil then state[item_key] = values[i] == true end
        NATIVE_API.ensure_control("checkbox", item_key, tostring(item), state[item_key] == true,
            nil, nil, nil, true)
    end

    NATIVE_API.ensure_control("checkbox", "buy_delay_enabled", "Autobuy Delay",
        state.buy_delay_enabled == true, nil, nil, nil, true)
    NATIVE_API.ensure_control("slider", "buy_delay_value", "Delay", state.buy_delay_value or 0.5,
        0.05, 5.0, nil, true)

    if state.cb_autobuy ~= true then
        return cy
    end

    local ix, iw = x + 20, cw - 20
    cy = SB.draw_checkbox(m, x, cy, "Weapons", "cb_weapons", dt)

    if state.cb_weapons then
        -- Use versioned native IDs so old combo indices are not misread after
        -- inserting the new None option at the top of each list.
        local primary_key = "combo_primary_v3"
        if state[primary_key] == nil then state[primary_key] = state.combo_primary or 4 end
        NATIVE_API.ensure_control("combo", primary_key, "Primary weapon", state[primary_key],
            {"None", "G3SG1 / SCAR-20", "AWP", "SSG 08", "AK-47", "M4A1-S", "M4A1", "Negev"})
        state.combo_primary = math.max(1, math.min(8, math.floor(tonumber(state[primary_key]) or 1)))
        cy = cy + 30

        local secondary_key = "combo_secondary_v3"
        if state[secondary_key] == nil then state[secondary_key] = state.combo_secondary or 2 end
        NATIVE_API.ensure_control("combo", secondary_key, "Secondary", state[secondary_key],
            {"None", "R8 Revolver", "Desert Eagle"})
        state.combo_secondary = math.max(1, math.min(3, math.floor(tonumber(state[secondary_key]) or 1)))
        cy = cy + 30

        cy = SB.draw_combo(m, ix, cy, "Armor", "combo_armor",
            {"None", "Armor", "Armor, Helmet"}, jc, iw)
    end

    cy = cy + 6
    cy = SB.draw_checkbox(m, x, cy, "Utility", "cb_utility", dt)
    if state.cb_utility then
        cy = SB.draw_autobuy_checkbox_list(ix, cy, "multi_utility",
            {"Molotov / Incendiary", "HE Grenade", "Smoke Grenade", "Flashbang"})
    end

    cy = cy + 6
    -- Keep old setups intuitive: if Utility was enabled before this category
    -- existed, use that as the initial value for the new independent category.
    if state.cb_another == nil then
        state.cb_another = state.cb_utility == true
    end
    cy = SB.draw_checkbox(m, x, cy, "Another", "cb_another", dt)
    if state.cb_another then
        cy = SB.draw_autobuy_checkbox_list(ix, cy, "multi_another",
            {"Zeus x27", "Defuse Kit"})
    end

    cy = cy + 6
    cy = SB.draw_checkbox(m, x, cy, "Autobuy Delay", "buy_delay_enabled", dt)
    if state.buy_delay_enabled == true then
        cy = SB.draw_slider(m, ix, cy, "Delay", "buy_delay_value", 0.05, 5.0, dt,
            function(v) return string.format("%.2fs", v) end, iw)
    end
    return cy
end

NATIVE_API.panels.awall = function(m, x, y, cw, dt)
    local cy = y
    -- Master switch is the only visible control while AutoWall is disabled.
    cy = SB.draw_checkbox(m, x, cy, "Truth AutoWall", "aw_truth", dt)
    if not state.aw_truth then return cy end

    cy = SB.draw_checkbox(m, x, cy, "Visualize AutoWall", "aw_visual", dt)
    if not state.aw_visual then return cy end

    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16
    render.text(ix, cy, "Through color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "aw_col_through")
    picker_positions.aw_col_through = {x = btn_x, y = cy + 12}
    cy = cy + 22
    render.text(ix, cy, "Blocked color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "aw_col_blocked")
    picker_positions.aw_col_blocked = {x = btn_x, y = cy + 12}
    cy = cy + 22
    cy = SB.draw_slider(m, ix, cy, "Square Size", "aw_sq_size", 4, 40, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Smoothing", "aw_smooth", 0.1, 1.0, dt,
        function(v) return string.format("%.2f", v) end, iw)
    cy = SB.draw_slider(m, ix, cy, "Marker Hold", "aw_hold", 0.05, 2.0, dt,
        function(v) return string.format("%.2fs", v) end, iw)
    return cy
end

-- NameChanger
NATIVE_API.panels.namechanger = function(m, x, y, cw, dt, jc)
    local cy = y

    -- Status indicator
    if NC_STATUS ~= "ok" then
        local st_txt, st_col
        if NC_STATUS == "no_dll" then
            st_txt = "DLL not found  set nc_dll_override"
            st_col = {220, 120, 120, 255}
        elseif NC_STATUS == "dll_init_failed" then
            st_txt = "DLL init failed (arch / missing deps?)"
            st_col = {220, 120, 120, 255}
        elseif NC_STATUS == "no_ffi" then
            st_txt = "FFI unavailable in sandbox"
            st_col = {220, 120, 120, 255}
        else
            st_txt = "initializing..."
            st_col = {220, 200, 120, 255}
        end
        render.text(x, cy, st_txt, st_col)
        cy = cy + 22
    end

    cy = SB.draw_checkbox(m, x, cy, "Name Changer", "nc_on", dt)
    local ix, iw = x + 20, cw - 20

    -- Compute valid steal targets once (excludes self)
    local valid_names = SB.nc_get_valid_names()
    local has_players = (#valid_names > 0)

    -- Force Default when there's nobody to steal from
    if not has_players and state.nc_type ~= 1 then
        state.nc_type = 1
    end

    -- Stealer option is non-clickable when list is empty
    local type_m = has_players and m or DEAD_MOUSE
    cy = SB.draw_combo(type_m, ix, cy, "Type", "nc_type", {"Default", "Stealer"}, jc, iw, not has_players)

    -- Reserve every NameChanger Type child immediately after Type.
    -- ui.create() order is fixed at registration time; later attachment alone
    -- cannot move a control back above controls created earlier/later in the menu.
    NATIVE_API.ensure_control("combo", "nc_steal_mode", "Stealer Mode",
        state.nc_steal_mode or 1, {"Certain", "Several"}, nil, nil, true)
    if has_players then
        NATIVE_API.ensure_control("combo", "nc_steal_single", "Select Player",
            state.nc_steal_single or 1, valid_names, nil, nil, true)
        NATIVE_API.reserve_multicombo("nc_steal_multi", "Select Players", valid_names)
    end
    NATIVE_API.ensure_control("slider", "nc_steal_delay", "Swap delay",
        state.nc_steal_delay or 1.0, 0.1, 10.0, nil, true)
    NATIVE_API.ensure_control("text", "nc_name", "Custom Nick",
        state.nc_name or "", nil, nil, nil, true)

    if not has_players then
        -- render.text(ix, cy - 4, "No players to steal - wait for someone",
        --    {160, 160, 160, 255})
        -- cy = cy + 12
    end

    if state.nc_type == 2 then
        cy = SB.draw_combo(m, ix, cy, "Stealer Mode", "nc_steal_mode", {"Certain", "Several"}, jc, iw)

        if not has_players then
            render.text(ix, cy, "No valid players found", {150,150,150,255})
            cy = cy + 22
        else
            -- Clamp index if player count shrunk since last selection
            if state.nc_steal_mode == 1 then
                if (state.nc_steal_single or 1) > #valid_names then
                    state.nc_steal_single = 1
                end
                if state.nc_steal_single < 1 then state.nc_steal_single = 1 end
                cy = SB.draw_combo(m, ix, cy, "Select Player", "nc_steal_single", valid_names, jc, iw)
            elseif state.nc_steal_mode == 2 then
                -- Re-densify multi array to current list length
                local old = state.nc_steal_multi or {}
                local dense = {}
                for i = 1, #valid_names do
                    dense[i] = old[i] == true
                end
                state.nc_steal_multi = dense

                cy = SB.draw_multicombo(m, ix, cy, "Select Players", "nc_steal_multi", valid_names, jc, nil, iw)
                cy = SB.draw_slider(m, ix, cy, "Swap delay", "nc_steal_delay", 0.1, 10.0, dt,
                    function(v) return string.format("%.1fs", v) end, iw)
            end
        end
        cy = cy + 4
    else
        cy = SB.draw_text_input(m, ix, cy, "Custom Nick", "nc_name", iw, dt)
        cy = cy + 4
    end

    -- Clantag settings (always rendered, independent of name type)
    cy = SB.draw_checkbox(m, x, cy, "Clantag", "nc_tag_on", dt)
    cy = SB.draw_combo(m, ix, cy, "Clantag Source", "nc_tag_source",
        {"Script", "Certain", "Several", "Custom"}, jc, iw)

    local preset_names = {}
    for i = 1, #NC_TAG_PRESETS do
        preset_names[i] = NC_TAG_PRESETS[i].name
    end

    -- Reserve source-specific controls directly below Clantag Source.
    -- This prevents Certain/Several/Custom controls from being created at the end
    -- of the native group on the first frame that a source is selected.
    NATIVE_API.ensure_control("combo", "nc_tag_single", "Tag",
        state.nc_tag_single or 1, preset_names, nil, nil, true)
    NATIVE_API.reserve_multicombo("nc_tag_presets", "Tags", preset_names)
    for i = 1, #NC_TAG_PRESETS do
        local preset = NC_TAG_PRESETS[i]
        if preset.postfixes then
            local pfx_key = "nc_pfx_" .. tostring(i)
            if state[pfx_key] == nil then state[pfx_key] = 1 end
            NATIVE_API.ensure_control("combo", pfx_key, preset.name .. " postfix",
                state[pfx_key], preset.postfixes, nil, nil, true)
        end
    end
    NATIVE_API.ensure_control("slider", "nc_swap_delay", "Swap delay",
        state.nc_swap_delay or 1.0, 0.1, 10.0, nil, true)
    NATIVE_API.ensure_control("text", "nc_tag", "Clantag text",
        state.nc_tag or "", nil, nil, nil, true)

    if state.nc_tag_source == 2 then
        cy = SB.draw_combo(m, ix, cy, "Tag", "nc_tag_single",
            preset_names, jc, iw)
        local single_preset_index = math.floor(tonumber(state.nc_tag_single) or 1)
        local preset = NC_TAG_PRESETS[single_preset_index]
        if preset and preset.postfixes then
            local pfx_key = "nc_pfx_" .. tostring(single_preset_index)
            if state[pfx_key] == nil then state[pfx_key] = 1 end
            cy = SB.draw_combo(m, ix, cy, preset.name .. " postfix",
                pfx_key, preset.postfixes, jc, iw)
            state.nc_pfx_single = state[pfx_key] or 1
        end
    elseif state.nc_tag_source == 3 then
        cy = SB.draw_multicombo(m, ix, cy, "Tags", "nc_tag_presets",
            preset_names, jc, nil, iw)
        for i = 1, #NC_TAG_PRESETS do
            if state.nc_tag_presets and state.nc_tag_presets[i] then
                local preset = NC_TAG_PRESETS[i]
                if preset.postfixes then
                    local pfx_key = "nc_pfx_" .. i
                    if state[pfx_key] == nil then state[pfx_key] = 1 end
                    cy = SB.draw_combo(m, ix, cy, preset.name .. " postfix",
                        pfx_key, preset.postfixes, jc, iw)
                end
            end
        end
        cy = SB.draw_slider(m, ix, cy, "Swap delay", "nc_swap_delay", 0.1, 10.0, dt,
            function(v) return string.format("%.1fs", v) end, iw)
    elseif state.nc_tag_source == 4 then
        cy = SB.draw_text_input(m, ix, cy, "Clantag text", "nc_tag", iw, dt)
    end

    -- Tag Animation children are registered immediately after their parent,
    -- even while hidden. They are revealed in place when Tag Animation is enabled.
    cy = SB.draw_checkbox(m, x, cy, "Tag Animation", "nc_tag_anim_enabled", dt)
    -- Retro was removed because the game cannot reliably transmit Braille characters.
    -- Migrate an old saved Retro index to Typing and synchronize the native control.
    if tonumber(state.nc_tag_mode) == 5 then
        state.nc_tag_mode = 1
        local old_mode_ctrl = NATIVE_API.ui.controls["nc_tag_mode"]
        if old_mode_ctrl and old_mode_ctrl.id then
            api.protect(function() ui.set(old_mode_ctrl.id, 1) end)
        end
    end
    NATIVE_API.ensure_control("combo", "nc_tag_mode", "Animation Type",
        state.nc_tag_mode or 1, {"Typing", "Jitter", "Sliding", "Selector"}, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_cursor", "Typing Cursor",
        state.nc_cursor or 1, CURSOR_CHARS, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_selector_wrap", "Selector Wrapper",
        state.nc_selector_wrap or 1, {"[]", "{}", "||", "<>"}, nil, nil, true)
    NATIVE_API.ensure_control("slider", "nc_tag_spd", "Tag Speed",
        state.nc_tag_spd or 0.15, 0.05, 1.0, nil, true)

    if state.nc_tag_anim_enabled then
        cy = SB.draw_combo(m, ix, cy, "Animation Type", "nc_tag_mode",
            {"Typing", "Jitter", "Sliding", "Selector"}, jc, iw)
        if state.nc_tag_mode == 1 then
            cy = SB.draw_combo(m, ix, cy, "Typing Cursor", "nc_cursor", {"|", "/", "\\", "_"}, jc, iw)
        elseif state.nc_tag_mode == 4 then
            cy = SB.draw_combo(m, ix, cy, "Selector Wrapper", "nc_selector_wrap",
                {"[]", "{}", "||", "<>"}, jc, iw)
        end
        cy = SB.draw_slider(m, ix, cy, "Tag Speed", "nc_tag_spd", 0.05, 1.0, dt,
            function(v) return string.format("%.2fs", v) end, iw)
    end

    -- Wrapper controls are reserved after the animation block and before Tag Position.
    -- This also covers switching away from Selector after the menu was first opened.
    NATIVE_API.ensure_control("checkbox", "nc_tag_wrap_enabled", "Tag Wrapper",
        state.nc_tag_wrap_enabled == true, nil, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_tag_wrap", "Wrapper Style",
        state.nc_tag_wrap or 1, {"Square []", "Curly {}", "Angle <>", "Equals =="}, nil, nil, true)

    if state.nc_tag_anim_enabled and state.nc_tag_mode == 4 then
        -- Selector supplies its own framing; regular Tag Wrapper is unavailable.
    else
        cy = SB.draw_checkbox(m, x, cy, "Tag Wrapper", "nc_tag_wrap_enabled", dt)
        if state.nc_tag_wrap_enabled then
            cy = SB.draw_combo(m, ix, cy, "Wrapper Style", "nc_tag_wrap",
                {"Square []", "Curly {}", "Angle <>", "Equals =="}, jc, iw)
        end
    end
    cy = SB.draw_combo(m, ix, cy, "Tag Position", "nc_tag_pos",
        {"Before", "After"}, jc, iw)
    return cy
end

local AA_STATE_LABELS = {
    aa_stand  = "Anti-Aim  Standing",
    aa_crouch = "Anti-Aim  Crouch",
    aa_move   = "Anti-Aim  Move",
    aa_air    = "Anti-Aim  Air",
}

NATIVE_API.panels.aa_state = function(m, x, y, cw, dt, jc, sk)
    -- One physical/native widget set is shared by Standing, Crouch, Move and Air.
    -- Profile-specific data remains stored under aa_stand_*, aa_crouch_*, etc.
    local cy = y
    local ix, iw = x + 20, cw - 20
    local function k(suffix) return "aa_slot_" .. suffix end
    local function reserve(kind, suffix, label, fallback, arg1, arg2)
        NATIVE_API.ensure_control(kind, k(suffix), label, fallback, arg1, arg2, nil, true)
    end

    cy = SB.draw_checkbox(m, x, cy, AA_STATE_LABELS[sk] or "Anti-Aim", k("enabled"), dt)
    cy = SB.draw_checkbox(m, x, cy, "At target", k("at_target"), dt)
    cy = SB.draw_combo(m, ix, cy, "Yaw", k("yaw"),
        {"Off", "Left", "Right", "Back", "Custom"}, jc, iw)
    reserve("slider", "yaw_custom", "Yaw angle", 0, -180, 180)
    if state[k("yaw")] == 5 then
        cy = SB.draw_slider(m, ix, cy, "Yaw angle", k("yaw_custom"), -180, 180, dt,
            function(v) return string.format("%d", math.floor(v)) end, iw)
    end

    cy = SB.draw_combo(m, ix, cy, "Pitch", k("pitch"),
        {"Off", "Camera", "Up", "Down", "Custom"}, jc, iw)
    reserve("slider", "pitch_custom", "Pitch angle", 0, -89, 89)
    if state[k("pitch")] == 5 then
        cy = SB.draw_slider(m, ix, cy, "Pitch angle", k("pitch_custom"), -89, 89, dt,
            function(v) return string.format("%d", math.floor(v)) end, iw)
    end

    -- Air-only settings are still created once as hidden slots while editing
    -- other profiles; selecting Air reveals the very same controls.
    reserve("checkbox", "only_space", "Only Space on hold", false)
    reserve("slider", "space_threshold", "Space Threshold", 0.5, 0.05, 1.0)
    reserve("checkbox", "duck", "Air-Duck", false)
    if sk == "aa_air" then
        cy = cy + 4
        cy = SB.draw_checkbox(m, x, cy, "Only Space on hold", k("only_space"), dt)
        cy = SB.draw_slider(m, ix, cy, "Space Threshold", k("space_threshold"), 0.05, 1.0, dt,
            function(v) return string.format("%.2fs", v) end, iw)
        cy = cy + 4
        cy = SB.draw_checkbox(m, x, cy, "Air-Duck", k("duck"), dt)
    end

    cy = cy + 6
    cy = SB.draw_checkbox(m, x, cy, "Additional AA", k("extra_yaw_enabled"), dt)
    reserve("combo", "aa_types", "AA type", 1, {"Spin", "Jitter"})
    reserve("combo", "spin_dir", "Around", 1, {"Left", "Right"})
    reserve("slider", "spin_speed", "Speed", 30, 0, 180)
    reserve("combo", "jitter_mode", "Mode", 1, {"Center", "Offset", "Random", "Three Way"})
    reserve("slider", "jitter_degree", "Degree", 30, 1, 90)
    reserve("slider", "jitter_speed", "Speed", 0.1, 0.05, 1.0)

    if state[k("extra_yaw_enabled")] == true then
        cy = SB.draw_combo(m, ix, cy, "AA type", k("aa_types"), {"Spin", "Jitter"}, jc, iw)
        local aa_type = tonumber(state[k("aa_types")]) or 1
        if aa_type == 1 then
            cy = SB.draw_combo(m, ix, cy, "Around", k("spin_dir"), {"Left", "Right"}, jc, iw)
            cy = SB.draw_slider(m, ix, cy, "Speed", k("spin_speed"), 0, 180, dt, nil, iw)
        elseif aa_type == 2 then
            cy = SB.draw_combo(m, ix, cy, "Mode", k("jitter_mode"),
                {"Center", "Offset", "Random", "Three Way"}, jc, iw)
            cy = SB.draw_slider(m, ix, cy, "Degree", k("jitter_degree"), 1, 90, dt,
                function(v) return string.format("%d", math.floor(v)) end, iw)
            cy = SB.draw_slider(m, ix, cy, "Speed", k("jitter_speed"), 0.05, 1.0, dt,
                function(v) return string.format("%.2fs", v) end, iw)
        end
    end

    cy = cy + 6
    cy = SB.draw_checkbox(m, x, cy, "Random Flick", k("flick_enabled"), dt)
    reserve("checkbox", "flick_yaw_enabled", "Flick Yaw", false)
    reserve("slider", "flick_yaw_delay", "Yaw Flick Delay", 1.0, 0.5, 10.0)
    reserve("checkbox", "flick_pitch_enabled", "Flick Pitch", false)
    reserve("slider", "flick_pitch_delay", "Pitch Flick Delay", 1.0, 0.5, 10.0)

    if state[k("flick_enabled")] == true then
        cy = SB.draw_checkbox(m, ix, cy, "Flick Yaw", k("flick_yaw_enabled"), dt)
        if state[k("flick_yaw_enabled")] == true then
            cy = SB.draw_slider(m, ix, cy, "Yaw Flick Delay", k("flick_yaw_delay"), 0.5, 10.0, dt,
                function(v) return string.format("%.2fs", v) end, iw)
        end
        cy = SB.draw_checkbox(m, ix, cy, "Flick Pitch", k("flick_pitch_enabled"), dt)
        if state[k("flick_pitch_enabled")] == true then
            cy = SB.draw_slider(m, ix, cy, "Pitch Flick Delay", k("flick_pitch_delay"), 0.5, 10.0, dt,
                function(v) return string.format("%.2fs", v) end, iw)
        end
    end

    -- Keep the legacy two-axis array synchronized for older config consumers.
    state[k("flick_axes")] = {
        state[k("flick_yaw_enabled")] == true,
        state[k("flick_pitch_enabled")] == true,
    }
    state[k("flick_flags_migrated")] = true
    return cy
end

NATIVE_API.panels.backtrack = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16

    cy = SB.draw_checkbox(m, x, cy, "Backtrack (Visual)", "bt_enabled", dt)

    -- Keep the optional Custom-target slider and Info color in their final
    -- positions even when those branches are initially disabled.
    NATIVE_API.ensure_control("combo", "bt_mode", "Mode", state.bt_mode or 1,
        {"Smooth", "Model"}, nil, nil, true)
    NATIVE_API.ensure_control("combo", "bt_history", "Backtrack after death", state.bt_history or 1,
        {"Last pos", "Clear"}, nil, nil, true)
    NATIVE_API.ensure_control("combo", "bt_targets_mode", "Max targets", state.bt_targets_mode or 1,
        {"Target", "All", "Custom"}, nil, nil, true)
    NATIVE_API.ensure_control("slider", "bt_targets", "Custom targets", state.bt_targets or 2,
        1, 10, nil, true)
    NATIVE_API.ensure_control("slider", "bt_fov", "Max FOV", state.bt_fov or 180,
        1, 180, nil, true)
    NATIVE_API.ensure_control("slider", "bt_age", "Max age", state.bt_age or 200,
        0, 500, nil, true)
    NATIVE_API.ensure_control("slider", "bt_records", "Records/target", state.bt_records or 8,
        1, 16, nil, true)
    NATIVE_API.ensure_control("slider", "bt_hc", "Min hitchance", state.bt_hc or 60,
        0, 100, nil, true)
    NATIVE_API.ensure_control("slider", "bt_queries", "HC per tick", state.bt_queries or 24,
        1, 32, nil, true)
    NATIVE_API.ensure_control("color", "bt_col_ok", "Good color", state.bt_col_ok,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("color", "bt_col_bad", "Bad color", state.bt_col_bad,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("slider", "bt_mult_all", "Smooth alpha multi", state.bt_mult_all or 0.15,
        0.01, 1.0, nil, true)
    NATIVE_API.ensure_control("slider", "bt_mult_one", "Model alpha multi", state.bt_mult_one or 1.0,
        0.01, 1.0, nil, true)
    NATIVE_API.ensure_control("checkbox", "bt_info", "Show info", state.bt_info == true,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("color", "bt_info_col", "Info color", state.bt_info_col,
        nil, nil, nil, true)

    if not state.bt_enabled then return cy end
    cy = SB.draw_combo(m, ix, cy, "Mode", "bt_mode", {"Smooth", "Model"}, jc, iw)
    cy = SB.draw_combo(m, ix, cy, "Backtrack after death", "bt_history",
        {"Last pos", "Clear"}, jc, iw)
    cy = SB.draw_combo(m, ix, cy, "Max targets", "bt_targets_mode",
        {"Target", "All", "Custom"}, jc, iw)
    if state.bt_targets_mode == 3 then
        cy = SB.draw_slider(m, ix, cy, "Custom targets", "bt_targets", 1, 10, dt, nil, iw)
    end

    cy = SB.draw_slider(m, ix, cy, "Max FOV", "bt_fov", 1, 180, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Max age", "bt_age", 0, 500, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Records/target", "bt_records", 1, 16, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Min hitchance", "bt_hc", 0, 100, dt, function(v) return string.format("%d%%", math.floor(v)) end, iw)
    cy = SB.draw_slider(m, ix, cy, "HC per tick", "bt_queries", 1, 32, dt, function(v) return string.format("%d%%", math.floor(v)) end, iw)

    render.text(ix, cy, "Good color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "bt_col_ok")
    picker_positions.bt_col_ok = {x = btn_x, y = cy + 12}
    cy = cy + 22
    render.text(ix, cy, "Bad color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "bt_col_bad")
    picker_positions.bt_col_bad = {x = btn_x, y = cy + 12}
    cy = cy + 22

    cy = SB.draw_slider(m, ix, cy, "Smooth alpha multi", "bt_mult_all", 0.01, 1.0, dt,
        function(v) return string.format("%.2f", v) end, iw)
    cy = SB.draw_slider(m, ix, cy, "Model alpha multi", "bt_mult_one", 0.01, 1.0, dt,
        function(v) return string.format("%.2f", v) end, iw)

    cy = SB.draw_checkbox(m, x, cy, "Show info", "bt_info", dt)
    if state.bt_info then
        render.text(ix, cy, "Info color", {200,200,200,255})
        SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "bt_info_col")
        picker_positions.bt_info_col = {x = btn_x, y = cy + 12}
        cy = cy + 22
    else
        picker_positions.bt_info_col = nil
    end

    return cy
end

NATIVE_API.panels.crosshair = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16
    cy = SB.draw_checkbox(m, x, cy, "Crosshair", "ch_enabled", dt)
    if not state.ch_enabled then
        picker_positions.ch_col_norm = nil
        picker_positions.ch_col_pen = nil
        picker_positions.ch_col_enemy = nil
        return cy
    end
    cy = SB.draw_checkbox(m, x, cy, "Black outline", "ch_outline", dt)
    cy = SB.draw_combo(m, ix, cy, "Type", "ch_type", {"Dot", "Small", "Plus"}, jc, iw)
    render.text(ix, cy, "Normal color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ch_col_norm")
    picker_positions.ch_col_norm = {x = btn_x, y = cy + 12}
    cy = cy + 22
    render.text(ix, cy, "Penetration Color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ch_col_pen")
    picker_positions.ch_col_pen = {x = btn_x, y = cy + 12}
    cy = cy + 22
    render.text(ix, cy, "On enemy", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ch_col_enemy")
    picker_positions.ch_col_enemy = {x = btn_x, y = cy + 12}
    cy = cy + 22
    return cy
end

NATIVE_API.panels.trail = function(m, x, y, cw, dt, jc)
    -- Always append Local Trail after the built-in Colored models controls.
    -- No selector dependency: the control is always appended to this group.
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16
    cy = SB.draw_checkbox(m, x, cy, "Local Trail", "tr_enabled", dt)
    NATIVE_API.ensure_control("checkbox", "tr_rainbow", "Rainbow", state.tr_rainbow == true,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("color", "tr_color", "Trail color", state.tr_color,
        nil, nil, nil, true)
    if not state.tr_enabled then
        picker_positions.tr_color = nil
        return cy
    end

    -- Rainbow is first. Manual color is available only when Rainbow is off.
    cy = SB.draw_checkbox(m, x, cy, "Rainbow", "tr_rainbow", dt)
    if not state.tr_rainbow then
        render.text(ix, cy, "Trail color", {200,200,200,255})
        SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "tr_color")
        picker_positions.tr_color = {x = btn_x, y = cy + 12}
        cy = cy + 22
    else
        picker_positions.tr_color = nil
    end

    cy = SB.draw_slider(m, ix, cy, "Height offset", "tr_height", -100, 200, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Trail length", "tr_len", 5, 100, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Lifetime", "tr_life", 0.1, 3.0, dt,
        function(v) return string.format("%.2fs", v) end, iw)
    cy = SB.draw_slider(m, ix, cy, "Width", "tr_width", 1, 30, dt, nil, iw)
    cy = SB.draw_checkbox(m, x, cy, "Fade out", "tr_fade", dt)
    return cy
end

NATIVE_API.panels.enemy_arrows = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16
    cy = SB.draw_checkbox(m, x, cy, "Enemy arrows", "ea_enabled", dt)
    if not state.ea_enabled then
        return cy
    end
    cy = SB.draw_checkbox(m, x, cy, "Only off-screen", "ea_offscreen", dt)
    cy = SB.draw_slider(m, ix, cy, "Ring radius", "ea_radius", 40, 600, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Arrow size", "ea_size", 4, 40, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Max arrows", "ea_limit", 1, 16, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Max distance", "ea_dist", 100, 20000, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Target height", "ea_eye", 0, 180, dt, nil, iw)
    cy = SB.draw_combo(m, ix, cy, "Style", "ea_style",
        {"Chevron", "Dart", "Double", "Diamond"}, jc, iw)
    cy = SB.draw_checkbox(m, x, cy, "Show health", "ea_hp", dt)
    cy = SB.draw_checkbox(m, x, cy, "Show name", "ea_name", dt)
    cy = SB.draw_checkbox(m, x, cy, "Fade with distance", "ea_fade", dt)
    cy = SB.draw_checkbox(m, x, cy, "Color by health", "ea_by_health", dt)
    cy = SB.draw_checkbox(m, x, cy, "Outline", "ea_outline", dt)
    cy = SB.draw_checkbox(m, x, cy, "Neon glow", "ea_neon", dt)
    NATIVE_API.ensure_control("slider", "ea_glow", "Glow layers", state.ea_glow or 4,
        1, 8, nil, true)
    if state.ea_neon then
        cy = SB.draw_slider(m, ix, cy, "Glow layers", "ea_glow", 1, 8, dt, nil, iw)
    end
    render.text(ix, cy, "Arrow color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ea_color")
    picker_positions.ea_color = {x = btn_x, y = cy + 12}
    cy = cy + 22
    -- Branch colors follow Arrow color in a fixed order even when their
    -- corresponding toggles are initially disabled.
    NATIVE_API.ensure_control("color", "ea_hp_high", "Health high", state.ea_hp_high,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("color", "ea_hp_low", "Health low", state.ea_hp_low,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("color", "ea_outline_color", "Outline color", state.ea_outline_color,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("color", "ea_text_color", "Text color", state.ea_text_color,
        nil, nil, nil, true)
    if state.ea_by_health then
        render.text(ix, cy, "Health high", {200,200,200,255})
        SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ea_hp_high")
        picker_positions.ea_hp_high = {x = btn_x, y = cy + 12}
        cy = cy + 22
        render.text(ix, cy, "Health low", {200,200,200,255})
        SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ea_hp_low")
        picker_positions.ea_hp_low = {x = btn_x, y = cy + 12}
        cy = cy + 22
    end
    if state.ea_outline then
        render.text(ix, cy, "Outline color", {200,200,200,255})
        SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ea_outline_color")
        picker_positions.ea_outline_color = {x = btn_x, y = cy + 12}
        cy = cy + 22
    else
        picker_positions.ea_outline_color = nil
    end
    if state.ea_name then
        render.text(ix, cy, "Text color", {200,200,200,255})
        SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "ea_text_color")
        picker_positions.ea_text_color = {x = btn_x, y = cy + 12}
        cy = cy + 22
    else
        picker_positions.ea_text_color = nil
    end
    return cy
end

-- Watermark content
NATIVE_API.panels.watermark = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20

    NATIVE_API.manage_control_visibility("wm_enabled", true)
    cy = SB.draw_checkbox(m, x, cy, "Watermark", "wm_enabled", dt)

    local active = state.wm_enabled == true
    NATIVE_API.manage_control_visibility("wm_pos", active)
    cy = SB.draw_combo(m, ix, cy, "Position", "wm_pos",
        {"Left-Top", "Left-Bottom", "Center-Top", "Center-Bottom", "Right-Top", "Right-Bottom"}, jc, iw)
    NATIVE_API.manage_control_visibility("wm_size", active)
    cy = SB.draw_combo(m, ix, cy, "Size", "wm_size", {"Small", "Medium", "Large"}, jc, iw)
    NATIVE_API.manage_control_visibility("wm_pad", active)
    cy = SB.draw_slider(m, ix, cy, "Padding extra", "wm_pad", 0, 12, dt, nil, iw)

    -- Background is the parent for Border Radius: keep the radius control
    -- registered immediately after its checkbox and hide it while disabled.
    NATIVE_API.manage_control_visibility("wm_bg_en", active)
    cy = SB.draw_checkbox(m, x, cy, "Background", "wm_bg_en", dt)
    local background_active = active and state.wm_bg_en == true
    NATIVE_API.manage_control_visibility("wm_radius", background_active)
    cy = SB.draw_slider(m, ix, cy, "Border radius", "wm_radius", 0, 16, dt,
        function(v) return string.format("%.0f", v) end, iw)
    return cy
end

SB.content_cs = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20

    -- The parent is the only visible control while Chat Spammer is disabled.
    cy = SB.draw_checkbox(m, x, cy, "Chat Spammer", "cs_enabled", dt)

    -- Reserve the children in their final order before applying visibility.
    NATIVE_API.ensure_control("text", "cs_message", "Message",
        state.cs_message or "euphoria p100 res", nil, nil, nil, true)
    NATIVE_API.ensure_control("slider", "cs_interval", "Interval",
        state.cs_interval or 5, 1, 30, nil, true)
    NATIVE_API.ensure_control("checkbox", "cs_team_only", "Team chat only",
        state.cs_team_only == true, nil, nil, nil, true)

    if not state.cs_enabled then return cy end

    cy = SB.draw_text_input(m, ix, cy, "Message", "cs_message", iw, dt)
    -- Upgrade only the old built-in default; preserve any user-authored message.
    if state.cs_message == "euphoria p100 res" then
        state.cs_message = "euphoria p100 res"
        local message_ctrl = NATIVE_API.ui.controls.cs_message
        if message_ctrl then
            ui.set(message_ctrl.id, state.cs_message)
            NATIVE_API.ui.snapshots.cs_message = state.cs_message
        end
    end
    cy = SB.draw_slider(m, ix, cy, "Interval", "cs_interval", 1, 30, dt,
        function(v) return string.format("%.0fs", v) end, iw)
    cy = SB.draw_checkbox(m, x, cy, "Team chat only", "cs_team_only", dt)
    return cy
end

SB.tt_phrase_labels = function(pool)
    local out = {}
    for i = 1, #pool do
        local phrase = pool[i]
        if type(phrase) == "string" then
            out[i] = phrase
        elseif type(phrase) == "table" then
            out[i] = "[" .. table.concat(phrase, ", ") .. "]"
        else
            out[i] = tostring(phrase or "")
        end
    end
    return out
end

SB.content_tt = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local languages = {"English", "Russian"}
    local modes = {"All", "Certain", "Several"}
    local legacy_mode = tonumber(state.tt_phrases_mode) or 1
    local legacy_default = legacy_mode == 2 and 3 or 1

    cy = SB.draw_checkbox(m, x, cy, "TrashTalk", "tt_enabled", dt)

    -- Reserve the complete TrashTalk tree in parent/child order. This prevents
    -- controls first exposed by a language/mode change from appearing at the end.
    NATIVE_API.reserve_multicombo("tt_situations", "Trashtalk Builder",
        {"On Kill", "On Death"})
    NATIVE_API.ensure_control("combo", "tt_lang", "Language",
        state.tt_lang or 1, languages, nil, nil, true)

    for _, situation in ipairs({"kill", "death"}) do
        local mode_key = "tt_" .. situation .. "_phrases_mode"
        if state[mode_key] == nil then state[mode_key] = legacy_default end
        NATIVE_API.ensure_control("combo", mode_key,
            situation == "kill" and "Phrases - On Kill" or "Phrases - On Death",
            state[mode_key], modes, nil, nil, true)

        for _, lang in ipairs({"EN", "RU"}) do
            local lang_lc = lang:lower()
            local pool = (situation == "kill") and TT_KILL[lang] or TT_DEATH[lang]
            local labels = SB.tt_phrase_labels(pool or {})
            local certain_key = "tt_certain_" .. situation .. "_" .. lang_lc
            NATIVE_API.ensure_control("combo", certain_key,
                situation == "kill" and "Phrase - On Kill" or "Phrase - On Death",
                state[certain_key] or 1, labels, nil, nil, true)
            local several_key = "tt_sel_" .. situation .. "_" .. lang_lc
            NATIVE_API.reserve_multicombo(several_key,
                situation == "kill" and "Several phrases - On Kill" or "Several phrases - On Death",
                labels)
        end
    end

    if not state.tt_enabled then return cy end

    cy = SB.draw_multicombo(m, ix, cy, "Trashtalk Builder", "tt_situations",
        {"On Kill", "On Death"}, jc, nil, iw)

    -- Language precedes every phrase mode/selector because each pool depends on it.
    cy = SB.draw_combo(m, ix, cy, "Language", "tt_lang", languages, jc, iw)
    local lang_key = state.tt_lang == 2 and "RU" or "EN"
    local lang_lc = lang_key:lower()
    local situations = state.tt_situations or {}

    if situations[1] then
        local mode_key = "tt_kill_phrases_mode"
        cy = SB.draw_combo(m, ix, cy, "Phrases - On Kill", mode_key, modes, jc, iw)
        local mode = math.floor(tonumber(state[mode_key]) or 1)
        local pool = TT_KILL[lang_key] or {}
        local labels = SB.tt_phrase_labels(pool)
        if mode == 2 then
            local certain_key = "tt_certain_kill_" .. lang_lc
            cy = SB.draw_combo(m, ix, cy, "Phrase - On Kill", certain_key, labels, jc, iw)
        elseif mode == 3 then
            local several_key = "tt_sel_kill_" .. lang_lc
            cy = SB.draw_multicombo(m, ix, cy, "Several phrases - On Kill", several_key,
                labels, jc, nil, iw)
        end
    end

    if situations[2] then
        local mode_key = "tt_death_phrases_mode"
        cy = SB.draw_combo(m, ix, cy, "Phrases - On Death", mode_key, modes, jc, iw)
        local mode = math.floor(tonumber(state[mode_key]) or 1)
        local pool = TT_DEATH[lang_key] or {}
        local labels = SB.tt_phrase_labels(pool)
        if mode == 2 then
            local certain_key = "tt_certain_death_" .. lang_lc
            cy = SB.draw_combo(m, ix, cy, "Phrase - On Death", certain_key, labels, jc, iw)
        elseif mode == 3 then
            local several_key = "tt_sel_death_" .. lang_lc
            cy = SB.draw_multicombo(m, ix, cy, "Several phrases - On Death", several_key,
                labels, jc, nil, iw)
        end
    end

    return cy
end

NATIVE_API.panels.blur = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20

    NATIVE_API.manage_control_visibility("menu_background_enabled", true)
    cy = SB.draw_checkbox(m, x, cy, "Menu Background", "menu_background_enabled", dt)
    local master = state.menu_background_enabled == true

    NATIVE_API.manage_control_visibility("blur_enabled", master)
    cy = SB.draw_checkbox(m, x, cy, "Blur", "blur_enabled", dt)
    local blur_active = master and state.blur_enabled == true

    NATIVE_API.manage_control_visibility("blur_mode", blur_active)
    cy = SB.draw_combo(m, ix, cy, "Tint", "blur_mode", {"White", "Black"}, jc, iw)
    NATIVE_API.manage_control_visibility("blur_opacity", blur_active)
    cy = SB.draw_slider(m, ix, cy, "Opacity", "blur_opacity", 0.1, 1.0, dt,
        function(v) return string.format("%.2f", v) end, iw)
    NATIVE_API.manage_control_visibility("blur_speed", blur_active)
    cy = SB.draw_slider(m, ix, cy, "Fade speed", "blur_speed", 1, 30, dt,
        function(v) return string.format("%.0f", v) end, iw)

    cy = cy + 6

    NATIVE_API.manage_control_visibility("blur_particles_enabled", master)
    cy = SB.draw_checkbox(m, x, cy, "Particles", "blur_particles_enabled", dt)
    local particles_active = master and state.blur_particles_enabled == true

    NATIVE_API.manage_control_visibility("blur_particles", particles_active)
    cy = SB.draw_combo(m, ix, cy, "Type", "blur_particles", {"Stars", "Snow", "Orbs"}, jc, iw)
    NATIVE_API.manage_control_visibility("particles_speed", particles_active)
    cy = SB.draw_slider(m, ix, cy, "Fade speed", "particles_speed", 1, 30, dt,
        function(v) return string.format("%.0f", v) end, iw)
    NATIVE_API.manage_control_visibility("particles_move_speed", particles_active)
    cy = SB.draw_slider(m, ix, cy, "Move speed", "particles_move_speed", 0.1, 3.0, dt,
        function(v) return string.format("%.2fx", v) end, iw)
    return cy
end

NATIVE_API.dt_cache.time = 0
NATIVE_API.dt_cache.result = nil
NATIVE_API.panels.dt_ind = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16

    -- Detect DT enabled - settings primary, combat fallback, cached 0.5s.
    local dt_active = false
    do
        local now = client.time()
        if now - (NATIVE_API.dt_cache.time or 0) >= 0.5 then
            NATIVE_API.dt_cache.time = now
            local tries = {
                {"rage", "double tap"}, {"ragebot", "double tap"},
                {"rage", "doubletap"},  {"double tap", "double tap"},
            }
            for _, t in ipairs(tries) do
                local ok, _, val = api.protect(function() return settings.get(t[1], t[2]) end)
                if ok and val ~= nil then
                    NATIVE_API.dt_cache.result = (val == true or val == 1)
                    break
                end
            end
            if NATIVE_API.dt_cache.result == nil then
                local dts = (combat and combat.double_tap) and combat.double_tap() or nil
                NATIVE_API.dt_cache.result = not not (dts and (dts.active or dts.enabled or dts.ready))
            end
        end
        dt_active = (NATIVE_API.dt_cache.result == true)
    end

    NATIVE_API.manage_control_visibility("dt_ind_enabled", true)
    cy = SB.draw_checkbox(m, x, cy, "DoubleTap Indicator", "dt_ind_enabled", dt, not dt_active)
    local active = state.dt_ind_enabled == true and dt_active

    NATIVE_API.manage_control_visibility("dt_ind_based_on", active)
    cy = SB.draw_combo(m, ix, cy, "Based on", "dt_ind_based_on",
        {"Scope", "Screen"}, jc, iw)

    -- Register all mode-specific controls in a fixed order; visibility follows
    -- the selected mode and enabled parent toggle.
    local scope_active = active and state.dt_ind_based_on == 1
    NATIVE_API.manage_control_visibility("dt_ind_type", scope_active)
    cy = SB.draw_combo(m, ix, cy, "Indicator Type", "dt_ind_type",
        {"Circle", "Square", "Line"}, jc, iw)

    local line_active = scope_active and state.dt_ind_type == 3
    NATIVE_API.manage_control_visibility("dt_ind_line_pos", line_active)
    cy = SB.draw_combo(m, ix, cy, "Line Position", "dt_ind_line_pos",
        {"Above", "Below", "Left", "Right"}, jc, iw)
    NATIVE_API.manage_control_visibility("dt_ind_line_offset", line_active)
    cy = SB.draw_slider(m, ix, cy, "Line Offset", "dt_ind_line_offset", 20, 300, dt, nil, iw)

    NATIVE_API.manage_control_visibility("dt_ind_size", scope_active)
    cy = SB.draw_slider(m, ix, cy, "Size", "dt_ind_size", 16, 120, dt, nil, iw)
    NATIVE_API.manage_control_visibility("dt_ind_thickness", scope_active)
    cy = SB.draw_slider(m, ix, cy, "Thickness", "dt_ind_thickness", 1, 8, dt,
        function(v) return string.format("%.1f", v) end, iw)

    NATIVE_API.manage_control_visibility("dt_ind_color", scope_active)
    render.text(ix, cy, "Color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "dt_ind_color")
    picker_positions.dt_ind_color = {x = btn_x, y = cy + 12}
    cy = cy + 22

    -- Screen controls: thickness uses the same range as Scope (1..8).
    local screen_active = active and state.dt_ind_based_on == 2
    NATIVE_API.manage_control_visibility("dt_ind_takes", screen_active)
    cy = SB.draw_combo(m, ix, cy, "Takes", "dt_ind_takes",
        {"Full", "Above", "Below", "Left", "Right"}, jc, iw)
    NATIVE_API.manage_control_visibility("dt_ind_screen_thickness", screen_active)
    cy = SB.draw_slider(m, ix, cy, "Thickness", "dt_ind_screen_thickness", 1, 8, dt,
        function(v) return string.format("%.1f", v) end, iw)

    NATIVE_API.manage_control_visibility("dt_ind_screen_color", screen_active)
    render.text(ix, cy, "Color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "dt_ind_screen_color")
    picker_positions.dt_ind_screen_color = {x = btn_x, y = cy + 12}
    cy = cy + 22

    if not dt_active then
        render.text(x + 20, cy - 4, "Enable Double Tap in Ragebot config", {220, 120, 120, 255})
        cy = cy + 14
    end
    return cy
end

-- On-Shot Anti-Aim profile editor
NATIVE_API.panels.on_shot_aa = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20

    cy = SB.draw_checkbox(m, x, cy, "On-shot Anti-Aim", "osaa_enabled", dt)
    if state.osaa_enabled then
        cy = cy + 2
        cy = SB.draw_combo(m, ix, cy, "Edit component", "osaa_editor_component",
            {"Yaw", "Pitch", "AA-type"}, false, iw)

        local selected = math.floor(tonumber(state.osaa_editor_component) or 1)
        selected = math.max(1, math.min(3, selected))
        state.osaa_editor_component = selected

        if selected == 1 then
            cy = SB.draw_combo(m, ix, cy, "Yaw Direction", "osaa_yaw",
                {"Off", "Left", "Right", "Back", "Custom"}, false, iw)
            if state.osaa_yaw == 5 then
                cy = SB.draw_slider(m, ix, cy, "Yaw angle", "osaa_yaw_custom", -180, 180, dt,
                    function(v) return string.format("%d", math.floor(v + 0.5)) end, iw)
            end
        elseif selected == 2 then
            cy = SB.draw_combo(m, ix, cy, "Pitch Direction", "osaa_pitch",
                {"Off", "Camera", "Up", "Down", "Custom"}, false, iw)
            if state.osaa_pitch == 5 then
                cy = SB.draw_slider(m, ix, cy, "Pitch angle", "osaa_pitch_custom", -89, 89, dt,
                    function(v) return string.format("%d", math.floor(v + 0.5)) end, iw)
            end
        else
            cy = SB.draw_combo(m, ix, cy, "AA-Type", "osaa_type", {"Spin", "Jitter"}, false, iw)
            if state.osaa_type == 1 then
                cy = SB.draw_combo(m, ix, cy, "Around", "osaa_spin_dir", {"Left", "Right"}, false, iw)
                cy = SB.draw_slider(m, ix, cy, "Speed", "osaa_spin_speed", 0, 180, dt, nil, iw)
            else
                cy = SB.draw_combo(m, ix, cy, "Mode", "osaa_jitter_mode",
                    {"Center", "Offset", "Random", "Three Way"}, false, iw)
                cy = SB.draw_slider(m, ix, cy, "Degree", "osaa_jitter_degree", 1, 90, dt,
                    function(v) return string.format("%d", math.floor(v + 0.5)) end, iw)
                cy = SB.draw_slider(m, ix, cy, "Speed", "osaa_jitter_speed", 0.05, 1.0, dt,
                    function(v) return string.format("%.2fs", v) end, iw)
            end
        end

        cy = cy + 4
        cy = SB.draw_slider(m, ix, cy, "On-shot Offset", "osaa_offset", 0.05, 1.0, dt,
            function(v) return string.format("%.2fs", v) end, iw)
    else
        render.text(ix, cy + 1, "Configure the local On-shot Anti-Aim", {145, 145, 145, 255})
        cy = cy + 24
    end

    return cy + 8
end

-- Messages (Chat Spammer + TrashTalk merged)
NATIVE_API.panels.messages = function(m, x, y, cw, dt, jc)
    local cy = y
    cy = SB.content_cs(m, x, cy, cw, dt, jc)
    cy = cy + 4
    -- render.rect(x, cy, cw, 1, {40,40,40,255}, true) -- <hr>
    cy = cy + 8
    cy = SB.content_tt(m, x, cy, cw, dt, jc)
    return cy
end

-- Author
NATIVE_API.panels.author = function(m, x, y, cw, dt)
    if NATIVE_API.mode then
        NATIVE_API.button("author_copy_all", "Copy all project links", function()
            local lines = {}
            for _, social in ipairs(AUTHOR_INFO.socials) do
                local target = social.url or social.val or ""
                lines[#lines + 1] = tostring(social.key) .. ": " .. tostring(target)
            end
            local target = table.concat(lines, "\n")
            SB.clipboard_set(target)
        end)
        return y + 20
    end
    local now = client.time()
    local cy  = y
    local N_FILL, N_STROKE, N_TEXT = {20,20,20,255}, {44,44,44,255}, {220,220,220,255}
    local N_HINT                   = {120,120,120,255}
    local H_FILL, H_STROKE, H_TEXT = {34,34,34,255}, {95,95,95,255}, {255,255,255,255}
    local H_HINT                   = {210,210,210,255}
    local F_FILL, F_STROKE, F_TEXT = {44,44,44,255}, {170,170,170,255}, {255,255,255,255}
    local F_HINT                   = {240,240,240,255}
    local function draw_arrow(ax, ay, col)
        render.line(ax,     ay,     ax + 7, ay,     col)
        render.line(ax + 4, ay - 3, ax + 7, ay,     col)
        render.line(ax + 4, ay + 3, ax + 7, ay,     col)
    end
    local av_r  = 32
    local av_cx = x + cw * 0.5
    local av_cy = cy + av_r + 6
    if author_avatar_tex then
        render.texture(author_avatar_tex, av_cx - av_r, av_cy - av_r,
            av_r*2, av_r*2, {255,255,255,255}, av_r)
    else
        render.circle(av_cx, av_cy, av_r + 3, {20,20,20,255}, true)
        render.circle(av_cx, av_cy, av_r + 3, {56,56,56,255}, false, 1)
        render.circle(av_cx, av_cy, av_r,     {26,26,26,255}, true)
        local initial = (AUTHOR_INFO.nick:sub(1,1)):upper()
        local iw = render.measure_text(initial)
        render.text(av_cx - iw/2,     av_cy - 6, initial, {230,230,230,255})
        render.text(av_cx - iw/2 + 1, av_cy - 6, initial, {230,230,230,255})
    end
    cy = av_cy + av_r + 12
    local nick = AUTHOR_INFO.nick
    local nw = render.measure_text(nick)
    render.text(x + cw/2 - nw/2,     cy, nick, {255,255,255,255})
    render.text(x + cw/2 - nw/2 + 1, cy, nick, {255,255,255,255})
    cy = cy + 20
    local tw = render.measure_text(AUTHOR_INFO.tagline)
    render.text(x + cw/2 - tw/2, cy, AUTHOR_INFO.tagline, {150,150,150,255})
    cy = cy + 22
    render.rect(x + 18, cy, cw - 36, 1, {42,42,42,255}, true)
    cy = cy + 12
    local btn_h, btn_gp = 32, 6
    for i, s in ipairs(AUTHOR_INFO.socials) do
        local by   = cy
        local bx   = x + 14
        local bw   = cw - 28
        local bhov = SB.is_hover(m, bx, by, bw, btn_h)
        local cur = author_btn_hov[i] or 0
        cur = SB.animate(cur, bhov and 1 or 0, 14, dt)
        author_btn_hov[i] = cur
        local flash_alpha = 0
        if url_show and url_show.name == s.key then
            local flash_t = now - url_show.t
            if flash_t >= 0 and flash_t < 0.8 then
                flash_alpha = (1 - flash_t / 0.8) ^ 1.8
            end
        end
        local bg     = SB.lerp_col(SB.lerp_col(N_FILL,   H_FILL,   cur), F_FILL,   flash_alpha)
        local br     = SB.lerp_col(SB.lerp_col(N_STROKE, H_STROKE, cur), F_STROKE, flash_alpha)
        local name_c = SB.lerp_col(SB.lerp_col(N_TEXT,   H_TEXT,   cur), F_TEXT,   flash_alpha)
        local hint_c = SB.lerp_col(SB.lerp_col(N_HINT,   H_HINT,   cur), F_HINT,   flash_alpha)
        render.rect(bx, by, bw, btn_h, bg, true)
        render.rect(bx, by, bw, btn_h, br, false)
        local accent_k = math.max(cur, flash_alpha)
        if accent_k > 0.02 then
            local g = math.floor(150 + 50 * flash_alpha)
            render.rect(bx, by + 6, 2, btn_h - 12, {g, g, g, math.floor(255 * accent_k)}, true)
        end
        render.text(bx + 16, by + btn_h/2 - 6, s.key, name_c)
        local open_txt = "SHOW"
        local otw      = render.measure_text(open_txt)
        local arrow_x  = bx + bw - 20
        render.text(arrow_x - 8 - otw, by + btn_h/2 - 6, open_txt, hint_c)
        draw_arrow(arrow_x, by + btn_h/2, hint_c)
        if bhov and m.clicked and ((now - (url_show and url_show.t or 0)) > 0.35) then
            local target  = s.url or s.val or ""
            local copied = SB.clipboard_set(target) == true
            url_show = { url = target, t = now, name = s.key, copied = copied, how = copied and "clipboard" or "unavailable" }
            m.clicked = false
        end
        cy = cy + btn_h + btn_gp
    end
    if url_show and (now - url_show.t) < 3 then
        local age   = now - url_show.t
        local alpha = math.min(1, age / 0.12) * math.min(1, (3 - age) / 0.4)
        local a = math.floor(255 * alpha)
        if a > 3 then
            local py = cy + 8
            local ph = 64
            local ok = url_show.copied
            render.rect(x + 14, py, cw - 28, ph, {24,24,24,a}, true)
            render.rect(x + 14, py, cw - 28, ph, {100,100,100,a}, false)
            render.text(x + 22, py + 8, ok and "URL copied to clipboard:" or "Clipboard unavailable:", {220,220,220,a})
            render.text(x + 22, py + 26, ok and "Paste it where you need it" or "Check clipboard permissions", {160,160,160, math.floor(a * 0.85)})
            render.text(x + 22, py + 44, url_show.url, {240,240,240,a})
            cy = py + ph + 6
        end
    end
    return cy + 4
end

-- Build
SB.content_build = function(m, x, y, cw, dt)
    local cy = y
    local vh = 80
    render.rect(x + 14, cy, cw - 28, vh, {16,16,16,255}, true)
    render.rect(x + 14, cy, cw - 28, vh, {48,48,48,255}, false)
    local vt = "v" .. BUILD_INFO.version
    render.text(x + 28,     cy + 16, vt, {255,255,255,255})
    render.text(x + 28 + 1, cy + 16, vt, {255,255,255,255})
    local chw = render.measure_text(BUILD_INFO.channel) + 14
    local chx = x + cw - 28 - chw
    local chy = cy + 16
    render.rect(chx, chy, chw, 16, {26,26,26,255}, true)
    render.rect(chx, chy, chw, 16, {62,62,62,255}, false)
    render.text(chx + 7, chy + 2, BUILD_INFO.channel, {210,210,210,255})
    render.text(x + 28, cy + 42, "Last update: " .. BUILD_INFO.date, {150,150,150,255})
    render.text(x + 28, cy + 58, "File: " .. BUILD_INFO.filename,    {110,110,110,255})
    cy = cy + vh + 14
    local row_h = 26
    local rows = {
        {"Author",  AUTHOR_INFO.nick}, {"Build",   BUILD_INFO.version},
        {"Updated", BUILD_INFO.date}, {"Channel", BUILD_INFO.channel},
    }
    for i, r in ipairs(rows) do
        local rh = cy + (i - 1) * row_h
        render.text(x + 20, rh + 7, r[1], {140,140,140,255})
        local vw2 = render.measure_text(r[2])
        render.text(x + cw - 20 - vw2, rh + 7, r[2], {220,220,220,255})
        if i < #rows then
            render.rect(x + 20, rh + row_h - 1, cw - 40, 1, {36,36,36,255}, true)
        end
    end
    cy = cy + #rows * row_h
    return cy + 4
end

-- EUPHORIA HUB: shared native entry point in ANTI-AIM / Fake lag.
-- The old gameplay state keys remain unchanged; only the UI routing is replaced.
NATIVE_API.hub_feature_labels = {
    "Home", "Backtrack", "Crosshair", "Local Trail", "Enemy Arrows",
    "DoubleTap Indicator", "Watermark", "Autobuy"
}

NATIVE_API.hub_resolve_group = function()
    if NATIVE_API.ui.groups.euphoria_hub then
        NATIVE_API.ui.initialized = true
        return true
    end
    local now = client and type(client.time) == "function" and client.time() or 0
    if now < (NATIVE_API.ui.hub_retry_at or 0) then return false end
    local ok, _, groups = api.protect(function() return ui.get_menu_groups() end)
    if not ok or type(groups) ~= "table" then
        NATIVE_API.ui.hub_retry_at = now + 1.0
        return false
    end
    local found = nil
    for _, item in ipairs(groups) do
        if type(item) == "table" then
            local tab = tostring(item.tab or ""):upper()
            local name = tostring(item.group or ""):lower():gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
            local compact = name:gsub("[^%w]", "")
            if tab == "AA" and (compact == "fakelag" or compact:find("fakelag", 1, true)) then
                found = { tab = item.tab, group = item.group }
                break
            end
        end
    end
    NATIVE_API.ui.groups.euphoria_hub = found
    NATIVE_API.ui.initialized = found ~= nil
    NATIVE_API.ui.hub_retry_at = found and math.huge or (now + 1.0)
    return NATIVE_API.ui.initialized
end

NATIVE_API.hub_draw_aa_profiles = function(m, x, y, w, dt)
    local cy = y
    cy = SB.draw_checkbox(m, x, cy, "Enable Euphoria Anti-Aim", "euphoria_enabled", dt)
    if state.euphoria_enabled ~= true then
        -- The native values were already pulled at scan start; keep the last
        -- selected profile's in-memory record current even while the editor is off.
        if NATIVE_API.ui.aa_loaded_profile then
            NATIVE_API.save_aa_profile(NATIVE_API.ui.aa_loaded_profile)
        end
        return cy
    end

    cy = SB.draw_combo(m, x + 20, cy, "Movement profile", "aa_active_profile",
        {"Standing", "Crouch", "Move", "Air"}, false, w - 20)
    local index = math.max(1, math.min(4, math.floor(tonumber(state.aa_active_profile) or 1)))
    local profiles = {"aa_stand", "aa_crouch", "aa_move", "aa_air"}
    local profile = profiles[index]

    -- Native controls are pulled before this callback. Save the previously
    -- edited profile first, then load the newly selected profile into the same
    -- aa_slot_* widgets. No per-profile ui.create() IDs are generated.
    local loaded = NATIVE_API.ui.aa_loaded_profile
    if loaded ~= profile then
        if loaded then NATIVE_API.save_aa_profile(loaded) end
        NATIVE_API.load_aa_profile(profile)
        NATIVE_API.ui.aa_loaded_profile = profile
    end

    NATIVE_API.panels.aa_state(m, x, cy, w, dt, false, profile)
    NATIVE_API.save_aa_profile(profile)
end

NATIVE_API.hub_draw_home = function(m, x, y, w, dt)
    NATIVE_API.button("dlc_home_import_button", "Import", function() SB.begin_import() end)
    NATIVE_API.button("dlc_home_export_button", "Export", function() SB.begin_export() end)
    return y + 52
end

NATIVE_API.hub_features = {
    function(m,x,y,w,dt) NATIVE_API.hub_draw_home(m,x,y,w,dt) end,
    function(m,x,y,w,dt) NATIVE_API.panels.backtrack(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.crosshair(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.trail(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.enemy_arrows(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.dt_ind(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.watermark(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.autobuy(m,x,y,w,dt,false) end,
}

NATIVE_API.hub_scan_begin = function()
    NATIVE_API.ui.seen = {}
    NATIVE_API.ui.button_callbacks = {}
    NATIVE_API.pull_native_values()
    NATIVE_API.mode = true
    NATIVE_API.ui.current_group = "euphoria_hub"
    NATIVE_API.ensure_control("checkbox", "euphoria_dlc_hub_enabled", "----- euphoria dlc -----", state.euphoria_dlc_hub_enabled == true)
    if state.euphoria_dlc_hub_enabled == true then
        NATIVE_API.ensure_control("combo", "euphoria_dlc_hub_feature", "Function", state.euphoria_dlc_hub_feature or 1,
            NATIVE_API.hub_feature_labels)
    end
end

NATIVE_API.hub_scan_end = function()
    NATIVE_API.mode = false
    NATIVE_API.ui.current_group = nil
    NATIVE_API.push_native_values()
    NATIVE_API.sync_scanned_visibility()
    for key, callback in pairs(NATIVE_API.ui.button_callbacks) do
        local ctrl = NATIVE_API.ui.controls[key]
        if ctrl and ctrl.kind == "button" then
            local pressed = ui.get(ctrl.id)
            if pressed == true then api.protect(callback) end
        end
    end
    NATIVE_API.diag_log_summary()
end

-- Native-only selector mode. All selected-function controls are native widgets.
NATIVE_API.scan_native_controls = function(dt)
    if not NATIVE_API.hub_resolve_group() then return end
    NATIVE_API.hub_scan_begin()
    if state.euphoria_dlc_hub_enabled == true then
        local index = math.max(1, math.min(#NATIVE_API.hub_features,
            math.floor(tonumber(state.euphoria_dlc_hub_feature) or 1)))
        state.euphoria_dlc_hub_feature = index
        local draw = NATIVE_API.hub_features[index]
        if draw then draw(NATIVE_API.fake_mouse, -100000, -100000, 520, dt) end
    end
    NATIVE_API.hub_scan_end()
    if (NATIVE_API.ui.control_count or 0) >= 128 and not NATIVE_API.ui.hub_limit_logged then
        NATIVE_API.ui.hub_limit_logged = true
        client.log_level("warning", "Euphoria Native selector reached the 128 ui.create control limit. Hidden controls still consume slots; ui.set_visible does not destroy controls.")
    end
end

-- NATIVE MENU INITIALIZATION / SYNC -------------------------------------------
-- Native controls are attached once to existing RazeClub groups through ui.attach_menu().
-- ui.set_visible() handles conditional controls; render.* remains for in-game visual overlays/effects.
events.on("paint", function()
    local dt = render.frame_time()
    if not NATIVE_API.ui.initialized then NATIVE_API.resolve_menu_destinations() end
    NATIVE_API.scan_native_controls(dt)
end)

-- Native control registrations are owned by the host and are cleaned up on unload.
