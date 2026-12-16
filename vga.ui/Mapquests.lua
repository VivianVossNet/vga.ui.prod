-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the world map's quest bar (K1452; manual/view/vga-map-questbar.html 2 to 4): LibVGA's dialog's side, 300 draft pixels at the map's right, folded out and in by the dialog's grip, the window growing to the right and the map keeping its size, whether it is out kept, out at first (K1454); in it LibVGA's quest list of the quests the log holds - the Questlog's list as it stands, its zones folding, at every opening the player's zone alone unfolded - with a tick box behind every quest: ticked the map shows the quest's sign and area, empty it hides them, kept for the character. Each zone's quests stand from easy to hard, or from hard to easy as the tab »Karte« chooses (the setting map_quest_order, K1455).

-- {K1455} {K1454} {K1452}

local _, addon = ...
local VGA = LibVGA
local HIDDEN = "map_quests_hidden"
addon.map_bar_width = 300
VGA.Settings.create({ key = "map_quest_bar", default = true })
VGA.Settings.create({ key = "map_quest_order", default = "easy" })
addon.map_quest_orders = { "easy", "hard" }

function addon.check_map_quest_shown(id)
    return VGA.Settings.read_store(HIDDEN)[id] ~= true
end

function addon.write_map_quest_bar(out)
    VGA.Settings.write("map_quest_bar", out)
end

function addon.write_map_quest_order(order)
    VGA.Settings.write("map_quest_order", order)
    addon.update_world_map_bar()
end

local function write_ticked(id, on)
    VGA.Settings.write_store(HIDDEN, id, (not on) or nil)
    addon.update_quest_areas_dropped()
    addon.render_map_layers()
end

function addon.create_map_quest_bar(window)
    window.quest_bar = VGA.QuestList.create(window.side, { read_item = addon.read_quest_item, ticks = true, bare = true, on_tick = write_ticked })
    window.quest_bar:SetAllPoints(window.side)
    window.quest_open = {}
end

function addon.update_map_quest_zone(window)
    window.quest_open = { [GetZoneText and GetZoneText() or ""] = true }
end

function addon.update_map_quest_bar(window)
    local width = VGA.Window.read_side_width(window)
    if width == 0 then return end
    local room = window:GetHeight() - VGA.Window.read_frame_height(window)
    VGA.QuestList.update(window.quest_bar, { book = addon.read_quest_book(), filter = "open", search = "", order = VGA.Settings.read("map_quest_order"), open = window.quest_open, hidden = VGA.Settings.read_store(HIDDEN), width = width - 1, room = room })
end
