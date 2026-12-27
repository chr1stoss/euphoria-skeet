-- Euphoria main Native SkeetRaze Lua build (separated feature set).
-- Build: euphoria-main-part-v1
-- @author chr1stoss
-- version: 1.3.3.7

local SB = {}

-- CONSTANTS

local DLL_PATH   = "native/namechanger.dll"

local picker_positions = {}

local state = {
    aa_active_profile = 1,
    rbv_enabled = false,
    rbv_visual = false,
    rbv_col_pen = {r = 0,   g = 255, b = 100, a = 255},
    rbv_col_blk = {r = 255, g = 50,  b = 50,  a = 255},
    rbv_sq_size = 9,
    rbv_smooth = 0.7,
    rbv_hold = 0.25,
    nc_on = false,
    nc_name = "chr1stoss",
    nc_type = 1,
    nc_steal_mode = 1,
    nc_steal_single = 1,
    nc_steal_multi = {},
    nc_steal_delay = 1.0,
    nc_tag_on = false,
    nc_tag = "velocity",
    nc_tag_presets = {},
    nc_tag_source = 4,
    nc_swap_delay = 1.0,
    nc_tag_single = 1,
    nc_tag_wrap_enabled = false,
    nc_tag_anim_enabled = false,
    nc_tag_wrap = 1,
    nc_tag_mode = 1,
    nc_selector_wrap = 1,
    nc_tag_pos = 1,
    nc_tag_spd = 0.15,
    nc_cursor = 1,
    -- Anti-Aim per state (all OFF)
    euphoria_enabled = false,
    euphoria_hub_enabled = false,
    euphoria_hub_feature = 1,
    aa_stand_enabled = false,
    aa_stand_at_target = false,
    aa_stand_disable_on_use = false,
    aa_stand_aa_types = 1,
    aa_stand_flick_axis = 1,
    aa_stand_flick_yaw_enabled = false,
    aa_stand_flick_pitch_enabled = false,
    aa_stand_extra_yaw_enabled = false,
    aa_stand_flick_yaw_delay = 1.0,
    aa_stand_flick_pitch_delay = 1.0,
    aa_stand_yaw = 1,
    aa_stand_yaw_custom = 0,
    aa_stand_pitch = 1,
    aa_stand_type = 1,
    aa_stand_spin_dir = 1,
    aa_stand_spin_speed = 30,
    aa_stand_jitter_mode = 1,
    aa_stand_jitter_degree = 30,
    aa_crouch_enabled = false,
    aa_crouch_at_target = false,
    aa_crouch_disable_on_use = false,
    aa_crouch_aa_types = 1,
    aa_crouch_flick_axis = 1,
    aa_crouch_flick_yaw_enabled = false,
    aa_crouch_flick_pitch_enabled = false,
    aa_crouch_extra_yaw_enabled = false,
    aa_crouch_flick_yaw_delay = 1.0,
    aa_crouch_flick_pitch_delay = 1.0,
    aa_crouch_yaw = 1,
    aa_crouch_yaw_custom = 0,
    aa_crouch_pitch = 1,
    aa_crouch_type = 1,
    aa_crouch_spin_dir = 1,
    aa_crouch_spin_speed = 30,
    aa_crouch_jitter_mode = 1,
    aa_crouch_jitter_degree = 30,
    aa_move_enabled = false,
    aa_move_at_target = false,
    aa_move_disable_on_use = false,
    aa_move_aa_types = 1,
    aa_move_flick_axis = 1,
    aa_move_flick_yaw_enabled = false,
    aa_move_flick_pitch_enabled = false,
    aa_move_extra_yaw_enabled = false,
    aa_move_flick_yaw_delay = 1.0,
    aa_move_flick_pitch_delay = 1.0,
    aa_move_yaw = 1,
    aa_move_yaw_custom = 0,
    aa_move_pitch = 1,
    aa_move_type = 1,
    aa_move_spin_dir = 1,
    aa_move_spin_speed = 30,
    aa_move_jitter_mode = 1,
    aa_move_jitter_degree = 30,
    aa_air_enabled = false,
    aa_air_at_target = false,
    aa_air_disable_on_use = false,
    aa_air_aa_types = 1,
    aa_air_flick_axis = 1,
    aa_air_flick_yaw_enabled = false,
    aa_air_flick_pitch_enabled = false,
    aa_air_extra_yaw_enabled = false,
    aa_air_flick_yaw_delay = 1.0,
    aa_air_flick_pitch_delay = 1.0,
    aa_air_yaw = 1,
    aa_air_yaw_custom = 0,
    aa_air_pitch = 1,
    aa_air_type = 1,
    aa_air_spin_dir = 1,
    aa_air_spin_speed = 30,
    aa_air_jitter_mode = 1,
    aa_air_jitter_degree = 30,
    aa_air_only_space = false,
    aa_air_space_threshold = 0.5,
    aa_air_duck = false,
    -- Chat spammer
    cs_enabled = false,
    cs_message = "euphoria p100 res",
    cs_interval = 5,
    cs_team_only = false,
    -- TrashTalk
    tt_enabled = false,
    tt_situations = {false, false},
    tt_phrases_mode = 1,
    tt_lang = 1,
    tt_sel_kill_en = {},
    tt_sel_kill_ru = {},
    tt_sel_death_en = {},
    tt_sel_death_ru = {},
    -- Background blur
    menu_background_enabled = false,
    blur_enabled = false,
    blur_opacity = 0.55,
    blur_speed = 8,
    blur_mode = 2,
    blur_particles_enabled = false,
    blur_particles = 1,
    particles_speed = 8,
    particles_move_speed = 1.0,
    osaa_enabled = false,
    osaa_editor_component = 1,
    osaa_offset = 0.20,
    osaa_yaw_enabled = false,
    osaa_yaw = 1,
    osaa_yaw_custom = 0,
    osaa_pitch_enabled = false,
    osaa_pitch = 1,
    osaa_type_enabled = false,
    osaa_type = 1,
    osaa_spin_dir = 1,
    osaa_spin_speed = 30,
    osaa_jitter_mode = 1,
    osaa_jitter_degree = 30,
    osaa_enemy_enabled = false,
    osaa_enemy_offset = 0,
    osaa_enemy_pitch = 1,
    -- Latency
    latency_enabled = false,
    latency_mode = 2,
    latency_pattern = 1,
    latency_value = 200,
    latency_min = 50,
    latency_max = 200,
    latency_interval = 500,
    latency_syscall = false
}

for key, value in pairs(state) do
    if type(value) == "boolean" then state[key] = false end
end


-- Latency native integration. Offsets are intentionally fixed in source.
local LATENCY_PING_OFFSET = 0x838 -- client.dll CCSPlayerController::m_iPing
local LATENCY_SMOOTHED_PING_OFFSET = 0 -- not present in the client controller schema
local latency_native = nil
local latency_ffi = nil
local latency_next_load_at = 0
local latency_visual_supported = false
local latency_runtime = {
    last_applied = -1,
    ramp_start = 0,
    pulse_start = 0,
    random_value = 0,
    last_random_update = -1,
    last_mode = 0,
    last_pattern = 0,
    syscall_applied = false,
    request_mode = 0,
    request_time = 0,
    retry_at = 0,
    native_status = 0,
    status_error_seen = false,
    shutdown_requested = false,
}
local custom_indicator_alpha = 255

-- Temporary Lua-side stage markers for Ping Spike / Local diagnosis.
-- Each stage is written once per script session to avoid per-frame log spam.
local latency_diag_seen = {}
local function latency_diag_mark(stage)
    local native = latency_native
    if not native or latency_diag_seen[stage] then return end
    latency_diag_seen[stage] = true
    api.protect(function()
        native.fp_latency_diag_mark(stage)
    end)
end
local LATENCY_RAMP_DURATION = 5.0
local LATENCY_PULSE_SPIKE_DURATION = 0.3

