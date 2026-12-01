-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's breadcrumb, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Brotkrumen«, K0775) after the auction house's path through the kinds (manual/view/vga-auctions.html .crumbs, K0624): the path's words in a line, the first quiet, the others gold, a quiet »›« between them, each word a button that leads back to its level; its owner names the words and what a click does (K0795). A path may be set in by its plan's inset and tells the width it took, VGA.Crumbs.read_size, so a pill holding it fits it (K0819).

-- {K1128} {K1125} {K0819} {K0795} {K0624} {K0775}

local VGA = LibVGA
VGA.Crumbs = {}
local colours = VGA.COLOURS

VGA.Crumbs.PLAN = {
    { "area", "frame" },
    { "count", "number" },
    { "on_choose", "function" },
    { "inset", "number" },
    { "words", "table" },
    { "top", "number" },
}

local function render_chosen(crumb)
    local on_choose = crumb.crumbs.plan.on_choose
    if on_choose then on_choose(crumb.crumbs, crumb.index) end
end

function VGA.Crumbs.create(parent, plan)
    local crumbs, area = { area = plan.area }, plan.area
    for index = 1, plan.count do
        local crumb = CreateFrame("Button", nil, parent)
        crumb.index = index
        crumb.word = VGA.Text.create(crumb, { kind = "small", colour = colours.gold })
        crumb.word:SetPoint("LEFT")
        crumb.mark = VGA.Text.create(area, { kind = "small", colour = colours.quiet })
        crumb.mark:SetText("›")
        crumb.crumbs = crumbs
        crumb:SetScript("OnClick", render_chosen)
        crumbs[index] = crumb
    end
    VGA.Plan.update_kept(crumbs, plan, VGA.Crumbs.PLAN)
    return crumbs
end

local function update_crumb(crumbs, crumb, word, x, top)
    local gap, height = VGA.Scale.read_size(-4), VGA.Scale.read_size(1) + VGA.Scale.read_size(-4)
    local ink = crumb.index == 1 and colours.label or colours.gold
    crumb.word:SetFontObject(VGA.Face.read_font("small"))
    crumb.word:SetTextColor(ink[1], ink[2], ink[3], 1)
    crumb.word:SetText(word)
    crumb.mark:SetFontObject(VGA.Face.read_font("small"))
    if crumb.index > 1 then
        crumb.mark:ClearAllPoints()
        crumb.mark:SetPoint("LEFT", crumbs.area, "TOPLEFT", x, -(top + height / 2))
        x = x + math.ceil(crumb.mark:GetStringWidth()) + gap
    end
    local width = math.ceil(crumb.word:GetStringWidth())
    crumb:SetSize(width, height)
    crumb:ClearAllPoints()
    crumb:SetPoint("TOPLEFT", crumbs.area, "TOPLEFT", x, -top)
    return x + width + gap
end

function VGA.Crumbs.update(crumbs, plan)
    VGA.Plan.update_kept(crumbs, plan, VGA.Crumbs.PLAN)
    local words, top, inset = crumbs.plan.words, crumbs.plan.top, crumbs.plan.inset or 0
    local x = inset
    for index, crumb in ipairs(crumbs) do
        local shown = words[index] ~= nil
        crumb:SetShown(shown)
        crumb.mark:SetShown(shown and index > 1)
        if shown then x = update_crumb(crumbs, crumb, words[index], x, top) end
    end
    crumbs.width, crumbs.height = x - VGA.Scale.read_size(-4) + inset, VGA.Scale.read_size(1) + VGA.Scale.read_size(-4)
end

function VGA.Crumbs.read_size(crumbs)
    return crumbs.width, crumbs.height
end
