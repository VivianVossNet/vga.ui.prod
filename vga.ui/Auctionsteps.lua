-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the offer lines of Kaufen's open result (K1225, manual/view/vga-auction-open.html B-D, manual/view/vga-auction-open-buy.html E-K2), which since Entwurf 2 are the price steps themselves (K1221's steps, no second table): the offers of the open item asked of the game once through the query line (addon.write_auction_query, K0693), sorted by price; a commodity's offers read as one line per price each with the quantity at that price, the player's own pieces marked and never counted as bought, since the game skips them; an item's auctions grouped by buyout and item level with their count, bid-only auctions left out, the player's own counted apart, the others kept cheapest first so a chosen line buys its own cheapest auction not the player's, never one of another line. How much a line is dearer than the first stands as a chip, at least 25 % red; a quantity runs through the lines from the cheapest, the last line it reaches ringed and, where only part of it is taken, its quantity told as »6 von 80«; where the last pieces taken cost at least 25 % more than the first, a sentence says how many and by how much (as the guard's Funktion 3 warned, K1221).

-- {K1225} {K1221}

local _, addon = ...
local VGA = LibVGA
local DEAR = 0.25

function addon.read_step_chip(unit, first)
    local share = first > 0 and unit / first - 1 or 0
    if share <= 0 then return { kind = "grey", arrow = "≈", figure = VGA.TEXTS.cheapest_step } end
    return { kind = share >= DEAR and "red" or "grey", arrow = "▲", figure = math.floor(share * 100 + 0.5) .. " %" }
end

function addon.read_commodity_lines(item)
    local lines, by_unit = {}, {}
    for index = 1, C_AuctionHouse.GetNumCommoditySearchResults(item) do
        local found = C_AuctionHouse.GetCommoditySearchResultInfo(item, index)
        if found and found.unitPrice then
            local line = by_unit[found.unitPrice]
            if not line then
                line = { unit = found.unitPrice, quantity = 0, own = 0 }
                by_unit[found.unitPrice] = line
                lines[#lines + 1] = line
            end
            line.quantity = line.quantity + (found.quantity or 0)
            line.own = line.own + (found.numOwnerItems or 0)
        end
    end
    table.sort(lines, function(one, other) return one.unit < other.unit end)
    return lines
end

local function read_item_group(groups, by_key, found)
    local level = found.itemKey and found.itemKey.itemLevel or 0
    local key = found.buyoutAmount .. ":" .. level
    local group = by_key[key]
    if group then return group end
    group = { unit = found.buyoutAmount, level = level > 0 and level or false, quantity = 0, own = 0, auctions = {} }
    by_key[key] = group
    groups[#groups + 1] = group
    return group
end

local function check_group_order(one, other)
    if one.unit ~= other.unit then return one.unit < other.unit end
    return (one.level or 0) < (other.level or 0)
end

function addon.read_item_lines(key)
    local groups, by_key = {}, {}
    for index = 1, C_AuctionHouse.GetNumItemSearchResults(key) do
        local found = C_AuctionHouse.GetItemSearchResultInfo(key, index)
        if found and found.buyoutAmount and found.buyoutAmount > 0 then
            local group = read_item_group(groups, by_key, found)
            group.quantity = group.quantity + 1
            if found.containsOwnerItem then
                group.own = group.own + 1
            else
                group.auctions[#group.auctions + 1] = found.auctionID
            end
        end
    end
    table.sort(groups, check_group_order)
    return groups
end

function addon.read_line_free(line)
    return math.max((line.quantity or 0) - (line.own or 0), 0)
end

function addon.read_offered(lines)
    local sum = 0
    for _, line in ipairs(lines) do sum = sum + addon.read_line_free(line) end
    return sum
end

function addon.read_taken(lines, quantity)
    local takes, left, last = {}, quantity, nil
    for index, line in ipairs(lines) do
        local take = math.min(left, addon.read_line_free(line))
        takes[index] = take
        if take > 0 then last = index end
        left = left - take
    end
    return takes, last
end

function addon.read_taken_sum(lines, takes)
    local sum = 0
    for index, line in ipairs(lines) do sum = sum + line.unit * (takes[index] or 0) end
    return sum
end

function addon.read_dear_words(lines, takes)
    local first = lines[1] and lines[1].unit or 0
    local pieces, most = 0, 0
    for index, line in ipairs(lines) do
        local share = first > 0 and line.unit / first - 1 or 0
        if share >= DEAR and (takes[index] or 0) > 0 then pieces, most = pieces + takes[index], math.max(most, share) end
    end
    if pieces == 0 then return nil end
    return string.format(VGA.TEXTS.steps_dear, pieces, math.floor(most * 100 + 0.5))
end

function addon.write_offers_query(row)
    if not (row and C_AuctionHouse.SendSearchQuery) then return end
    local price = Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0
    addon.write_auction_query(function() C_AuctionHouse.SendSearchQuery(row.key, { { sortOrder = price, reverseSort = false } }, true) end)
end
