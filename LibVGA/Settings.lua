-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's settings, the store (K1131, K1132, K1154): what the player chose, kept per character. VGA.Settings.KEYS declares each plain setting once - default, stops, and what a write lays -, read and write are the one way to them; a widget's own ground is read and written beside them, a few named readers reckon something from a setting. update_defaults brings a store of any age up to what the code expects, update_reset sets everything back to the delivered state. The layout vga.ui is delivered with, the owner's own - his profile »Prinzessin« as it stood on 20 November 2026 (K0555), before that his layout of 19 November -: a new character starts with it where no profile was saved or loaded before, and »Alles zurücksetzen …« returns to it. Places are kept from the nearest edges in the owner's screen units, so they fit every screen - the bags too, from the lower right corner; the profile's flag that the chat's font was set is left out, so a new player's chat gets its 12 pixels. The settings' window is VGA.SettingsWindow (Settingswindow.lua). Since K1157 a setting is declared by VGA.Settings.create(plan) - key, default, stops, lays -, LibVGA's own in this file, a module's where it lives, and KEYS holds what was declared; a state that is no setting lives in a store of its owner's, read by VGA.Settings.read_store(name) - which changes nothing and gives an empty table where none is kept -, written entry by entry by VGA.Settings.write_store(name, key, value), which makes the store on the first writing, and taken away by delete_store; check_store tells whether a store is kept at all, check_loaded whether the saved table is there yet; an owner may take entries out of the kept table it read, since that makes no store, and puts them in by write_store alone; read_whole and write_whole hand the profiles the whole saved table. No other file names the saved table. A widget's ground may be given a default of its own - VGA.Settings.create({ key, default, ground = true }) -, read where the player set none, in place of the general ground; such a widget counts as having a ground of its own (K1174).

-- {K1217} {K1215} {K1214} {K1195} {K1174} {K1159} {K1158} {K1157} {K1154} {K1132} {K1131} {K0555} {K0449}

local VGA = LibVGA
VGA.Settings = {}
VGA.Settings.KEYS = {}
VGA.Settings.PLAN = {
    { "key", "string" },
    { "default", "any" },
    { "stops", "table" },
    { "lays", "string" },
    { "ground", "boolean" },
    { "state", "boolean" },
}
local grounds = {}
local states = {}
local OWN = {
    { key = "size", default = "medium", lays = "all" },
    { key = "face", default = "geologica", stops = { "geologica", "friz", "exo", "philosopher", "fira" }, lays = "all" },
    { key = "ground", default = 0.75, stops = { 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1 }, lays = "grounds" },
    { key = "dialog", default = 1, stops = { 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1 }, lays = "all" },
    { key = "faces", default = "moving", lays = "all" },
    { key = "cursor", default = "off", lays = "all" },
    { key = "values", default = "absolute", lays = "all" },
    { key = "plate_level", default = "number", lays = "all" },
    { key = "plate_colours", default = "vga", stops = { "vga", "original" }, lays = "all" },
    { key = "plate_outline", default = "thick", lays = "all" },
    { key = "friend_style", default = "line", lays = "all" },
    { key = "friend_name", default = "below", lays = "all" },
    { key = "buffs_player", default = "frame", lays = "all" },
    { key = "buffs_target", default = "frame", lays = "all" },
    { key = "pvp_mark", default = "dagger", lays = "all" },
    { key = "alignment", default = "free" },
    { key = "tip_fix_after", default = 5 },
    { key = "talk_delay", default = 1, stops = { 0, 0.5, 1, 1.5, 2, 2.5, 3 } },
    { key = "talk_immersion", default = true },
    { key = "quest_auto", default = false },
    { key = "game_map", default = false },
    { key = "new_rank", default = true },
    { key = "auto_thank", default = true },
    { key = "bag_pins_place", default = "end", lays = "bags" },
    { key = "loot_linger", default = 1, stops = { 0, 1, 2 } },
}

function VGA.Settings.create(plan)
    if plan.state then
        states[plan.key] = true
        return
    end
    if plan.ground then
        grounds[plan.key] = plan.default
        return
    end
    VGA.Settings.KEYS[plan.key] = { default = plan.default, stops = plan.stops, lays = plan.lays }
end

for _, plan in ipairs(OWN) do VGA.Settings.create(plan) end

function VGA.Settings.read_whole()
    return LibVGASettings
end

function VGA.Settings.write_whole(saved)
    LibVGASettings = saved
end

function VGA.Settings.check_loaded()
    return LibVGASettings ~= nil
end

function VGA.Settings.check_state(key)
    return states[key] == true
end

function VGA.Settings.check_store(name)
    return LibVGASettings ~= nil and LibVGASettings[name] ~= nil
end

function VGA.Settings.read_store(name)
    return LibVGASettings and LibVGASettings[name] or {}
