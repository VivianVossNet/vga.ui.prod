-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's layers of map marks (K1154; before in Mapmark.lua): every sign of one layer on a canvas - the player, the party, the corpse, the quests, the flight points, the pins, the townsfolk - made on need from a pool, each LibVGA's map mark, sized by its kind, raised by its layer and stood at its place on the map, hidden where it would leave the canvas. VGA.MapMarks.update lays one layer by its plan - layer, items, size -, update_placed stands every mark anew after the view moved; VGA.MapMarks.create makes a surface of signs for a map that is not LibVGA's canvas, the minimap, which says itself where a point lies, how large a sign is and which kinds show. A mark is told its item's own sign each time, false for its kind's (K1440). A surface may name card_left, the gap at which its signs' cards stand to its left (K1442). The signs lie in three tiers: the quests on top, the inn, flight masters, zeppelins and boats beneath them, the rest at the bottom - the player, the party and the corpse above all (K1443). A surface may name bare, its signs standing free on their dark glow instead of the box - the minimap (K1456). A sign's size on a canvas is its kind's for the layer's (VGA.MapMark.read_kind_size, K1457). Since K1491 the flight masters, harbours and zeppelin towers of every faction lie at the inn's level. Since K1539 a quest's sign stands with the quests by its kind, whatever layer brings it - Questie's quest givers too -, so a quest is always above every other place's sign. Since K1545 the marks whose item carries an id named in the plan's breathing breathe - LibVGA's breath, each growing to 1.4 times its size and back -, whatever layer holds them, so a quest's sign breathes with its area. An item naming a shift stands that many of its sign's widths to the side of its place, so two signs of one place stand beside each other (K1595).

-- {K1595} {K1545} {K1539} {K1491} {K1457} {K1456} {K1443} {K1442} {K1440} {K1198} {K1155} {K1154}

local VGA = LibVGA
VGA.MapMarks = {}
local LEVELS = { me = 10, party = 8, corpse = 7, quests = 6 }
local REST = 4
local GROW = 0.4
local KIND_LEVELS = { Inn = 5, Flight = 5, FlightHorde = 5, FlightAlliance = 5, FlightNeutral = 5, Zeppelin = 5, ZeppelinHorde = 5, ZeppelinAlliance = 5, ZeppelinNeutral = 5, Boat = 5, BoatHorde = 5, BoatAlliance = 5, BoatNeutral = 5, QuestTake = 6, QuestTakeLow = 6, QuestTakeHigh = 6, QuestTakeRepeat = 6, QuestTurn = 6, QuestTurnOpen = 6, QuestTurnRepeat = 6, QuestOpen = 6 }

local function update_mark_placed(canvas, mark, across, down, size)
    local read_point = canvas.read_mark_point or VGA.MapCanvas.read_mark_point
    local x, y
    if across and down then x, y = read_point(canvas, across, down) end
    if x and mark.item and mark.item.shift then x = x + mark.item.shift * size end
    local half, width, height = size / 2, canvas:GetWidth(), canvas:GetHeight()
    local inside = x and x - half >= 0 and x + half <= width and y - half >= 0 and y + half <= height
    mark:SetShown(inside and true or false)
    if not inside then return end
    VGA.MapMark.update_at(mark, x, y)
end

function VGA.MapMarks.update_placed(canvas)
    for _, pool in pairs(canvas.mark_layers or {}) do
        for _, mark in ipairs(pool) do
            if mark.item then update_mark_placed(canvas, mark, mark.item.across, mark.item.down, mark.sized) end
        end
    end
end

function VGA.MapMarks.create(parent, plan)
    local surface = CreateFrame("Frame", nil, parent)
    surface.marks = CreateFrame("Frame", nil, surface)
    surface.marks:SetAllPoints()
    surface.read_mark_point, surface.read_mark_size, surface.read_kind_shown = plan.read_point, plan.read_size, plan.read_kind_shown
    surface.card_left, surface.bare = plan.card_left, plan.bare
    return surface
end

local function read_items_shown(canvas, items)
    if not canvas.read_kind_shown then return items end
    local shown = {}
    for _, item in ipairs(items) do
        if canvas.read_kind_shown(item.kind) then shown[#shown + 1] = item end
    end
    return shown
end

local function update_items(canvas, given)
    local layer, size = canvas.vga_mapmarks.plan.layer, canvas.vga_mapmarks.plan.size
    local items = read_items_shown(canvas, given)
    canvas.mark_layers = canvas.mark_layers or {}
    local pool = canvas.mark_layers[layer] or {}
    canvas.mark_layers[layer] = pool
    for index, item in ipairs(items) do
        pool[index] = pool[index] or VGA.MapMark.create(canvas, { kind = item.kind })
        local mark = pool[index]
        mark.item = item
        local sized = canvas.read_mark_size and canvas.read_mark_size(layer, item.kind) or VGA.MapMark.read_kind_size(size, item.kind)
        VGA.MapMark.update(mark, { kind = item.kind, sign = item.sign or false })
        VGA.MapMark.update_turned(mark, sized, item.facing)
        mark:SetFrameLevel(canvas.marks:GetFrameLevel() + (KIND_LEVELS[item.kind] or LEVELS[layer] or REST))
        mark.sized, mark.vga_grow = sized, 1
        update_mark_placed(canvas, mark, item.across, item.down, sized)
    end
    for index = #items + 1, #pool do
        pool[index].item = nil
        pool[index]:Hide()
    end
end

local function update_marks_swing(breath, swing)
    local canvas = breath.canvas
    local breathing = canvas.vga_mapmarks.plan.breathing
    for _, pool in pairs(canvas.mark_layers or {}) do
        for _, mark in ipairs(pool) do
            local id = mark.item and mark.item.id
            local grow = breathing and id and breathing[id] and 1 + GROW * swing or 1
            if mark.item and grow ~= mark.vga_grow then
                mark.vga_grow = grow
                VGA.MapMark.update_turned(mark, mark.sized * grow, mark.item.facing)
            end
        end
    end
end

local function update_breathing(canvas, breathing)
    if not canvas.vga_breath then
        canvas.vga_breath = VGA.Breath.create(canvas.marks, { on_swing = update_marks_swing })
        canvas.vga_breath.canvas = canvas
    end
    update_marks_swing(canvas.vga_breath, 0)
    VGA.Breath.update(canvas.vga_breath, { on = breathing and next(breathing) ~= nil or false })
end

VGA.MapMarks.PLAN = {
    { "read_point", "function" },
    { "read_size", "function" },
    { "read_kind_shown", "function" },
    { "card_left", "number" },
    { "bare", "boolean" },
    { "layer", "string" },
    { "size", "number" },
    { "items", "table", update_items },
    { "breathing", "table|false", update_breathing },
}

function VGA.MapMarks.update(canvas, plan)
    canvas.vga_mapmarks = canvas.vga_mapmarks or {}
    VGA.Plan.update_kept(canvas.vga_mapmarks, plan, VGA.MapMarks.PLAN)
    VGA.Plan.update(canvas, plan, VGA.MapMarks.PLAN)
end
