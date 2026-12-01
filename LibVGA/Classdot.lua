-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's class dot, an object of the unit frame's (K0864): a round dot in the colour of a unit's class, standing where the class's word stood so the name keeps its width, a tooltip naming the class where asked (K0717); made by VGA.ClassDot.create, sized and coloured by VGA.ClassDot.update, its side read by VGA.ClassDot.read_size and a unit's class colour by VGA.Unit.read_class_colour, the quiet colour where the unit has no class. An object of its own since K1142, VGA.ClassDot; the class's colour is read by VGA.Unit.read_class_colour in LibVGA.lua.

-- {K1142} {K0864} {K0860} {K0717}

local VGA = LibVGA
VGA.ClassDot = {}

function VGA.ClassDot.read_size()
    return math.floor(VGA.Scale.read_base() * 0.77 + 0.5)
end

local function render_class_tip(spot)
    if not spot.word then return end
    GameTooltip:SetOwner(spot, "ANCHOR_TOP")
    GameTooltip:SetText(spot.word, 1, 1, 1)
    GameTooltip:Show()
end

local function update_class_tip_hidden()
    GameTooltip:Hide()
end

local function update_colour(spot, colour)
    spot.colour = colour
end

local function update_word(spot, word)
    spot.word = word
end

VGA.ClassDot.PLAN = {
    { "tipped", "boolean" },
    { "colour", "colour", update_colour },
    { "word", "string", update_word },
}

function VGA.ClassDot.create(parent, plan)
    local tipped = plan and plan.tipped
    local spot = CreateFrame("Frame", nil, parent)
    spot.dot = VGA.Surface.create(spot, { layer = "ARTWORK", level = 0 })
    if tipped then
        spot:EnableMouse(true)
        spot:SetScript("OnEnter", render_class_tip)
        spot:SetScript("OnLeave", update_class_tip_hidden)
    end
    return spot
end

function VGA.ClassDot.update(spot, plan)
    VGA.Plan.update(spot, plan, VGA.ClassDot.PLAN)
    local size, colour = VGA.ClassDot.read_size(), spot.colour
    spot:SetSize(size, size)
    VGA.Surface.update(spot.dot, { inset = 0, radius = size / 2, top = colour, bottom = colour, alpha = 1 })
end
