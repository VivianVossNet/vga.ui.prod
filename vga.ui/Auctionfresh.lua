-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: »Meine Auktionen« checked afresh on a click (K1221, manual/view/vga-auctions.html »Meine Auktionen: frisch prüfen«): a line between the figures and the list - at the left in quiet words how old the state is, »Stand: Lesung des Hauses vor 14 Min.«, »Prüfe 2 von 3 …« while it checks, »Frisch geprüft · gerade eben« after -, at the right the metal button »Jetzt prüfen«, off while a check runs. A click asks the house once for the offers of every item the player offers, one after another through the query line (addon.write_auction_query, K0693), and keeps for each the cheapest offer not the player's own, its price each; the page's chips, its red count and the sidebar's then follow that state instead of the last whole reading, for this visit. No toast: the result stands on the page looked at. The line is a composition judged once (wowmock/compositions.lua), built as an object: one maker, one layer.

-- {K1221}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local SOLD = 1
local fresh = { lowest = {}, pending = {}, total = 0, done = 0 }

function addon.create_fresh_line(page)
    local line = CreateFrame("Frame", nil, page)
    line.words = VGA.Text.create(line, { kind = "small", colour = colours.quiet })
    line.button = VGA.Button.create(line, { words = VGA.TEXTS.fresh_check, kind = "metal", on_click = addon.render_fresh_check })
    line.grid = VGA.Grid.create(line, { columns = { "rest", "auto" }, row = 0, x = { "left", "right" }, y = "middle", padding = { 0, 4, 0, 4 } })
    return line
end

local function read_minutes(stamp)
    return stamp and math.floor((time() - stamp) / 60)
end

local function read_line_words()
    local texts = VGA.TEXTS
    if fresh.done < fresh.total then return string.format(texts.fresh_running, fresh.done + 1, fresh.total) end
    local checked = read_minutes(fresh.stamp)
    if checked then return checked < 1 and texts.fresh_now or string.format(texts.fresh_done, checked) end
    local read = read_minutes(addon.read_auction_store().scanned)
    return read and string.format(texts.fresh_reading, read) or texts.fresh_unread
end

function addon.update_fresh_line(line, width)
    line.words:SetText(read_line_words())
    VGA.Button.update(line.button, { enabled = fresh.done >= fresh.total })
    local height = math.max(line.button:GetHeight(), VGA.Text.read_height(line.words))
    line:SetSize(width, height)
    VGA.Grid.update(line.grid, { row = { pixels = height }, rows = { { line.words, line.button } }, width = width, start = 0 })
end

function addon.read_fresh_lowest(item)
    if not fresh.stamp then return false end
    return true, fresh.lowest[item]
end

local function read_commodity_lowest(item)
    for index = 1, C_AuctionHouse.GetNumCommoditySearchResults(item) do
        local found = C_AuctionHouse.GetCommoditySearchResultInfo(item, index)
        if found and found.quantity - (found.numOwnerItems or 0) > 0 then return found.unitPrice end
    end
end

local function read_item_lowest(key)
    local lowest
    for index = 1, C_AuctionHouse.GetNumItemSearchResults(key) do
        local found = C_AuctionHouse.GetItemSearchResultInfo(key, index)
        if found and found.buyoutAmount and not found.containsOwnerItem then
            local each = found.buyoutAmount / math.max(found.quantity or 1, 1)
            lowest = math.min(lowest or each, each)
        end
    end
    return lowest
end

local function write_fresh_query(key)
    local price = Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0
    addon.write_auction_query(function() C_AuctionHouse.SendSearchQuery(key, { { sortOrder = price, reverseSort = false } }, true) end)
end

function addon.render_fresh_check()
    local owned = C_AuctionHouse.GetOwnedAuctions and C_AuctionHouse.GetOwnedAuctions() or {}
    fresh.pending, fresh.found, fresh.total, fresh.done = {}, {}, 0, 0
    for _, auction in ipairs(owned) do
        local key = auction.itemKey
        if key and auction.status ~= SOLD and not fresh.pending[key.itemID] then
            fresh.pending[key.itemID] = key
            fresh.total = fresh.total + 1
            write_fresh_query(key)
        end
    end
    if fresh.total == 0 then fresh.stamp, fresh.lowest = time(), {} end
    addon.render_fresh_done()
end

local function update_fresh_heard(item, commodity)
    local key = fresh.pending[item]
    if not key then return end
    fresh.pending[item] = nil
    fresh.found[item] = commodity and read_commodity_lowest(item) or (not commodity and read_item_lowest(key)) or nil
    fresh.done = fresh.done + 1
    if fresh.done >= fresh.total then fresh.stamp, fresh.lowest = time(), fresh.found end
    addon.render_fresh_done()
end

local function update_fresh_visit()
    fresh.lowest, fresh.pending, fresh.total, fresh.done, fresh.stamp = {}, {}, 0, 0, nil
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_SHOW" }) do pcall(events.RegisterEvent, events, name) end
events:SetScript("OnEvent", function(_, event, first)
    if event == "AUCTION_HOUSE_SHOW" then return update_fresh_visit() end
    local item = type(first) == "table" and first.itemID or first
    VGA.Safely.update("auctions fresh", update_fresh_heard, item, event == "COMMODITY_SEARCH_RESULTS_UPDATED")
end)
