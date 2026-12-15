-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's accordion label, first drawn for the quest tracker's zones (manual/view/vga-questzones.html, K0547) and lifted here (K0633) for the item tooltip's Auktionen and Entzaubern (manual/view/vga-tooltip.html, K0604): a thin line above, a chevron pointing right when closed and down when open (LibVGA's open-or-closed arrow, VGA.Disclosure, K1249) - none where the label cannot be opened, as in the plain item tooltip, the word then at the chevron's place (K0752) -, the word in small capitals and a figure or money at the right, all in VGA's orange but the money in the ink; twenty-six draft pixels high, with eight draft pixels of room before the line and eight more after it by default, so a separator never sits tight against the lines around it (K0671); given a height of its own it takes that and no room before the line, standing as a row of a list (VGA.ListHeading, K1407).

-- {K1407} {K1249} {K1198} {K1163} {K1146} {K0837} {K0789} {K0752} {K0547} {K0633} {K0671}

local VGA = LibVGA
VGA.Accordion = {}
local colours = VGA.COLOURS
local LABEL_HEIGHT = 26
local MARGIN = 8
local CHEVRON = 9

function VGA.Accordion.create(parent)
    local label = CreateFrame("Button", nil, parent)
    label.line = label:CreateTexture(nil, "BACKGROUND")
    label.line:SetColorTexture(colours.edge[1], colours.edge[2], colours.edge[3], 1)
    label.chevron = VGA.Disclosure.create(label)
    label.name = VGA.Text.create(label, { kind = "caption", colour = colours.orange })
    label.count = VGA.Text.create(label, { kind = "small", colour = colours.orange })
    label.money = VGA.Money.create(label, { colour = colours.ink, kind = "small" })
    label:RegisterForClicks("AnyUp")
    return label
end

function VGA.Accordion.read_height()
    return VGA.Scale.read_draft_size(LABEL_HEIGHT + 2 * MARGIN)
end

VGA.Accordion.PLAN = {
    { "word", "string" },
    { "open", "boolean" },
    { "width", "number" },
    { "count", "any" },
    { "copper", "number|false" },
    { "height", "number" },
}

local function read_way(open)
    if open == nil then return false end
    return open and "down" or "right"
end

function VGA.Accordion.update(label, plan)
    VGA.Plan.update_kept(label, plan, VGA.Accordion.PLAN)
    local word, open, width, count, copper = label.plan.word, label.plan.open, label.plan.width, label.plan.count, label.plan.copper
    if not width then return end
    local pad, height, chevron = VGA.Scale.read_draft_size(12), label.plan.height or VGA.Accordion.read_height(), VGA.Scale.read_draft_size(CHEVRON)
    local margin = label.plan.height and 0 or VGA.Scale.read_draft_size(MARGIN)
    local middle = -margin / 2
    label:SetSize(width, height)
    label.line:ClearAllPoints()
    label.line:SetPoint("TOPLEFT", label, "TOPLEFT", 0, -margin)
    label.line:SetPoint("TOPRIGHT", label, "TOPRIGHT", 0, -margin)
    label.line:SetHeight(1)
    label.chevron:ClearAllPoints()
    label.chevron:SetPoint("LEFT", label, "LEFT", pad, middle)
    VGA.Disclosure.update(label.chevron, { way = read_way(open), size = chevron, colour = colours.orange })
    label.name:SetFontObject(VGA.Face.read_frame_font("caption"))
    label.name:SetText(word)
    label.name:ClearAllPoints()
    label.name:SetPoint("LEFT", label, "LEFT", pad + (open ~= nil and VGA.Scale.read_draft_size(20) or 0), middle)
    label.count:SetFontObject(VGA.Face.read_frame_font("figures_small"))
    label.count:SetText(count or "")
    label.count:ClearAllPoints()
    label.count:SetPoint("RIGHT", label, "RIGHT", -pad, middle)
    label.money:SetShown(copper and true or false)
    if copper then
        VGA.Money.update(label.money, { copper = copper })
        label.money:ClearAllPoints()
        label.money:SetPoint("RIGHT", label, "RIGHT", -pad, middle)
    end
end
