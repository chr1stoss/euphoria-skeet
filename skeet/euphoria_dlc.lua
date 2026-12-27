-- Euphoria DLC Native SkeetRaze Lua build (separated feature set).
-- Build: euphoria-dlc-part-v1
-- @author chr1stoss
-- version: 1.3.3.7

local SB = {}

-- CONSTANTS

local picker_positions = {}

local state = {
    cb_autobuy = false,
    cb_weapons = false,
    cb_utility = false,
    combo_primary = 4,
    combo_primary_schema = 3,
    combo_secondary = 2,
    combo_armor = 2,
    multi_utility   = {false, false, false, false},
    multi_another   = {false, false},
    autobuy_multi_schema = 2,
    euphoria_dlc_hub_enabled = false,
    euphoria_dlc_hub_feature = 1,
    -- Backtrack
    bt_enabled = false,
    bt_mode = 1,
    bt_targets_mode = 1,
    bt_history = 1,
    bt_age = 200,
    bt_hc = 60,
    bt_fov = 180,
    bt_targets = 2,
    bt_records = 8,
    bt_queries = 24,
    bt_col_ok = {r = 90,  g = 220, b = 130, a = 255},
    bt_col_bad = {r = 255, g = 80,  b = 80,  a = 255},
    bt_info_col = {r = 255, g = 255, b = 255, a = 255},
    bt_info = false,
    bt_mult_all = 0.15,
    bt_mult_one = 1.00,
    -- Crosshair / penetration
    ch_enabled = false,
    ch_type = 3,
    ch_outline = false,
    ch_col_norm = {r = 255, g = 255, b = 255, a = 255},
    ch_col_pen = {r = 0,   g = 255, b = 100, a = 255},
    ch_col_enemy = {r = 255, g = 255, b = 255, a = 255},
    fos_enabled = false,
    fos_fov = 40,
    fos_color = {r = 255, g = 255, b = 255, a = 255},
    -- Trail
    tr_enabled = false,
    tr_height = 0,
    tr_len = 30,
    tr_life = 0.8,
    tr_width = 6,
    tr_rainbow = false,
    tr_color = {r = 255, g = 255, b = 255, a = 220},
    tr_fade = false,
    -- Local player halo (3D world-space ring)
    halo_enabled = false,
    halo_style = 1,
    halo_size = 12,
    halo_bloom = 5,
    halo_color = {r = 255, g = 255, b = 255, a = 255},
    halo_height = 8,
    halo_rotation = 1200,
    -- Enemy arrows
    ea_enabled = false,
    ea_offscreen = false,
    ea_radius = 140,
    ea_size = 11,
    ea_limit = 8,
    ea_dist = 3000,
    ea_eye = 64,
    ea_hp = false,
    ea_name = false,
    ea_fade = false,
    ea_by_health = false,
    ea_outline = false,
    ea_color = {r = 255, g = 120, b = 90,  a = 235},
    ea_hp_high = {r = 120, g = 220, b = 120, a = 255},
    ea_hp_low = {r = 255, g = 80,  b = 80,  a = 255},
    ea_outline_color = {r = 0, g = 0, b = 0, a = 160},
    ea_text_color = {r = 235, g = 240, b = 250, a = 255},
    ea_style = 1,
    ea_neon = false,
    ea_glow = 4,
    -- Watermark
    wm_enabled = false,
    wm_pos = 5,
    wm_size = 2,
    wm_pad = 3,
    wm_radius = 4,
    wm_bg_en = false,
    -- Autobuy delay
    buy_delay_enabled = false,
    buy_delay_value = 0.5,
    -- DoubleTap Indicator
    dt_ind_enabled = false,
    dt_ind_based_on = 1,
    dt_ind_type = 1,
    dt_ind_line_pos = 1,
    dt_ind_line_offset = 60,
    dt_ind_size = 40,
    dt_ind_thickness = 2,
    dt_ind_color = {r = 255, g = 255, b = 255, a = 255},
    dt_ind_takes = 1,
    dt_ind_screen_thickness = 4,
    dt_ind_screen_color = {r = 255, g = 255, b = 255, a = 255}
}

for key, value in pairs(state) do
    if type(value) == "boolean" then state[key] = false end
end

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
    filename = "euphoria_dlc.lua",
}

local author_avatar_tex = nil

SB.config_blob_loaded = true

SB.api_safe = function(fn)
    return api.protect(fn)
end

-- Force Scope Lines native settings integration.
local FOS_REMOVE_SCOPE_FIELD = nil
local FOS_SCOPED_FOV_FIELD = nil
local FOS_CUSTOM_SCOPE_FIELD = nil
local FOS_SCOPED_FOV_OVERRIDE_FIELD = nil
local FOS_NEXT_SETTINGS_SCAN = 0
local FOS_REMOVE_SCOPE_APPLIED = false
local FOS_APPLIED_FOV = nil
local FOS_CUSTOM_SCOPE_APPLIED = nil
local FOS_SCOPED_FOV_OVERRIDE_APPLIED = nil

local function FOS_compact(value)
    return tostring(value or ""):lower():gsub("[^%w]", "")
end

local function FOS_is_numeric_type(type_key)
    return type_key == "number" or type_key == "float" or type_key == "int"
        or type_key == "integer" or type_key == "slider"
end

