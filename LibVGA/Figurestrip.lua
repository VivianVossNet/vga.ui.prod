-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's figure strip, an object made once (K0869, K0860) as the accepted draft draws the figures of the auction's pages (manual/view/vga-auctions.html, K0798): one of LibVGA's groups, fifty-two draft pixels high, holding so many cells side by side, in each a caption in capitals above its value, a hairline between the cells. Its owner feeds it a plan once - its figures, each { word, kind - »money«, »money_small«, »chip« or »text« -, font and colour of a text, colour of money } - and fills each figure's value with that value's own layer (VGA.Money.update, VGA.Chip.update, SetText); the strip owns its group, captions, values and hairlines and lays them at each laying by its width, reporting its height. One task: lay a strip of figures.

-- {K1198} {K1163} {K1146} {K0869} {K0860} {K0798}

local VGA = LibVGA
VGA.FigureStrip = {}
local colours = VGA.COLOURS
local HEIGHT = 52
local PAD = 12
local TOP = 10
local APART = 4

local function create_value(strip, figure)
    if figure.kind == "chip" then return VGA.Chip.create(strip) end
    if figure.kind == "text" then return VGA.Text.create(strip, { kind = figure.font or "bold", colour = figure.colour or colours.ink }) end
    return VGA.Money.create(strip, { colour = figure.colour or colours.ink, kind = figure.kind == "money_small" and "small" or nil })
end

function VGA.FigureStrip.create(parent, plan)
    local strip = VGA.Group.create(parent)
    strip.figures = {}
    for index, figure in ipairs(plan.figures) do
        local made = { label = VGA.Text.create(strip, { kind = "caption", colour = colours.quiet }), value = create_value(strip, figure) }
        made.label:SetText(VGA.Text.read_capitals(figure.word))
        made.rule = index > 1 and VGA.Hairline.create(strip, { upright = true }) or nil
        strip.figures[index] = made
    end
    return strip
end

function VGA.FigureStrip.read_height()
    return VGA.Scale.read_draft_size(HEIGHT)
end

local function update_width(strip, width)
    local height = VGA.FigureStrip.read_height()
    strip:SetSize(width, height)
    VGA.Group.update(strip)
    local cell, pad = width / #strip.figures, VGA.Scale.read_draft_size(PAD)
    for index, figure in ipairs(strip.figures) do
        local x = (index - 1) * cell
        figure.label:SetFontObject(VGA.Face.read_font("caption"))
        figure.label:ClearAllPoints()
        figure.label:SetPoint("TOPLEFT", strip, "TOPLEFT", x + pad, -VGA.Scale.read_draft_size(TOP))
        figure.value:ClearAllPoints()
        figure.value:SetPoint("TOPLEFT", figure.label, "BOTTOMLEFT", 0, -VGA.Scale.read_draft_size(APART))
        if figure.rule then
            figure.rule:ClearAllPoints()
            figure.rule:SetPoint("TOPLEFT", strip, "TOPLEFT", x, -1)
            figure.rule:SetPoint("BOTTOMLEFT", strip, "BOTTOMLEFT", x, 1)
        end
    end
end

VGA.FigureStrip.PLAN = {
    { "figures", "table" },
    { "width", "number", update_width },
}

function VGA.FigureStrip.update(strip, plan)
    VGA.Plan.update(strip, plan, VGA.FigureStrip.PLAN)
end
