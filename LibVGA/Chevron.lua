-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's chevron of a creature's kind, a meta-object made once (K1080): the picture Media/Chevron in the kind's colour - silver for a rare, gold for a rare elite, an elite and a world boss, as the nameplates first drew it (K0590) - over its black shade a pixel larger all round, sized by one measure, a font's size or the plates' base: its width 1.05 times it, its height 0.75. The nameplates set it beside the level; the toast of a rare creature before its name. A kind without a colour hides it.

-- {K1080} {K0590}

local library = LibVGA
local GOLD = { 0.843, 0.663, 0.271 }
local SILVER = { 0.769, 0.792, 0.824 }
local COLOURS = { elite = GOLD, worldboss = GOLD, rareelite = GOLD, rare = SILVER }
local WIDE = 1.05
local HIGH = 0.75
local SHADE = 2

function library.read_chevron_colour(kind)
    return COLOURS[kind]
end

function library.create_chevron(parent)
    local chevron = parent:CreateTexture(nil, "OVERLAY")
    chevron:SetTexture(library.media .. "Chevron")
    chevron.shade = parent:CreateTexture(nil, "ARTWORK", nil, 2)
    chevron.shade:SetTexture(library.media .. "Chevron")
    chevron.shade:SetVertexColor(0, 0, 0, 1)
    chevron.shade:SetPoint("CENTER", chevron, "CENTER")
    return chevron
end

function library.update_chevron(chevron, kind, size)
    local colour = COLOURS[kind]
    local width, height = math.floor(size * WIDE + 0.5), math.floor(size * HIGH + 0.5)
    chevron:SetShown(colour ~= nil)
    chevron.shade:SetShown(colour ~= nil)
    chevron:SetSize(width, height)
    chevron.shade:SetSize(width + SHADE, height + SHADE)
    if colour then chevron:SetVertexColor(colour[1], colour[2], colour[3], 1) end
end