local function FOS_is_boolean_type(type_key)
    return type_key == "boolean" or type_key == "bool"
        or type_key == "checkbox" or type_key == "switch" or type_key == "toggle"
end

local function FOS_name_ends_with(name_key, suffix)
    return name_key == suffix or name_key:sub(-#suffix) == suffix
end

local function FOS_resolve_native_settings(force)
    local now = client.time()
    if not force and now < FOS_NEXT_SETTINGS_SCAN
        and FOS_REMOVE_SCOPE_FIELD and FOS_SCOPED_FOV_FIELD
        and FOS_CUSTOM_SCOPE_FIELD and FOS_SCOPED_FOV_OVERRIDE_FIELD then
        return true
    end
    if not force and now < FOS_NEXT_SETTINGS_SCAN then return false end
    FOS_NEXT_SETTINGS_SCAN = now + 2.0

    local ok, _, fields = api.protect(function() return settings.list() end)
    if not ok or type(fields) ~= "table" then return false end

    local remove_scope, scoped_fov = nil, nil
    local custom_scope, scoped_fov_override = nil, nil
    local remove_scope_score, scoped_fov_score = -1, -1

    for _, field in ipairs(fields) do
        if type(field) == "table" then
            local category = tostring(field.category or "")
            local category_key = FOS_compact(category)
            local name_key = FOS_compact(field.name)
            local type_key = FOS_compact(field.type)
            local is_visual = category_key:find("visual", 1, true) ~= nil
            local is_effects = category_key:find("effects", 1, true) ~= nil
            local is_misc = category_key == "misc" or category_key == "miscellaneous"
                or category_key:find("misc", 1, true) ~= nil

            if field.writable == true then
                if is_visual and name_key == "removescope"
                    and (type_key == "boolean" or type_key == "bool" or type_key == "checkbox" or type_key == "switch") then
                    local score = is_effects and 2 or 1
                    if score > remove_scope_score then
                        remove_scope_score = score
                        remove_scope = {category = category, name = tostring(field.name)}
                    end
                elseif name_key == "scopedfov" and FOS_is_numeric_type(type_key) then
                    local score = (is_visual and 2 or 0) + (is_effects and 2 or 0)
                    if score > scoped_fov_score then
                        scoped_fov_score = score
                        scoped_fov = {category = category, name = tostring(field.name), value_type = type_key}
                    end
                end

                if FOS_is_boolean_type(type_key) and is_visual
                    and FOS_name_ends_with(name_key, "customscope") then
                    custom_scope = {category = category, name = tostring(field.name)}
                end

                if FOS_is_boolean_type(type_key) and is_misc
                    and FOS_name_ends_with(name_key, "scopedfovoverride") then
                    scoped_fov_override = {category = category, name = tostring(field.name)}
                end
            end
        end
    end

    if remove_scope then FOS_REMOVE_SCOPE_FIELD = remove_scope end
    if scoped_fov then FOS_SCOPED_FOV_FIELD = scoped_fov end
    if custom_scope then FOS_CUSTOM_SCOPE_FIELD = custom_scope end
    if scoped_fov_override then FOS_SCOPED_FOV_OVERRIDE_FIELD = scoped_fov_override end

    return FOS_REMOVE_SCOPE_FIELD ~= nil and FOS_SCOPED_FOV_FIELD ~= nil
end

local function FOS_set_remove_scope(enabled)
    local field = FOS_REMOVE_SCOPE_FIELD
    if not field then return false end
    enabled = enabled == true
    if enabled == FOS_REMOVE_SCOPE_APPLIED then return true end

    local ok = api.protect(function()
        settings.override(field.category, field.name, enabled and true or nil)
    end)
    if ok then FOS_REMOVE_SCOPE_APPLIED = enabled end
    return ok
end

local function FOS_set_scoped_fov(value)
    local field = FOS_SCOPED_FOV_FIELD
    if not field then return false end
    value = tonumber(value)
    if not value then return false end
    value = math.floor(value + 0.5)
    if field.value_type == "int" or field.value_type == "integer" then
        value = math.floor(value + 0.5)
    end
    if FOS_APPLIED_FOV == value then return true end

    local ok = api.protect(function()
        settings.override(field.category, field.name, value)
    end)
    if ok then FOS_APPLIED_FOV = value end
    return ok
end

local function FOS_release_scoped_fov()
    local field = FOS_SCOPED_FOV_FIELD
    if not field or FOS_APPLIED_FOV == nil then return end
    local ok = api.protect(function()
        settings.override(field.category, field.name, nil)
    end)
    if ok then FOS_APPLIED_FOV = nil end
end

local function FOS_set_custom_scope_off()
    local field = FOS_CUSTOM_SCOPE_FIELD
    if not field then return false end
    if FOS_CUSTOM_SCOPE_APPLIED == false then return true end
    local ok = api.protect(function()
        settings.override(field.category, field.name, false)
    end)
    if ok then FOS_CUSTOM_SCOPE_APPLIED = false end
    return ok
end

local function FOS_release_custom_scope()
    local field = FOS_CUSTOM_SCOPE_FIELD
    if not field or FOS_CUSTOM_SCOPE_APPLIED == nil then return end
    local ok = api.protect(function()
        settings.override(field.category, field.name, nil)
    end)
    if ok then FOS_CUSTOM_SCOPE_APPLIED = nil end
end

local function FOS_set_scoped_fov_override_off()
    local field = FOS_SCOPED_FOV_OVERRIDE_FIELD
    if not field then return false end
    if FOS_SCOPED_FOV_OVERRIDE_APPLIED == false then return true end
    local ok = api.protect(function()
        settings.override(field.category, field.name, false)
    end)
    if ok then FOS_SCOPED_FOV_OVERRIDE_APPLIED = false end
    return ok
end

local function FOS_release_scoped_fov_override()
    local field = FOS_SCOPED_FOV_OVERRIDE_FIELD
    if not field or FOS_SCOPED_FOV_OVERRIDE_APPLIED == nil then return end
    local ok = api.protect(function()
        settings.override(field.category, field.name, nil)
    end)
    if ok then FOS_SCOPED_FOV_OVERRIDE_APPLIED = nil end
end

local function FOS_get_combat_context()
    local ok, _, context = api.protect(function()
        return combat.context()
    end)
    if ok and type(context) == "table" and context.valid == true then
        return context
    end
    return nil
end

local function FOS_is_scoped(scope_info, combat_context)

    if type(combat_context) == "table" and combat_context.scoped == true then return true end
    local me = entity.local_player()
    if me and me.scoped == true then return true end
    return type(scope_info) == "table" and scope_info.scoped == true
end

local function FOS_get_active_weapon_item_id(context)
    if type(context) == "table" and context.valid == true then
        local item_id = tonumber(context.item_id)
        if item_id then return math.floor(item_id) end
    end

    local me = entity.local_player()
    if me and entity and type(entity.weapon) == "function" then
        local wok, _, weapon = api.protect(function()
            return entity.weapon(me.id)
        end)
        if wok and type(weapon) == "table" then
            local item_id = tonumber(weapon.item_id)
            if item_id then return math.floor(item_id) end
        end
    end
    return nil
end

local function FOS_should_draw_scope_lines(scope_info, combat_context, scoped)
    if not scoped then return false end
    local item_id = FOS_get_active_weapon_item_id(combat_context)
    if not item_id then return false end

    if item_id == 11 or item_id == 38 or item_id == 9 or item_id == 40 then
        return true
    end

    if item_id == 8 or item_id == 39 then
        return true
    end

    return false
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

-- Autobuy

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

        if prim == 2 then
            if me.team == 2 then add("buy g3sg1")
            elseif me.team == 3 then add("buy scar20") end
        elseif prim == 3 then add("buy awp")
        elseif prim == 4 then add("buy ssg08")
        elseif prim == 5 then add("buy ak47")
        elseif prim == 6 then add("buy m4a1_silencer")
        elseif prim == 7 then add("buy m4a1")
        elseif prim == 8 then add("buy negev") end

        local armor = math.floor(tonumber(state.combo_armor) or 1)
        if armor == 2 then add("buy vest")
        elseif armor == 3 then add("buy vesthelm") end

        local secondary = math.floor(tonumber(state.combo_secondary) or 1)
        if secondary == 2 then add("buy revolver")
        elseif secondary == 3 then add("buy deagle") end
    end

    local extras = type(state.multi_another) == "table" and state.multi_another or {}

    if state.cb_another and extras[2] and me.team == 3 then add("buy defuser") end

    if state.cb_utility then
        local u = type(state.multi_utility) == "table" and state.multi_utility or {}

        if u[1] then
            if me.team == 2 then add("buy molotov")
            elseif me.team == 3 then add("buy incgrenade") end
        end
        if u[2] then add("buy hegrenade") end
        if u[3] then add("buy smokegrenade") end
        if u[4] then add("buy flashbang") end
    end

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

    SB.bt_scan_tick()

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

    if not is_death_view and bt_chosen and bt_eye and state.bt_info then
        local tx, ty = render.world_to_screen(bt_chosen.point)
        if tx and ty then
            local label = string.format("bt %dms  hc %d%%",
                math.floor(bt_chosen.age + 0.5), math.floor(bt_chosen.hc + 0.5))
            render.text(tx + 10, ty - 14, label, info_col)
        end
    end
end)

