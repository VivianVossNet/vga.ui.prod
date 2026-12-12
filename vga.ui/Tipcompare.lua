-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the item tooltip's comparison with what is worn in the item's place, as the accepted draft draws form B (manual/view/vga-tooltip.html, K0605 to K0607) and the rating's preview its verdict (manual/view/vga-rating.html, K1347): one verdict on top, in a head of its own whose room LibVGA's tooltip block keeps by moving the game's first line down (K0780) - Besser in green, Schlechter in red, Gleichwertig in the quiet grey, each after the chips' own flat picture of its sign tinted alike, never a glyph, which none of LibVGA's faces carries (K0763), »als Angelegtes« quiet at its right with how far the item's score lies from the worn one's in per cent, or »Platz ist leer« where nothing is worn -, the verdict the one of vga.ui's item rating (Rating.lua), the same that sets the bags' green arrow; then beside each value of the game's lines that changed, LibVGA's chip - the arrow left, the number right, green up, red down -, every chip as wide as the others, the line's right text holding their room unseen; what the worn item has and the new one lacks, a line of its own in the quiet grey after the game's lines, the stat's name and its red chip, so a loss is seen; a set that would break a line of its own in red, »Bricht Set: name 3 → 2« after the chips' down arrow as an inline picture. What is worn comes from the rating: the weaker of two places, both hands for a two-hander, the two-hander for a one-hander; an empty place shows the verdict alone. Only for what the rating rates: weapons and armour the player can use, never the worn item itself, never a profession's tool (K1347).

-- {K1347} {K1163} {K1151} {K0783} {K0780} {K0754} {K0763} {K0605} {K0606} {K0607}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local HEAD = 30
local RESERVE = "|T%s:0|t 8888 %%"
local BREAK = VGA.COLOURS.red
local VERDICTS = {
    up = { arrow = "▲", colour = VGA.COLOURS.green, word = "compare_better" },
    down = { arrow = "▼", colour = BREAK, word = "compare_worse" },
    equal = { arrow = "◆", colour = colours.quiet, word = "compare_equal" },
}
local kept = setmetatable({}, { __mode = "k" })

local function read_stats(link)
    return link and C_Item.GetItemStats(link) or {}
end

local function read_worn_stats(worn)
    local sum = {}
    for _, link in pairs(worn) do
        for key, value in pairs(read_stats(link)) do sum[key] = (sum[key] or 0) + value end
    end
    return sum
end

local function read_deltas(fresh, worn)
    local deltas = {}
    for key, value in pairs(fresh) do deltas[key] = value - (worn[key] or 0) end
    for key, value in pairs(worn) do
        if fresh[key] == nil then deltas[key] = -value end
    end
    return deltas
end

local function read_note(rating)
    if rating.bare then return VGA.TEXTS.compare_empty end
    if not rating.percent then return VGA.TEXTS.compare_worn end
    local rounded = math.floor(math.abs(rating.percent) + 0.5)
    return string.format("%s · %s%d %%", VGA.TEXTS.compare_worn, rating.percent < 0 and "−" or "+", rounded)
end

local function read_figure(value)
    local plain = math.abs(value)
    if plain == math.floor(plain) then return tostring(plain) end
    return (string.format("%.1f", plain):gsub("%.", ","))
end

local function create_kept(tip)
    local pieces = { chips = {}, used = 0, hidden = {} }
    pieces.verdict = CreateFrame("Frame", nil, tip)
    pieces.verdict.mark = pieces.verdict:CreateTexture(nil, "ARTWORK")
    pieces.verdict.word = VGA.Text.create(pieces.verdict, { kind = "bold", colour = colours.ink })
    pieces.verdict.note = VGA.Text.create(pieces.verdict, { kind = "small", colour = colours.quiet })
    pieces.verdict.line = VGA.Hairline.create(pieces.verdict)
    pieces.verdict:Hide()
    kept[tip] = pieces
    VGA.TooltipBlock.create(tip)
    tip:HookScript("OnTooltipCleared", function(self) VGA.Safely.update("compare cleared", addon.update_compare_cleared, self) end)
    return pieces
end

function addon.update_compare_cleared(tip)
    local pieces = kept[tip]
    if not pieces then return end
    for _, chip in ipairs(pieces.chips) do chip:Hide() end
    for _, text in ipairs(pieces.hidden) do text:SetAlpha(1) end
    pieces.used, pieces.hidden, pieces.shown_verdict = 0, {}, nil
    pieces.verdict:Hide()
end

local function update_verdict(tip, pieces, rating)
    local look, frame = VERDICTS[rating.verdict], pieces.verdict
    local pad, head = VGA.Scale.read_draft_size(14), VGA.Scale.read_draft_size(HEAD)
    local mark = VGA.Scale.read_size(-2)
    frame.mark:SetTexture(VGA.MEDIA .. VGA.Chip.read_picture(look.arrow))
    frame.mark:SetVertexColor(look.colour[1], look.colour[2], look.colour[3], 1)
    frame.mark:SetSize(mark, mark)
    frame.mark:ClearAllPoints()
    frame.mark:SetPoint("LEFT", frame, "LEFT", pad, 0)
    frame.word:SetText(VGA.TEXTS[look.word])
    frame.word:SetTextColor(look.colour[1], look.colour[2], look.colour[3], 1)
    frame.note:SetText(read_note(rating))
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", tip, "TOPLEFT", 0, -VGA.Scale.read_draft_size(4))
    frame:SetPoint("TOPRIGHT", tip, "TOPRIGHT", 0, -VGA.Scale.read_draft_size(4))
    frame:SetHeight(head)
    frame.word:ClearAllPoints()
    frame.word:SetPoint("LEFT", frame.mark, "RIGHT", VGA.Scale.read_draft_size(6), 0)
    frame.note:ClearAllPoints()
    frame.note:SetPoint("RIGHT", frame, "RIGHT", -pad, 0)
    frame.line:ClearAllPoints()
    frame.line:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    frame.line:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    frame:Show()
    pieces.shown_verdict = frame.word:GetText()
    VGA.TooltipBlock.update(tip, { part = "head", height = head })
