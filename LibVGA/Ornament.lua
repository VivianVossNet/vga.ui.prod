-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's ornament (K1037, K1102): the book ornament of Z1 of manual/view/vga-toast-colours.html, Media/Ornament made by tools/questmark/ornament.py, a pair - one above a frame and one beneath, turned over - in a colour of its user's, 144 by 18 draft pixels, a given distance clear of the frame or set into it. Made once, worn by both forms of the toast (LibVGA/Toastnotice.lua, LibVGA/Toastbanner.lua), each its own pair. One task: the ornament above and beneath. (K1104)

-- {K1104} {K1102} {K1098} {K1037}

local library = LibVGA
local SIZE = { 144, 18 }

function library.create_ornaments(frame)
    local ornaments = { frame:CreateTexture(nil, "ARTWORK"), frame:CreateTexture(nil, "ARTWORK") }
    for index, ornament in ipairs(ornaments) do
        ornament:SetTexture(library.media .. "Ornament")
        ornament:SetTexCoord(0, 1, index == 1 and 0 or 1, index == 1 and 1 or 0)
    end
    return ornaments
end

function library.update_ornaments(ornaments, around, shown, colour, away)
    local width, height = library.read_draft_size(SIZE[1]), library.read_draft_size(SIZE[2])
    for index, ornament in ipairs(ornaments) do
        ornament:SetShown(shown)
        ornament:SetSize(width, height)
        ornament:SetVertexColor(colour[1], colour[2], colour[3], 1)
        ornament:ClearAllPoints()
        if index == 1 then ornament:SetPoint("BOTTOM", around, "TOP", 0, away) else ornament:SetPoint("TOP", around, "BOTTOM", 0, -away) end
    end
    return shown and height + away or 0
end