-- Crosshair / penetration (integrated from standalone v35)
local CH = {
    NORMAL = 0, PEN = 1, ENEMY = 2,
    INTERVAL = 0.05, HOLD = 0.15,
}
local ch_state, ch_expires, ch_next = CH.NORMAL, 0, 0
local ch_last_cmd = 0
local ch_has_run = false

local ch_ffi = nil
local ch_native = nil
local ch_scratch = nil
local ch_native_ready = false
local ch_native_faulted = false
local ch_cached_weapon_id = nil
local ch_cached_weapon_supported = false
local function ch_protected(fn, limits)
    return api.protect(fn, limits)
end

local function ch_load_native()
    local ok, _, result = ch_protected(function()
        local ffi_mod = rawget(_G, "ffi")
        if not ffi_mod then
            local require_ok, _, loaded = ch_protected(function() return require("ffi") end)
            if require_ok then ffi_mod = loaded end
        end
        if not ffi_mod then error("FFI unavailable") end

        local cdef_ok, cdef_error = ch_protected(function()
            ffi_mod.cdef[[
                unsigned long __stdcall GetEnvironmentVariableW(const unsigned short*, unsigned short*, unsigned long);
                int __stdcall WideCharToMultiByte(unsigned int, unsigned long, const unsigned short*, int, char*, int, const char*, int*);
                unsigned int __cdecl crosshair_api_version(void);
                int __cdecl crosshair_self_test(void);
                int __cdecl crosshair_weapon_supported(int);
                int __cdecl crosshair_probe_first_surface(const float*, const float*, int, float, float);
                void __cdecl crosshair_shutdown(void);
            ]]
        end)
        if not cdef_ok and not tostring(cdef_error or ""):lower():find("redef", 1, true) then
            error("FFI declarations failed: " .. tostring(cdef_error))
        end

        local kernel32 = ffi_mod.load("kernel32.dll")
        local env_name = ffi_mod.new("unsigned short[13]", {76,79,67,65,76,65,80,80,68,65,84,65,0})
        local wide_buffer = ffi_mod.new("unsigned short[32768]")
        local wide_length = tonumber(kernel32.GetEnvironmentVariableW(env_name, wide_buffer, 32768))
        if not wide_length or wide_length <= 0 or wide_length >= 32768 then error("LOCALAPPDATA unavailable") end
        local utf8_length = tonumber(kernel32.WideCharToMultiByte(65001, 0, wide_buffer, wide_length, nil, 0, nil, nil))
        if not utf8_length or utf8_length <= 0 or utf8_length > 131072 then error("LOCALAPPDATA conversion failed") end
        local utf8_buffer = ffi_mod.new("char[?]", utf8_length + 1)
        local converted = tonumber(kernel32.WideCharToMultiByte(65001, 0, wide_buffer, wide_length,
            utf8_buffer, utf8_length, nil, nil))
        if converted ~= utf8_length then error("LOCALAPPDATA conversion incomplete") end

        local path = ffi_mod.string(utf8_buffer, utf8_length) .. "/skeet/native/penetration.dll"
        local library = ffi_mod.load(path)
        local version = tonumber(library.crosshair_api_version())
        if version ~= 35 then error("penetration.dll API mismatch: " .. tostring(version)) end
        if tonumber(library.crosshair_self_test()) ~= 1 then error("penetration.dll self-test failed") end

        return {
            ffi = ffi_mod,
            library = library,
            scratch = {eye = ffi_mod.new("float[3]"), forward = ffi_mod.new("float[3]")},
        }
    end, {instructions = 2000000, time_ms = 250})

    if not ok or type(result) ~= "table" then
        ch_native_ready = false
        ch_native_faulted = false
        ch_native = nil
        ch_scratch = nil
        ch_ffi = nil
        return false
    end
    ch_ffi = result.ffi
    ch_native = result.library
    ch_scratch = result.scratch
    ch_native_ready = true
    ch_native_faulted = false
    ch_cached_weapon_id = nil
    ch_cached_weapon_supported = false
    return true
