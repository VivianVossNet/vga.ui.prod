-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's ornament (K1037, K1102): the book ornament of Z1 of manual/view/vga-toast-colours.html, Media/Ornament made by tools/questmark/ornament.py, a pair - one above a frame and one beneath, turned over - in a colour of its user's, 144 by 18 draft pixels, a given distance clear of the frame or set into it. Made once, worn by both forms of the toast (LibVGA/Toastnotice.lua, LibVGA/Toastbanner.lua), each its own pair. One task: the ornament above and beneath. (K1104)

-- {K1163} {K1152} {K1151} {K1104} {K1102} {K1098} {K1037}

local VGA = LibVGA
VGA.Ornaments = {}
VGA.Ornaments.PLAN = {
    { "around", "frame" },
    { "shown", "boolean" },
    { "colour", "colour" },
    { "away", "number" },
}
local SIZE = { 144, 18 }

function VGA.Ornaments.create(frame)
    local ornaments = { frame:CreateTexture(nil, "ARTWORK"), frame:CreateTexture(nil, "ARTWORK") }
    for index, ornament in ipairs(ornaments) do
        ornament:SetTexture(VGA.MEDIA .. "Ornament")
        ornament:SetTexCoord(0, 1, index == 1 and 0 or 1, index == 1 and 1 or 0)
    end
    return ornaments
end

function VGA.Ornaments.update(ornaments, plan)
    VGA.Plan.update_kept(ornaments, plan, VGA.Ornaments.PLAN)
    local around, shown, colour, away = ornaments.plan.around, ornaments.plan.shown == true, ornaments.plan.colour, ornaments.plan.away
    local width, height = VGA.Scale.read_draft_size(SIZE[1]), VGA.Scale.read_draft_size(SIZE[2])
    for index, ornament in ipairs(ornaments) do
        ornament:SetShown(shown)
        ornament:SetSize(width, height)
        ornament:SetVertexColor(colour[1], colour[2], colour[3], 1)
        ornament:ClearAllPoints()
        if index == 1 then ornament:SetPoint("BOTTOM", around, "TOP", 0, away) else ornament:SetPoint("TOP", around, "BOTTOM", 0, -away) end
    end
    ornaments.room = shown and height + away or 0
end

function VGA.Ornaments.read_room(ornaments)
    return ornaments.room or 0
end
