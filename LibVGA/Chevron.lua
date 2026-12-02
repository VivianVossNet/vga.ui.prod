-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's chevron of a creature's kind, a meta-object made once (K1080): the picture Media/Chevron in the kind's colour - silver for a rare, gold for a rare elite, an elite and a world boss, as the nameplates first drew it (K0590) - over its black shade a pixel larger all round, sized by one measure, a font's size or the plates' base: its width 1.05 times it, its height 0.75. The nameplates set it beside the level; the toast of a rare creature before its name. A kind without a colour hides it. Read as text (VGA.Chevron.read_text) it is one inline picture, Media/ChevronText - the chevron white over its own black rim, so the kind's tint leaves the rim black -, as large as the object beside a face of that size, carried after a quest's name in the tracker and the talk where the quest is elite (K1094). Asked for »dungeon«, it is the same gold chevron in a strong glow of the portal's blue, Media/ChevronDungeon, untinted, its chevron as large as the elite's (K1095). Asked for »ice«, it is ice blue, #b4dcf2, the rare toast's own colour (K1098).

-- {K1198} {K1142} {K1098} {K1095} {K1094} {K1080} {K0590}

local VGA = LibVGA
VGA.Chevron = {}
local GOLD = { 0.843, 0.663, 0.271 }
local SILVER = { 0.769, 0.792, 0.824 }
local ICE = { 0.706, 0.863, 0.949 }
local COLOURS = { elite = GOLD, worldboss = GOLD, rareelite = GOLD, rare = SILVER, ice = ICE }
local WIDE = 1.05
local HIGH = 0.75
local SHADE = 2

function VGA.Chevron.read_colour(kind)
    return COLOURS[kind]
end

local DUNGEON_GROW = 56 / 42

function VGA.Chevron.read_text(kind, size)
    if kind == "dungeon" then
        local side = math.floor((size * WIDE + SHADE) * DUNGEON_GROW + 0.5)
        return string.format("|T%sChevronDungeon:%d:%d|t", VGA.MEDIA, side, side)
    end
    local colour = COLOURS[kind]
    if not colour then return "" end
    local width, height = math.floor(size * WIDE + 0.5) + SHADE, math.floor(size * HIGH + 0.5) + SHADE
    local red, green, blue = math.floor(colour[1] * 255 + 0.5), math.floor(colour[2] * 255 + 0.5), math.floor(colour[3] * 255 + 0.5)
    return string.format("|T%sChevronText:%d:%d:0:0:64:64:0:64:0:64:%d:%d:%d|t", VGA.MEDIA, height, width, red, green, blue)
end

VGA.Chevron.PLAN = {
    { "kind", "string|false" },
    { "size", "number" },
}

function VGA.Chevron.create(parent)
    local chevron = parent:CreateTexture(nil, "OVERLAY")
    chevron:SetTexture(VGA.MEDIA .. "Chevron")
    chevron.shade = parent:CreateTexture(nil, "ARTWORK", nil, 2)
    chevron.shade:SetTexture(VGA.MEDIA .. "Chevron")
    chevron.shade:SetVertexColor(0, 0, 0, 1)
    chevron.shade:SetPoint("CENTER", chevron, "CENTER")
    return chevron
end

function VGA.Chevron.update(chevron, plan)
    VGA.Plan.update_kept(chevron, plan, VGA.Chevron.PLAN)
    local kind, size = chevron.plan.kind, chevron.plan.size
    if not size then return end
    local colour = COLOURS[kind]
    local width, height = math.floor(size * WIDE + 0.5), math.floor(size * HIGH + 0.5)
    chevron:SetShown(colour ~= nil)
    chevron.shade:SetShown(colour ~= nil)
    chevron:SetSize(width, height)
    chevron.shade:SetSize(width + SHADE, height + SHADE)
    if colour then chevron:SetVertexColor(colour[1], colour[2], colour[3], 1) end
end