end

local function valid_vector3(value)
    return value ~= nil
        and tonumber(value.x) ~= nil
        and tonumber(value.y) ~= nil
        and tonumber(value.z) ~= nil
end

local function ray_sphere_entry(eye, forward, center, radius)
    local mx = eye.x - center.x
    local my = eye.y - center.y
    local mz = eye.z - center.z
    local b = mx * forward.x + my * forward.y + mz * forward.z
    local c = mx * mx + my * my + mz * mz - radius * radius
    if c <= 0 then return 0 end
    local h = b * b - c
    if h < 0 then return nil end
    local t = -b - math.sqrt(h)
    if t < 0 then return nil end
    return t
end

local function lua_ray_hit(eye, forward, hitbox, max_distance)
    if not valid_vector3(hitbox.capsule_a)
        or not valid_vector3(hitbox.capsule_b) then
        return false, 0
    end

    local radius = tonumber(hitbox.radius) or 0
    if radius <= 0 then return false, 0 end

    local ax, ay, az = hitbox.capsule_a.x, hitbox.capsule_a.y, hitbox.capsule_a.z
    local bx, by, bz = hitbox.capsule_b.x, hitbox.capsule_b.y, hitbox.capsule_b.z
    local bax, bay, baz = bx - ax, by - ay, bz - az
    local oax, oay, oaz = eye.x - ax, eye.y - ay, eye.z - az

    local baba = bax * bax + bay * bay + baz * baz
    if baba <= 1e-8 then
        local t = ray_sphere_entry(eye, forward, hitbox.capsule_a, radius)
        return t ~= nil and t <= max_distance, t or 0
    end

    local eye_projection = (oax * bax + oay * bay + oaz * baz) / baba
    if eye_projection < 0 then eye_projection = 0 elseif eye_projection > 1 then eye_projection = 1 end
    local eye_dx = oax - eye_projection * bax
    local eye_dy = oay - eye_projection * bay
    local eye_dz = oaz - eye_projection * baz
    if eye_dx * eye_dx + eye_dy * eye_dy + eye_dz * eye_dz <= radius * radius then
        return true, 0
    end

    local bard = bax * forward.x + bay * forward.y + baz * forward.z
    local baoa = bax * oax + bay * oay + baz * oaz
    local rdoa = forward.x * oax + forward.y * oay + forward.z * oaz
    local oaoa = oax * oax + oay * oay + oaz * oaz
    local aa = baba - bard * bard
    local bb = baba * rdoa - baoa * bard
    local cc = baba * oaoa - baoa * baoa - radius * radius * baba
    local h = bb * bb - aa * cc

    local best = nil
    if aa > 1e-8 and h >= 0 then
        local t = (-bb - math.sqrt(h)) / aa
        local y = baoa + t * bard
        if t >= 0 and y > 0 and y < baba then
            best = t
        end
    end

    local ta = ray_sphere_entry(eye, forward, hitbox.capsule_a, radius)
    if ta ~= nil then
        local ya = baoa + ta * bard
        if ya <= 0 and (best == nil or ta < best) then best = ta end
    end

    local tb = ray_sphere_entry(eye, forward, hitbox.capsule_b, radius)
    if tb ~= nil then
        local yb = baoa + tb * bard
        if yb >= baba and (best == nil or tb < best) then best = tb end
    end

    if best == nil or best > max_distance then return false, 0 end
    return true, best