end

local function read_line_for(tip, label)
    local name = tip:GetName()
    for index = 1, tip:NumLines() do
        local left, right = _G[name .. "TextLeft" .. index], _G[name .. "TextRight" .. index]
        local words = left and left:GetText()
        if words and right and (right:GetText() or "") == "" and words:find(label, 1, true) then return right end
    end
end

local function read_chip(tip, pieces)
    pieces.used = pieces.used + 1
    pieces.chips[pieces.used] = pieces.chips[pieces.used] or VGA.Chip.create(tip)
    return pieces.chips[pieces.used]
end

local function write_chip(tip, pieces, right, value)
    right:SetText(string.format(RESERVE, VGA.MEDIA .. VGA.Chip.read_picture("▲")))
    right:SetAlpha(0)
    right:Show()
    pieces.hidden[#pieces.hidden + 1] = right
    local chip = read_chip(tip, pieces)
    VGA.Chip.update(chip, { kind = value > 0 and "green" or "red", arrow = value > 0 and "▲" or "▼", figure = (read_figure(value)) or "" })
    chip:ClearAllPoints()
    chip:SetPoint("RIGHT", right, "RIGHT", 0, 0)
    chip:Show()
end

local function write_lost_line(tip, pieces, label, value)
    local quiet = colours.quiet
    tip:AddDoubleLine(label, " ", quiet[1], quiet[2], quiet[3], quiet[1], quiet[2], quiet[3])
    write_chip(tip, pieces, _G[tip:GetName() .. "TextRight" .. tip:NumLines()], value)
end

local function check_label_before(one, other)
    return one.label < other.label
end

local function read_lost(tip, deltas)
    local lost = {}
    for key, value in pairs(deltas) do
        local label = _G[key]
        if value < 0 and type(label) == "string" and not read_line_for(tip, label) then lost[#lost + 1] = { label = label, value = value } end
    end
    table.sort(lost, check_label_before)
    return lost
end

local function write_chips(tip, pieces, deltas)
    local lost = read_lost(tip, deltas)
    for key, value in pairs(deltas) do
        local label = _G[key]
        local right = value ~= 0 and type(label) == "string" and read_line_for(tip, label)
        if right then write_chip(tip, pieces, right, value) end
    end
    for _, line in ipairs(lost) do write_lost_line(tip, pieces, line.label, line.value) end
    local shown = {}
    for index = 1, pieces.used do shown[index] = pieces.chips[index] end
    VGA.Chip.update_widths(shown)
end

local function read_inline_mark(arrow, colour)
    local tint = math.floor(colour[1] * 255) .. ":" .. math.floor(colour[2] * 255) .. ":" .. math.floor(colour[3] * 255)
    return "|T" .. VGA.MEDIA .. VGA.Chip.read_picture(arrow) .. ":0:0:0:0:32:32:0:32:0:32:" .. tint .. "|t"
end

local function read_set_count(set)
    local count = 0
    for place = 1, 19 do
        local link = GetInventoryItemLink("player", place)
        if link and select(16, C_Item.GetItemInfo(link)) == set then count = count + 1 end
    end
    return count
end

local function write_set_break(tip, link, worn)
    local _, first = next(worn)
    local set = first and select(16, C_Item.GetItemInfo(first))
    if not set or select(16, C_Item.GetItemInfo(link)) == set then return end
    local count = read_set_count(set)
    if count < 2 then return end
    local name = C_Item.GetItemSetInfo and C_Item.GetItemSetInfo(set) or ""
    tip:AddLine(read_inline_mark("▼", BREAK) .. " " .. string.format(VGA.TEXTS.compare_breaks_set, name, count, count - 1), BREAK[1], BREAK[2], BREAK[3], true)
end

local function update_compare(tip, data)
    if not (tip.GetName and tip:GetName() and tip.GetPadding and data) then return end
    local link = data.hyperlink or (tip.GetItem and select(2, tip:GetItem()))
    local rating = addon.read_rating(link)
    if not rating then return end
    local pieces = kept[tip] or create_kept(tip)
    addon.update_compare_cleared(tip)
    write_chips(tip, pieces, read_deltas(read_stats(link), read_worn_stats(rating.worn)))
    write_set_break(tip, link, rating.worn)
    update_verdict(tip, pieces, rating)
end

function addon.read_tip_verdict(tip)
    return kept[tip] and kept[tip].shown_verdict
end

function addon.read_tip_note(tip)
    return kept[tip] and kept[tip].verdict.note:GetText()
end

function addon.read_tip_verdict_mark(tip)
    return kept[tip] and kept[tip].verdict.mark
end

function addon.read_tip_chips(tip)
    return kept[tip] and kept[tip].chips
end

if TooltipDataProcessor and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data)
        VGA.Safely.update("tooltip compare", update_compare, tip, data)
    end)
end
