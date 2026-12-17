-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the minimap's filters, as the accepted draft draws them (manual/view/vga-minimap-filters.html B, K0952): the magnifier opens our list - LibVGA's list of switches on the widgets' frame and head, »Verfolgen« (K0954), its ground at three quarters (K0956), each row with its sign - instead of the game's menu, holding what the game's menu holds, each tracking known by its picture's number, not its name (K0951): the searches of a race or a class - every tracking of the kind »spell« the player has - first, under »Suchen«, in a round cell with the game's own picture; then »Reisen«, »Dienste«, »Lehrer und Quests«. What vga.ui draws itself - flight masters, inns, auction, repair, trainers, the low quests - is switched in our own state (the store map_filters, each on until the player turns it off, whatever the game's tracking was - the values once taken from the game cleared a single time, the setting map_filters_started marking it (K1077)) and kept off in the game; bank, mailbox, stable and battle masters are ours too, from Questie (K0957); vendors and barbers, which the game tracks under no picture, have rows of our own under »Dienste«, the vendors before the repairers, the barbers after them, on until the player turns them off, switching the minimap's signs alone (K1191); the searches switch the game's own tracking, and while one of them is on the game's signs are shown on the minimap, so the finds of a search appear as the game's yellow points, the game's arrow beneath ours. addon.check_minimap_kind_shown answers the minimap's signs - never a quest under way, whose »?« the game sets in the middle of its area and would read as a place to hand it in; a quest's »?« stands only where it is handed in (K0967) -; addon.read_game_signs_shown the scale of the game's signs. The low quests are the game's own since K1106: the owner on 30 November 2026, their marks above the NPCs gone though switched on in the game's options, asked, »⭐ Nur niedrige Quests«, »⭐ Spiel entscheidet« - their tracking (237607) is never switched off by us, our row switches the game's own tracking, and the minimap shows our faint gold »!« while the game's tracking is on. It is the one place of vga.ui that switches the game's tracking: the work bar asks it whether a search of a spell runs (addon.check_search_on) and has it switched off (addon.write_search_off, K1246). Each filter's picture is the sign as drawn, untinted (K1441). Since K1491 the flight masters' filter covers every faction's.

-- {K1491} {K1441} {K1246} {K1191} {K1159} {K1136} {K1106} {K1077} {K0967} {K0957} {K0956} {K0954} {K0952} {K0951}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "map_filters_started", default = false })
local texts = VGA.TEXTS
local SEARCHES = "spell"
local OURS = {
    [136456] = { "Flight", "FlightHorde", "FlightAlliance", "FlightNeutral" }, [136458] = { "Inn" }, [136452] = { "Auction" }, [136465] = { "Repair" },
    [136455] = { "ClassTrainer" }, [136463] = { "ProfessionTrainer" },
    [136453] = { "Bank" }, [136459] = { "Mail" }, [136466] = { "Stable" }, [136454] = { "Battle" },
}
local UNTRACKED = { Vendor = "map_vendor", Barber = "map_barber" }
local GROUPS = {
    { key = "map_filter_travel", rows = { { 136456, "Flight" }, { 136466, "Stable" } } },
    { key = "map_filter_services", rows = { { 136458, "Inn" }, { 136453, "Bank" }, { 136459, "Mail" }, { 136452, "Auction" }, { "Vendor", "Vendor" }, { 136465, "Repair" }, { "Barber", "Barber" }, { 136454, "Battle" } } },
    { key = "map_filter_teachers", rows = { { 136455, "ClassTrainer" }, { 136463, "ProfessionTrainer" }, { 237607, "QuestTakeLow" } } },
}
local GROUND = 0.75
local NEVER = { QuestOpen = true }
local GAME_KEPT = { QuestTakeLow = 237607 }
local list

local function read_trackings()
    local found = {}
    if not (C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo) then return found end
    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local tracking = C_Minimap.GetTrackingInfo(index)
        if tracking and not found[tracking.texture] then found[tracking.texture] = { index = index, name = tracking.name, active = tracking.active, search = tracking.type == SEARCHES, spell = tracking.spellID } end
    end
    return found
end

local function read_filters()
    if not VGA.Settings.read("map_filters_started") then
        VGA.Settings.delete_store("map_filters")
        VGA.Settings.write("map_filters_started", true)
    end
    return VGA.Settings.read_store("map_filters")