end

local function scan_enemy_target(eye, forward, max_distance)
    local ok, _, players = ch_protected(function()
        return entity.players(true)
    end)
    if not ok or type(players) ~= "table" then return nil end

    local best = nil
    for _, player in ipairs(players) do
        if player.alive == true and player.id ~= nil and valid_vector3(player.origin) then
            local dx = player.origin.x - eye.x
            local dy = player.origin.y - eye.y
            local dz = player.origin.z - eye.z
            local broadphase_range = max_distance + 128.0
            if dx * dx + dy * dy + dz * dz < broadphase_range * broadphase_range then
                local hitboxes_ok, _, hitbox_data = ch_protected(function()
                    return combat.hitboxes(player.id)
                end)
                if hitboxes_ok and hitbox_data and type(hitbox_data.hitboxes) == "table" then
                    for _, hitbox in ipairs(hitbox_data.hitboxes) do
                        local hit, distance = lua_ray_hit(eye, forward, hitbox, max_distance)
                        if hit and (best == nil or distance < best.distance) then
                            best = {distance = distance}
                        end
                    end
                end
            end
        end
    end
    return best
end

local function scan_crosshair()
    local context = combat.context()
    local command = cmd.get()
    if not context or context.valid ~= true or not command or not command.angles or not context.eye then
        return CH.NORMAL
    end

    local eye = context.eye
    local forward = math.angle_vectors(command.angles)
    if not forward or not forward.x or not forward.y or not forward.z then
        return CH.NORMAL
    end
    local forward_length = math.sqrt(
        forward.x * forward.x + forward.y * forward.y + forward.z * forward.z)
    if forward_length <= 1e-8 then return CH.NORMAL end
    forward = {
        x = forward.x / forward_length,
        y = forward.y / forward_length,
        z = forward.z / forward_length,
    }

    local current_item_id = tonumber(context.item_id) or -1
    local weapon_range = tonumber(context.range) or 0

    if not ch_native_ready or ch_native_faulted or not ch_native or not ch_scratch
        or weapon_range <= 1 then
        return CH.NORMAL
    end

    if current_item_id ~= ch_cached_weapon_id then
        ch_cached_weapon_id = current_item_id
        local supported_ok, _, supported = ch_protected(function()
            return ch_native.crosshair_weapon_supported(current_item_id)
        end)
        ch_cached_weapon_supported = supported_ok and tonumber(supported) == 1 or false
    end
    if not ch_cached_weapon_supported then
        return CH.NORMAL
    end

    -- Find the nearest geometric hitbox candidate. The native world-only trace
    -- below decides whether that candidate is directly visible or separated
    -- from the eye by a penetrable/blocked surface.
    local target = scan_enemy_target(eye, forward, weapon_range)
    -- DLL traces the complete weapon range so UpdateValue fractions share the
    -- same scale as BulletStats.range. target.distance is passed only as a
    -- cutoff: surfaces behind a directly visible target are ignored.
    local probe_distance = target and target.distance or weapon_range
    if not probe_distance or probe_distance <= 0 or probe_distance > weapon_range then
        return CH.NORMAL
    end

    local scratch = ch_scratch
    scratch.eye[0], scratch.eye[1], scratch.eye[2] = eye.x, eye.y, eye.z
    scratch.forward[0], scratch.forward[1], scratch.forward[2] = forward.x, forward.y, forward.z

    -- The DLL export is noexcept and has its own C++/SEH fault boundary.
    -- Keep this as a direct FFI call: wrapping the native call in api.protect()
    -- regressed v20 at the FFI/protection boundary on the first AWP probe.
    local probe_result = ch_native.crosshair_probe_first_surface(
        scratch.eye, scratch.forward, current_item_id, probe_distance, weapon_range)
    local probe_value = tonumber(probe_result)
    if probe_value == 1 then
        return CH.PEN
    end
    if probe_value == 0 and target then
        return CH.ENEMY
    end

    -- Status 2 means a solid first surface blocks this weapon. It must never
    -- be misreported as an enemy hit merely because a hitbox is behind it.
    return CH.NORMAL
end


ch_load_native()

events.on("pre_rage", function()
    ch_last_cmd = client.time()
    ch_has_run = true
    if not state.ch_enabled then ch_state = CH.NORMAL; return end
    local now = client.time()
    if now < ch_next then return end
    ch_next = now + CH.INTERVAL
    local result = scan_crosshair()
    ch_state = type(result) == "number" and result or CH.NORMAL
    ch_expires = now + CH.HOLD
end)

