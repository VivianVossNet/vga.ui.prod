-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's map ribbon (K1470, K1473; manual/view/vga-map-capitals.html): a place's name on a heraldic ribbon drawn by Nano Banana 3, sagging downward, each letter its own text set on the ribbon's arch and turned with it. Two kinds: a capital, the ribbon 44 draft pixels high, crimson for the Horde and midnight blue for the Alliance, its name in gold capitals; a village, a smaller and flatter golden yellow ribbon of 29, its name as written, engraved in red for the Horde and blue for the Alliance, a neutral one in black (K1480). A capital of both factions, the side Both, lies on the crimson ribbon's left half and the blue ribbon's right half, cut cleanly in the middle, Horde left (K1493). The ribbon is stretched across when the name needs more room than it gives; the arch is measured on each picture (its middle, its depth, both shares of its height). Made by tools/ribbons from the drawn sources.

-- {K1493} {K1480} {K1476} {K1473} {K1470}

local VGA = LibVGA
VGA.MapRibbon = {}
local colours = VGA.COLOURS
local LETTER = "[%z\1-\127\194-\244][\128-\191]*"
local FILL = 0.66
local LETTER_ROOM = 1
local LOOKS = {
    capital = { height = 44, drawn = 698 / 120, middle = 0.62, depth = 0.46, face = "map_ribbon", capitals = true },
    village = { height = 29, drawn = 652 / 120, middle = 0.533, depth = 0.33, face = "map_engraved", band = "RibbonYellow" },
}
local CAPITAL_BANDS = { Horde = "RibbonCrimson", Alliance = "RibbonBlue" }
local ENGRAVED = { Horde = { 0.59, 0.11, 0.09, 1 }, Alliance = { 0.11, 0.2, 0.54, 1 }, Neutral = { 0.04, 0.04, 0.04, 1 } }

function VGA.MapRibbon.create(parent, plan)
    local ribbon = CreateFrame("Frame", nil, parent)
    ribbon.band = ribbon:CreateTexture(nil, "ARTWORK")
    ribbon.band:SetAllPoints()
    ribbon.half = ribbon:CreateTexture(nil, "ARTWORK")
    ribbon.half:SetPoint("TOPLEFT", ribbon, "TOP")
    ribbon.half:SetPoint("BOTTOMRIGHT")
    ribbon.half:SetTexCoord(0.5, 1, 0, 1)
    ribbon.letters = {}
    VGA.MapRibbon.update(ribbon, plan)
    return ribbon
end

local function read_letters(look, name)
    local words, letters = look.capitals and VGA.Text.read_capitals(name) or name, {}
    for letter in words:gmatch(LETTER) do letters[#letters + 1] = letter end
    return letters
end

local function update_letter(ribbon, index, letter, look)
    local text = ribbon.letters[index] or VGA.Text.create(ribbon, { across = "CENTER" })
    ribbon.letters[index] = text
    local colour = look.capitals and colours.gold or ENGRAVED[ribbon.plan.side] or ENGRAVED.Alliance
    VGA.Text.update(text, { kind = look.face, colour = colour, words = letter, shown = true })
    return text, VGA.Text.read_width(text) + LETTER_ROOM
end

local function update_arch(ribbon, laid, total, look)
    local height = VGA.Scale.read_draft_size(look.height)
    local width = math.max(height * look.drawn, total / FILL)
    local half, along = width / 2, -total / 2
    for _, item in ipairs(laid) do
        local across = along + item.width / 2
        local share = across / half
        item.text:ClearAllPoints()
        item.text:SetPoint("CENTER", ribbon, "TOP", across, -height * (look.middle - look.depth * share * share))
        item.text:SetRotation(math.atan(2 * height * look.depth * across / (half * half)))
        along = along + item.width
    end
    ribbon:SetSize(width, height)
end

local function update_band(ribbon, look)
    local both = not look.band and ribbon.plan.side == "Both"
    local band = look.band or CAPITAL_BANDS[both and "Horde" or ribbon.plan.side] or CAPITAL_BANDS.Alliance
    ribbon.band:SetTexture(VGA.MEDIA .. "Map\\" .. band)
    ribbon.band:SetTexCoord(0, both and 0.5 or 1, 0, 1)
    ribbon.band:SetPoint("BOTTOMRIGHT", ribbon, both and "BOTTOM" or "BOTTOMRIGHT")
    ribbon.half:SetTexture(VGA.MEDIA .. "Map\\" .. CAPITAL_BANDS.Alliance)
    ribbon.half:SetShown(both)
end

local function update_laid(ribbon)
    local look = LOOKS[ribbon.plan.kind] or LOOKS.village
    update_band(ribbon, look)
    local laid, total = {}, 0
    for index, letter in ipairs(read_letters(look, ribbon.plan.name or "")) do
        local text, width = update_letter(ribbon, index, letter, look)
        laid[index], total = { text = text, width = width }, total + width
    end
    for index = #laid + 1, #ribbon.letters do ribbon.letters[index]:Hide() end
    update_arch(ribbon, laid, total, look)
end

VGA.MapRibbon.PLAN = {
    { "kind", "capital|village" },
    { "side", "Horde|Alliance|Neutral|Both" },
    { "name", "string" },
}

function VGA.MapRibbon.update(ribbon, plan)
    VGA.Plan.update_kept(ribbon, plan, VGA.MapRibbon.PLAN)
    update_laid(ribbon)
end