end

function VGA.Settings.write_store(name, key, value)
    LibVGASettings[name] = LibVGASettings[name] or {}
    LibVGASettings[name][key] = value
end

function VGA.Settings.delete_store(name)
    LibVGASettings[name] = nil
end

local DEFAULTS = {
    alignment = "grid",
    arc_left = "resource",
    arc_right = "health",
    arc_shape = "full",
    arc_band = "off",
    arc_shown = "combat",
    bags_place = { "BOTTOMRIGHT", -417, 332 },
    bar_end_left = "dragon",
    bar_end_right = "dragon",
    bars_shown = { [4] = true, [5] = false, [6] = false, [7] = false, [8] = false },
    chat_sized = true,
    cursor = "on",
    dialog = 1,
    face = "geologica",
    faces = "moving",
    friend_name = "below",
    friend_style = "line",
    ground = 0.25,
    grounds = { party = 0, quests = 0.1, units = 0.25 },
    mainbar_form = "two",
    menu_icons = "game",
    places = {
        bar4 = { "RIGHT", "RIGHT", -27, 9 },
        map = { "TOPRIGHT", "TOPRIGHT", -21, -23 },
        quests = { "TOPRIGHT", "TOPRIGHT", -96, -320 },
    },
    plate_level = "number",
    quest_most_height = 0.45,
    quest_most_width = 302,
    quests_outer = true,
    reputation_colour = "hunter",
    size = "large",
    sizes = { bags = "small" },
    target_health = "absolute",
    xp_both = "both",
    xp_colour = "mage",
    xp_labels = "on",
    xp_money = "on",
    xp_pace = "minute",
    xp_system = "on",
}

local function read_copy(source)
    if type(source) ~= "table" then return source end
    local copy = {}
    for key, value in pairs(source) do copy[key] = read_copy(value) end
    return copy
end

function VGA.Settings.read_defaults()
    return read_copy(DEFAULTS)
end

function VGA.Settings.read(key)
    local value = LibVGASettings and LibVGASettings[key]
    if value == nil then return VGA.Settings.KEYS[key].default end
    return value
end

local function update_laid(lays)
    if lays == "all" then return VGA.Module.update_all() end
    if lays == "grounds" then return VGA.Frame.update_grounds() end
    if lays then VGA.Module.update(lays) end
end

function VGA.Settings.write(key, value)
    local lays = VGA.Settings.KEYS[key].lays
    LibVGASettings[key] = value
    update_laid(lays)
end

function VGA.Settings.read_ground(key)
    local own = key and LibVGASettings and LibVGASettings.grounds and LibVGASettings.grounds[key]
    return own or key and grounds[key] or VGA.Settings.read("ground")
end

function VGA.Settings.check_ground_own(key)
    return LibVGASettings.grounds[key] ~= nil or grounds[key] ~= nil
end

function VGA.Settings.write_ground(key, value)
    LibVGASettings.grounds[key] = value
    VGA.Frame.update_grounds()
end

function VGA.Settings.read_faces_moving()
    return VGA.Settings.read("faces") ~= "still"
end

function VGA.Settings.read_dialog_ground()
    return math.max(VGA.Settings.read("dialog"), VGA.DIALOG_FLOOR)
end

function VGA.Settings.read_values_percent()
    local chosen = LibVGASettings and (LibVGASettings.values or LibVGASettings.target_health)
    return chosen == "percent"
end

function VGA.Settings.read_plate_number()
    return VGA.Settings.read("plate_level") ~= "shield"
end

function VGA.Settings.read_cursor_trail()
    return VGA.Settings.read("cursor") == "on"
end

local KEPT_ON_RESET = { faults = true, measures = true, friendly = true, reach = true }

function VGA.Settings.update_defaults()
    LibVGASettings.size = VGA.Scale.SIZES[LibVGASettings.size] and LibVGASettings.size or "medium"
    LibVGASettings.font = nil
    LibVGASettings.faults = LibVGASettings.faults or {}
    LibVGASettings.ground = LibVGASettings.ground or 0.75
    LibVGASettings.dialog = LibVGASettings.dialog or 1
    LibVGASettings.places = LibVGASettings.places or {}
    LibVGASettings.grounds = LibVGASettings.grounds or {}
    LibVGASettings.sizes = LibVGASettings.sizes or {}
end

function VGA.Settings.update_reset()
    for key in pairs(LibVGASettings) do
        if not (KEPT_ON_RESET[key] or states[key]) then LibVGASettings[key] = nil end
    end
    for key, value in pairs(VGA.Settings.read_defaults()) do LibVGASettings[key] = value end
    VGA.Settings.update_defaults()
    VGA.Place.update_all_back()
    VGA.Place.update_all()
    VGA.Module.update_all()
end