events.on("shutdown", function()
    if ch_native then api.protect(function() ch_native.crosshair_shutdown() end) end
    ch_scratch = nil
    ch_native = nil
    ch_native_ready = false
    ch_native_faulted = false
    ch_cached_weapon_id = nil
    ch_cached_weapon_supported = false
    ch_ffi = nil
    api.protect(function()
        collectgarbage("collect")
        collectgarbage("collect")
    end)
end)

events.on("paint", function()
    local scope_info = nil
    if type(scope) == "table" and type(scope.state) == "function" then
        local ok, _, snapshot = api.protect(function() return scope.state() end)
        if ok and type(snapshot) == "table" then scope_info = snapshot end
    end
    local combat_context = FOS_get_combat_context()
    local scoped = FOS_is_scoped(scope_info, combat_context)
    FOS_resolve_native_settings(false)

    if state.fos_enabled == true then
        FOS_set_remove_scope(true)
        FOS_set_custom_scope_off()
        FOS_release_scoped_fov_override()

        FOS_set_scoped_fov(state.fos_fov or 40)

        if FOS_should_draw_scope_lines(scope_info, combat_context, scoped)
            and (not ui or type(ui.is_menu_opened) ~= "function" or not ui.is_menu_opened()) then
            local sw, sh = render.screen_size()
            if sw and sh and sw > 0 and sh > 0 then
                local c = state.fos_color or {r=255,g=255,b=255,a=255}
                local rgba = {
                    math.max(0, math.min(255, math.floor(tonumber(c.r) or 255))),
                    math.max(0, math.min(255, math.floor(tonumber(c.g) or 255))),
                    math.max(0, math.min(255, math.floor(tonumber(c.b) or 255))),
                    math.max(0, math.min(255, math.floor(tonumber(c.a) or 255))),
                }

                local cx = math.floor((tonumber(scope_info and scope_info.center_x) or (sw * 0.5)) + 0.5)
                local cy = math.floor((tonumber(scope_info and scope_info.center_y) or (sh * 0.5)) + 0.5)
                render.rect(cx, 0, 1, sh, rgba, true)
                render.rect(0, cy, sw, 1, rgba, true)
            end
        end
    else
        FOS_set_remove_scope(false)
        FOS_release_scoped_fov()
        FOS_release_custom_scope()
        FOS_set_scoped_fov_override_off()
    end
end)

events.on("shutdown", function()
    FOS_set_remove_scope(false)
    FOS_release_scoped_fov()
    FOS_release_custom_scope()
    FOS_release_scoped_fov_override()
end)

