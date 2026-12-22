-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's cell dress (K0793, K1142): what makes any frame look a cell - a ground, a black line, an edge ring, each where the plan names its level - worn by the cell itself, the item row, the container slot, the action key, the game menu's keys and the split dialog's slot. It lays what stands inside the edge - a picture and a count, told the inset - and owns the marks a dressed frame may carry: the two corners of a pinned item (K0898), in LibVGA's ice blue three draft pixels in, inside the quality rim, where a rare item's blue rim had swallowed them (K1267) and the gold question mark of a quest item, made on first need, or at the making where the plan names them; where the plan asks it large (quest_large) the mark stands one step larger with a thick outline (face kind mark), five draft pixels from the side and four from the bottom, clear of a slot's rim and readable over the item's picture, and where it asks it struck (quest_struck) a short red stroke, black-rimmed, rising to the right and half the mark's diagonal, crosses it (Media/StrikeBar), so a quest item whose quests are all handed in keeps its question mark struck through (K1591, the red »X« of K1590 before; manual/view/vga-bags-quest-done.html). The quest mark is the one mark of every dressed frame, three draft pixels from the left as the bags' slots drew it (K1144); before, the container slot built a second one of its own. A cell that stands empty for something to be laid in - the trade's free places (K1391) - shows only a fine dashed rounded line in its rim's colour, its ground, line and edge put away (plan.empty, Media/CellDashed).

-- {K1591} {K1590} {K1391} {K1267} {K1198} {K1164} {K1144} {K1142} {K0898} {K0793}

local VGA = LibVGA
VGA.CellDress = {}
local COUNT_RIGHT = 4
local COUNT_BOTTOM = 2
local QUEST_LEFT = 3
local LARGE_SIDE, LARGE_BOTTOM = 5, 4
local PINNED_SHARE, PINNED_INSET = 12 / 38, 3
local colours = VGA.COLOURS

local function create_pins(frame)
    local marks = { frame:CreateTexture(nil, "OVERLAY", nil, 6), frame:CreateTexture(nil, "OVERLAY", nil, 6) }
    for _, mark in ipairs(marks) do
        mark:SetTexture(VGA.MEDIA .. "GoldCornerSmall")
        mark:Hide()
    end
    marks[2]:SetTexCoord(1, 0, 1, 0)
    frame.vga_marks = marks
end

local function update_pinned(frame, shown)
    if not (shown or frame.vga_marks) then return end
    if not frame.vga_marks then create_pins(frame) end
    local size, inset, ice = math.floor(frame:GetWidth() * PINNED_SHARE + 0.5), VGA.Scale.read_draft_size(PINNED_INSET), colours.sky
    for index, mark in ipairs(frame.vga_marks) do
        mark:SetShown(shown)
        mark:SetVertexColor(ice[1], ice[2], ice[3], 1)
        mark:SetSize(size, size)
        mark:ClearAllPoints()
        if index == 1 then mark:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, -inset) else mark:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset, inset) end
    end
end

local function create_quest(frame)
    frame.vga_quest = VGA.Text.create(frame, { kind = "figure", colour = colours.gold, words = "?" })
end

local function update_struck(frame, mark, struck)
    if not (struck or frame.vga_struck) then return end
    if not frame.vga_struck then
        frame.vga_struck = frame:CreateTexture(nil, "OVERLAY", nil, 7)
        frame.vga_struck:SetTexture(VGA.MEDIA .. "StrikeBar")
        frame.vga_struck:SetPoint("CENTER", mark, "CENTER")
    end
    local red, side = colours.red, select(2, mark:GetFont())
    frame.vga_struck:SetVertexColor(red[1], red[2], red[3], 1)
    frame.vga_struck:SetSize(side, side)
    frame.vga_struck:SetShown(struck)
end

