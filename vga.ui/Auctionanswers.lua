-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' fresh answers kept in the one place for prices (K1227, K1262): every answer the house gives between two whole readings - Kaufen's list, an item's offers on Kaufen or Verkaufen, the fresh check of »Meine Auktionen«, the game's own window's searches alike - writes the item's lowest price each - an item answer's buyoutAmount as the game gives it, by the piece, as its own sell frame takes it (K1464) - and the quantity on offer into today's day of the item with the time (addon.write_fresh_price, Auctions.lua); the player's own offers count, as the whole reading counts them, and beside it the lowest price each of the others' offers - a commodity's first price with pieces beyond numOwnerItems, an item's least not containsOwnerItem -, false where only the player offers (K1466); an answer for a part of an item - one item level of a piece of equipment, one pet - is left, since its lowest is not the item's; then the one signal (addon.update_prices_heard, Auctionwindow.lua) re-lays the open frames showing prices and tells a watched item below its threshold once a visit. Nothing is asked of the house here; only what it answered is read (manual/view/vga-auctions.html). One task: keep each fresh answer.

-- {K1466} {K1464} {K1262} {K1227}

local _, addon = ...
local VGA = LibVGA

local function read_least(least, price)
    return math.min(least or price, price)
end

local function read_commodity_answer(item)
    local house, lowest, others = C_AuctionHouse, nil, false
    for index = 1, house.GetNumCommoditySearchResults(item) do
        local found = house.GetCommoditySearchResultInfo(item, index)
        if found and found.unitPrice then
            lowest = read_least(lowest, found.unitPrice)
            if (found.quantity or 0) > (found.numOwnerItems or 0) then others = read_least(others or nil, found.unitPrice) end
        end
    end
    return lowest, house.GetCommoditySearchResultsQuantity(item), others
end

local function read_item_answer(key)
    local house, lowest, others = C_AuctionHouse, nil, false
    for index = 1, house.GetNumItemSearchResults(key) do
        local found = house.GetItemSearchResultInfo(key, index)
        if found and found.buyoutAmount then
            lowest = read_least(lowest, found.buyoutAmount)
            if not found.containsOwnerItem then others = read_least(others or nil, found.buyoutAmount) end
        end
    end
    return lowest, house.GetItemSearchResultsQuantity(key), others
end

local function check_whole_item(key)
    if (key.battlePetSpeciesID or 0) ~= 0 then return false end
    local known = C_AuctionHouse.GetItemKeyInfo(key)
    return known ~= nil and (not known.isEquipment or ((key.itemLevel or 0) == 0 and (key.itemSuffix or 0) == 0))
end

local function update_commodity_heard(item)
    addon.write_fresh_price(item, read_commodity_answer(item))
    addon.update_prices_heard({ item })
end

local function update_item_heard(key)
    if not check_whole_item(key) then return end
    addon.write_fresh_price(key.itemID, read_item_answer(key))
    addon.update_prices_heard({ key.itemID })
end

local function read_browse_answer()
    local found = {}
    for _, result in ipairs(C_AuctionHouse.GetBrowseResults()) do
        local key = result.itemKey
        if (key.battlePetSpeciesID or 0) == 0 and (result.minPrice or 0) > 0 then
            local item = found[key.itemID] or { quantity = 0 }
            item.lowest = math.min(item.lowest or result.minPrice, result.minPrice)
            item.quantity = item.quantity + (result.totalQuantity or 0)
            found[key.itemID] = item
        end
    end
    return found
end

local function update_browse_heard()
    local items = {}
    for item, answer in pairs(read_browse_answer()) do
        addon.write_fresh_price(item, answer.lowest, answer.quantity)
        items[#items + 1] = item
    end
    addon.update_prices_heard(items)
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" }) do pcall(events.RegisterEvent, events, name) end
events:SetScript("OnEvent", function(_, event, first)
    if event == "COMMODITY_SEARCH_RESULTS_UPDATED" then return VGA.Safely.update("auctions commodity answer", update_commodity_heard, first) end
    if event == "ITEM_SEARCH_RESULTS_UPDATED" then return VGA.Safely.update("auctions item answer", update_item_heard, first) end
    VGA.Safely.update("auctions list answer", update_browse_heard)
end)