events.on("paint", function()
    if not state.ch_enabled or not ch_has_run then return end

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

    halo_projected_face({c[4], c[3], c[7], c[8]}, color)
    halo_projected_face({c[1], c[4], c[8], c[5]}, color)
    halo_projected_face({c[2], c[3], c[7], c[6]}, color)
    halo_projected_face({c[1], c[2], c[3], c[4]}, color)
    halo_projected_face({c[5], c[6], c[7], c[8]}, color)
    halo_projected_face({c[1], c[2], c[6], c[5]}, color)
end

local function halo_draw_box_bloom(center, half_x, half_y, half_z, yaw, color, bloom)
    local bloom_factor = halo_clamp(bloom, 0, 10) / 10
    if bloom_factor <= 0 then return end

    local c = halo_box_corners(center, half_x, half_y, half_z, yaw)
    local faces = {
        {4, 3, 7, 8}, {1, 4, 8, 5}, {2, 3, 7, 6},
        {1, 2, 3, 4}, {5, 6, 7, 8}, {1, 2, 6, 5},
    }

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

    halo_draw_box_bloom(base, stem_x, stem_y, stem_z, yaw, color, bloom)
    halo_draw_box_bloom(crossbar, bar_x, bar_y, bar_z, yaw, color, bloom)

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

        wm_rt.loaded = true
        wm_rt.bg_tex = nil
        SB.wm_measure()
        if not state.wm_enabled then return end

        local base_size = state.wm_size == 1 and 10 or (state.wm_size == 2 and 16 or 20)
        local scale = base_size / 10
        local PAD_X = state.wm_pad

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

            if c >= 1.0 then
                render.line(0, h_th, sw, h_th, col, th)
            else
                render.line(0, h_th, sw, h_th, bg, th)
                if c > 0.005 then
                    render.line(0, h_th, px(sw * c), h_th, col, th)
                end
            end

        elseif takes == 3 then

            if c >= 1.0 then
                render.line(0, sh - h_th, sw, sh - h_th, col, th)
            else
                render.line(0, sh - h_th, sw, sh - h_th, bg, th)
                if c > 0.005 then
                    render.line(0, sh - h_th, px(sw * c), sh - h_th, col, th)
                end
            end

        elseif takes == 4 then

            if c >= 1.0 then
                render.line(h_th, sh, h_th, 0, col, th)
            else
                render.line(h_th, 0, h_th, sh, bg, th)
                if c > 0.005 then
                    render.line(h_th, sh, h_th, sh - py(sh * c), col, th)
                end
            end

        else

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
    bt_col_ok = "Good color",
    bt_col_bad = "Bad color",
    bt_info_col = "Info color",
    ch_col_norm = "Normal color",
    ch_col_pen = "Penetrable color",
    ch_col_enemy = "Enemy color",
    tr_color = "Trail color",
    ea_color = "Arrow color",
    ea_hp_high = "Health high",
    ea_hp_low = "Health low",
    ea_outline_color = "Outline color",
    ea_text_color = "Text color",
    dt_ind_color = "Indicator color",
    dt_ind_screen_color = "Screen indicator color",
    halo_color = "Headwear color",
    fos_color = "Scope line color",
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
    return "chr1_dlc_" .. NATIVE_API.clean_id(text) .. "_" .. NATIVE_API.hash(text)
end

NATIVE_API.diag_log = function() end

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
    "cb_autobuy",
    "bt_enabled",
    "ch_enabled",
    "fos_enabled",
    "ea_enabled",
    "dt_ind_enabled",
    "halo_enabled",
    "wm_enabled",
    "tr_enabled"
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
                    api.protect(function()
                        return ui.bind(ctrl.id, binding.key, binding.mode)
                    end)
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
        {"cb_autobuy", "Autobuy"},
        {"bt_enabled", "Backtrack (Visual)"},
        {"ch_enabled", "Crosshair"},
        {"fos_enabled", "Force scope lines"},
        {"ea_enabled", "Enemy arrows"},
        {"dt_ind_enabled", "DoubleTap Indicator"},
        {"halo_enabled", "Headwear"},
        {"wm_enabled", "Watermark"},
        {"tr_enabled", "Local Trail"},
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

NATIVE_API.normalize_slider_value = function(key, value)
    value = tonumber(value)
    if not value then return value end
    if key == "fos_fov" then
        return math.max(10, math.min(150, math.floor(value + 0.5)))
    end
    return value
end

NATIVE_API.pull_native_values = function()

    for key, ctrl in pairs(NATIVE_API.ui.controls) do
        if ctrl.attached_target and ctrl.kind ~= "button" then
            local value = ui.get(ctrl.id)
            if value ~= nil then
                state[key] = NATIVE_API.from_native_value(ctrl.kind, value, state[key])
                if ctrl.kind == "slider" then
                    local normalized = NATIVE_API.normalize_slider_value(key, state[key])
                    if normalized ~= state[key] then
                        state[key] = normalized
                        api.protect(function() ui.set(ctrl.id, normalized) end)
                    end
                end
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
        default = NATIVE_API.normalize_slider_value(key, default)
        state[key] = default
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
        if key:sub(1, 3) == "nc_" or SB.config_blob_loaded then

            ui.set(ctrl.id, NATIVE_API.to_native_value(kind, state[key]))
        else
            local persisted = ui.get(ctrl.id)
            if persisted ~= nil then
                state[key] = NATIVE_API.from_native_value(kind, persisted, state[key])
                if kind == "slider" then
                    local normalized = NATIVE_API.normalize_slider_value(key, state[key])
                    if normalized ~= state[key] then
                        state[key] = normalized
                        api.protect(function() ui.set(ctrl.id, normalized) end)
                    end
                end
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

    NATIVE_API.ensure_control("combo", picker_key, (tostring(label) .. " | option"), state[picker_key], items)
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

    NATIVE_API.ensure_control("combo", picker_key, (tostring(label) .. " | option"),
        current_index, items, nil, nil, true)
    NATIVE_API.ensure_control("checkbox", toggle_key, "Selected",
        state[toggle_key] == true, nil, nil, nil, true)
end

NATIVE_API.resolve_profile_key = function(key) return tostring(key) end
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

local EUPHORIA_CONFIG_SCOPE = "dlc"
local function EUPHORIA_CONFIG_OWNS_KEY(key)
    if type(key) ~= "string" then return false end
    if key:sub(1, 7) == "config_" or key:sub(1, 3) == "kb_"
        or key:find("__native_", 1, true) or key:sub(1, 9) == "ab_multi_" then return false end
    return key:sub(1, 3) == "bt_" or key:sub(1, 3) == "ch_"
        or key:sub(1, 4) == "fos_" or key:sub(1, 5) == "halo_"
        or key:sub(1, 3) == "tr_" or key:sub(1, 3) == "ea_"
        or key:sub(1, 7) == "dt_ind_" or key:sub(1, 3) == "wm_"
        or key:sub(1, 3) == "cb_" or key:sub(1, 6) == "combo_"
        or key:sub(1, 6) == "multi_" or key:sub(1, 8) == "autobuy_"
        or key:sub(1, 10) == "buy_delay_"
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

SB.config_prefix = "euphoria.dlc:"
SB.config_export = function()
    local keys = SB.config_key_list()
    local settings = {}
    for _, key in ipairs(keys) do
        settings[key] = NATIVE_API.copy_value(state[key])
    end
    local envelope = {
        format = "euphoria.dlc",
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
    local autobuy_multi_schema_seen = false

    local function apply_setting(key, value)
        if not EUPHORIA_CONFIG_OWNS_KEY(key) then return end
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

    -- Optional for backward compatibility with version 3 configs created before main binds.
    count = count + NATIVE_API.import_main_bindings(payload.binds)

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

    state.combo_primary_v3 = math.max(1, math.min(8, math.floor(tonumber(state.combo_primary) or 1)))
    state.combo_secondary_v3 = math.max(1, math.min(3, math.floor(tonumber(state.combo_secondary) or 1)))

    for i = 1, 4 do
        state["ab_multi_v2_multi_utility_" .. tostring(i)] = state.multi_utility[i] == true
    end
    for i = 1, 2 do
        state["ab_multi_v2_multi_another_" .. tostring(i)] = state.multi_another[i] == true
    end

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




NATIVE_API.panels.halo = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16

    cy = SB.draw_checkbox(m, x, cy, "Headwear", "halo_enabled", dt)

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

    for i = #items + 1, #values do values[i] = nil end
    state[key] = values
    return cy + 4
end

-- AutoBuy
NATIVE_API.panels.autobuy = function(m, x, y, cw, dt, jc)
    local cy = y

    cy = SB.draw_checkbox(m, x, cy, "Autobuy", "cb_autobuy", dt)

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




NATIVE_API.panels.backtrack = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16

    cy = SB.draw_checkbox(m, x, cy, "Backtrack (Visual)", "bt_enabled", dt)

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

NATIVE_API.panels.force_old_scope = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16

    cy = SB.draw_checkbox(m, x, cy, "Force scope lines", "fos_enabled", dt)

    NATIVE_API.ensure_control("slider", "fos_fov", "Scope FOV",
        state.fos_fov or 40, 10, 150, nil, true)
    NATIVE_API.ensure_control("color", "fos_color", "Scope line color",
        state.fos_color, nil, nil, nil, true)
    if state.fos_enabled ~= true then
        picker_positions.fos_color = nil
        return cy
    end

    cy = SB.draw_slider(m, ix, cy, "Scope FOV", "fos_fov", 10, 150, dt,
        function(v) return string.format("%.0f", v) end, iw)

    render.text(ix, cy, "Scope line color", {200,200,200,255})
    SB.draw_color_button(m, btn_x, cy + 1, 16, 8, "fos_color")
    picker_positions.fos_color = {x = btn_x, y = cy + 12}
    cy = cy + 22
    return cy
end

NATIVE_API.panels.trail = function(m, x, y, cw, dt, jc)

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

    NATIVE_API.manage_control_visibility("wm_bg_en", active)
    cy = SB.draw_checkbox(m, x, cy, "Background", "wm_bg_en", dt)
    local background_active = active and state.wm_bg_en == true
    NATIVE_API.manage_control_visibility("wm_radius", background_active)
    cy = SB.draw_slider(m, ix, cy, "Border radius", "wm_radius", 0, 16, dt,
        function(v) return string.format("%.0f", v) end, iw)
    return cy
end





NATIVE_API.dt_cache.time = 0
NATIVE_API.dt_cache.result = nil
NATIVE_API.panels.dt_ind = function(m, x, y, cw, dt, jc)
    local cy = y
    local ix, iw = x + 20, cw - 20
    local btn_x = x + cw - 16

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
    "Home", "Autobuy", "Backtrack", "Crosshair", "Force scope lines",
    "Enemy Arrows", "DoubleTap Indicator", "HeadWear", "Watermark", "Local Trail"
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


NATIVE_API.hub_draw_home = function(m, x, y, w, dt)
    NATIVE_API.button("dlc_home_import_button", "Import", function() SB.begin_import() end)
    NATIVE_API.button("dlc_home_export_button", "Export", function() SB.begin_export() end)
    return y + 52
end

NATIVE_API.hub_features = {
    function(m,x,y,w,dt) NATIVE_API.hub_draw_home(m,x,y,w,dt) end,
    function(m,x,y,w,dt) NATIVE_API.panels.autobuy(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.backtrack(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.crosshair(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.force_old_scope(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.enemy_arrows(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.dt_ind(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.halo(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.watermark(m,x,y,w,dt,false) end,
    function(m,x,y,w,dt) NATIVE_API.panels.trail(m,x,y,w,dt,false) end,
}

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
    NATIVE_API.ensure_control("checkbox", "euphoria_dlc_hub_enabled", "----- euphoria dlc -----", state.euphoria_dlc_hub_enabled == true)
    -- Create Function before the feature master checkboxes even while the
    -- hub is disabled. reserve_only keeps it hidden until the hub is enabled,
    -- but fixes the native menu's creation/attachment order permanently.
    NATIVE_API.ensure_control("combo", "euphoria_dlc_hub_feature", "Function", state.euphoria_dlc_hub_feature or 1,
        NATIVE_API.hub_feature_labels, nil, nil, state.euphoria_dlc_hub_enabled ~= true)
    NATIVE_API.bootstrap_bind_controls()
    if state.euphoria_dlc_hub_enabled == true then
        NATIVE_API.reorder_hub_master_controls()
    end
end

NATIVE_API.hub_scan_end = function()
    NATIVE_API.mode = false
    NATIVE_API.ui.current_group = nil
    NATIVE_API.push_native_values()
    NATIVE_API.apply_main_bindings()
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
    if state.euphoria_dlc_hub_enabled == true then
        local index = math.max(1, math.min(#NATIVE_API.hub_features,
            math.floor(tonumber(state.euphoria_dlc_hub_feature) or 1)))
        state.euphoria_dlc_hub_feature = index
        local draw = NATIVE_API.hub_features[index]
        if draw then draw(NATIVE_API.fake_mouse, -100000, -100000, 520, dt) end
    end
    NATIVE_API.hub_scan_end()
end

events.on("paint", function()
    local dt = render.frame_time()
    NATIVE_API.scan_native_controls(dt)
end)
