-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's money as the accepted draft draws it (manual/view/vga-windows.html .money): gold, silver and copper, each figure followed by its coin, the coin centred on the figure's line, two draft pixels between figure and coin and six between the groups, closer than the draft's four and twelve since the owner's word of 20 November 2026 (K0539), so a separator beside the money reads as one; leading empty groups left out, the copper always shown; shared by every element that shows money; read as text with the coins as inline pictures for lines of text and tooltips (VGA.Money.read_text, K0632) - the money in text a meta-object fed by the amount, the text's face and the gap between units (K1063, manual/view/vga-money-text.html): each coin 0.8 of the face, so it keeps within the line (K1549), two draft pixels after its figure, the units eight apart by default, never fewer than four, the gaps the wholly clear picture Media/Empty of their width - not Media/Clear, the inputs' cross, which showed as a thin white line (K1086) -, so figures and coins never run into each other; greyed, its figures in LibVGA's grey and its coins without colour and darkened, as a loot entry taken shows it (VGA.Money.update with greyed, K0874). VGA.Money.update with colour sets the figures in a colour of their own, red where the player cannot pay, its own ink again without one (K0994). Money told in a sentence, where coins would break its flow, is written in words - »13 Gold 9 Silber 60 Kupfer«, the units in the player's language, none left at nought but the last (VGA.Money.read_words, K1225).

-- {K1549} {K1225} {K1163} {K1147} {K1146} {K1136} {K1086} {K1063} {K0994} {K0874} {K0789} {K0258} {K0388} {K0403} {K0539} {K0632}

local VGA = LibVGA
local WIDEST_MONEY = 99999999
local probes = {}
VGA.Money = {}
local DRAFT_BASE = 13
local NEAR = 2
local DIMMED = 0.6
local APART = 6
local TEXT_COIN_GAP = 2
local TEXT_UNIT_GAP = 8
local TEXT_LEAST_GAP = 4
local COIN_SHARE = 0.8
local COINS = { { 10000, "CoinGold" }, { 100, "CoinSilver" }, { 1, "CoinCopper" } }

function VGA.Money.create(parent, plan)
    local money, colour = CreateFrame("Frame", nil, parent), plan and plan.colour
    money.groups, money.vga_colour, money.kind = {}, colour or VGA.COLOURS.ink, plan and plan.kind
    for index, coin in ipairs(COINS) do
        local group = { text = VGA.Text.create(money, { kind = "body", colour = colour }), coin = money:CreateTexture(nil, "ARTWORK") }
        group.coin:SetTexture(VGA.MEDIA .. coin[2])
        money.groups[index] = group
    end
    return money
end

local function update_group(money, group, count, x)
    local scale = VGA.Scale.read_base() / DRAFT_BASE
    local size, near = math.floor(10 * scale + 0.5), math.floor(NEAR * scale + 0.5)
    group.text:SetFontObject(VGA.Face.read_frame_font("figures_" .. (money.kind or "body")))
    group.text:SetText(count)
    group.text:ClearAllPoints()
    group.text:SetPoint("TOPLEFT", money, "TOPLEFT", x, 0)
    group.coin:SetSize(size, size)
    group.coin:ClearAllPoints()
    group.coin:SetPoint("LEFT", group.text, "RIGHT", near, 0)
    return x + math.ceil(VGA.Text.read_width(group.text)) + near + size
end

local function update_copper(money, copper)
    local apart = VGA.Scale.read_draft_size(APART)
    local left, x, shown = copper or 0, 0, false
    for index, coin in ipairs(COINS) do
        local group = money.groups[index]
        local count = math.floor(left / coin[1])
        left = left - count * coin[1]
        shown = shown or count > 0 or index == #COINS
        group.text:SetShown(shown)
        group.coin:SetShown(shown)
        if shown then x = update_group(money, group, count, x) + apart end
    end
    money.vga_width = math.max(1, x - apart)
    money:SetWidth(money.vga_width)
    money:SetHeight(math.ceil(VGA.Text.read_height(money.groups[#COINS].text)))
end

local function update_colour(money, colour)
    local ink = colour or money.vga_colour
    for _, group in ipairs(money.groups) do group.text:SetTextColor(ink[1], ink[2], ink[3], 1) end
end

local function update_greyed(money, greyed)
    local ink, light = greyed and VGA.COLOURS.greyed or money.vga_colour, greyed and DIMMED or 1
    for _, group in ipairs(money.groups) do
        group.text:SetTextColor(ink[1], ink[2], ink[3], 1)
        group.coin:SetDesaturated(greyed)
        group.coin:SetVertexColor(light, light, light)
    end
end

VGA.Money.PLAN = {
    { "kind", "string" },
    { "copper", "number", update_copper },
    { "greyed", "boolean", update_greyed },
    { "colour", "colour|false", update_colour },
}

function VGA.Money.update(money, plan)
    VGA.Plan.update(money, plan, VGA.Money.PLAN)
end

local function read_face_size(kind)
    local _, size = VGA.Face.read_font(kind or "body"):GetFont()
    return math.floor((size or VGA.Scale.read_size(0)) + 0.5)
end

local function read_text_gap(pixels)
    return "|T" .. VGA.MEDIA .. "Empty:1:" .. math.floor(VGA.Scale.read_draft_size(pixels) + 0.5) .. "|t"
end

function VGA.Money.read_widest(kind, copper)
    local key = kind or "plain"
    if not probes[key] then
        probes[key] = VGA.Money.create(UIParent, { colour = VGA.COLOURS.ink, kind = kind })
        probes[key]:Hide()
    end
    VGA.Money.update(probes[key], { copper = copper or WIDEST_MONEY })
    return math.ceil(probes[key]:GetWidth())
end

function VGA.Money.read_text(copper, plan)
    plan = plan or {}
    local size = math.floor(read_face_size(plan.kind) * COIN_SHARE + 0.5)
    local parts = {}
    for index, coin in ipairs(COINS) do
        local count = math.floor(copper / coin[1])
        if index > 1 then count = count % 100 end
        if count > 0 or (index == #COINS and #parts == 0) then
            parts[#parts + 1] = count .. read_text_gap(TEXT_COIN_GAP) .. "|T" .. VGA.MEDIA .. coin[2] .. ":" .. size .. ":" .. size .. "|t"
        end
    end
    return table.concat(parts, read_text_gap(math.max(plan.gap or TEXT_UNIT_GAP, TEXT_LEAST_GAP)))
end

function VGA.Money.read_words(copper)
    local texts, parts = VGA.TEXTS, {}
    local counts = { math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100 }
    local words = { texts.money_gold, texts.money_silver, texts.money_copper }
    for index, count in ipairs(counts) do
        if count > 0 or (index == #counts and #parts == 0) then parts[#parts + 1] = string.format(words[index], count) end
    end
    return table.concat(parts, " ")
end

