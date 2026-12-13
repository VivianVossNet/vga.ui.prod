-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the blue badge »Angepinnt« in an item's tooltip, as the accepted draft draws place C (manual/view/vga-tooltip-pinned.html, K0900): for every item that stands fixed at the end of the bags - the hearthstone, the tools, the player's own pins (addon.check_bag_pinned, K0898) - LibVGA's chip as a label without a sign, blue, at the right beneath the game's lines and a hairline, above vga.auctions' accordions, a layer of LibVGA's tooltip foot (VGA.TooltipBlock.update_foot); in every tooltip that shows an item, the fixed window excepted, which carries its own accordions. Beneath everything, the foot's lowest layer, a small quiet line tells how to pin, for an item in the bags alone, where the click works: »Alt + Rechtsklick: anpinnen«, »… lösen« for the player's own pins, »Immer angepinnt« for the hearthstone and the tools, which cannot be loosened (K0902). While the auction house is open, an item of the bags it takes reads »Rechtsklick: in Verkaufen wählen« on a line of its own above the pinning hint, so the foot stays within the tooltip's width, every hint left-aligned, the right-click choosing it on Verkaufen (addon.check_bag_sellable, K1221 function 7); never while the house is closed. The badge and the hint name the width they need to LibVGA's tooltip block, which makes the tooltip as wide as its longest text (K1277). The quiet line is laid by addon.update_tip_hint(tip, words), which a key's tooltip uses too - the totem bar's Shift+click line (K1384).

-- {K1384} {K1277} {K1151} {K0904} {K0902} {K0900} {K0898} {K0888} {K0780}

local _, addon = ...
local VGA = LibVGA
local INSET = 10
local GAP = 6
local FOOT_RANK, HINT_RANK = 1, 3
local badges = setmetatable({}, { __mode = "k" })
local hints = setmetatable({}, { __mode = "k" })

local function read_width(content)
    return content + 2 * VGA.Scale.read_draft_size(INSET)
end

local function create_badge(tip)
    local frame = CreateFrame("Frame", nil, tip)
    local badge = { frame = frame, chip = VGA.Chip.create(frame) }
    badge.grid = VGA.Grid.create(frame, { columns = { "rest" }, padding = { GAP, INSET, GAP, INSET }, row = 0, x = "right", lines = "all" })
    tip:HookScript("OnTooltipCleared", function() frame:Hide() end)
    return badge
end

local function create_hint(tip)
    local frame = CreateFrame("Frame", nil, tip)
    local hint = { frame = frame, text = VGA.Text.create(frame, { kind = "small", colour = VGA.COLOURS.quiet }) }
    hint.text:SetJustifyH("LEFT")
    hint.grid = VGA.Grid.create(frame, { columns = { "rest" }, padding = { 0, INSET, GAP, INSET }, row = 0 })
    tip:HookScript("OnTooltipCleared", function() frame:Hide() end)
    return hint
end

local function read_bag_owner(tip)
    local owner = tip.GetOwner and tip:GetOwner()
    local holder = owner and owner.GetParent and owner:GetParent()
    local bag = holder and holder.slots and holder:GetID()
    if bag ~= nil and bag >= 0 and bag <= addon.read_final_bag() then return owner, bag end
    return nil
end

local function read_hint(item, owner, bag)
    local texts = VGA.TEXTS
    if addon.check_bag_pin_fixed(item) then return texts.tip_pinned_fixed end
    local pin = addon.check_bag_pinned({ itemID = item }) and texts.tip_unpin_hint or texts.tip_pin_hint
    local sellable = addon.check_bag_sellable and addon.check_bag_sellable(bag, owner:GetID())
    return sellable and (texts.tip_sell_hint .. "\n" .. pin) or pin
end

local function update_hint_laid(tip)
    local hint = hints[tip]
    VGA.Grid.update(hint.grid, { rows = { { hint.text } }, width = math.max(tip:GetWidth(), read_width(VGA.Text.read_width(hint.text))), start = 0 })
    local _, height = VGA.Grid.read_size(hint.grid)
    return height or 0
end

function addon.update_tip_hint(tip, words)
    hints[tip] = hints[tip] or create_hint(tip)
    local hint = hints[tip]
    hint.text:SetText(words)
    hint.frame:Show()
    VGA.TooltipBlock.update_foot(tip, { rank = HINT_RANK, height = update_hint_laid(tip), lay = update_hint_laid, frame = hint.frame, width = read_width(VGA.Text.read_width(hint.text)) })
end

local function update_hint(tip, item)
    local owner, bag = read_bag_owner(tip)
    if not owner then return end
    addon.update_tip_hint(tip, read_hint(item, owner, bag))
end

function addon.read_tip_hint(tip)
    return hints[tip]
end

local function update_badge_laid(tip)
    local badge = badges[tip]
    VGA.Grid.update(badge.grid, { rows = { { badge.chip } }, width = math.max(tip:GetWidth(), read_width(badge.chip:GetWidth())), start = 0 })
    local _, height = VGA.Grid.read_size(badge.grid)
    return height or 0
end

local function update_badge(tip, item)
    if not addon.check_bag_pinned({ itemID = item }) then return end
    badges[tip] = badges[tip] or create_badge(tip)
    local badge = badges[tip]
    VGA.Chip.update(badge.chip, { kind = "blue", arrow = false, figure = VGA.TEXTS.tip_pinned or "" })
    badge.frame:Show()
    VGA.TooltipBlock.update_foot(tip, { rank = FOOT_RANK, height = update_badge_laid(tip), lay = update_badge_laid, frame = badge.frame, width = read_width(badge.chip:GetWidth()) })
end

function addon.read_tip_badge(tip)
    return badges[tip]
end

local function update_item_tip(tip, data)
    local item = data and data.id
    if not (item and tip.GetPadding and tip.SetPadding) or tip.vga_window then return end
    update_badge(tip, item)
    update_hint(tip, item)
end

if TooltipDataProcessor and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip, data) VGA.Safely.update("pinned tooltip", update_item_tip, tip, data) end)
end
