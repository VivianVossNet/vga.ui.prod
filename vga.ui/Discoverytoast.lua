-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the discovery toast (K1037), LibVGA's toast of the kind »discovery«, gold rimmed with the book ornament above and beneath (Z1 of manual/view/vga-toast-colours.html), told in the place toast's own place (key »place«), which it turns from white to gold (vga.ui/Placetoast.lua, K1044), silenced by its switch on the tab »Hinweise« (K1035): an area the player discovers is told by its name alone, large, and beneath it, small, »Entdeckt · +120 EP«, the word ours in the player's language, the name taken from the game's own sentence (K1053). Read from the game's own sentence of it in the player's language - with experience (ERR_ZONE_EXPLORED_XP) or without (ERR_ZONE_EXPLORED), read by vga.read_game_sentence - in the system chat or the game's info message, whichever brings it (CHAT_MSG_SYSTEM, UI_INFO_MESSAGE); which of them Forever sends is not yet measured, so both are heard and one discovery told once. Bare and centred as the place toast is, no head word and no picture, twice as large (K1046); the bags' shimmer ran once round its rim (K1048), gone with the rim: since K1098 it stands on LibVGA's brush stroke, its name on one row, its ornament kept (manual/view/vga-toast-brush.html). The area discovered is kept a moment (vga.discovered), so the place toast does not turn it white again (K1050). While »Entdeckungen« is on, the game's own yellow discovery line is silenced by vga.ui/Gamelines.lua (LE_GAME_ERR_ZONE_EXPLORED, LE_GAME_ERR_ZONE_EXPLORED_XP), shown again when it is off (K1058).

-- {K1098} {K1058} {K1053} {K1050} {K1048} {K1046} {K1044} {K1037} {K1035} {K1034}

local _, vga = ...
local library = LibVGA
local SAME = 3
local LINES = { "LE_GAME_ERR_ZONE_EXPLORED", "LE_GAME_ERR_ZONE_EXPLORED_XP" }
local last = {}

local function read_discovery(message)
    local words = vga.read_game_sentence(ERR_ZONE_EXPLORED_XP, message)
    if words then return words[1], tonumber(words[2]) end
    words = vga.read_game_sentence(ERR_ZONE_EXPLORED, message)
    if words then return words[1] end
end

local function check_new(area)
    local now = GetTime()
    if last.area == area and now - last.at < SAME then return false end
    last.area, last.at = area, now
    return true
end

local function render_discovery(message)
    local area, points = read_discovery(message)
    if not area or not check_new(area) then return end
    local texts = library.texts
    vga.discovered = { area = area, at = GetTime() }
    local below = points and texts.discovery_word .. " · " .. string.format(texts.discovery_xp, points) or texts.discovery_word
    library.render_toast({ line = area, second = below, kind = "discovery", ornate = true, key = "place", centred = true })
end

local function render_from_message(_, message)
    render_discovery(message)
end

local function update_lines()
    vga.update_game_lines("discovery", LINES)
end

local HEARD = { PLAYER_ENTERING_WORLD = update_lines, CHAT_MSG_SYSTEM = render_discovery, UI_INFO_MESSAGE = render_from_message }

local events = CreateFrame("Frame")
library.update_events(events, { "PLAYER_ENTERING_WORLD", "CHAT_MSG_SYSTEM", "UI_INFO_MESSAGE" })
events:SetScript("OnEvent", function(_, event, first, second) library.update_safely("discovery toast " .. event, HEARD[event], first, second) end)
