-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's arc mark (K1318), as the owner chose it for a rogue's or cat's combo points beside the arcs (variant B): a short piece of an arc, its fill in one colour laid over a rim in another, a soft glow beneath both where its user asks for one; the pictures (Media/ArcMark<span>, Rim, Glow, made by tools/arcmark) stand as the piece stands at the top of its circle, a square of 80 draft units, and are turned to the mark's place on the arc; span Full (17 degrees) for five marks on an arc of 120 degrees, Half (7 degrees, the gaps kept as on the full arc) on one of 60.

-- {K1318}

local VGA = LibVGA
VGA.ArcMark = {}
VGA.ArcMark.SIDE = 80

function VGA.ArcMark.create(parent, plan)
    local layer, level = plan.layer, plan.level
    local mark = parent:CreateTexture(nil, layer, nil, level)
    mark.rim = parent:CreateTexture(nil, layer, nil, level + 1)
    mark.rim:SetAllPoints(mark)
    mark.fill = parent:CreateTexture(nil, layer, nil, level + 2)
    mark.fill:SetAllPoints(mark)
    mark.shown, mark.glowing = false, false
    return mark
end

local function update_glow_shown(mark)
    mark:SetShown(mark.shown and mark.glowing)
end

local function update_span(mark, span)
    if mark.span == span then return end
    mark.span = span
    mark:SetTexture(VGA.MEDIA .. "ArcMark" .. span .. "Glow")
    mark.rim:SetTexture(VGA.MEDIA .. "ArcMark" .. span .. "Rim")
    mark.fill:SetTexture(VGA.MEDIA .. "ArcMark" .. span)
end

local function update_turn(mark, turn)
    mark:SetRotation(turn)
    mark.rim:SetRotation(turn)
    mark.fill:SetRotation(turn)
end

local function update_fill(mark, colour)
    mark.fill:SetVertexColor(colour[1], colour[2], colour[3], colour[4] or 1)
end

local function update_rim(mark, colour)
    mark.rim:SetVertexColor(colour[1], colour[2], colour[3], colour[4] or 1)
end

local function update_glow(mark, colour)
    mark.glowing = colour ~= false
    if mark.glowing then mark:SetVertexColor(colour[1], colour[2], colour[3], colour[4] or 1) end
    update_glow_shown(mark)
end

local function update_shown(mark, shown)
    mark.shown = shown
    mark.rim:SetShown(shown)
    mark.fill:SetShown(shown)
    update_glow_shown(mark)
end

VGA.ArcMark.PLAN = {
    { "layer", "string" },
    { "level", "number" },
    { "span", "string", update_span },
    { "turn", "number", update_turn },
    { "fill", "table", update_fill },
    { "rim", "table", update_rim },
    { "glow", "table|false", update_glow },
    { "shown", "boolean", update_shown },
}

function VGA.ArcMark.update(mark, plan)
    VGA.Plan.update(mark, plan, VGA.ArcMark.PLAN)
end