local function update_quest(frame, colour)
    if not (colour or frame.vga_quest) then return end
    if not frame.vga_quest then create_quest(frame) end
    local mark, draft, kept = frame.vga_quest, VGA.Scale.read_draft_size, frame.vga_celldress.plan
    mark:SetShown(colour ~= false)
    if not colour then return update_struck(frame, mark, false) end
    local large = kept.quest_large == true
    mark:SetFontObject(VGA.Face.read_font(large and "mark" or "figure"))
    mark:SetTextColor(colour[1], colour[2], colour[3], 1)
    mark:ClearAllPoints()
    mark:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", draft(large and LARGE_SIDE or QUEST_LEFT), draft(large and LARGE_BOTTOM or COUNT_BOTTOM))
    update_struck(frame, mark, kept.quest_struck == true)
end

local BLACK = colours.black

local function update_grounds(frame, radius)
    local colour = frame.vga_celldress.plan.ground_colour
    if frame.vga_ground and colour then VGA.Surface.update(frame.vga_ground, { inset = 0, radius = radius, top = colour, bottom = colour, alpha = 1 }) end
    if frame.vga_line then VGA.Surface.update(frame.vga_line, { inset = -1, radius = radius + 1, top = BLACK, bottom = BLACK, alpha = 1 }) end
end

local function update_edge(frame, thickness)
    local colour = frame.vga_celldress.plan.colour
    if frame.vga_edge and colour then VGA.Ring.update(frame.vga_edge, { thickness = thickness, colour = colour, alpha = 1, rounding = false }) end
end

local function update_picture(frame, picture)
    local inset = frame.vga_celldress.plan.inset
    if not inset then return end
    picture:ClearAllPoints()
    picture:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
    picture:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
end

local function update_empty(frame, empty)
    if not (empty or frame.vga_dashed) then return end
    if not frame.vga_dashed then
        frame.vga_dashed = frame:CreateTexture(nil, "OVERLAY", nil, 5)
        frame.vga_dashed:SetTexture(VGA.MEDIA .. "CellDashed")
        frame.vga_dashed:SetAllPoints(frame)
    end
    local colour = frame.vga_celldress.plan.colour or colours.quiet
    frame.vga_dashed:SetVertexColor(colour[1], colour[2], colour[3], 1)
    frame.vga_dashed:SetShown(empty)
    if frame.vga_ground then VGA.Surface.update(frame.vga_ground, { shown = not empty }) end
    if frame.vga_line then VGA.Surface.update(frame.vga_line, { shown = not empty }) end
    VGA.Ring.update(frame.vga_edge, { shown = not empty })
end

local function update_count(frame, count)
    local draft = VGA.Scale.read_draft_size
    count:ClearAllPoints()
    count:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -draft(COUNT_RIGHT), draft(COUNT_BOTTOM))
end

VGA.CellDress.PLAN = {
    { "ground", "number" },
    { "line", "number" },
    { "edge", "number" },
    { "edge_frame", "frame" },
    { "inset", "number" },
    { "ground_colour", "colour" },
    { "colour", "colour" },
    { "radius", "number", update_grounds },
    { "thickness", "number", update_edge },
    { "picture", "frame", update_picture },
    { "count", "frame", update_count },
    { "pinned", "boolean", update_pinned },
    { "quest_large", "boolean" },
    { "quest_struck", "boolean" },
    { "quest", "colour|false", update_quest },
    { "empty", "boolean", update_empty },
}

function VGA.CellDress.create(frame, plan)
    if plan.ground then frame.vga_ground = VGA.Surface.create(frame, { layer = "BACKGROUND", level = plan.ground }) end
    if plan.line then frame.vga_line = VGA.Surface.create(frame, { layer = "BACKGROUND", level = plan.line }) end
    frame.vga_edge = VGA.Ring.create(plan.edge_frame or frame, { layer = "OVERLAY", level = plan.edge or 5, bold = true })
    frame.vga_dressed = true
    if plan.pinned ~= nil then create_pins(frame) end
    if plan.quest ~= nil then create_quest(frame) end
    return frame
end

function VGA.CellDress.update(frame, plan)
    frame.vga_celldress = frame.vga_celldress or {}
    VGA.Plan.update_kept(frame.vga_celldress, plan, VGA.CellDress.PLAN)
    VGA.Plan.update(frame, plan, VGA.CellDress.PLAN)
end
