-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's open-or-closed arrow (K1249), made once where it had been built by hand four times - the accordion's label (K0547), the debug row (K0919), the pop-up menu (K0565) and the offer fold (K1225): the picture Media/NaviChevron, its middle half, as wide as its size and half as high, in its owner's colour, pointing the way its owner names - »down« for open, »right« for closed, »up« and »left« for a list that opens upwards or to the left (VGA.ChoiceBar, K1254) -, hidden where the way is false. Its owner places it and says its size in pixels. One task: show which way something opens.

-- {K1254} {K1249}

local VGA = LibVGA
VGA.Disclosure = {}
local TURNS = { down = math.pi, right = -math.pi / 2, up = 0, left = math.pi / 2 }

VGA.Disclosure.PLAN = {
    { "way", "string|false" },
    { "size", "number" },
    { "colour", "table" },
}

function VGA.Disclosure.create(parent)
    local arrow = parent:CreateTexture(nil, "ARTWORK")
    arrow:SetTexture(VGA.MEDIA .. "NaviChevron")
    arrow:SetTexCoord(0, 1, 0.25, 0.75)
    return arrow
end

local function update_laid(arrow)
    local kept = arrow.plan
    local turn = kept.way and TURNS[kept.way]
    arrow:SetShown(turn and true or false)
    if not (turn and kept.size) then return end
    arrow:SetSize(kept.size, math.floor(kept.size / 2 + 0.5))
    arrow:SetRotation(turn)
    local colour = kept.colour or VGA.COLOURS.quiet
    arrow:SetVertexColor(colour[1], colour[2], colour[3], 1)
end

function VGA.Disclosure.update(arrow, plan)
    VGA.Plan.update_kept(arrow, plan, VGA.Disclosure.PLAN)
    update_laid(arrow)
end
