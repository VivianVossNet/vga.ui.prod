-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's chip, every comparison's one look as the accepted drafts draw it (manual/view/vga-tooltip.html, vga-auctions.html, K0605 to K0607): a small rounded ground in its kind's colour, faint, the arrow - up, down, even, a mark, drawn as our own small pictures since the game's faces lack the signs (K0623) - at its left edge and the figure at its right, both in the kind's colour; every chip at least as wide as »8888 %« needs, so a column never changes its width, its height an even number of whole screen pixels so the faint ground's halves meet without a darker line (K0654); the chips of one column made as wide as the widest of them by the caller (VGA.Chip.read_width, VGA.Chip.update_widths); its colour and sign picture read out for chips written into a tooltip's text (VGA.Chip.read_colour, VGA.Chip.read_picture, K0626). The widest a chip can be is read from a hidden probe for a list's column (VGA.Chip.read_widest, K0686). Where its owner names a picture of LibVGA's media instead of an arrow, the chip carries that picture in its kind's colour - the talk's anvil beside »Reparatur« (K0848). A chip given no sign is a label - the experience of a quest, »Verfügbar«, »Abgeben«, a trainer's »lernbar« -: it shows its word alone, centred, as wide as the word and its two margins, never a sign it was not given (K0888). Its kinds: gold, green, grey, red and blue - the blue of what is fixed in the bags (K0900). Framed (K1404), the badge of a data source: a ring of one pixel in the kind's colour at a third's strength in place of the ground, corners unrounded, six draft pixels at either side of the word and one above and below, the word in the caption face or the plan's font; the kind source in colours.source. A colour of its own in the plan overrides its kind's (false back to the kind's), as a quest's level in its difficulty colour (K1407). A ground of its own in the plan is laid full beneath the figure in place of the faint one, as the level on the quest's parchment stands on the parchment's dark ink (K1409). A share of the market is written signed by VGA.Chip.read_share, »+205 %« above, »−12 %« below (K1517).

-- {K1517} {K1421} {K1409} {K1407} {K1404} {K1163} {K1128} {K1125} {K0900} {K0888} {K0848} {K0789} {K0607} {K0623} {K0626} {K0654} {K0686}

local VGA = LibVGA
VGA.Chip = {}
local colours = VGA.COLOURS
local KINDS = {
    gold = colours.gold,
    blue = colours.blue,
    green = colours.green,
    grey = colours.quiet,
    red = colours.red,
    source = colours.source,
}
local GROUND = 0.14
local FRAME = 0.33
local FRAME_SIDE = 6
local FRAME_EDGE = 1
local WIDEST = "8888 %"
local probe
local ARROWS = { ["▲"] = "ChipUp", ["▼"] = "ChipDown", ["≈"] = "ChipEven", ["◆"] = "ChipMark" }

function VGA.Chip.create(parent)
    local chip = CreateFrame("Frame", nil, parent)
    chip.ground = VGA.Surface.create(chip, { layer = "BACKGROUND", level = 0 })
    chip.ring = VGA.Ring.create(chip, { layer = "BORDER", level = 0, shown = false })
    chip.arrow = chip:CreateTexture(nil, "ARTWORK")
    chip.figure = VGA.Text.create(chip, { kind = "caption" })
    return chip
end

VGA.Chip.PLAN = {
    { "kind", "string" },
    { "arrow", "string|false" },
    { "figure", "any" },
    { "framed", "boolean" },
    { "bare", "boolean" },
    { "font", "any" },
    { "colour", "colour|false" },
    { "ground", "colour|false" },
}

local function update_figure(chip, colour)
    chip.figure:SetFontObject(chip.plan.font or VGA.Face.read_font(chip.plan.framed and "caption" or "figures_caption"))
    chip.figure:SetTextColor(colour[1], colour[2], colour[3], 1)
    chip.figure:SetText(chip.plan.figure)
end

local function update_arrow(chip, colour, signed, pad)
    local mark = signed and math.ceil(VGA.Text.read_height(chip.figure) * 0.8) or nil
    chip.vga_mark = mark
    chip.arrow:SetShown(signed)
    chip.arrow:SetTexture(signed and VGA.MEDIA .. VGA.Chip.read_picture(chip.plan.arrow) or nil)
    chip.arrow:SetVertexColor(colour[1], colour[2], colour[3], 1)
    chip.arrow:SetSize(mark or 1, mark or 1)
    chip.arrow:ClearAllPoints()
    chip.arrow:SetPoint("LEFT", chip, "LEFT", pad, 0)
end

local function update_sized(chip, colour, signed, pad)
    chip.figure:ClearAllPoints()
    chip.figure:SetPoint(signed and "RIGHT" or "CENTER", chip, signed and "RIGHT" or "CENTER", signed and -pad or 0, 0)
    local radius = VGA.Scale.read_whole_pixels(math.ceil((VGA.Text.read_height(chip.figure) + 2) / 2), chip)
    chip:SetSize(VGA.Scale.read_whole_pixels(VGA.Chip.read_width(chip), chip), 2 * radius)
    local ground = chip.plan.ground
    VGA.Surface.update(chip.ground, { inset = 0, radius = radius, top = ground or colour, bottom = ground or colour, alpha = ground and 1 or GROUND })
end

local function update_bare(chip)
    chip.arrow:Hide()
    chip.figure:ClearAllPoints()
    chip.figure:SetPoint("CENTER")
    chip:SetSize(math.ceil(chip.figure:GetStringWidth()), math.ceil(chip.figure:GetStringHeight()))
    VGA.Surface.update(chip.ground, { shown = false })
    VGA.Ring.update(chip.ring, { shown = false })
end

local function update_framed(chip, colour)
    local side, edge = VGA.Scale.read_draft_size(FRAME_SIDE), VGA.Scale.read_draft_size(FRAME_EDGE)
    chip.arrow:Hide()
    chip.figure:ClearAllPoints()
    chip.figure:SetPoint("CENTER")
    chip:SetSize(math.ceil(chip.figure:GetStringWidth()) + 2 * side, math.ceil(chip.figure:GetStringHeight()) + 2 * edge + 2)
    VGA.Surface.update(chip.ground, { shown = false })
    VGA.Ring.update(chip.ring, { thickness = 1, colour = colour, alpha = FRAME, rounding = false, shown = true })
end

function VGA.Chip.update(chip, plan)
    VGA.Plan.update_kept(chip, plan, VGA.Chip.PLAN)
    local arrow = chip.plan.arrow
    local colour, pad, signed = chip.plan.colour or VGA.Chip.read_colour(chip.plan.kind), VGA.Scale.read_size(-4), arrow and arrow ~= "" or false
    update_figure(chip, colour)
    if chip.plan.bare then return update_bare(chip) end
    if chip.plan.framed then return update_framed(chip, colour) end
    VGA.Ring.update(chip.ring, { shown = false })
    VGA.Surface.update(chip.ground, { shown = true })
    update_arrow(chip, colour, signed, pad)
    update_sized(chip, colour, signed, pad)
end

function VGA.Chip.read_colour(kind)
    return KINDS[kind] or KINDS.grey
end

function VGA.Chip.read_share(share)
    local percent = math.floor(math.abs(share) * 100 + 0.5)
    return (percent == 0 and "" or share < 0 and "−" or "+") .. percent .. " %"
end

function VGA.Chip.read_picture(arrow)
    return ARROWS[arrow] or (arrow and arrow ~= "" and arrow) or "ChipEven"
end

function VGA.Chip.read_width(chip)
    if not chip.vga_mark then return math.ceil(VGA.Text.read_width(chip.figure)) + 2 * VGA.Scale.read_size(-4) end
    local room = VGA.Text.read_sample_width(VGA.Face.read_font("figures_caption"), WIDEST)
    return math.ceil(chip.vga_mark + math.max(room, VGA.Text.read_width(chip.figure))) + 3 * VGA.Scale.read_size(-4)
end

function VGA.Chip.update_widths(chips)
    local widest = 0
    for _, chip in ipairs(chips) do widest = math.max(widest, VGA.Chip.read_width(chip)) end
    for _, chip in ipairs(chips) do chip:SetWidth(widest) end
end

function VGA.Chip.read_widest()
    if not probe then
        probe = VGA.Chip.create(UIParent)
        probe:Hide()
    end
    VGA.Chip.update(probe, { kind = "grey", arrow = "≈", figure = WIDEST })
    return math.ceil(probe:GetWidth())
end