end

local function read_own(texture)
    if read_filters()[texture] == nil then VGA.Settings.write_store("map_filters", texture, true) end
    return read_filters()[texture]
end

local function write_game_ours_off(trackings)
    for texture, tracking in pairs(trackings) do
        if OURS[texture] then
            read_own(texture)
            if tracking.active and C_Minimap.SetTracking then C_Minimap.SetTracking(tracking.index, false) end
        end
    end
end

function addon.check_minimap_kind_shown(kind)
    if NEVER[kind] then return false end
    if UNTRACKED[kind] then return VGA.Settings.read_store("map_filters")[kind] ~= false end
    if GAME_KEPT[kind] then
        local tracking = read_trackings()[GAME_KEPT[kind]]
        return not tracking or tracking.active == true
    end
    for texture, kinds in pairs(OURS) do
        for _, named in ipairs(kinds) do
            if named == kind then return VGA.Settings.read_store("map_filters")[texture] ~= false end
        end
    end
    return true
end

function addon.read_game_signs_shown()
    for _, tracking in pairs(read_trackings()) do
        if tracking.active and tracking.search then return true end
    end
    return false
end

function addon.check_search_on(spell)
    for _, tracking in pairs(read_trackings()) do
        if tracking.spell == spell then return tracking.active == true end
    end
    return false
end

function addon.write_search_off(spell)
    for _, tracking in pairs(read_trackings()) do
        if tracking.spell == spell and tracking.active and C_Minimap.SetTracking then C_Minimap.SetTracking(tracking.index, false) end
    end
end

function addon.update_map_filters_kept()
    write_game_ours_off(read_trackings())
end

local function write_filter(texture, on)
    local tracking = read_trackings()[texture]
    if not (tracking or UNTRACKED[texture]) then return end
    if OURS[texture] or UNTRACKED[texture] then
        read_filters()
        VGA.Settings.write_store("map_filters", texture, on)
        return
    end
    if C_Minimap.SetTracking then C_Minimap.SetTracking(tracking.index, on) end
end

local function read_row(texture, kind, tracking)
    local row = { key = texture, word = tracking.name, on = OURS[texture] and read_own(texture) or tracking.active }
    row.picture, row.faint = VGA.MapMark.read_picture(kind)
    return row
end

local function read_untracked_row(kind)
    local row = { key = kind, word = texts[UNTRACKED[kind]], on = read_own(kind) }
    row.picture, row.faint = VGA.MapMark.read_picture(kind)
    return row
end

local function read_groups(trackings)
    local searches = { heading = texts.map_filter_searches, rows = {} }
    for texture, tracking in pairs(trackings) do
        if tracking.search then searches.rows[#searches.rows + 1] = { key = texture, word = tracking.name, on = tracking.active, picture = texture, round = true } end
    end
    table.sort(searches.rows, function(one, other) return one.word < other.word end)
    local groups = { searches }
    for _, group in ipairs(GROUPS) do
        local made = { heading = texts[group.key], rows = {} }
        for _, entry in ipairs(group.rows) do
            if UNTRACKED[entry[1]] then made.rows[#made.rows + 1] = read_untracked_row(entry[1]) end
            if trackings[entry[1]] then made.rows[#made.rows + 1] = read_row(entry[1], entry[2], trackings[entry[1]]) end
        end
        if #made.rows > 0 then groups[#groups + 1] = made end
    end
    return groups
end

local function render_filter_changed(_, texture, on)
    VGA.Safely.update("map filter", write_filter, texture, on)
end

function addon.render_map_filters(anchor)
    if list and list:IsShown() then return list:Hide() end
    local trackings = read_trackings()
    write_game_ours_off(trackings)
    list = list or VGA.SwitchList.create(UIParent, { groups = read_groups(trackings), on_change = render_filter_changed, widget = { title = texts.map_filters, ground = GROUND } })
    list:SetFrameStrata("DIALOG")
    list:ClearAllPoints()
    list:SetPoint("TOPRIGHT", anchor, "BOTTOMLEFT", 0, 0)
    VGA.SwitchList.update(list)
    list:Show()
end

function addon.read_map_filters()
    return list
end
