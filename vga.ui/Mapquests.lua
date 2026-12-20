-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the world map's quest bar (K1452; manual/view/vga-map-questbar.html 2 to 4): LibVGA's dialog's side, 300 draft pixels at the map's right, folded out and in by the dialog's grip, the window growing to the right and the map keeping its size, whether it is out kept, out at first (K1454); in it LibVGA's quest list of the quests the log holds - the Questlog's list as it stands, its zones folding, at every opening the player's zone alone unfolded - with a tick box behind every quest: ticked the map shows the quest's sign and area, empty it hides them, kept for the character. Each zone's quests stand from easy to hard, or from hard to easy as the tab »Karte« chooses (the setting map_quest_order, K1455). Since K1541 the bar and the quests' areas tell each other under the mouse (manual/view/vga-map-quest-hover.html): a quest under the mouse makes its area breathe; the areas under the pointer breathe, light their quests in the bar and name them at the pointer in LibVGA's pointer tooltip, each in its row's colour. Since K1545 the quest's signs on the map - its »?« where it is handed in - breathe with its area.

-- {K1545} {K1541} {K1455} {K1454} {K1452}

local _, addon = ...
local VGA = LibVGA
local HIDDEN = "map_quests_hidden"
addon.map_bar_width = 300
local map_window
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

local function read_set(list)
    local set = {}
    for _, id in ipairs(list) do set[id] = true end
    return set
end

local function update_breathing()
    local set = read_set(map_window.areas_under)
    if map_window.quest_under then set[map_window.quest_under] = true end
    VGA.MapArea.update(map_window.areas, { breathing = set })
    VGA.MapMarks.update(map_window.canvas, { breathing = set })
end

local function render_quest_hovered(id)
    map_window.quest_under = id
    update_breathing()
end

local function render_area_tip(canvas, ids)
    if #ids == 0 then
        if GameTooltip:GetOwner() == canvas then GameTooltip:Hide() end
        return
    end
    VGA.PointerTip.update(GameTooltip, canvas)
    local book = addon.read_quest_book()
    for _, id in ipairs(ids) do
        local item = addon.read_quest_item(book[id] or {})
        GameTooltip:AddLine(item.name, item.colour[1], item.colour[2], item.colour[3])
    end
    GameTooltip:Show()
end

function addon.update_map_areas_under(ids)
    if table.concat(ids, ":") == table.concat(map_window.areas_under, ":") then return end
    map_window.areas_under = ids
    update_breathing()
    render_area_tip(map_window.canvas, ids)
    VGA.QuestList.update(map_window.quest_bar, { lit = read_set(ids) })
end

function addon.create_map_quest_bar(window)
    map_window = window
    window.quest_bar = VGA.QuestList.create(window.side, { read_item = addon.read_quest_item, ticks = true, bare = true, on_tick = write_ticked, on_hover = render_quest_hovered })
    window.quest_bar:SetAllPoints(window.side)
    window.quest_open, window.areas_under, window.quest_under = {}, {}, false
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