local function latency_load_native()
    local ffi_mod = rawget(_G, "ffi")
    if not ffi_mod then
        local require_ok, _, loaded = api.protect(function() return require("ffi") end)
        if require_ok and loaded then ffi_mod = loaded end
    end
    if not ffi_mod then return end

    local cdef_ok, cdef_error = api.protect(function()
        ffi_mod.cdef[[
            int  __cdecl fp_latency_set(int enabled, int added_rtt_ms);
            int  __cdecl fp_latency_request(int mode, int value);
            int  __cdecl fp_latency_status(void);
            int  __cdecl fp_latency_heartbeat(void);
            int  __cdecl fp_latency_diag_mark(int stage);
            int  __cdecl fp_latency_diag_mode(int mode);
            int  __cdecl fp_visual_ping_set(int enabled, int value);
            void __cdecl fp_visual_set_offsets(int ping_off, int smoothed_off);
            int  __cdecl fp_latency_set_syscall_hook(int enabled);
            int  __cdecl fp_shutdown(void);
        ]]
    end)
    if not cdef_ok and not tostring(cdef_error or ""):lower():find("redefin", 1, true) then
        return
    end

    -- Same path discovery strategy used by NameChanger.
    api.protect(function()
        ffi_mod.cdef[[
            unsigned int __stdcall GetCurrentDirectoryA(unsigned int, char*);
            unsigned int __stdcall GetModuleFileNameA(void*, char*, unsigned int);
            unsigned int __stdcall ExpandEnvironmentStringsA(const char*, char*, unsigned int);
            unsigned int __stdcall GetFileAttributesA(const char*);
        ]]
    end)

    local k32_ok, _, k32 = api.protect(function() return ffi_mod.load("kernel32") end)
    if not k32_ok or not k32 then return end

    local cwd = nil
    api.protect(function()
        local buf = ffi_mod.new("char[1024]")
        local len = k32.GetCurrentDirectoryA(1024, buf)
        if len > 0 and len < 1024 then cwd = ffi_mod.string(buf, len) end
    end)

    local exe_dir = nil
    api.protect(function()
        local buf = ffi_mod.new("char[1024]")
        local len = k32.GetModuleFileNameA(nil, buf, 1024)
        if len > 0 and len < 1024 then
            local full = ffi_mod.string(buf, len)
            exe_dir = full:match("^(.*)[/\\][^/\\]+$")
        end
    end)

    local function expand(env_str)
        local result = nil
        api.protect(function()
            local buf = ffi_mod.new("char[1024]")
            local len = k32.ExpandEnvironmentStringsA(env_str, buf, 1024)
            if len > 0 and len < 1024 then result = ffi_mod.string(buf, len - 1) end
        end)
        return result
    end

    local localappdata = expand("%LOCALAPPDATA%")
    local appdata = expand("%APPDATA%")
    local userprofile = expand("%USERPROFILE%")

    local candidates, seen = {}, {}
    local function add(path)
        if path and path ~= "" and not seen[path] then
            seen[path] = true
            candidates[#candidates + 1] = path
        end
    end

    if localappdata then
        add(localappdata .. "\\skeet\\native\\latency.dll")
        add(localappdata .. "/skeet/native/latency.dll")
        add(localappdata .. "\\skeet\\latency.dll")
        add(localappdata .. "/skeet/latency.dll")
    end
    if appdata then
        add(appdata .. "\\skeet\\native\\latency.dll")
        add(appdata .. "/skeet/native/latency.dll")
        add(appdata .. "\\skeet\\latency.dll")
        add(appdata .. "/skeet/latency.dll")
    end
    if userprofile then
        add(userprofile .. "\\AppData\\Local\\skeet\\native\\latency.dll")
        add(userprofile .. "/AppData/Local/skeet/native/latency.dll")
        add(userprofile .. "\\AppData\\Local\\skeet\\latency.dll")
        add(userprofile .. "/AppData/Local/skeet/latency.dll")
    end
    if cwd then
        add(cwd .. "\\native\\latency.dll")
        add(cwd .. "/native/latency.dll")
        add(cwd .. "\\latency.dll")
        add(cwd .. "/latency.dll")
    end
    if exe_dir then
        add(exe_dir .. "\\native\\latency.dll")
        add(exe_dir .. "/native/latency.dll")
        add(exe_dir .. "\\latency.dll")
        add(exe_dir .. "/latency.dll")
    end
    add("native/latency.dll")
    add("latency.dll")

    local INVALID_ATTRS = 0xFFFFFFFF
    local lib = nil
    for _, path in ipairs(candidates) do
        local attrs = INVALID_ATTRS
        api.protect(function()
            attrs = tonumber(k32.GetFileAttributesA(path)) or INVALID_ATTRS
        end)

        if attrs ~= INVALID_ATTRS and attrs ~= 4294967295 then
            local load_ok, _, library = api.protect(function() return ffi_mod.load(path) end)
            if load_ok and library then
                lib = library
                break
            end
        end
    end

    if not lib then return end
    latency_native = lib
    latency_ffi = ffi_mod
    latency_diag_mark(100) -- DLL loaded and assigned

    local probe_ok, _, probe_status = api.protect(function()
        return tonumber(latency_native.fp_latency_status())
    end)
    latency_visual_supported = probe_ok == true and probe_status ~= nil
    latency_diag_mark(101) -- native status export probe returned
    latency_diag_mark(latency_visual_supported and 103 or 104) -- API probe result

    api.protect(function()
        latency_native.fp_visual_set_offsets(LATENCY_PING_OFFSET, LATENCY_SMOOTHED_PING_OFFSET)
        -- One reset request only. The native export applies the immediate bypass
        -- before queuing worker cleanup.
        latency_native.fp_latency_request(0, 0)
        latency_native.fp_latency_set_syscall_hook(0)
    end)
    latency_runtime.shutdown_requested = false
    latency_diag_mark(102) -- DLL reset/initialization request returned
end

local function latency_clamp_int(value, minimum, maximum, fallback)
    local n = tonumber(value)
    if not n then n = fallback end
    n = math.floor(n + 0.5)
    if n < minimum then n = minimum end
    if n > maximum then n = maximum end
    return n
end

local function latency_unload_native()
    if not latency_native then
        latency_runtime.shutdown_requested = false
        latency_runtime.last_applied = -1
        latency_runtime.request_mode = 0
        latency_runtime.request_time = 0
        latency_runtime.retry_at = 0
        latency_runtime.native_status = 0
        latency_runtime.status_error_seen = false
        latency_runtime.syscall_applied = false
        return true
    end

    -- fp_shutdown immediately disables both network and Local writers, then
    -- queues joins/cleanup on the native controller thread. Keep the Lua FFI
    -- handle until the native status confirms completion; do not race the
    -- controller by dropping references immediately after enqueueing shutdown.
    if not latency_runtime.shutdown_requested then
        local ok, _, result = api.protect(function()
            return tonumber(latency_native.fp_shutdown())
        end)
        if ok and result == 1 then
            latency_runtime.shutdown_requested = true
        end
        return false
    end

    local status_ok, _, status = api.protect(function()
        return tonumber(latency_native.fp_latency_status())
    end)
    if not status_ok or status ~= 0 then
        return false
    end

    latency_native = nil
    latency_ffi = nil
    latency_visual_supported = false
    latency_runtime.last_applied = -1
    latency_runtime.last_mode = 0
    latency_runtime.last_pattern = 0
    latency_runtime.last_random_update = -1
    latency_runtime.syscall_applied = false
    latency_runtime.request_mode = 0
    latency_runtime.request_time = 0
    latency_runtime.retry_at = 0
    latency_runtime.native_status = 0
    latency_runtime.status_error_seen = false
    latency_runtime.shutdown_requested = false
    latency_next_load_at = 0

    api.protect(function()
        collectgarbage("collect")
        collectgarbage("collect")
    end)
    return true
end

local function latency_compute_value(now, mode, pattern, minimum, maximum, interval)
    if pattern == 1 then return latency_clamp_int(state.latency_value, 0, 1000, 200) end
    if pattern == 2 then
        if latency_runtime.last_random_update < 0
            or now - latency_runtime.last_random_update >= interval then
            latency_runtime.random_value = minimum + math.random() * (maximum - minimum)
            latency_runtime.last_random_update = now
        end
        return latency_runtime.random_value
    elseif pattern == 3 then
        local t = (now - latency_runtime.ramp_start) % LATENCY_RAMP_DURATION
        return minimum + (maximum - minimum) * (t / LATENCY_RAMP_DURATION)
    elseif pattern == 4 then
        local t = (now - latency_runtime.ramp_start) % LATENCY_RAMP_DURATION
        return maximum - (maximum - minimum) * (t / LATENCY_RAMP_DURATION)
    elseif pattern == 5 then
        local phase = (now - latency_runtime.pulse_start) % interval
        return phase < LATENCY_PULSE_SPIKE_DURATION and maximum or minimum
    end
    return maximum
end

local function latency_apply_value(value, mode, now)
    if not latency_native then return end
    local rounded = latency_clamp_int(value, 0, 1000, 0)
    if rounded == latency_runtime.last_applied
        and mode == latency_runtime.request_mode then
        return
    end
    if now < (latency_runtime.retry_at or 0) then return end

    local ok, _, result = api.protect(function()
        return tonumber(latency_native.fp_latency_request(mode, rounded))
    end)
    if ok and result == 1 then
        -- This records the accepted request, not completion. Native status is
        -- polled separately; the Lua/UI callback never waits for MinHook.
        latency_runtime.last_applied = rounded
        latency_runtime.request_mode = mode
        latency_runtime.request_time = now
    else
        latency_runtime.last_applied = -1
        latency_runtime.request_mode = 0
        latency_runtime.retry_at = now + 1.0
    end
end

local function latency_update()
    local enabled = state.latency_enabled == true
    if not enabled then
        if latency_native then latency_unload_native() end
        return
    end
    if latency_runtime.shutdown_requested then
        -- If the user re-enables Latency while a prior stop is still completing,
        -- wait for status=0, release the old FFI handle, then load on next paint.
        latency_unload_native()
        return
    end
    if not latency_native then
        local now = client.time()
        if now >= latency_next_load_at then
            latency_next_load_at = now + 3.0
            latency_load_native()
        end
    end
    if not latency_native then return end
    latency_diag_mark(1) -- enabled update reached a loaded native DLL
    latency_diag_mark(2) -- native loader returned; DLL handle exists

    local heartbeat_ok, _, heartbeat_result = api.protect(function()
        return tonumber(latency_native.fp_latency_heartbeat())
    end)
    if not heartbeat_ok then
        -- The native export call failed inside api.protect. Stage 15 is emitted once.
        latency_diag_mark(15)
    elseif heartbeat_result == nil then
        -- The call completed but api.protect returned no third result.
        latency_diag_mark(16)
    elseif heartbeat_result == 0 then
        -- The native status export below owns retry throttling after watchdog expiry.
        latency_diag_mark(14)
    end

    local status_ok, _, native_status = api.protect(function()
        return tonumber(latency_native.fp_latency_status())
    end)
    if status_ok and native_status ~= nil then
        latency_runtime.native_status = native_status
        if native_status == -1 then
            if not latency_runtime.status_error_seen then
                latency_runtime.status_error_seen = true
                latency_runtime.last_applied = -1
                latency_runtime.request_mode = 0
                latency_runtime.retry_at = client.time() + 1.0
            end
        else
            latency_runtime.status_error_seen = false
        end
    end

    local mode = latency_clamp_int(state.latency_mode, 1, 2, 1)
    latency_diag_mark(mode == 2 and 12 or 11) -- selected mode: Local or Ping Spike
    local pattern = latency_clamp_int(state.latency_pattern, 1, 5, 1)
    local minimum = latency_clamp_int(state.latency_min, 0, 1000, 50)
    local maximum = latency_clamp_int(state.latency_max, 0, 1000, 200)
    local interval = latency_clamp_int(state.latency_interval, 50, 5000, 500) / 1000
    if minimum > maximum then
        minimum = maximum
        state.latency_min = minimum
    end
    latency_diag_mark(3) -- mode/pattern/ranges computed

    if latency_runtime.last_mode ~= mode then
        -- Submit one asynchronous mode request. The resident native controller
        -- performs all joins, Local snapshot restoration and MinHook changes off
        -- the Lua/UI callback thread; fp_latency_status() confirms completion.
        latency_runtime.last_applied = -1
        latency_runtime.request_mode = 0
        latency_runtime.retry_at = 0
        latency_runtime.status_error_seen = false
        latency_runtime.last_mode = mode
    end

    if latency_runtime.last_pattern ~= pattern then
        latency_runtime.last_pattern = pattern
        local now = client.time()
        latency_runtime.ramp_start = now
        latency_runtime.pulse_start = now
        latency_runtime.last_random_update = -1
        latency_runtime.last_applied = -1
    end

    local hook_enabled = enabled and mode == 1 and state.latency_syscall == true
    if hook_enabled ~= latency_runtime.syscall_applied then
        api.protect(function()
            latency_native.fp_latency_set_syscall_hook(hook_enabled and 1 or 0)
        end)
        latency_runtime.syscall_applied = hook_enabled
    end
    latency_diag_mark(4) -- optional hook state processed

    local now = client.time()
    latency_diag_mark(5) -- client.time returned
    local value = latency_compute_value(now, mode, pattern, minimum, maximum, interval)
    latency_diag_mark(6) -- latency value computed

    local active_status = latency_runtime.native_status
    local mode_is_active = (mode == 1 and active_status == 1)
        or (mode == 2 and active_status == 2)
    local same_mode_request_pending = latency_runtime.request_mode == mode
        and latency_runtime.last_applied >= 0
    if mode_is_active or not same_mode_request_pending then
        latency_apply_value(value, mode, now)
    end
    latency_diag_mark(7) -- asynchronous mode request submitted or live value updated

    active_status = latency_runtime.native_status
    if (mode == 1 and active_status ~= 1) or (mode == 2 and active_status ~= 2) then
        latency_diag_mark(17) -- native mode transition is pending or failed
    end

    local me = entity.local_player()
    latency_diag_mark(8) -- entity.local_player returned
    if me and me.alive
        and type(renderer) == "table"
        and type(renderer.indicator) == "function" then

        api.protect(function()
            if mode == 1 and active_status == 1 then
                renderer.indicator(220, 220, 220,
                    custom_indicator_alpha, "PS")
            elseif mode == 2 and active_status == 2 then
                renderer.indicator(220, 220, 220,
                    custom_indicator_alpha, "PSL")
            end
        end)
    end
    latency_diag_mark(9) -- indicator branch returned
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

local AUTHOR_INFO = {
    nick    = "chr1stoss",
    tagline = "Euphoria  Skeet Multi",
    socials = {
        {key = "Discord",    url = "https://discord.com/users/chr1stxss"},
        {key = "Telegram",   url = "https://t.me/chr1stxss"},
        {key = "t.me/euphoria", url = "https://t.me/euphoria_skeet"},
        {key = "GitHub",     url = "https://github.com/chr1stoss"},
        {key = "YouTube",    url = "https://youtube.com/@chr1stxss"},
    },
}

local BUILD_INFO = {
    version  = "1.3.3.7",
    channel  = "stable",
    date     = "2026-12-13",
    filename = "euphoria.lua",
}

local author_avatar_tex = nil

SB.config_blob_loaded = true

do
    state.osaa_editor_component = math.max(1, math.min(3, math.floor(tonumber(state.osaa_editor_component) or 1)))
    state.osaa_enemy_offset = math.max(-89, math.min(89, tonumber(state.osaa_enemy_offset) or 0))
    state.osaa_enemy_pitch = math.max(1, math.min(5, math.floor(tonumber(state.osaa_enemy_pitch) or 1)))
end

SB.api_safe = function(fn)
    return api.protect(fn)
end

SB.play_import_sfx = function()
    if type(audio) == "table" and type(audio.play) == "function" then
        SB.api_safe(function()
            audio.play("sounds/euphoria_import_sfx.mp3", false)
        end)
    end
end

SB.play_failed_sfx = function()
    if type(audio) == "table" and type(audio.play) == "function" then
        SB.api_safe(function()
            audio.play("sounds/euphoria_failed_sfx.mp3", false)
        end)
    end
end

if type(audio) == "table" and type(audio.preload) == "function" then
    SB.api_safe(function()
        audio.preload("sounds/euphoria_import_sfx.mp3")
        audio.preload("sounds/euphoria_failed_sfx.mp3")
    end)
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

    if mode == 1 then return base_pool end

    local lang_lc = tostring(lang or "EN"):lower()
    if mode == 2 then

        local certain_key = "tt_certain_" .. situation .. "_" .. lang_lc
        local index = math.floor(tonumber(state[certain_key]) or 1)
        local phrase = base_pool[index]
        return phrase ~= nil and {phrase} or {}
    end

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

events.on("paint", function()
    local dt = render.frame_time()
    local menu_open = ui.is_menu_opened()

    local bt = (state.blur_enabled and menu_open) and 1 or 0
    local bspd = math.max(1, tonumber(state.blur_speed) or 8)
    blur_fade = blur_fade + (bt - blur_fade) * (1 - math.exp(-bspd * dt))
    if blur_fade < 0.005 then blur_fade = 0 end

    local blur_strength = (state.blur_enabled and menu_open)
        and math.max(0, math.min(1,
            (tonumber(state.blur_opacity) or 0.55) * blur_fade))
        or 0

    custom_indicator_alpha = math.max(0, math.min(255,
        math.floor(255 - 230 * blur_strength)))

    local pt = (state.blur_particles_enabled and menu_open) and 1 or 0
    local pspd = math.max(1, tonumber(state.particles_speed) or 8)
    particles_fade = particles_fade + (pt - particles_fade) * (1 - math.exp(-pspd * dt))
    if particles_fade < 0.005 then particles_fade = 0 end

    local sw, sh = render.screen_size()
    if not sw or not sh then return end

    local lp = entity.local_player()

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

-- Ragebot visual
local rbv_target, rbv_is_pen, rbv_init = nil, false, false
local rbv_pos = {x=0, y=0, z=0}
local rbv_expires = 0
SB.rbv_reset = function()
    rbv_target, rbv_is_pen, rbv_init, rbv_expires = nil, false, false, 0
end
events.on("shutdown", SB.rbv_reset)

events.on("pre_rage", function()
    if not (state.rbv_enabled and state.rbv_visual) then SB.rbv_reset(); return end

    -- These combat/entity APIs are native extension calls. Protect each boundary so
    -- a stale entity or unavailable hitbox cannot abort the Lua extension callback.
    local me_ok, _, me_origin = api.protect(function()
        local me = entity.local_player()
        if not me or not me.alive or not me.origin then return nil end
        return {x = tonumber(me.origin.x), y = tonumber(me.origin.y), z = tonumber(me.origin.z)}
    end)
    if not me_ok or type(me_origin) ~= "table"
        or not me_origin.x or not me_origin.y or not me_origin.z then
        SB.rbv_reset()
        return
    end

    local players_ok, _, players = api.protect(function() return entity.players(true) end)
    if not players_ok or type(players) ~= "table" then
        SB.rbv_reset()
        return
    end

    local best, best_s = nil, -math.huge
    for _, pl in ipairs(players) do
        local pl_ok, _, player_data = api.protect(function()
            if not pl or not pl.alive or not pl.id or not pl.origin then return nil end
            return {
                id = pl.id,
                x = tonumber(pl.origin.x),
                y = tonumber(pl.origin.y),
                z = tonumber(pl.origin.z),
            }
        end)
        if pl_ok and type(player_data) == "table"
            and player_data.x and player_data.y and player_data.z then
            local dx = player_data.x - me_origin.x
            local dy = player_data.y - me_origin.y
            local dz = player_data.z - me_origin.z
            if dx*dx + dy*dy + dz*dz < 4000*4000 then
                local hb_ok, _, hb = api.protect(function()
                    return combat.hitboxes(player_data.id)
                end)
                if hb_ok and type(hb) == "table" and type(hb.hitboxes) == "table" then
                    for _, h2 in ipairs(hb.hitboxes) do
                        local center_ok, _, raw_center, center_pos = api.protect(function()
                            local center = h2 and h2.center
                            if not center then return nil, nil end
                            local pos = {
                                x = tonumber(center.x),
                                y = tonumber(center.y),
                                z = tonumber(center.z),
                            }
                            if not pos.x or not pos.y or not pos.z then return nil, nil end
                            return center, pos
                        end)
                        if center_ok and raw_center and center_pos then
                            local dmg_ok, _, dmg = api.protect(function()
                                return combat.damage(player_data.id, raw_center, hb.tick)
                            end)
                            if dmg_ok and dmg ~= nil then
                                local info_ok, _, damage, penetrated, hitgroup = api.protect(function()
                                    return tonumber(dmg.damage), dmg.penetrated == true, tonumber(dmg.hitgroup)
                                end)
                                if info_ok and type(damage) == "number" then
                                    local score = damage
                                    if penetrated then score = score + 20 end
                                    if hitgroup == 1 then score = score + 40 end
                                    if score > best_s then
                                        best = {pos = center_pos, pen = penetrated}
                                        best_s = score
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if best then
        rbv_target = best.pos
        rbv_is_pen = best.pen
        local time_ok, _, now = api.protect(function() return client.time() end)
        if time_ok and type(now) == "number" then
            rbv_expires = now + (tonumber(state.rbv_hold) or 0.25)
        else
            SB.rbv_reset()
        end
    else
        SB.rbv_reset()
    end
end)

events.on("paint", function()
    if not (state.rbv_enabled and state.rbv_visual) then SB.rbv_reset(); return end
    if not rbv_target then return end

    local time_ok, _, now = api.protect(function() return client.time() end)
    if not time_ok or type(now) ~= "number" or now > rbv_expires then
        SB.rbv_reset()
        return
    end

    if not rbv_init then
        rbv_pos.x, rbv_pos.y, rbv_pos.z = rbv_target.x, rbv_target.y, rbv_target.z
        rbv_init = true
    else
        local frame_ok, _, frame_time = api.protect(function() return render.frame_time() end)
        frame_time = frame_ok and tonumber(frame_time) or nil
        if not frame_time or frame_time < 0 then return end
        local smooth = math.max(0.1, math.min(1.0, tonumber(state.rbv_smooth) or 0.7))
        local k = 1 - math.exp(-smooth * 20 * frame_time)
        rbv_pos.x = rbv_pos.x + (rbv_target.x - rbv_pos.x) * k
        rbv_pos.y = rbv_pos.y + (rbv_target.y - rbv_pos.y) * k
        rbv_pos.z = rbv_pos.z + (rbv_target.z - rbv_pos.z) * k
    end

    local screen_ok, _, sx, sy, on = api.protect(function()
        return render.world_to_screen(rbv_pos)
    end)
    if not screen_ok or not sx or not sy or not on then return end

    local sz = math.max(4, math.min(40, tonumber(state.rbv_sq_size) or 9))
    local half = sz * 0.5
    local b = rbv_is_pen and state.rbv_col_pen or state.rbv_col_blk
    if type(b) ~= "table" then return end
    local r, g, bl = tonumber(b.r), tonumber(b.g), tonumber(b.b)
    if not r or not g or not bl then return end
    api.protect(function()
        render.rect(sx - half, sy - half, sz, sz, {r, g, bl, 255}, false)
        render.rect(sx - half + 1, sy - half + 1, sz - 2, sz - 2, {r, g, bl, 80}, true)
    end)
end)

-- NAMECHANGER
local nc_data = nil
local NC_NEXT_INIT_AT = 0

local NC_STATUS = "init"

SB.nc_init = function()

    local ffi_mod = rawget(_G, "ffi")
    if not ffi_mod then
        local rok, _, r = api.protect(function() return require("ffi") end)
        if rok and r then ffi_mod = r end
    end
    if not ffi_mod then
        NC_STATUS = "no_ffi"
        return
    end

    api.protect(function() ffi_mod.cdef([[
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

    local cwd = nil
    api.protect(function()
        local buf = ffi_mod.new("char[1024]")
        local len = k32.GetCurrentDirectoryA(1024, buf)
        if len > 0 and len < 1024 then
            cwd = ffi_mod.string(buf, len)
        end
    end)

    local exe_dir = nil
    api.protect(function()
        local buf = ffi_mod.new("char[1024]")
        local len = k32.GetModuleFileNameA(nil, buf, 1024)
        if len > 0 and len < 1024 then
            local full = ffi_mod.string(buf, len)
            exe_dir = full:match("^(.*)[/\\][^/\\]+$")
        end
    end)

    local function expand(env_str)
        local result = nil
        api.protect(function()
            local buf = ffi_mod.new("char[1024]")
            local len = k32.ExpandEnvironmentStringsA(env_str, buf, 1024)
            if len > 0 and len < 1024 then
                result = ffi_mod.string(buf, len - 1)
            end
        end)
        return result
    end

    local localappdata = expand("%LOCALAPPDATA%")
    local appdata      = expand("%APPDATA%")
    local userprofile  = expand("%USERPROFILE%")

    local candidates = {}
    local seen = {}
    local function add(p)
        if p and p ~= "" and not seen[p] then
            seen[p] = true
            candidates[#candidates+1] = p
        end
    end

    if localappdata then
        add(localappdata .. "\\skeet\\native\\namechanger.dll")
        add(localappdata .. "/skeet/native/namechanger.dll")
        add(localappdata .. "\\skeet\\namechanger.dll")
    end

    if appdata then
        add(appdata .. "\\skeet\\native\\namechanger.dll")
        add(appdata .. "/skeet/native/namechanger.dll")
    end

    if userprofile then
        add(userprofile .. "\\AppData\\Local\\skeet\\native\\namechanger.dll")
        add(userprofile .. "/AppData/Local/skeet/native/namechanger.dll")
    end

    if cwd then
        add(cwd .. "\\native\\namechanger.dll")
        add(cwd .. "/native/namechanger.dll")
        add(cwd .. "\\namechanger.dll")
        add(cwd .. "/namechanger.dll")
    end

    if exe_dir then
        add(exe_dir .. "\\namechanger.dll")
        add(exe_dir .. "/namechanger.dll")
    end

    add(DLL_PATH)
    add("namechanger.dll")

    -- GetFileAttributesA (fast stat, no DLL loading)
    api.protect(function() ffi_mod.cdef("unsigned int __stdcall GetFileAttributesA(const char*);") end)

    local INVALID_ATTRS = 0xFFFFFFFF

    local lib, loaded_path = nil, nil
    for _, path in ipairs(candidates) do
        local attrs = INVALID_ATTRS
        api.protect(function()
            local a = k32.GetFileAttributesA(path)
            attrs = tonumber(a) or INVALID_ATTRS
        end)

        if attrs ~= INVALID_ATTRS and attrs ~= 4294967295 then
            local lok, _, loaded_lib = api.protect(function() return ffi_mod.load(path) end)
            if lok and loaded_lib then
                lib = loaded_lib
                loaded_path = path
                break
            end
        end
    end

    if not lib then
        NC_STATUS = "no_dll"
        return
    end

    local init_ok = api.protect(function() return lib.nc_init() end)
    if not init_ok then
        lib = nil
        NC_STATUS = "dll_init_failed"
        return
    end

    nc_data = {
        ffi = ffi_mod, path = loaded_path, lib = lib,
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

SB.nc_selector = function(t, selector_idx)
    local wrappers = {
        {"[", "]"}, {"{", "}"}, {"|", "|"}, {"<", ">"},
    }
    local pair = wrappers[selector_idx or 1] or wrappers[1]
    local chars = {}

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

    local wrap = (mode == 4) and 0
        or (cu.tag_wrap_enabled and (cu.tag_wrap or 1) or 0)
    local cursor = cu.nc_cursor or 1
    if cu.tag_on then
        local base = ""
        if cu.tag_source == 1 then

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

                    nc_data.selector_index = 1
                    nc_data.selector_last_sent = nil
                else nc_data.cached_frames = {SB.nc_wrap(base, wrap)} end
            end
            if mode == 4 and #nc_data.cached_frames > 1 then
                --      :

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

    --      cached_ui: nc_set  ,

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

SB.nc_unload = function()
    local data = nc_data
    if not data then return end
    data.alive = false
    SB.api_safe(function()
        data.lib.nc_set_clantag(data.buf_empty, data.buf_sep)
        data.lib.nc_disable()
    end)

    data.lib = nil
    data.ffi = nil
    nc_data = nil

    SB.api_safe(function()
        collectgarbage("collect")
        collectgarbage("collect")
    end)
    NC_STATUS = "disabled"
end

SB.nc_tick_paint = function()
    local now = client.time()
    if state.nc_on == true then
        if not nc_data then
            if now >= NC_NEXT_INIT_AT then
                NC_NEXT_INIT_AT = now + 3.0
                SB.nc_init()
                if not nc_data then
                    SB.api_safe(function()
                        collectgarbage("collect")
                        collectgarbage("collect")
                    end)
                end
            end
        end
    elseif nc_data then
        SB.nc_unload()
        return
    end
    if not nc_data or not nc_data.alive then return end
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

            local single_preset_index = math.floor(tonumber(state.nc_tag_single) or 1)
            local single_preset_key = "nc_pfx_" .. tostring(single_preset_index)
            cu.nc_pfx_single = state[single_preset_key] or 1
            state.nc_pfx_single = cu.nc_pfx_single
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
    SB.nc_unload()
end)

-- ANTI-AIM
local aa_rt = {
    flick_yaw_next = { aa_stand=nil, aa_crouch=nil, aa_move=nil, aa_air=nil },
    flick_pit_next = { aa_stand=nil, aa_crouch=nil, aa_move=nil, aa_air=nil },
    manual_arrows_checked_at = -1,
    manual_arrows_cached = false,
    native_spin_active = false,
    native_spin_speed = nil,
    native_spin_scan_at = -1,
    native_spin_applied_spin_field = nil,
    native_spin_applied_speed_field = nil,
    native_controls_scan_at = -1,
    pipeline_active = false,
    rotation_override_active = false,
    defensive_aa_active = false,
}

local function aa_random_flick_due(now, profile, next_times, upper_window, enabled)
    if not enabled then
        next_times[profile] = nil
        return false
    end

    local maximum = tonumber(upper_window) or 5.0
    maximum = math.max(0.5, math.min(10.0, maximum))
    local next_at = next_times[profile]
    if not next_at then
        next_times[profile] = now + 0.5 + math.random() * (maximum - 0.5)
        return false
    end

    if now < next_at then return false end
    next_times[profile] = now + 0.5 + math.random() * (maximum - 0.5)
    return true
end

-- Euphoria's UI combo is 1-based, but the native AA Pitch enum is 0-based:
-- Off=0, Down=1, Up=2, Zero=3, Jitter=4.
local AA_PITCH_MAP = { [1] = 0, [2] = 1, [3] = 2, [4] = 3, [5] = 4 }

local AA_RESERVED = {
    ["anti aim"] = true, ["anti-aim"] = true,
    ["rotation"] = true, ["aarotation"] = true, ["pitch mode"] = true, ["custom pitch"] = true,
    ["pitch"] = true, ["yaw"] = true, ["yaw mode"] = true,
    ["yaw offset"] = true, ["pitch offset"] = true,
    ["at target"] = true, ["attarget"] = true,
    ["disable on use"] = true, ["disableonuse"] = true,
    ["disable jitter in air"] = true, ["disablejitterinair"] = true,
    ["aa jitter"] = true, ["aajitter"] = true,
    ["jitter mode"] = true, ["jittermode"] = true,
    ["spin"] = true, ["spinspeed"] = true,
}
local AA_MODIFIERS = {}
local AA_ROTATION_FIELD = nil
local AA_NATIVE_SPIN_FIELD = nil
local AA_NATIVE_SPIN_SPEED_FIELD = nil
local AA_NATIVE_JITTER_FIELD = nil
local AA_NATIVE_JITTER_MODE_FIELD = nil
local AA_NATIVE_PITCH_FIELD = nil
local AA_NATIVE_AT_TARGET_FIELD = nil
local AA_NATIVE_DISABLE_ON_USE_FIELD = nil
SB.aa_manual_settings = {}
do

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

                if is_aa_cat and (nc == "rotation" or nc == "aarotation") then
                    AA_ROTATION_FIELD = {
                        cat = real_cat, name = real_name,
                        type = type_name, writable = f.writable,
                    }
                elseif is_aa_cat and nc == "spin" then
                    AA_NATIVE_SPIN_FIELD = {
                        cat = real_cat, name = real_name,
                        type = type_name, writable = f.writable,
                    }
                elseif is_aa_cat and nc == "spinspeed" then
                    AA_NATIVE_SPIN_SPEED_FIELD = {
                        cat = real_cat, name = real_name,
                        type = type_name, writable = f.writable,
                    }
                elseif is_aa_cat and nc == "aajitter" then
                    AA_NATIVE_JITTER_FIELD = { cat = real_cat, name = real_name, type = type_name, writable = f.writable }
                elseif is_aa_cat and nc == "jittermode" then
                    AA_NATIVE_JITTER_MODE_FIELD = { cat = real_cat, name = real_name, type = type_name, writable = f.writable }
                elseif is_aa_cat and nc == "pitch" then
                    AA_NATIVE_PITCH_FIELD = { cat = real_cat, name = real_name, type = type_name, writable = f.writable }
                elseif is_aa_cat and nc == "pitchmode" and not AA_NATIVE_PITCH_FIELD then
                    AA_NATIVE_PITCH_FIELD = { cat = real_cat, name = real_name, type = type_name, writable = f.writable }
                elseif is_aa_cat and nc == "attarget" then
                    AA_NATIVE_AT_TARGET_FIELD = { cat = real_cat, name = real_name, type = type_name, writable = f.writable }
                elseif is_aa_cat and nc == "disableonuse" then
                    AA_NATIVE_DISABLE_ON_USE_FIELD = { cat = real_cat, name = real_name, type = type_name, writable = f.writable }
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
    end
end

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
local function aa_rotation_target()
    local field = AA_ROTATION_FIELD
    if field then
        return field.cat, field.name, field
    end
    return "anti aim", "rotation", nil
end

SB.aa_reset_native_rotation = function()
    local category, name, field = aa_rotation_target()
    if field and field.writable == false then
        category, name, field = "anti aim", "rotation", nil
    end

    local set_ok, _, set_result = api.protect(function()
        return settings.set(category, name, 0)
    end)
    if set_ok and set_result ~= false then
        return true
    end

    -- Some loader builds expose override() but not settings.set(). Keep the
    -- native rotation at its neutral value instead of leaving the last AA value.
    local override_ok, _, override_result = api.protect(function()
        return settings.override(category, name, 0)
    end)
    return override_ok and override_result ~= false
end

SB.aa_set_rotation = function(value)
    local category, name, field = aa_rotation_target()
    if field and field.writable == false then
        category, name = "anti aim", "rotation"
    end

    local ok, _, result = api.protect(function()
        return settings.override(category, name, value)
    end)
    local applied = ok and result ~= false

    if value ~= nil then
        if applied then aa_rt.rotation_override_active = true end
    elseif aa_rt.rotation_override_active then
        local reset = SB.aa_reset_native_rotation()
        aa_rt.rotation_override_active = not (applied and reset)
    end

    return applied
end

SB.aa_refresh_native_spin_fields = function(force)
    local spin_is_real = AA_NATIVE_SPIN_FIELD and not AA_NATIVE_SPIN_FIELD.fallback
    local speed_is_real = AA_NATIVE_SPIN_SPEED_FIELD and not AA_NATIVE_SPIN_SPEED_FIELD.fallback
    if spin_is_real and speed_is_real then return true end

    local now = client.time()
    if not force and now - (aa_rt.native_spin_scan_at or -1) < 0.50 then
        return true
    end
    aa_rt.native_spin_scan_at = now

    local function compact_name(value)
        return tostring(value or ""):lower():gsub("[^%w]", "")
    end
    local ok, _, list = api.protect(function() return settings.list() end)
    if ok and type(list) == "table" then
        for _, field in ipairs(list) do
            if type(field) == "table" then
                local category = tostring(field.category or field.cat or "")
                local compact_category = compact_name(category .. " "
                    .. tostring(field.tab or "") .. " "
                    .. tostring(field.group or "") .. " "
                    .. tostring(field.section or ""))
                local is_aa_category = compact_category:find("antiaim", 1, true) ~= nil
                    or compact_category == "aa"
                    or compact_category:match("^aa[%w_]*") ~= nil
                if is_aa_category then
                    local name = tostring(field.name or field.label or "")
                    local compact_field_name = compact_name(name)
                    local descriptor = {
                        cat = category,
                        name = name,
                        type = tostring(field.type or ""):lower(),
                        writable = field.writable,
                    }
                    if compact_field_name == "spin"
                        and (not AA_NATIVE_SPIN_FIELD or AA_NATIVE_SPIN_FIELD.fallback) then
                        AA_NATIVE_SPIN_FIELD = descriptor
                    elseif compact_field_name == "spinspeed"
                        and (not AA_NATIVE_SPIN_SPEED_FIELD or AA_NATIVE_SPIN_SPEED_FIELD.fallback) then
                        AA_NATIVE_SPIN_SPEED_FIELD = descriptor
                    end
                end
            end
        end
    end

    -- Keep exact native labels as a fallback for builds that expose the controls
    -- only after the first settings.list() scan. Re-scan periodically while a
    -- fallback descriptor is in use, replacing it as soon as the real one appears.
    local fallback_category = (AA_ROTATION_FIELD and AA_ROTATION_FIELD.cat) or "anti aim"
    if not AA_NATIVE_SPIN_FIELD then
        AA_NATIVE_SPIN_FIELD = {
            cat = fallback_category, name = "Spin", type = "boolean", fallback = true,
        }
    end
    if not AA_NATIVE_SPIN_SPEED_FIELD then
        AA_NATIVE_SPIN_SPEED_FIELD = {
            cat = fallback_category, name = "Spin Speed", type = "slider", fallback = true,
        }
    end
    return AA_NATIVE_SPIN_FIELD ~= nil and AA_NATIVE_SPIN_SPEED_FIELD ~= nil
end

SB.aa_refresh_native_controls = function(force)
    local now = client.time()
    if not force and now - (aa_rt.native_controls_scan_at or -1) < 0.50 then return end
    aa_rt.native_controls_scan_at = now

    local function compact_name(value)
        return tostring(value or ""):lower():gsub("[^%w]", "")
    end
    local ok, _, list = api.protect(function() return settings.list() end)
    if not ok or type(list) ~= "table" then return end

    for _, field in ipairs(list) do
        if type(field) == "table" then
            local category = tostring(field.category or field.cat or "")
            local compact_category = compact_name(category .. " "
                .. tostring(field.tab or "") .. " "
                .. tostring(field.group or "") .. " "
                .. tostring(field.section or ""))
            local is_aa_category = compact_category:find("antiaim", 1, true) ~= nil
                or compact_category == "aa" or compact_category:match("^aa[%w_]*") ~= nil
            if is_aa_category then
                local name = tostring(field.name or field.label or "")
                local compact_field_name = compact_name(name)
                local descriptor = {
                    cat = category, name = name,
                    type = tostring(field.type or ""):lower(), writable = field.writable,
                }
                if compact_field_name == "aajitter" then AA_NATIVE_JITTER_FIELD = descriptor
                elseif compact_field_name == "jittermode" then AA_NATIVE_JITTER_MODE_FIELD = descriptor
                elseif compact_field_name == "pitch" then AA_NATIVE_PITCH_FIELD = descriptor
                elseif compact_field_name == "pitchmode" and not AA_NATIVE_PITCH_FIELD then AA_NATIVE_PITCH_FIELD = descriptor
                elseif compact_field_name == "attarget" then AA_NATIVE_AT_TARGET_FIELD = descriptor
                elseif compact_field_name == "disableonuse" then AA_NATIVE_DISABLE_ON_USE_FIELD = descriptor
                end
            end
        end
    end
end

SB.aa_set_native_control = function(field, value)
    if not field or field.writable == false then return false end
    local ok, _, result = api.protect(function()
        return settings.override(field.cat, field.name, value)
    end)
    return ok and result ~= false
end

SB.aa_update_native_controls = function(args)
    SB.aa_refresh_native_controls()
    args = args or {}

    local jitter_active = args.jitter_active == true
    if jitter_active then
        local degree = tonumber(args.jitter_degree) or 0
        degree = math.floor(math.max(0, math.min(180, degree)) + 0.5)
        local mode = math.floor(tonumber(args.jitter_mode) or 1)
        mode = math.max(1, math.min(4, mode))
        SB.aa_set_native_control(AA_NATIVE_JITTER_FIELD, degree)
        SB.aa_set_native_control(AA_NATIVE_JITTER_MODE_FIELD, mode)
    else
        SB.aa_set_native_control(AA_NATIVE_JITTER_FIELD, nil)
        SB.aa_set_native_control(AA_NATIVE_JITTER_MODE_FIELD, nil)
    end

    if args.pitch_active == true then
        local pitch_value = AA_PITCH_MAP[math.floor(tonumber(args.pitch) or 1)] or 0
        if args.pitch_flick == true then
            -- Flick only between native Down (1) and Up (2).
            pitch_value = (pitch_value == 1) and 2 or 1
        end
        SB.aa_set_native_control(AA_NATIVE_PITCH_FIELD, pitch_value)
    else
        SB.aa_set_native_control(AA_NATIVE_PITCH_FIELD, nil)
    end

    if args.base_active == true then
        if args.at_target_allowed == true then
            SB.aa_set_native_control(AA_NATIVE_AT_TARGET_FIELD, args.at_target == true)
        else
            SB.aa_set_native_control(AA_NATIVE_AT_TARGET_FIELD, nil)
        end
        SB.aa_set_native_control(AA_NATIVE_DISABLE_ON_USE_FIELD, args.disable_on_use == true)
    else
        SB.aa_set_native_control(AA_NATIVE_AT_TARGET_FIELD, nil)
        SB.aa_set_native_control(AA_NATIVE_DISABLE_ON_USE_FIELD, nil)
    end
end

SB.aa_update_native_spin = function(active, speed)
    active = active == true
    local function same_field(a, b)
        return a and b and a.cat == b.cat and a.name == b.name
    end
    local function clear_field(field)
        if field then
            api.protect(function()
                settings.override(field.cat, field.name, nil)
            end)
        end
    end

    if active then
        SB.aa_refresh_native_spin_fields()

        local spin_field = AA_NATIVE_SPIN_FIELD
        local speed_field = AA_NATIVE_SPIN_SPEED_FIELD
        local numeric_speed = tonumber(speed) or 0
        if numeric_speed < -180 then numeric_speed = -180
        elseif numeric_speed > 180 then numeric_speed = 180 end

        -- If a late settings.list() scan replaced a fallback descriptor,
        -- release the old override before applying the exact native field.
        if aa_rt.native_spin_applied_spin_field
            and not same_field(aa_rt.native_spin_applied_spin_field, spin_field) then
            clear_field(aa_rt.native_spin_applied_spin_field)
        end
        if aa_rt.native_spin_applied_speed_field
            and not same_field(aa_rt.native_spin_applied_speed_field, speed_field) then
            clear_field(aa_rt.native_spin_applied_speed_field)
        end

        if spin_field then
            api.protect(function()
                settings.override(spin_field.cat, spin_field.name, true)
            end)
            aa_rt.native_spin_applied_spin_field = spin_field
        end
        if speed_field then
            api.protect(function()
                settings.override(speed_field.cat, speed_field.name, numeric_speed)
            end)
            aa_rt.native_spin_applied_speed_field = speed_field
        end
        aa_rt.native_spin_active = true
        aa_rt.native_spin_speed = numeric_speed
    elseif aa_rt.native_spin_active then
        clear_field(aa_rt.native_spin_applied_spin_field or AA_NATIVE_SPIN_FIELD)
        clear_field(aa_rt.native_spin_applied_speed_field or AA_NATIVE_SPIN_SPEED_FIELD)
        aa_rt.native_spin_applied_spin_field = nil
        aa_rt.native_spin_applied_speed_field = nil
        aa_rt.native_spin_active = false
        aa_rt.native_spin_speed = nil
    end
end

SB.aa_update_defensive_state = function(active)
    aa_rt.defensive_aa_active = active == true
end

SB.aa_release = function()
    local was_active = aa_rt.pipeline_active == true
    local had_rotation_override = aa_rt.rotation_override_active == true
    aa_rt.pipeline_active = false
    SB.aa_update_native_spin(false)
    SB.aa_update_native_controls({})
    SB.aa_update_defensive_state(false)
    SB.aa_set_rotation(nil)
    if was_active and not had_rotation_override then
        aa_rt.rotation_override_active = not SB.aa_reset_native_rotation()
    end
    SB.aa_release_modifiers()
end

SB.aa_neutralize_for_state = function()
    local was_active = aa_rt.pipeline_active == true
    local had_rotation_override = aa_rt.rotation_override_active == true
    aa_rt.pipeline_active = false
    SB.aa_update_native_spin(false)
    SB.aa_update_native_controls({})
    SB.aa_update_defensive_state(false)
    SB.aa_set_rotation(nil)
    if was_active and not had_rotation_override then
        aa_rt.rotation_override_active = not SB.aa_reset_native_rotation()
    end
    SB.aa_release_modifiers()
end
SB.aa_get_state = function(me)
    if (me.flags & 1) == 0 then return "aa_air" end
    if (me.flags & 2) ~= 0 then return "aa_crouch" end
    local v = me.velocity
    if math.sqrt(v.x*v.x + v.y*v.y) > 20 then return "aa_move" end
    return "aa_stand"
end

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

SB.aa_is_local_game_event_user = function(ev)
    local userid = tonumber(ev and ev.userid)
    if userid == 0 then return true end
    if not userid then return false end

    local me = entity.local_player()
    if not me then return false end

    for _, key in ipairs({ "userid", "user_id" }) do
        local numeric = tonumber(me[key])
        if numeric ~= nil and numeric == userid then
            return true
        end
    end

    local local_index = tonumber(me.index or me.entindex or me.entity_index or me.id)
    if not local_index and entity and type(entity.get_local_player) == "function" then
        local ok, _, value = api.protect(function()
            return entity.get_local_player()
        end)
        if ok then local_index = tonumber(value) end
    end

    if local_index and client and type(client.userid_to_entindex) == "function" then
        local ok, _, event_index = api.protect(function()
            return client.userid_to_entindex(userid)
        end)
        if ok and tonumber(event_index) == local_index then
            return true
        end
    end

    return false
end

events.on("game_event", function(ev)
    if not ev then return end
    local userid = tonumber(ev.userid)
    local is_local_user = SB.aa_is_local_game_event_user(ev)

    if is_local_user then
        if ev.name == "weapon_fire" and state.osaa_enabled == true then
            local offset = tonumber(state.osaa_offset) or 0.20
            if offset < 0.05 then offset = 0.05 elseif offset > 1.0 then offset = 1.0 end

            -- Start OSAA Offset. Native Spin is applied in create_move using
            -- the native Spin / Spin Speed controls.
            aa_rt.osaa_until = client.time() + offset
        end
        return
    end

    if not userid or not state.osaa_enemy_enabled then return end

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
    local osaa_enemy_active = SB.aa_osaa_enemy_check(me, now)
    SB.aa_update_defensive_state(osaa_enemy_active == true)
    local osaa_active = state.osaa_enabled == true
        and now < (aa_rt.osaa_until or 0)

    local osaa_yaw_active = osaa_active and state.osaa_yaw_enabled ~= false
    local osaa_pitch_active = osaa_active and state.osaa_pitch_enabled ~= false
    local osaa_type_active = osaa_active and state.osaa_type_enabled ~= false
    local osaa_enemy_pitch_active = osaa_enemy_active == true

    if state.euphoria_enabled == true and sk == "aa_air" and state.aa_air_only_space then
        local space_down = false
        if client and type(client.key_down) == "function" then
            local ok, _, res = api.protect(function() return client.key_down(0x20) end)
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
        aa_rt.flick_yaw_next[sk] = nil
        aa_rt.flick_pit_next[sk] = nil
        SB.aa_neutralize_for_state()
        return
    end

    aa_rt.pipeline_active = true
    SB.aa_suppress_modifiers()

    local yaw_idx = osaa_yaw_active and state.osaa_yaw or state[sk .. "_yaw"]
    local native_at_target = base_profile_active and not osaa_yaw_active
        and state[sk .. "_at_target"] == true
    local base_yaw = nil
    if base_yaw == nil then
        -- Keep the Euphoria Left/Right presets aligned with the requested
        -- native Anti-Aim Rotation values. This shared mapping is used by
        -- every movement state and by OSAA; Defensive AA remains additive.
        if     yaw_idx == 1 then base_yaw = 180
        elseif yaw_idx == 2 then base_yaw = -72
        elseif yaw_idx == 3 then base_yaw = 72
        elseif yaw_idx == 4 then base_yaw = 0
        elseif osaa_yaw_active then base_yaw = state.osaa_yaw_custom
        else                      base_yaw = state[sk .. "_yaw_custom"] end
    end

    local aa_type = osaa_type_active and (state.osaa_type or 1) or (state[sk .. "_aa_types"] or 1)
    local yaw_aa_on = osaa_type_active or (base_profile_active and state[sk .. "_extra_yaw_enabled"] == true)
    local spin_on = yaw_aa_on and (aa_type == 1)
    local jitter_on = yaw_aa_on and (aa_type == 2)
    local type_prefix = osaa_type_active and "osaa" or sk
    local spin_direction = state[type_prefix .. "_spin_dir"] == 1 and -1 or 1
    local spin_magnitude = tonumber(state[type_prefix .. "_spin_speed"]) or 0
    spin_magnitude = math.floor(math.max(0, math.min(180, spin_magnitude)) + 0.5)
    local native_spin_speed = spin_magnitude * spin_direction
    SB.aa_update_native_spin(spin_on, native_spin_speed)
    local jitter_degree = tonumber(state[type_prefix .. "_jitter_degree"]) or 0
    local jitter_mode = tonumber(state[type_prefix .. "_jitter_mode"]) or 1
    local native_manual_arrows_active = SB.aa_manual_arrows_active(now)
    local flick_yaw_on = base_profile_active and not (osaa_yaw_active or osaa_type_active)
        and state[sk .. "_flick_yaw_enabled"] == true and not spin_on
    local flick_pit_on = base_profile_active and not (osaa_pitch_active or osaa_enemy_pitch_active)
        and state[sk .. "_flick_pitch_enabled"] == true
    local pitch_idx = osaa_pitch_active and state.osaa_pitch
        or osaa_enemy_pitch_active and state.osaa_enemy_pitch
        or state[sk .. "_pitch"]
    local flick_pit = aa_random_flick_due(
        now, sk, aa_rt.flick_pit_next, state[sk .. "_flick_pitch_delay"], flick_pit_on) and 1 or 0
    SB.aa_update_native_controls({
        jitter_active = jitter_on,
        jitter_degree = jitter_degree,
        jitter_mode = jitter_mode,
        pitch_active = base_profile_active or osaa_pitch_active or osaa_enemy_pitch_active,
        pitch = pitch_idx,
        pitch_flick = flick_pit ~= 0,
        base_active = base_profile_active,
        at_target_allowed = not osaa_yaw_active,
        at_target = native_at_target,
        disable_on_use = state[sk .. "_disable_on_use"] == true,
    })

    -- Random Flick (yaw)
    local flick_yaw = aa_random_flick_due(
        now, sk, aa_rt.flick_yaw_next, state[sk .. "_flick_yaw_delay"], flick_yaw_on) and 180 or 0

    local enemy_yaw_offset = osaa_enemy_active and (tonumber(state.osaa_enemy_offset) or 0) or 0

    local selected_yaw_active = (yaw_idx ~= nil) and not native_at_target
    local profile_yaw_active = base_profile_active and selected_yaw_active
    local script_yaw_active = profile_yaw_active
        or (osaa_yaw_active and selected_yaw_active)
        or spin_on or flick_yaw_on
    local apply_yaw_override = script_yaw_active or osaa_enemy_active
    local script_yaw_offset = script_yaw_active and (base_yaw + flick_yaw) or 0
    if native_manual_arrows_active and not spin_on then
        SB.aa_set_rotation(nil)
    elseif apply_yaw_override then
        -- Defensive AA is additive: with no Euphoria yaw profile active,
        -- zero leaves the native yaw direction untouched (e.g. Back), while
        -- -30 adds a further 30-degree turn to the left.
        SB.aa_set_rotation(math.normalize_angle(script_yaw_offset + enemy_yaw_offset))
    else
        SB.aa_set_rotation(nil)
    end

    -- Pitch is controlled through the native Anti-aimbot angles Pitch combo.

end)
events.on("paint", function()
    if type(renderer) ~= "table" or type(renderer.indicator) ~= "function" then return end
    local me = entity.local_player()
    if not me or not me.alive then return end
    if state.osaa_enabled == true then
        api.protect(function() renderer.indicator(156, 199, 40, custom_indicator_alpha, "OSAA") end)
    end
    if state.osaa_enemy_enabled == true then
        api.protect(function() renderer.indicator(156, 199, 40, custom_indicator_alpha, "DA") end)
    end
end)

events.on("shutdown", function()
    SB.aa_air_duck_release()
    SB.aa_release()
end)

-- UI HELPERS
SB.is_hover = function(m, x, y, w, h)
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
local TI = {}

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

local NATIVE_API = {}
SB.native_api_ref = NATIVE_API
NATIVE_API.color_labels = {
    rbv_col_pen = "Through color",
    rbv_col_blk = "Blocked color",
}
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
    aa_current_profile = nil, aa_last_profile = nil, aa_children_reserved = false,
    aa_loaded_profile = nil,
}
NATIVE_API.fake_mouse = { x = -100000, y = -100000, down = false, clicked = false, wheel = 0 }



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
    return "chr1_" .. NATIVE_API.clean_id(text) .. "_" .. NATIVE_API.hash(text)
end

NATIVE_API.diag_log = function() end

NATIVE_API.diag_feature_name = function()
    if state.euphoria_hub_enabled ~= true then return "Hub disabled" end
    local labels = NATIVE_API.hub_feature_labels or {}
    local index = math.max(1, math.min(math.max(1, #labels),
        math.floor(tonumber(state.euphoria_hub_feature) or 1)))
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

NATIVE_API.main_bind_control_list = {
    "euphoria_enabled",
    "osaa_enabled",
    "osaa_enemy_enabled",
    "latency_enabled",
    "nc_on",
    "cs_enabled",
    "tt_enabled",
    "rbv_enabled",
    "menu_background_enabled"
}
NATIVE_API.main_bind_control_keys = {}
SB.main_bindings = {}
SB.main_bindings_pending = {}
for _, bind_key in ipairs(NATIVE_API.main_bind_control_list) do
    NATIVE_API.main_bind_control_keys[bind_key] = true
    SB.main_bindings[bind_key] = {key = 0, mode = 0}
end

NATIVE_API.normalize_main_bind = function(binding)
    if type(binding) ~= "table" then return nil end
    local key = tonumber(binding.key)
    local mode = tonumber(binding.mode)
    if not key or key ~= key or key < 0 or key > 255 or key % 1 ~= 0 then return nil end
    if not mode or mode ~= mode or mode < 0 or mode > 3 or mode % 1 ~= 0 then return nil end
    return {key = key, mode = mode}
end

NATIVE_API.capture_main_bindings = function()
    local bindings = {}
    for _, bind_key in ipairs(NATIVE_API.main_bind_control_list) do
        local binding = NATIVE_API.normalize_main_bind(SB.main_bindings[bind_key]) or {key = 0, mode = 0}
        local ctrl = NATIVE_API.ui.controls[bind_key]
        if type(ctrl) == "table" and type(ctrl.id) == "string" then
            local read_ok, _, native_binding = api.protect(function()
                return ui.bind(ctrl.id)
            end)
            if read_ok then
                local current = NATIVE_API.normalize_main_bind(native_binding)
                if current then
                    binding = current
                    SB.main_bindings[bind_key] = {key = current.key, mode = current.mode}
                end
            end
        end
        bindings[bind_key] = {key = binding.key, mode = binding.mode}
    end
    return bindings
end

NATIVE_API.import_main_bindings = function(bindings)
    if type(bindings) ~= "table" then return 0 end
    local count = 0
    for bind_key, raw_binding in pairs(bindings) do
        if NATIVE_API.main_bind_control_keys[bind_key] then
            local binding = NATIVE_API.normalize_main_bind(raw_binding)
            if binding then
                SB.main_bindings[bind_key] = {key = binding.key, mode = binding.mode}
                SB.main_bindings_pending[bind_key] = true
                local ctrl = NATIVE_API.ui.controls[bind_key]
                if type(ctrl) == "table" and type(ctrl.id) == "string" then
                    local applied = api.protect(function()
                        return ui.bind(ctrl.id, binding.key, binding.mode)
                    end)
                    if applied then SB.main_bindings_pending[bind_key] = nil end
                end
                count = count + 1
            end
        end
    end
    return count
end


NATIVE_API.apply_main_bindings = function()
    for _, bind_key in ipairs(NATIVE_API.main_bind_control_list) do
        if SB.main_bindings_pending[bind_key] == true then
            local binding = NATIVE_API.normalize_main_bind(SB.main_bindings[bind_key])
            local ctrl = NATIVE_API.ui.controls[bind_key]
            if binding and type(ctrl) == "table" and type(ctrl.id) == "string" then
                local ok = api.protect(function()
                    return ui.bind(ctrl.id, binding.key, binding.mode)
                end)
                if ok then SB.main_bindings_pending[bind_key] = nil end
            end
        end
    end
end

NATIVE_API.bootstrap_bind_controls = function()
    local controls = {
        {"euphoria_enabled", "Anti-Aim Builder"},
        {"osaa_enabled", "On-shot-anti-aim"},
        {"osaa_enemy_enabled", "Defensive anti-aim"},
        {"latency_enabled", "Latency"},
        {"nc_on", "Name Changer"},
        {"cs_enabled", "Chat Spammer"},
        {"tt_enabled", "TrashTalk"},
        {"rbv_enabled", "Ragebot visual"},
        {"menu_background_enabled", "Menu Background"},
    }
    for _, item in ipairs(controls) do
        NATIVE_API.ensure_control("checkbox", item[1], item[2], state[item[1]] == true, nil, nil, nil, true)
    end

    -- Native cheat configs may persist key binds attached to these Lua controls.
    -- Clear them exactly once per script load; Lua's own import can reapply them later.
    if NATIVE_API.ui.main_bindings_reset_on_load ~= true then
        for _, bind_key in ipairs(NATIVE_API.main_bind_control_list) do
            local ctrl = NATIVE_API.ui.controls[bind_key]
            SB.main_bindings[bind_key] = {key = 0, mode = 0}
            SB.main_bindings_pending[bind_key] = nil
            if type(ctrl) == "table" and type(ctrl.id) == "string" then
                api.protect(function()
                    return ui.bind(ctrl.id, 0, 0)
                end)
            end
        end
        NATIVE_API.ui.main_bindings_reset_on_load = true
    end

    NATIVE_API.apply_main_bindings()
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
            elseif kind == "checkbox" and NATIVE_API.main_bind_control_keys[key] then
                local bind = NATIVE_API.normalize_main_bind(SB.main_bindings[key]) or {key = 0, mode = 0}
                return ui.create("checkbox", id, tostring(label), default, {
                    key = bind.key,
                    mode = bind.mode,
                })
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

    if reserve_only then
        ctrl.reserved_only = true
    else
        ctrl.reserved_only = nil
        NATIVE_API.ui.seen[key] = true
    end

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

            NATIVE_API.set_control_visible(ctrl, false)
            return nil
        end
        ctrl.attached_target = target_id
        newly_attached = true
    end

    if newly_attached and kind ~= "button" then
        if SB.config_blob_loaded then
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
    "enabled", "at_target", "disable_on_use", "yaw", "yaw_custom", "pitch",
    "extra_yaw_enabled", "aa_types", "spin_dir", "spin_speed",
    "jitter_mode", "jitter_degree", "flick_axis",
    "flick_yaw_enabled", "flick_pitch_enabled",
    "flick_yaw_delay", "flick_pitch_delay",
    "only_space", "space_threshold", "duck",
}

NATIVE_API.resolve_profile_key = function(key)
    return tostring(key)
end

NATIVE_API.load_aa_profile = function(profile)
    for _, suffix in ipairs(NATIVE_API.aa_profile_suffixes) do
        local source_key = profile .. "_" .. suffix
        local slot_key = "aa_slot_" .. suffix
        state[slot_key] = state[source_key] ~= nil and NATIVE_API.copy_value(state[source_key]) or nil
    end

    if profile ~= "aa_air" then
        state.aa_slot_only_space = false
        state.aa_slot_space_threshold = 0.5
        state.aa_slot_duck = false
    end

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
end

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

local EUPHORIA_CONFIG_SCOPE = "main"
local function EUPHORIA_CONFIG_OWNS_KEY(key)
    if type(key) ~= "string" then return false end
    if key:sub(1, 7) == "config_" or key:sub(1, 3) == "kb_"
        or key:sub(1, 8) == "aa_slot_" or key:find("__native_", 1, true) then return false end
    return key:sub(1, 3) == "aa_" or key:sub(1, 5) == "osaa_"
        or key == "euphoria_enabled"
        or key:sub(1, 4) == "rbv_" or key:sub(1, 8) == "latency_"
        or key:sub(1, 3) == "nc_" or key:sub(1, 3) == "cs_"
        or key:sub(1, 3) == "tt_" or key == "menu_background_enabled"
        or key:sub(1, 5) == "blur_" or key:sub(1, 10) == "particles_"
end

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

SB.config_prefix = "euphoria:"
SB.config_export = function()
    local keys = SB.config_key_list()
    local settings = {}
    for _, key in ipairs(keys) do
        settings[key] = NATIVE_API.copy_value(state[key])
    end
    local envelope = {
        format = "euphoria",
        version = 3,
        schema = SB.config_schema(keys),
        settings = settings,
        binds = NATIVE_API.capture_main_bindings(),
    }
    return SB.config_prefix .. SB.base64_encode(SB.json_encode(envelope))
end
SB.config_import = function(encoded)

    if type(encoded) ~= "string" or encoded:sub(1, #SB.config_prefix) ~= SB.config_prefix then
        error("wrong configuration prefix; expected " .. SB.config_prefix)
    end
    local encoded_json = encoded:sub(#SB.config_prefix + 1)
    if encoded_json == "" then error("clipboard config payload is empty") end
    local decoded = SB.base64_decode(encoded_json)
    if type(decoded) ~= "string" or decoded == "" then error("clipboard config is invalid Base64") end

    local count = 0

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
        end
    end

    local payload = SB.json_decode(decoded)
    if type(payload) ~= "table" or payload.format ~= "euphoria"
        or payload.version ~= 3 or type(payload.settings) ~= "table" then
        error("unsupported euphoria config format/version")
    end

    for key, value in pairs(payload.settings) do
        apply_setting(key, value)
    end

    count = count + NATIVE_API.import_main_bindings(payload.binds)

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

    NATIVE_API.ui.aa_loaded_profile = nil

    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        if ctrl and ctrl.kind ~= "button" and ctrl.attached_target and state[key] ~= nil then
            local push_ok, _, push_result = api.protect(function()
                return ui.set(ctrl.id, NATIVE_API.to_native_value(ctrl.kind, state[key]))
            end)
            if push_ok and push_result ~= false then
                NATIVE_API.ui.snapshots[key] = NATIVE_API.copy_value(state[key])
            end
        end
    end
    return count
end

SB.log = function() end

SB.begin_import = function()
    local read_ok, read_err, encoded = api.protect(function() return SB.clipboard_get() end)
    if not read_ok or type(encoded) ~= "string" or encoded == "" then
        SB.play_failed_sfx()
        SB.log("error", "Clipboard read failed: " .. tostring(read_err or "clipboard is empty"))
        return
    end

    if encoded:sub(1, #SB.config_prefix) ~= SB.config_prefix then
        SB.play_failed_sfx()
        SB.log("error", "Wrong config type. Expected prefix: " .. SB.config_prefix)
        return
    end
    local apply_ok, apply_err, count = api.protect(function() return SB.config_import(encoded) end)
    if not apply_ok then
        SB.play_failed_sfx()
        SB.log("error", "Import failed: " .. tostring(apply_err))
        return
    end
    if (tonumber(count) or 0) > 0 then
        SB.play_import_sfx()
        SB.log("ok", "Imported " .. tostring(count or 0) .. " settings/binds from clipboard.")
    else
        SB.play_failed_sfx()
        SB.log("error", "Import failed: no matching settings or binds were imported.")
    end
end

SB.begin_export = function()
    local build_ok, build_err, encoded, setting_count, bind_count = api.protect(function()
        local data = SB.config_export()
        return data, #SB.config_key_list(), #NATIVE_API.main_bind_control_list
    end)
    if not build_ok or type(encoded) ~= "string" then
        SB.log("error", "Config serialization failed: " .. tostring(build_err))
        return
    end
    local copy_ok, copy_err, copied, reason = api.protect(function() return SB.clipboard_set(encoded) end)
    if copy_ok and copied == true then
        SB.log("ok", "Exported " .. tostring(setting_count or 0) .. " settings and " .. tostring(bind_count or 0) .. " main binds. Prefix: " .. SB.config_prefix)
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

    reserve("slider", "yaw_custom", "Yaw angle", state[profile .. "_yaw_custom"] or 0, -180, 180)
    reserve("combo", "aa_types", "AA type", state[profile .. "_aa_types"] or 1, {"Spin", "Jitter"})
    reserve("combo", "spin_dir", "Around", state[profile .. "_spin_dir"] or 1, {"Left", "Right"})
    reserve("slider", "spin_speed", "Speed", state[profile .. "_spin_speed"] or 30, 0, 180)
    reserve("combo", "jitter_mode", "Mode", state[profile .. "_jitter_mode"] or 1,
        {"Center", "Offset", "Random", "Three Way"})
    reserve("slider", "jitter_degree", "Degree", state[profile .. "_jitter_degree"] or 30, 0, 180)
    reserve("checkbox", "disable_on_use", "Disable on Use", state[profile .. "_disable_on_use"] == true)
    reserve("combo", "flick_axis", "Random Flick", state[profile .. "_flick_axis"] or 1, {"Yaw", "Pitch"})
    reserve("checkbox", "flick_yaw_enabled", "Enabled", state[profile .. "_flick_yaw_enabled"] == true)
    reserve("slider", "flick_yaw_delay", "Flick interval window", state[profile .. "_flick_yaw_delay"] or 1.0, 0.5, 10.0)
    reserve("checkbox", "flick_pitch_enabled", "Enabled", state[profile .. "_flick_pitch_enabled"] == true)
    reserve("slider", "flick_pitch_delay", "Flick interval window", state[profile .. "_flick_pitch_delay"] or 1.0, 0.5, 10.0)

    NATIVE_API.ui.aa_children_reserved = true
end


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

NATIVE_API.reorder_namechanger_controls = function()
    if NATIVE_API.ui.namechanger_controls_reordered == true then return true end
    if not NATIVE_API.ui.controls["nc_steal_single"] then return false end

    local ordered_names = {
        "nc_on", "nc_type", "nc_steal_mode", "nc_steal_single",
        "nc_steal_multi__native_picker", "nc_steal_multi__native_toggle",
        "nc_steal_delay", "nc_name",
        "nc_tag_on", "nc_tag_source", "nc_tag_single",
        "nc_tag_presets__native_picker", "nc_tag_presets__native_toggle",
    }
    for i = 1, #NC_TAG_PRESETS do
        if NC_TAG_PRESETS[i].postfixes then
            ordered_names[#ordered_names + 1] = "nc_pfx_" .. tostring(i)
        end
    end
    local tail = {
        "nc_swap_delay", "nc_tag", "nc_tag_anim_enabled", "nc_tag_mode",
        "nc_cursor", "nc_selector_wrap", "nc_tag_spd", "nc_tag_wrap_enabled",
        "nc_tag_wrap", "nc_tag_pos",
    }
    for i = 1, #tail do ordered_names[#ordered_names + 1] = tail[i] end

    local rank = {}
    for i = 1, #ordered_names do rank[ordered_names[i]] = i end

    local entries, target_id, target_tab, target_group = {}, nil, nil, nil
    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        if type(key) == "string" and key:sub(1, 3) == "nc_"
            and type(ctrl) == "table" and ctrl.attached_target then
            if target_id == nil then
                target_id, target_tab, target_group = ctrl.attached_target, ctrl.target_tab, ctrl.target_group
            elseif ctrl.attached_target ~= target_id then
                return false
            end
            entries[#entries + 1] = { key = key, ctrl = ctrl }
        end
    end
    if #entries < 4 or not target_tab or not target_group then return false end

    table.sort(entries, function(a, b)
        local ar = rank[a.key] or 100000
        local br = rank[b.key] or 100000
        if ar == br then return a.key < b.key end
        return ar < br
    end)

    local detached = {}
    for i = 1, #entries do
        local entry = entries[i]
        local ok, _, result = api.protect(function()
            return ui.attach_menu(entry.ctrl.id, nil, nil)
        end)
        if not ok or result == false then

            for j = 1, #detached do
                local old = detached[j]
                local restored, _, restore_result = api.protect(function()
                    return ui.attach_menu(old.ctrl.id, target_tab, target_group)
                end)
                if restored and restore_result ~= false then old.ctrl.attached_target = target_id end
            end
            return false
        end
        entry.ctrl.attached_target = nil
        detached[#detached + 1] = entry
    end

    for i = 1, #entries do
        local entry = entries[i]
        local ok, _, result = api.protect(function()
            return ui.attach_menu(entry.ctrl.id, target_tab, target_group)
        end)
        if not ok or result == false then

            for j = 1, #entries do
                local item = entries[j]
                if item.ctrl.attached_target then
                    api.protect(function() ui.attach_menu(item.ctrl.id, nil, nil) end)
                    item.ctrl.attached_target = nil
                end
            end
            for j = 1, #entries do
                local item = entries[j]
                local restored, _, restore_result = api.protect(function()
                    return ui.attach_menu(item.ctrl.id, target_tab, target_group)
                end)
                if restored and restore_result ~= false then item.ctrl.attached_target = target_id end
            end
            return false
        end
        entry.ctrl.attached_target = target_id
    end

    NATIVE_API.ui.namechanger_controls_reordered = true
    return true
end

NATIVE_API.panels.defensive_aa = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    cy = SB.draw_checkbox(m, x, cy, "Defensive anti-aim", "osaa_enemy_enabled", dt)

    NATIVE_API.ensure_control("slider", "osaa_enemy_offset", "Yaw Offset", state.osaa_enemy_offset or 0,
        -89, 89, nil, true)
    NATIVE_API.ensure_control("combo", "osaa_enemy_pitch", "Pitch", state.osaa_enemy_pitch or 1,
        {"Off", "Down", "Up", "Zero", "Jitter"}, nil, nil, true)

    if state.osaa_enemy_enabled then
        cy = cy + 2
        cy = SB.draw_slider(m, ix, cy, "Yaw Offset", "osaa_enemy_offset", -89, 89, dt,
            function(v)
                local rounded = math.floor(v + 0.5)
                if rounded == 0 then return "0" end
                return string.format("%+d", rounded)
            end, iw)
        cy = SB.draw_combo(m, ix, cy, "Pitch", "osaa_enemy_pitch",
            {"Off", "Down", "Up", "Zero", "Jitter"}, jc, iw)
    else
        render.text(ix, cy + 1, "Configure Defensive anti-aim triggered by enemy shots", {145, 145, 145, 255})
        cy = cy + 24
    end
    return cy + 8
end

-- CONTENT FUNCTIONS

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
    NATIVE_API.ensure_control("color", control_key, (NATIVE_API.color_labels or {})[key] or key, state[key])
    if control_key ~= key then state[key] = NATIVE_API.copy_value(state[control_key]) end
end



NATIVE_API.panels.latency = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20

    cy = SB.draw_checkbox(m, x, cy, "Latency", "latency_enabled", dt)
    if state.latency_enabled ~= true then return cy end

    cy = SB.draw_combo(m, ix, cy, "Mode", "latency_mode",
        {"Ping Spike", "Local"}, jc, iw)
    cy = SB.draw_combo(m, ix, cy, "Pattern", "latency_pattern",
        {"Constant", "Random", "Ramp Up", "Ramp Down", "Pulse"}, jc, iw)

    local pattern = latency_clamp_int(state.latency_pattern, 1, 5, 1)
    if pattern == 1 then
        cy = SB.draw_slider(m, ix, cy, "Value (ms)", "latency_value", 0, 1000, dt,
            function(v) return string.format("%d ms", math.floor(v + 0.5)) end, iw)
    else
        cy = SB.draw_slider(m, ix, cy, "Min (ms)", "latency_min", 0, 1000, dt,
            function(v) return string.format("%d ms", math.floor(v + 0.5)) end, iw)
        cy = SB.draw_slider(m, ix, cy, "Max (ms)", "latency_max", 0, 1000, dt,
            function(v) return string.format("%d ms", math.floor(v + 0.5)) end, iw)
        if pattern == 2 or pattern == 5 then
            cy = SB.draw_slider(m, ix, cy, "Interval (ms)", "latency_interval", 50, 5000, dt,
                function(v) return string.format("%d ms", math.floor(v + 0.5)) end, iw)
        end
    end

    if latency_clamp_int(state.latency_mode, 1, 2, 1) == 1 then
        cy = SB.draw_checkbox(m, ix, cy, "Syscall hook (AFD)", "latency_syscall", dt)
    end
    return cy
end

NATIVE_API.panels.ragebot_visual = function(m, x, y, cw, dt)
    local cy = y

    cy = SB.draw_checkbox(m, x, cy, "Ragebot visual", "rbv_enabled", dt)
    if not state.rbv_enabled then return cy end

    cy = SB.draw_checkbox(m, x, cy, "Enable visuals", "rbv_visual", dt)
    if not state.rbv_visual then return cy end

    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16
    render.text(ix, cy, "Through color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "rbv_col_pen")
    picker_positions.rbv_col_pen = {x = btn_x, y = cy + 12}
    cy = cy + 22
    render.text(ix, cy, "Blocked color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "rbv_col_blk")
    picker_positions.rbv_col_blk = {x = btn_x, y = cy + 12}
    cy = cy + 22
    cy = SB.draw_slider(m, ix, cy, "Square Size", "rbv_sq_size", 4, 40, dt, nil, iw)
    cy = SB.draw_slider(m, ix, cy, "Smoothing", "rbv_smooth", 0.1, 1.0, dt,
        function(v) return string.format("%.2f", v) end, iw)
    cy = SB.draw_slider(m, ix, cy, "Marker Hold", "rbv_hold", 0.05, 2.0, dt,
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

    local valid_names = SB.nc_get_valid_names()
    local has_players = (#valid_names > 0)
    local preset_names = {}
    for i = 1, #NC_TAG_PRESETS do
        preset_names[i] = NC_TAG_PRESETS[i].name
    end

    NATIVE_API.ensure_control("combo", "nc_type", "Type", state.nc_type or 1,
        {"Default", "Stealer"}, nil, nil, true)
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

    NATIVE_API.ensure_control("checkbox", "nc_tag_on", "Clantag",
        state.nc_tag_on == true, nil, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_tag_source", "Clantag Source",
        state.nc_tag_source or 1, {"Script", "Certain", "Several", "Custom"}, nil, nil, true)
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
    NATIVE_API.ensure_control("checkbox", "nc_tag_anim_enabled", "Tag Animation",
        state.nc_tag_anim_enabled == true, nil, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_tag_mode", "Animation Type",
        state.nc_tag_mode or 1, {"Typing", "Jitter", "Sliding", "Selector"}, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_cursor", "Typing Cursor",
        state.nc_cursor or 1, CURSOR_CHARS, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_selector_wrap", "Selector Wrapper",
        state.nc_selector_wrap or 1, {"[]", "{}", "||", "<>"}, nil, nil, true)
    NATIVE_API.ensure_control("slider", "nc_tag_spd", "Tag Speed",
        state.nc_tag_spd or 0.15, 0.05, 1.0, nil, true)
    NATIVE_API.ensure_control("checkbox", "nc_tag_wrap_enabled", "Tag Wrapper",
        state.nc_tag_wrap_enabled == true, nil, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_tag_wrap", "Wrapper Style",
        state.nc_tag_wrap or 1, {"Square []", "Curly {}", "Angle <>", "Equals =="}, nil, nil, true)
    NATIVE_API.ensure_control("combo", "nc_tag_pos", "Tag Position",
        state.nc_tag_pos or 1, {"Before", "After"}, nil, nil, true)

    if state.nc_on ~= true then
        return cy
    end

    if not has_players and state.nc_type ~= 1 then
        state.nc_type = 1
    end

    local type_m = has_players and m or DEAD_MOUSE
    cy = SB.draw_combo(type_m, ix, cy, "Type", "nc_type", {"Default", "Stealer"}, jc, iw, not has_players)

    if not has_players then

        --    {160, 160, 160, 255})

    end

    if state.nc_type == 2 then
        cy = SB.draw_combo(m, ix, cy, "Stealer Mode", "nc_steal_mode", {"Certain", "Several"}, jc, iw)

        if not has_players then
            render.text(ix, cy, "No valid players found", {150,150,150,255})
            cy = cy + 22
        else

            if state.nc_steal_mode == 1 then
                if (state.nc_steal_single or 1) > #valid_names then
                    state.nc_steal_single = 1
                end
                if state.nc_steal_single < 1 then state.nc_steal_single = 1 end
                cy = SB.draw_combo(m, ix, cy, "Select Player", "nc_steal_single", valid_names, jc, iw)
            elseif state.nc_steal_mode == 2 then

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

    cy = SB.draw_checkbox(m, x, cy, "Clantag", "nc_tag_on", dt)
    if state.nc_tag_on ~= true then
        return cy
    end
    cy = SB.draw_combo(m, ix, cy, "Clantag Source", "nc_tag_source",
        {"Script", "Certain", "Several", "Custom"}, jc, iw)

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

    cy = SB.draw_checkbox(m, x, cy, "Tag Animation", "nc_tag_anim_enabled", dt)

    if tonumber(state.nc_tag_mode) == 5 then
        state.nc_tag_mode = 1
        local old_mode_ctrl = NATIVE_API.ui.controls["nc_tag_mode"]
        if old_mode_ctrl and old_mode_ctrl.id then
            api.protect(function() ui.set(old_mode_ctrl.id, 1) end)
        end
    end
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

    if state.nc_tag_anim_enabled and state.nc_tag_mode == 4 then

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

NATIVE_API.panels.aa_state = function(m, x, y, cw, dt, jc, sk)

    local cy = y
    local ix, iw = x + 20, cw - 20
    local function k(suffix) return "aa_slot_" .. suffix end
    local function reserve(kind, suffix, label, fallback, arg1, arg2)
        NATIVE_API.ensure_control(kind, k(suffix), label, fallback, arg1, arg2, nil, true)
    end

    cy = SB.draw_checkbox(m, x, cy, "Enabled", k("enabled"), dt)
    cy = SB.draw_checkbox(m, x, cy, "At target", k("at_target"), dt)
    cy = SB.draw_checkbox(m, x, cy, "Disable on Use", k("disable_on_use"), dt)
    cy = SB.draw_combo(m, ix, cy, "Yaw", k("yaw"),
        {"Off", "Left", "Right", "Back", "Custom"}, jc, iw)
    reserve("slider", "yaw_custom", "Yaw angle", 0, -180, 180)
    if state[k("yaw")] == 5 then
        cy = SB.draw_slider(m, ix, cy, "Yaw angle", k("yaw_custom"), -180, 180, dt,
            function(v) return string.format("%d", math.floor(v)) end, iw)
    end

    cy = SB.draw_combo(m, ix, cy, "Pitch", k("pitch"),
        {"Off", "Down", "Up", "Zero", "Jitter"}, jc, iw)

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
    reserve("slider", "jitter_degree", "Degree", 30, 0, 180)

    if state[k("extra_yaw_enabled")] == true then
        cy = SB.draw_combo(m, ix, cy, "AA type", k("aa_types"), {"Spin", "Jitter"}, jc, iw)
        local aa_type = tonumber(state[k("aa_types")]) or 1
        if aa_type == 1 then
            cy = SB.draw_combo(m, ix, cy, "Around", k("spin_dir"), {"Left", "Right"}, jc, iw)
            cy = SB.draw_slider(m, ix, cy, "Speed", k("spin_speed"), 0, 180, dt, nil, iw)
        elseif aa_type == 2 then
            cy = SB.draw_combo(m, ix, cy, "Mode", k("jitter_mode"),
                {"Center", "Offset", "Random", "Three Way"}, jc, iw)
            cy = SB.draw_slider(m, ix, cy, "Degree", k("jitter_degree"), 0, 180, dt,
                function(v) return string.format("%d", math.floor(v)) end, iw)
        end
    end

    cy = cy + 6
    reserve("combo", "flick_axis", "Random Flick", 1, {"Yaw", "Pitch"})
    reserve("checkbox", "flick_yaw_enabled", "Enabled", false)
    reserve("slider", "flick_yaw_delay", "Flick interval window", 1.0, 0.5, 10.0)
    reserve("checkbox", "flick_pitch_enabled", "Enabled", false)
    reserve("slider", "flick_pitch_delay", "Flick interval window", 1.0, 0.5, 10.0)

    cy = SB.draw_combo(m, ix, cy, "Random Flick", k("flick_axis"), {"Yaw", "Pitch"}, jc, iw)
    local flick_axis = math.floor(tonumber(state[k("flick_axis")]) or 1)
    flick_axis = math.max(1, math.min(2, flick_axis))
    local flick_enabled_key = flick_axis == 1 and k("flick_yaw_enabled") or k("flick_pitch_enabled")
    local flick_window_key = flick_axis == 1 and k("flick_yaw_delay") or k("flick_pitch_delay")
    cy = SB.draw_checkbox(m, ix, cy, "Enabled", flick_enabled_key, dt)
    if state[flick_enabled_key] == true then
        cy = SB.draw_slider(m, ix, cy, "Flick interval window", flick_window_key, 0.5, 10.0, dt,
            function(v) return string.format("%.2fs", v) end, iw)
    end
    return cy
end






SB.content_cs = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20

    cy = SB.draw_checkbox(m, x, cy, "Chat Spammer", "cs_enabled", dt)

    NATIVE_API.ensure_control("text", "cs_message", "Message",
        state.cs_message or "euphoria p100 res", nil, nil, nil, true)
    NATIVE_API.ensure_control("slider", "cs_interval", "Interval",
        state.cs_interval or 5, 1, 30, nil, true)
    NATIVE_API.ensure_control("checkbox", "cs_team_only", "Team chat only",
        state.cs_team_only == true, nil, nil, nil, true)

    if not state.cs_enabled then return cy end

    cy = SB.draw_text_input(m, ix, cy, "Message", "cs_message", iw, dt)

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

-- On-Shot Anti-Aim profile editor
NATIVE_API.panels.on_shot_aa = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20

    cy = SB.draw_checkbox(m, x, cy, "On-shot-anti-aim", "osaa_enabled", dt)
    if state.osaa_enabled then
        cy = cy + 2

        cy = SB.draw_slider(m, ix, cy, "OSAA Offset", "osaa_offset", 0.05, 1.0, dt,
            function(v) return string.format("%.2f", v) end, iw)
        cy = SB.draw_combo(m, ix, cy, "Edit component", "osaa_editor_component",
            {"Yaw", "Pitch", "AA-type"}, false, iw)

        local selected = math.floor(tonumber(state.osaa_editor_component) or 1)
        selected = math.max(1, math.min(3, selected))
        state.osaa_editor_component = selected

        if selected == 1 then
            cy = SB.draw_checkbox(m, ix, cy, "Enabled", "osaa_yaw_enabled", dt)
            cy = SB.draw_combo(m, ix, cy, "Yaw Direction", "osaa_yaw",
                {"Off", "Left", "Right", "Back", "Custom"}, false, iw)
            if state.osaa_yaw == 5 then
                cy = SB.draw_slider(m, ix, cy, "Yaw angle", "osaa_yaw_custom", -180, 180, dt,
                    function(v) return string.format("%d", math.floor(v + 0.5)) end, iw)
            end
        elseif selected == 2 then
            cy = SB.draw_checkbox(m, ix, cy, "Enabled", "osaa_pitch_enabled", dt)
            cy = SB.draw_combo(m, ix, cy, "Pitch Direction", "osaa_pitch",
                {"Off", "Down", "Up", "Zero", "Jitter"}, false, iw)
        else
            cy = SB.draw_checkbox(m, ix, cy, "Enabled", "osaa_type_enabled", dt)
            cy = SB.draw_combo(m, ix, cy, "AA-Type", "osaa_type", {"Spin", "Jitter"}, false, iw)
            if state.osaa_type == 1 then
                cy = SB.draw_combo(m, ix, cy, "Around", "osaa_spin_dir", {"Left", "Right"}, false, iw)
                cy = SB.draw_slider(m, ix, cy, "Speed", "osaa_spin_speed", 0, 180, dt, nil, iw)
            else
                cy = SB.draw_combo(m, ix, cy, "Mode", "osaa_jitter_mode",
                    {"Center", "Offset", "Random", "Three Way"}, false, iw)
                cy = SB.draw_slider(m, ix, cy, "Degree", "osaa_jitter_degree", 0, 180, dt,
                    function(v) return string.format("%d", math.floor(v + 0.5)) end, iw)
            end
        end
    else
        render.text(ix, cy + 1, "Configure the local On-shot-anti-aim", {145, 145, 145, 255})
        cy = cy + 24
    end

    return cy + 8
end

-- Messages (Chat Spammer + TrashTalk merged)
NATIVE_API.panels.messages = function(m, x, y, cw, dt, jc)
    local cy = y
    cy = SB.content_cs(m, x, cy, cw, dt, jc)
    cy = cy + 4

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

NATIVE_API.hub_feature_labels = {
    "Home", "Anti-Aim Builder", "On-shot-anti-aim", "Defensive anti-aim",
    "Latency", "NameChanger", "TrashTalk", "Ragebot visual", "Menu Background"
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
    cy = SB.draw_checkbox(m, x, cy, "Anti-Aim Builder", "euphoria_enabled", dt)
    if state.euphoria_enabled ~= true then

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
    NATIVE_API.button("home_import_button", "Import", function() SB.begin_import() end)
    NATIVE_API.button("home_export_button", "Export", function() SB.begin_export() end)
    return y + 52
end

NATIVE_API.hub_features = {
    function(m,x,y,w,dt) NATIVE_API.hub_draw_home(m,x,y,w,dt) end,
    function(m,x,y,w,dt) NATIVE_API.hub_draw_aa_profiles(m,x,y,w,dt) end,
    function(m,x,y,w,dt) NATIVE_API.panels.on_shot_aa(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.defensive_aa(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.latency(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.namechanger(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.messages(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.ragebot_visual(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.blur(m,x,y,w,dt,false) end,
}

NATIVE_API.reserve_latency_controls = function()
    NATIVE_API.ensure_control("checkbox", "latency_enabled", "Latency", state.latency_enabled == true,
        nil, nil, nil, true)
    NATIVE_API.ensure_control("combo", "latency_mode", "Mode", state.latency_mode or 1,
        {"Ping Spike", "Local"}, nil, nil, true)
    NATIVE_API.ensure_control("combo", "latency_pattern", "Pattern", state.latency_pattern or 1,
        {"Constant", "Random", "Ramp Up", "Ramp Down", "Pulse"}, nil, nil, true)
    NATIVE_API.ensure_control("slider", "latency_value", "Value (ms)", state.latency_value or 200,
        0, 1000, nil, true)
    NATIVE_API.ensure_control("slider", "latency_min", "Min (ms)", state.latency_min or 50,
        0, 1000, nil, true)
    NATIVE_API.ensure_control("slider", "latency_max", "Max (ms)", state.latency_max or 200,
        0, 1000, nil, true)
    NATIVE_API.ensure_control("slider", "latency_interval", "Interval (ms)", state.latency_interval or 500,
        50, 5000, nil, true)
    NATIVE_API.ensure_control("checkbox", "latency_syscall", "Syscall hook (AFD)",
        state.latency_syscall == true, nil, nil, nil, true)
end

NATIVE_API.reorder_latency_syscall_last = function()
    local ctrl = NATIVE_API.ui.controls["latency_syscall"]
    if not ctrl or not ctrl.attached_target then return false end
    local current_count = tonumber(NATIVE_API.ui.control_count) or 0
    if NATIVE_API.ui.latency_last_reordered_count == current_count then return true end

    local target_tab, target_group = ctrl.target_tab, ctrl.target_group
    if not target_tab or not target_group then return false end

    local detached, _, detach_result = api.protect(function()
        return ui.attach_menu(ctrl.id, nil, nil)
    end)
    if not detached or detach_result == false then
        NATIVE_API.ui.latency_last_reordered_count = current_count
        return false
    end
    ctrl.attached_target = nil

    local attached, _, attach_result = api.protect(function()
        return ui.attach_menu(ctrl.id, target_tab, target_group)
    end)
    if attached and attach_result ~= false then
        ctrl.attached_target = tostring(target_tab) .. "\31" .. tostring(target_group)
        ctrl.target_id = ctrl.attached_target
        ctrl.visible = nil
    else
        local restored, _, restore_result = api.protect(function()
            return ui.attach_menu(ctrl.id, target_tab, target_group)
        end)
        if restored and restore_result ~= false then
            ctrl.attached_target = tostring(target_tab) .. "\31" .. tostring(target_group)
            ctrl.target_id = ctrl.attached_target
            ctrl.visible = nil
        end
        NATIVE_API.ui.latency_last_reordered_count = current_count
        return false
    end

    NATIVE_API.ui.latency_last_reordered_count = current_count
    return true
end

NATIVE_API.reorder_hub_master_controls = function()
    if NATIVE_API.ui.hub_master_controls_reordered == true then return true end
    local group = NATIVE_API.ui.groups.euphoria_hub
    if type(group) ~= "table" or not group.tab or not group.group then return false end
    local target = tostring(group.tab) .. "\31" .. tostring(group.group)
    for _, key in ipairs(NATIVE_API.main_bind_control_list) do
        local ctrl = NATIVE_API.ui.controls[key]
        if ctrl and ctrl.id and ctrl.attached_target then
            local detached, _, detach_result = api.protect(function()
                return ui.attach_menu(ctrl.id, nil, nil)
            end)
            if not detached or detach_result == false then return false end
            ctrl.attached_target = nil
            local attached, _, attach_result = api.protect(function()
                return ui.attach_menu(ctrl.id, group.tab, group.group)
            end)
            if not attached or attach_result == false then
                api.protect(function() return ui.attach_menu(ctrl.id, group.tab, group.group) end)
                ctrl.attached_target = target
                return false
            end
            ctrl.attached_target = target
            ctrl.target_id = target
            ctrl.visible = nil
        end
    end
    NATIVE_API.ui.hub_master_controls_reordered = true
    return true
end

NATIVE_API.hub_scan_begin = function()
    NATIVE_API.ui.seen = {}
    NATIVE_API.ui.button_callbacks = {}
    NATIVE_API.pull_native_values()
    NATIVE_API.mode = true
    NATIVE_API.ui.current_group = "euphoria_hub"
    NATIVE_API.ensure_control("checkbox", "euphoria_hub_enabled", "----- euphoria -----", state.euphoria_hub_enabled == true)
    -- Create Function before the feature master checkboxes even while the
    -- hub is disabled. reserve_only keeps it hidden until the hub is enabled,
    -- but fixes the native menu's creation/attachment order permanently.
    NATIVE_API.ensure_control("combo", "euphoria_hub_feature", "Function", state.euphoria_hub_feature or 1,
        NATIVE_API.hub_feature_labels, nil, nil, state.euphoria_hub_enabled ~= true)
    NATIVE_API.bootstrap_bind_controls()
    if state.euphoria_hub_enabled == true then
        NATIVE_API.reorder_hub_master_controls()
        NATIVE_API.reserve_latency_controls()
    end
end

NATIVE_API.hub_scan_end = function()
    NATIVE_API.mode = false
    NATIVE_API.ui.current_group = nil
    NATIVE_API.push_native_values()
    NATIVE_API.apply_main_bindings()
    NATIVE_API.reorder_latency_syscall_last()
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

NATIVE_API.scan_native_controls = function(dt)
    if not NATIVE_API.hub_resolve_group() then return end
    NATIVE_API.hub_scan_begin()
    if state.euphoria_hub_enabled == true then
        local index = math.max(1, math.min(#NATIVE_API.hub_features,
            math.floor(tonumber(state.euphoria_hub_feature) or 1)))
        state.euphoria_hub_feature = index
        local draw = NATIVE_API.hub_features[index]
        if draw then draw(NATIVE_API.fake_mouse, -100000, -100000, 520, dt) end
    end
    NATIVE_API.hub_scan_end()
end

events.on("paint", function()
    local dt = render.frame_time()
    NATIVE_API.scan_native_controls(dt)
end)

events.on("paint", function()
    latency_update()
end)

events.on("shutdown", function()
    if latency_native and not latency_runtime.shutdown_requested then
        local ok, _, result = api.protect(function()
            return tonumber(latency_native.fp_shutdown())
        end)
        if ok and result == 1 then
            latency_runtime.shutdown_requested = true
        end
    end
end)
