-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's cell dress (K0793, K1142): what makes any frame look a cell - a ground, a black line, an edge ring, each where the plan names its level - worn by the cell itself, the item row, the container slot, the action key, the game menu's keys and the split dialog's slot. It lays what stands inside the edge - a picture and a count, told the inset - and owns the marks a dressed frame may carry: the two blue corners of a pinned item (K0898) and the gold question mark of a quest item, made on first need, or at the making where the plan names them. The quest mark is the one mark of every dressed frame, three draft pixels from the left as the bags' slots drew it (K1144); before, the container slot built a second one of its own.

-- {K1164} {K1144} {K1142} {K0898} {K0793}

local VGA = LibVGA
VGA.CellDress = {}
local COUNT_RIGHT = 4
local COUNT_BOTTOM = 2
local QUEST_LEFT = 3
local PINNED_SHARE, PINNED_INSET = 12 / 38, 1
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
    local size, inset, blue = math.floor(frame:GetWidth() * PINNED_SHARE + 0.5), VGA.Scale.read_draft_size(PINNED_INSET), colours.blue
    for index, mark in ipairs(frame.vga_marks) do
        mark:SetShown(shown)
        mark:SetVertexColor(blue[1], blue[2], blue[3], 1)
        mark:SetSize(size, size)
        mark:ClearAllPoints()
        if index == 1 then mark:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, -inset) else mark:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset, inset) end
    end
end

local function create_quest(frame)
    frame.vga_quest = VGA.Text.create(frame, { kind = "figure", colour = colours.gold, words = "?" })
end

local function update_quest(frame, colour)
    if not (colour or frame.vga_quest) then return end
    if not frame.vga_quest then create_quest(frame) end
    local mark, draft = frame.vga_quest, VGA.Scale.read_draft_size
    mark:SetShown(colour ~= false)
    if not colour then return end
    mark:SetFontObject(VGA.Face.read_font("figure"))
    mark:SetTextColor(colour[1], colour[2], colour[3], 1)
    mark:ClearAllPoints()
    mark:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", draft(QUEST_LEFT), draft(COUNT_BOTTOM))
end

local KEPT = { "radius", "ground_colour", "thickness", "colour", "inset" }
local BLACK = colours.black

local function update_kept(frame, plan)
    frame.vga_dress = frame.vga_dress or {}
    local kept = frame.vga_dress
    for _, name in ipairs(KEPT) do
        if plan[name] ~= nil then kept[name] = plan[name] end
    end
    return kept
end

local function update_grounds(frame, kept)
    local radius, colour = kept.radius, kept.ground_colour
    if not radius then return end
    if frame.vga_ground and colour then VGA.Surface.update(frame.vga_ground, { inset = 0, radius = radius, top = colour, bottom = colour, alpha = 1 }) end
    if frame.vga_line then VGA.Surface.update(frame.vga_line, { inset = -1, radius = radius + 1, top = BLACK, bottom = BLACK, alpha = 1 }) end
end

local function update_edge(frame, kept)
    if frame.vga_edge and kept.thickness and kept.colour then VGA.Ring.update(frame.vga_edge, { thickness = kept.thickness, colour = kept.colour, alpha = 1, rounding = false }) end
end

local function update_inside(frame, picture, count, inset)
    local draft = VGA.Scale.read_draft_size
    if picture and inset then
        picture:ClearAllPoints()
        picture:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
        picture:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
    end
    if not count then return end
    count:ClearAllPoints()
    count:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -draft(COUNT_RIGHT), draft(COUNT_BOTTOM))
end

VGA.CellDress.PLAN = {
    { "ground", "number" },
    { "line", "number" },
    { "edge", "number" },
    { "edge_frame", "frame" },
    { "picture", "frame" },
    { "count", "frame" },
    { "inset", "number" },
    { "radius", "number" },
    { "ground_colour", "colour" },
    { "thickness", "number" },
    { "colour", "colour" },
    { "pinned", "boolean", update_pinned },
    { "quest", "colour|false", update_quest },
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
    local kept = update_kept(frame, plan)
    if plan.radius or plan.ground_colour then update_grounds(frame, kept) end
    if plan.thickness or plan.colour then update_edge(frame, kept) end
    if plan.picture or plan.count or plan.inset then update_inside(frame, plan.picture, plan.count, kept.inset) end
    VGA.Plan.update(frame, plan, VGA.CellDress.PLAN)
end
