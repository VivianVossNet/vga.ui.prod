-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' line beneath the game's item tooltip as the accepted draft draws it (manual/view/vga-tooltip.html, K0604, K0626, K0633): LibVGA's accordion »AUKTIONEN«, closed, the market value at its right in our coins, in a block of its own at the tooltip's foot, the lowest of its layers (VGA.TooltipBlock.update_foot, K0900), below every line of the game's - the room kept by LibVGA's tooltip block (VGA.TooltipBlock.update, K0780) - so no line of the game's, as the sell price, ever lies under it and no room stays empty (K0744); nothing where the auction house was never read for the item. Beneath it, for a player who knows Enchanting (K0636), LibVGA's accordion »ENTZAUBERN« with the expected value of disenchanting the item (Disenchant.lua, K0752), »–« where a material has no market value, nothing for an item that cannot be disenchanted; each accordion as high as one, the foot as high as all; the tooltip at least as wide as the widest word and its figure need beside each other, so a short item's tooltip never lets them run into each other (K0752). In the plain tooltip neither carries a chevron, since it cannot be opened there (K0752). Opening them - the graph, market value, lowest now, thirty days, basis; the materials with amount, chance and value - belongs to the fixed window of K0604 (Tipwindow.lua, K0753), whose lines this foot leaves alone.

-- {K1198} {K1151} {K1146} {K0900} {K0780} {K0752} {K0604} {K0626} {K0633} {K0744}

local _, addon = ...
local VGA = LibVGA
local INSET = 10
local BOTTOM = 10
local FOOT_RANK = 2
local kept = {}

local function update_cleared(tip)
    for _, piece in ipairs(kept[tip] or {}) do piece:Hide() end
    if kept[tip] then kept[tip].used = 0 end
    if tip.vga_least then tip:SetMinimumWidth(0) end
    tip.vga_least = nil
end

function addon.create_tip_room(tip)
    if kept[tip] then return kept[tip] end
    kept[tip] = { used = 0 }
    tip:HookScript("OnTooltipCleared", update_cleared)
    VGA.TooltipBlock.create(tip)
    return kept[tip]
end

local function read_piece(tip, create)
    local pieces = addon.create_tip_room(tip)
    pieces.used = pieces.used + 1
    pieces[pieces.used] = pieces[pieces.used] or create(tip)
    pieces[pieces.used]:Show()
    return pieces[pieces.used]
end

local function create_label(tip)
    local label = VGA.Accordion.create(tip)
    label:EnableMouse(false)
    return label
end

local function update_labels_placed(tip, height)
    local pieces = kept[tip] or { used = 0 }
    local step = VGA.Accordion.read_height()
    for index = 1, pieces.used do
        local label = pieces[index]
        local rise = BOTTOM + height + (pieces.used - index) * step
        label:ClearAllPoints()
        label:SetPoint("BOTTOMLEFT", tip, "BOTTOMLEFT", INSET, rise)
        label:SetPoint("BOTTOMRIGHT", tip, "BOTTOMRIGHT", -INSET, rise)
    end
end

local function update_least_width(tip)
    if not tip.SetMinimumWidth then return end
    local pieces, pad, widest = kept[tip], VGA.Scale.read_draft_size(12), 0
    for index = 1, pieces.used do
        local label = pieces[index]
        local figure = label.money:IsShown() and (label.money.vga_width or 0) or VGA.Text.read_width(label.count)
        widest = math.max(widest, VGA.Text.read_width(label.name) + figure)
    end
    tip:SetMinimumWidth(math.ceil(widest + 3 * pad + 2 * INSET))
    tip.vga_least = true
end

local function write_accordions(tip, rows)
    for _, row in ipairs(rows) do
        local label = read_piece(tip, create_label)
        VGA.Accordion.update(label, { word = VGA.Text.read_capitals(row.word), width = 1, count = row.copper == nil and "–" or false, copper = row.copper or false })
    end
    update_least_width(tip)
    VGA.TooltipBlock.update_foot(tip, { rank = FOOT_RANK, height = #rows * VGA.Accordion.read_height(), lay = update_labels_placed })
end

local function read_rounded(copper)
    return copper and math.floor(copper + 0.5)
end

local function read_tip_rows(item, link)
    local rows = {}
    local market = addon.read_market(item)
    if market then rows[#rows + 1] = { word = VGA.TEXTS.auctions, copper = read_rounded(market) } end
    local found = addon.check_enchanter() and addon.read_disenchant(link)
    if found then rows[#rows + 1] = { word = VGA.TEXTS.disenchant, copper = read_rounded(addon.read_disenchant_value(found)) } end
    return rows
end

local function update_item_tip(tip, data)
    local item = data and data.id
    if not (item and tip.GetPadding and tip.SetPadding) or tip.vga_window then return end
    local rows = read_tip_rows(item, data.hyperlink or item)
    if #rows > 0 then write_accordions(tip, rows) end
end

function addon.read_tip_label(tip, index)
    return kept[tip] and kept[tip][index or 1]
end

local function update_item_tip_safely(tip, data)
    VGA.Safely.update("auctions tooltip", update_item_tip, tip, data)
end

if TooltipDataProcessor and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, update_item_tip_safely)
end
