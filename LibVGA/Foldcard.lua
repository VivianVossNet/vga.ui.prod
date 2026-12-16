-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's fold card (K1407), a meta-object as the quest log's second round draws its cards (manual/view/vga-questlog-round2.html, K1406): LibVGA's group as the card, its accent where its owner names one (»Nächster Schritt« in gold); a head of fourteen draft pixels, twelve in from the top and fourteen from the sides, carrying LibVGA's open-or-closed arrow, the caption word in small capitals in the quiet colour and, where given, a framed chip as the badge of a data source (»DATEN: QUESTIE«, K1404); beneath it, eight draft pixels down, a body its owner fills. Given whether it stands open, a click on its head is handed to its owner, the arrow pointing down open and right closed, the body shown only open; given no open, it has no arrow and its body always shows. Its height is read for its owner's layout (VGA.FoldCard.read_height). On ground »paper« it lies on the speech bubble's parchment, laid without a tail (VGA.Bubble, K0859), in place of the group - the quest on parchment (manual/view/vga-questlog-paper.html, K1408) -; given no word it has no head, its body held from the top margin (K1409). One task: frame one block of a page, folding or not.

-- {K1422} {K1409} {K1408} {K1407} {K1406} {K1404}

local VGA = LibVGA
VGA.FoldCard = {}
local colours = VGA.COLOURS
local PAD, SIDE, HEAD, GAP, ARROW = 12, 14, 14, 8, 8

VGA.FoldCard.PLAN = {
    { "word", "string|false" },
    { "open", "boolean" },
    { "badge", "string|false" },
    { "accent", "colour|false" },
    { "ground", "string" },
    { "paper", "string" },
    { "width", "number" },
    { "height", "number" },
    { "on_toggle", "function" },
}

function VGA.FoldCard.write_clicked(head)
    local card = head.card
    if card.plan.open ~= nil and card.plan.on_toggle then card.plan.on_toggle(card) end
end

function VGA.FoldCard.create(parent, plan)
    local card = CreateFrame("Frame", nil, parent)
    VGA.Plan.update_kept(card, plan, VGA.FoldCard.PLAN)
    card.group = VGA.Group.create(card)
    card.group:SetAllPoints(card)
    card.paper = VGA.Bubble.create(card)
    card.paper:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
    card.head = CreateFrame("Button", nil, card)
    card.head.card = card
    card.head:RegisterForClicks("AnyUp")
    card.head:SetScript("OnClick", VGA.FoldCard.write_clicked)
    card.arrow = VGA.Disclosure.create(card.head)
    card.word = VGA.Text.create(card.head, { kind = "caption", colour = colours.quiet, across = "LEFT", lines = 1 })
    card.badge = VGA.Chip.create(card.head)
    card.body = CreateFrame("Frame", nil, card)
    return card
end

local function read_way(open)
    if open == nil then return false end
    return open and "down" or "right"
end

local function update_ground(card, kept, height)
    local paper = kept.ground == "paper"
    card.group:SetShown(not paper)
    card.paper:SetShown(paper)
    if paper then return VGA.Bubble.update(card.paper, { width = kept.width, height = height, paper = kept.paper or "fresh" }) end
    VGA.Group.update(card.group, { accent = kept.accent or false })
end

local function update_head(card, kept, width)
    local size, head = VGA.Scale.read_draft_size, card.head
    head:ClearAllPoints()
    head:SetPoint("TOPLEFT", card, "TOPLEFT", size(SIDE), -size(PAD))
    head:SetSize(width - 2 * size(SIDE), kept.word and size(HEAD) or 1)
    head:SetShown(kept.word and true or false)
    card.arrow:ClearAllPoints()
    card.arrow:SetPoint("LEFT", head, "LEFT", 0, 0)
    VGA.Disclosure.update(card.arrow, { way = read_way(kept.open), size = size(ARROW), colour = colours.quiet })
    local left = kept.open ~= nil and size(ARROW + GAP) or 0
    VGA.Text.update(card.word, { kind = "caption", words = VGA.Text.read_capitals(kept.word or "") })
    card.word:ClearAllPoints()
    card.word:SetPoint("LEFT", head, "LEFT", left, 0)
    card.badge:SetShown(kept.badge and true or false)
    if not kept.badge then return end
    VGA.Chip.update(card.badge, { kind = "source", arrow = false, framed = true, figure = kept.badge })
    card.badge:ClearAllPoints()
    card.badge:SetPoint("LEFT", card.word, "RIGHT", size(GAP), 0)
end

function VGA.FoldCard.read_height(card)
    local size, kept = VGA.Scale.read_draft_size, card.plan
    if not kept.word then return 2 * size(PAD) + (kept.height or 0) end
    local shut = 2 * size(PAD) + size(HEAD)
    if kept.open == false then return shut end
    return shut + size(GAP) + (kept.height or 0)
end

function VGA.FoldCard.update(card, plan)
    VGA.Plan.update_kept(card, plan, VGA.FoldCard.PLAN)
    local kept = card.plan
    if not kept.width then return end
    update_head(card, kept, kept.width)
    local height = VGA.FoldCard.read_height(card)
    card:SetSize(kept.width, height)
    update_ground(card, kept, height)
    card.body:SetShown(kept.open ~= false)
    card.body:ClearAllPoints()
    if kept.word then card.body:SetPoint("TOPLEFT", card.head, "BOTTOMLEFT", 0, -VGA.Scale.read_draft_size(GAP)) else card.body:SetPoint("TOPLEFT", card.head, "TOPLEFT", 0, 0) end
    card.body:SetSize(card.head:GetWidth(), kept.height or 0)
end
