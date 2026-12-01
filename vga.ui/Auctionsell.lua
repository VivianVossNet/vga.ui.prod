-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' page Verkaufen as the accepted draft draws it (manual/view/vga-auctions.html »Seite Verkaufen«, K0603, K0617, K0619, K0632), every part in LibVGA's groups: at the left the bags' items the auction house takes in LibVGA's list (K0631) - picture, name in its quality's colour with the count and the required level beneath it (K0647), the market value at the right -, the chosen one ringed in gold on a faint gold ground; at the right the figures in LibVGA's figure strip (VGA.FigureStrip.create, K0869) - market value, lowest now, the seven days as a chip, the quantity on offer -, the graph in its group with its legend - median, seven-day mean, lowest to median, on offer - and the range 7, 30 or 90 days, the item's current offers in LibVGA's list under their heads, each sorting them (K0655) - the rating against the market as a chip, the quantity, the price each, the player's own marked -, the posting row - the price each in LibVGA's money field, the quantity in its stepper, the game's three durations in the hours its own texts name - 12, 24 or 48 only where it names none (K0973) -, the gold »Einstellen« -, the player's average cost and the result after the cut as a chip, and the note how the price is proposed and what the deposit is: one copper under the cheapest offer neither the player's own nor a bargain. Offers asked for as the game's own window asks (K0629), anew on every visit (K0625). The bags read for it are every bag the player carries, the reagent bag too, and the profession bags in the bag slots (K0738). Each bag item stands as LibVGA's item row in the bags' cell, a fixed item of the bags with their two blue corners and at the end of the list, never chosen first, as at the merchant (item.pinned, K0975). The offers' list is LibVGA's item table (K0862); the bags' list stays LibVGA's plain list, having no sortable heads.

-- {K1146} {K1136} {K0975} {K0973} {K0869} {K0862} {K0802} {K0800} {K0798} {K0789} {K0785} {K0617} {K0619} {K0625} {K0628} {K0693} {K0629} {K0631} {K0632} {K0647} {K0648} {K0655} {K0738}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local CUT = 0.05
local DURATIONS = { 12, 24, 48 }
local DURATION_NAMES = { "AUCTION_DURATION_ONE", "AUCTION_DURATION_TWO", "AUCTION_DURATION_THREE" }
local RANGES = { 7, 30, 90 }
local BAND = { 0.894, 0.718, 0.314, 0.16 }
local BARS = { 0.227, 0.243, 0.275, 1 }
local MEAN = { 0.604, 0.588, 0.549, 1 }
local OFFERS = 4
local OFFER_HEAD = 28
local OFFER_ROW = 30
local OFFER_CHIP = 82
local BARGAIN, GOOD_DEAL, USUAL = -0.15, -0.03, 0.03
local sell_page
local update_offers
local render_search

local function check_before(one, other)
    if one.pinned ~= other.pinned then return other.pinned end
    return one.place < other.place
end

local function read_bag_items()
    local found, order = {}, {}
    for bag = 0, addon.read_final_bag() do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local content = C_Container.GetContainerItemInfo(bag, slot)
            local location = content and not content.isBound and ItemLocation:CreateFromBagAndSlot(bag, slot)
            if location and C_AuctionHouse.IsSellItemValid(location, false) then
                local entry = found[content.itemID]
                if not entry then
                    entry = { item = content.itemID, count = 0, location = location, icon = content.iconFileID, quality = content.quality, bag = bag, slot = slot, pinned = addon.check_bag_pinned(content), place = #order + 1 }
                    found[content.itemID], order[#order + 1] = entry, entry
                end
                entry.count = entry.count + (content.stackCount or 1)
            end
        end
    end
    table.sort(order, check_before)
    return order
end

local function read_name(item)
    return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(item) or tostring(item)
end


local function read_known_days(values)
    local count = 0
    for _ in pairs(values) do count = count + 1 end
    return count
end

local function read_mean(values, count)
    local means = {}
    for index = 1, count do
        local sum, seen = 0, 0
        for back = math.max(1, index - 6), index do
            if values[back] then sum, seen = sum + values[back], seen + 1 end
        end
        if seen > 0 then means[index] = sum / seen end
    end
    return means
end

local function read_commodity(entry)
    return Enum.ItemCommodityStatus and C_AuctionHouse.GetItemCommodityStatus(entry.location) == Enum.ItemCommodityStatus.Commodity
end

local function read_deposit(page, entry)
    local duration, quantity = page.duration or 2, page.quantity or 1
    if read_commodity(entry) then
        return C_AuctionHouse.CalculateCommodityDeposit and C_AuctionHouse.CalculateCommodityDeposit(entry.item, duration, quantity)
    end
    return C_AuctionHouse.CalculateItemDeposit and C_AuctionHouse.CalculateItemDeposit(entry.location, duration, quantity)
end

local function update_note(page, entry)
    local deposit = read_deposit(page, entry)
    page.note:SetText(string.format(VGA.TEXTS.sell_note, deposit and VGA.Money.read_text(deposit, { kind = "small" }) or "–"))
end

local function update_result(page, entry)
    local average, _, bought = addon.read_cost(entry.item)
    page.result_group:SetShown(average ~= nil)
    if not average then return end
    local holding = addon.read_holdings()[entry.item]
    local way = holding and holding.way and VGA.TEXTS["way_" .. holding.way] or ""
    page.cost_text:SetText(VGA.TEXTS.your_cost)
    VGA.Money.update(page.cost_money, { copper = math.floor(average + 0.5) })
    page.cost_more:SetText("· " .. string.format(VGA.TEXTS.pieces, bought or 0) .. (way ~= "" and (", " .. way) or ""))
    local unit = VGA.MoneyField.read_value(page.price)
    local share = (unit * (1 - CUT) - average) / math.max(average, 1)
    VGA.Chip.update(page.result, { kind = share >= 0 and "green" or "red", arrow = share >= 0 and "▲" or "▼", figure = math.floor(math.abs(share) * 100 + 0.5) .. " %" })
end

function addon.read_week_trend(item)
    local _, median = addon.read_days(item, 8)
    local share = median[8] and median[1] and (median[8] - median[1]) / math.max(median[1], 1)
    if not share then return "grey", "≈", "–" end
    return share >= 0 and "green" or "red", share >= 0 and "▲" or "▼", math.floor(math.abs(share) * 100 + 0.5) .. " %"
end

local function update_figures(page, entry)
    local market, lowest, quantity = addon.read_market(entry.item)
    local figures = page.facts.figures
    VGA.Money.update(figures[1].value, { copper = math.floor((market or 0) + 0.5) })
    VGA.Money.update(figures[2].value, { copper = math.floor((lowest or 0) + 0.5) })
    local kind, arrow, figure = addon.read_week_trend(entry.item)
    VGA.Chip.update(figures[3].value, { kind = kind or "grey", arrow = arrow or false, figure = figure or "" })
    figures[4].value:SetText(quantity or "–")
    return lowest
end

function addon.read_history_graph(item, days)
    local least, median, quantity = addon.read_days(item, days)
    return {
        count = days,
        bars = { values = quantity, colour = BARS },
        band = { low = least, high = median, colour = BAND },
        series = { { values = median, colour = colours.gold, thickness = 2 }, { values = read_mean(median, days), colour = MEAN, dashed = true } },
        note = read_known_days(median) < 2 and VGA.TEXTS.graph_from_two_days or nil,
    }
end

local function update_graph(page, entry)
    VGA.Graph.update(page.graph, { data = addon.read_history_graph(entry.item, RANGES[page.range or 2]), width = page.graph_width, height = page.graph_height })
end

local function update_detail(page)
    local entry = page.chosen
    page.detail:SetShown(entry ~= nil)
    if not entry then return end
    local lowest = update_figures(page, entry)
    update_graph(page, entry)
    page.quantity = math.min(page.quantity or entry.count, entry.count)
    VGA.Stepper.update(page.stepper, { number = page.quantity })
    if page.proposed ~= entry.item then
        page.proposed = entry.item
        local market = addon.read_market(entry.item)
        VGA.MoneyField.update(page.price, { copper = math.max(1, math.floor((lowest and lowest - 1) or market or 1)) })
    end
    update_result(page, entry)
    update_note(page, entry)
end

local function update_entry_line(line, entry)
    local page = sell_page
    local chosen, pad = page.chosen == entry, VGA.Scale.read_draft_size(12)
    local level = addon.read_item_level(entry.item)
    local sub = string.format(VGA.TEXTS.pieces, entry.count) .. ((level and level > 1) and (" · " .. VGA.TEXTS.level .. " " .. addon.read_level_text(level)) or "")
    VGA.Money.update(line.money, { copper = math.floor((addon.read_market(entry.item) or 0) + 0.5) })
    line.money:ClearAllPoints()
    line.money:SetPoint("RIGHT", line, "RIGHT", -pad, 0)
    VGA.ItemRow.update(line, { item = { icon = entry.icon, id = entry.item, name = read_name(entry.item), quality = entry.quality, sub = sub, pinned = entry.pinned }, left = 0, right = page.list_width * 0.55 + VGA.Scale.read_draft_size(36) })
    VGA.ItemRow.update(line, { chosen = chosen or false })
    line.rule:SetShown(line.index > 1 and not chosen)
end

local function update_lines(page)
    local height = VGA.Scale.read_draft_size(40)
    local room = page:GetHeight()
    page.list_group:ClearAllPoints()
    page.list_group:SetPoint("TOPLEFT", page, "TOPLEFT")
    page.list_group:SetSize(page.list_width, math.max(room, height))
    VGA.Group.update(page.list_group)
    page.list:ClearAllPoints()
    page.list:SetPoint("TOPLEFT", page.list_group, "TOPLEFT")
    VGA.List.update(page.list, { items = page.entries, width = page.list_width, room = math.max(room, height), row_height = height })
end

local function render_chosen(line)
    local page = sell_page
    page.chosen, page.quantity = page.entries[line.index], nil
    update_lines(page)
    update_detail(page)
    update_offers(page)
    render_search(page)
end

local function render_entry_tip(line)
    local entry = sell_page.entries[line.index]
    if entry then addon.render_item_tip(line, { bag = entry.bag, slot = entry.slot, id = entry.item }) end
end

local function create_entry_line(parent, index)
    local line = VGA.ItemRow.create(parent, { choosable = true, cell = true, on_click = render_chosen, on_enter = render_entry_tip, on_leave = addon.update_item_tip_hidden })
    line.index = index
    line.money = VGA.Money.create(line, { colour = colours.ink })
    return line
end

local function render_step(stepper, step)
    local page = sell_page
    if not page.chosen then return end
    page.quantity = math.max(1, math.min(page.chosen.count, (page.quantity or 1) + step))
    VGA.Stepper.update(stepper, { number = page.quantity })
    update_note(page, page.chosen)
end

local function render_post()
    local page = sell_page
    local entry = page.chosen
    if not entry then return end
    local unit, duration = VGA.MoneyField.read_value(page.price), page.duration or 2
    local commodity = read_commodity(entry)
    if commodity then
        C_AuctionHouse.PostCommodity(entry.location, duration, page.quantity or 1, unit)
    else
        C_AuctionHouse.PostItem(entry.location, duration, page.quantity or 1, nil, unit)
    end
end

local function read_deal(unit, market)
    if not market or market <= 0 then return "grey", "≈", "–" end
    local share = (unit - market) / market
    local percent = math.floor(math.abs(share) * 100 + 0.5) .. " %"
    if share <= BARGAIN then return "gold", "▼", percent end
    if share <= GOOD_DEAL then return "green", "▼", percent end
    if share < USUAL then return "grey", "≈", percent end
    return "red", "▲", percent
end

addon.read_deal = read_deal

local function read_offers(entry)
    local offers = {}
    if entry.commodity then
        for index = 1, C_AuctionHouse.GetNumCommoditySearchResults(entry.item) do
            local found = C_AuctionHouse.GetCommoditySearchResultInfo(entry.item, index)
            if found then offers[#offers + 1] = { unit = found.unitPrice, quantity = found.quantity, own = found.containsOwnerItem } end
        end
    elseif entry.key then
        for index = 1, C_AuctionHouse.GetNumItemSearchResults(entry.key) do
            local found = C_AuctionHouse.GetItemSearchResultInfo(entry.key, index)
            if found and found.buyoutAmount then offers[#offers + 1] = { unit = found.buyoutAmount, quantity = found.quantity, own = found.containsOwnerItem } end
        end
    end
    return offers
end

local function update_offer_line(line, offer)
    local page = sell_page
    local kind, arrow, figure = read_deal(offer.unit, page.market)
    VGA.Chip.update(line.chip, { kind = kind or "grey", arrow = arrow or false, figure = figure or "" })
    line.quantity:SetText(offer.quantity)
    line.own:SetShown(offer.own == true)
    VGA.Money.update(line.money, { copper = offer.unit or 0 })
    VGA.Grid.update(line.grid, { rows = { { line.chip, line.quantity, line.own, nil, line.money } }, width = page.detail_width or false, start = 0 })
end

local function create_offer_line(parent)
    local line = CreateFrame("Frame", nil, parent)
    line.grid = VGA.Grid.create(line, { columns = { 86, "auto", "auto", "rest", "auto" }, gaps = { 0, 8, 0, 0 }, padding = { 0, 12, 0, 12 }, row = 30, x = { "left", "left", "left", "left", "right" } })
    line.chip = VGA.Chip.create(line)
    line.quantity = VGA.Text.create(line, { kind = "figures_small", colour = colours.ink })
    line.own = VGA.Text.create(line, { kind = "caption", colour = colours.gold })
    line.own:SetText(VGA.TEXTS.yours)
    line.money = VGA.Money.create(line, { colour = colours.ink, kind = "small" })
    return line
end

local function read_offers_height()
    return VGA.Scale.read_draft_size(OFFER_HEAD) + OFFERS * (VGA.Scale.read_draft_size(OFFER_ROW) + 2)
end

local function update_offer_chips(list)
    local chips = {}
    for _, line in ipairs(VGA.List.read_rows_shown(list)) do chips[#chips + 1] = line.chip end
    VGA.Chip.update_widths(chips)
end

function update_offers(page)
    local entry = page.chosen
    local offers = entry and read_offers(entry) or {}
    page.market = entry and addon.read_market(entry.item)
    VGA.ItemTable.update(page.offers_group, { items = offers, width = page.detail_width, height = read_offers_height() })
    return offers
end

local function update_live_price(page, offers)
    if page.live_proposed == page.chosen.item then return end
    for _, offer in ipairs(offers) do
        if not offer.own and read_deal(offer.unit, page.market) ~= "gold" then
            page.live_proposed = page.chosen.item
            VGA.MoneyField.update(page.price, { copper = math.max(1, offer.unit - 1) })
            update_result(page, page.chosen)
            return
        end
    end
end

local function write_offers_query(entry)
    local price = Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0
    local sorts = { { sortOrder = price, reverseSort = false } }
    local known = C_AuctionHouse.GetItemKeyInfo and C_AuctionHouse.GetItemKeyInfo(entry.key)
    if known and known.isEquipment then
        entry.key.itemLevel, entry.key.itemSuffix = 0, 0
        C_AuctionHouse.SendSellSearchQuery(entry.key, sorts, true)
    else
        C_AuctionHouse.SendSearchQuery(entry.key, sorts, true)
    end
end

function render_search(page)
    local entry = page.chosen
    if not (entry and C_AuctionHouse.SendSearchQuery and C_AuctionHouse.GetItemKeyFromItem) then return end
    entry.commodity = Enum.ItemCommodityStatus and C_AuctionHouse.GetItemCommodityStatus(entry.location) == Enum.ItemCommodityStatus.Commodity
    entry.key = C_AuctionHouse.GetItemKeyFromItem(entry.location)
    addon.write_auction_query(function() write_offers_query(entry) end)
end

local function create_figures(page, texts)
    local figures = { { word = texts.market_value, kind = "money" }, { word = texts.lowest_now, kind = "money" }, { word = texts.days_7, kind = "chip" }, { word = texts.offered, kind = "text", font = "bold" } }
    page.facts = VGA.FigureStrip.create(page.detail, { figures = figures })
end

local function render_range(_, index)
    sell_page.range = index
    if sell_page.chosen then update_graph(sell_page, sell_page.chosen) end
end

local function create_chart(page, texts)
    page.chart = VGA.Group.create(page.detail)
    page.legend = {}
    for index, entry in ipairs({ { "median", colours.gold }, { "mean_7", MEAN }, { "low_to_median", BAND }, { "offered", BARS } }) do
        local item = { mark = page.chart:CreateTexture(nil, "ARTWORK"), word = VGA.Text.create(page.chart, { kind = "small", colour = colours.quiet }) }
        item.mark:SetColorTexture(entry[2][1], entry[2][2], entry[2][3], index == 3 and 0.5 or 1)
        item.word:SetText(texts[entry[1]])
        page.legend[index] = item
    end
    local labels = {}
    for index, days in ipairs(RANGES) do labels[index] = string.format(texts.days_short, days) end
    page.range = 2
    page.ranges = VGA.Choice.create(page.chart, { labels = labels, chosen = 2, on_choose = render_range })
    page.graph = VGA.Graph.create(page.chart)
end

local function read_offer_share(offer) return sell_page.market and sell_page.market > 0 and offer.unit / sell_page.market or nil end
local function read_offer_quantity(offer) return offer.quantity end
local function read_offer_unit(offer) return offer.unit end

local function render_offers_sorted()
    update_offers(sell_page)
end

local function create_offers(page, texts)
    local columns = {
        { key = "to_market", word = texts.to_market, sort = read_offer_share, least = OFFER_CHIP },
        { key = "quantity", word = texts.quantity, sort = read_offer_quantity },
        { key = "price_each", word = texts.price_each, sort = read_offer_unit, least = "money_small", x = "right" },
    }
    page.offers_group = VGA.ItemTable.create(page.detail, { columns = columns, create_row = create_offer_line, update_row = update_offer_line, empty = texts.no_offers, on_sort = render_offers_sorted, on_rows = update_offer_chips, head = OFFER_HEAD, row = OFFER_ROW })
    page.offers, page.offer_heads, page.offers_none = page.offers_group.list, page.offers_group.heads, page.offers_group.empty
end

local function read_duration_hours(index)
    local named = _G[DURATION_NAMES[index]]
    return tonumber(type(named) == "string" and named:match("%d+") or nil) or DURATIONS[index]
end

local function create_post_row(page, texts)
    page.post_group = VGA.Group.create(page.detail)
    page.price_label = VGA.Text.create(page.post_group, { kind = "small", colour = colours.quiet })
    page.price_label:SetText(texts.price_each)
    local function render_price_changed()
        if page.chosen then update_result(page, page.chosen) end
    end
    page.price = VGA.MoneyField.create(page.post_group, { on_change = render_price_changed })
    page.stepper = VGA.Stepper.create(page.post_group, { on_step = render_step })
    local labels = {}
    for index in ipairs(DURATIONS) do labels[index] = string.format(texts.hours_count, read_duration_hours(index)) end
    page.duration = 2
    local function render_duration(_, index) page.duration = index if page.chosen then update_note(page, page.chosen) end end
    page.durations = VGA.Choice.create(page.post_group, { labels = labels, chosen = 2, on_choose = render_duration })
    page.post = VGA.Button.create(page.post_group, { words = texts.post, kind = "gold", on_click = render_post })
    page.result_group = VGA.Group.create(page.detail)
    page.cost_text = VGA.Text.create(page.result_group, { kind = "small", colour = colours.quiet })
    page.cost_money = VGA.Money.create(page.result_group, { colour = colours.quiet, kind = "small" })
    page.cost_more = VGA.Text.create(page.result_group, { kind = "small", colour = colours.quiet })
    page.after_cut = VGA.Text.create(page.result_group, { kind = "small", colour = colours.quiet })
    page.after_cut:SetText(texts.after_cut)
    page.result = VGA.Chip.create(page.result_group)
    page.note = VGA.Text.create(page.detail, { kind = "small", colour = colours.quiet })
    page.note:SetJustifyH("LEFT")
end

function addon.create_sell_page(page)
    local texts = VGA.TEXTS
    sell_page = page
    page.list_group = VGA.Group.create(page)
    page.list = VGA.List.create(page.list_group, { create_row = create_entry_line, update_row = update_entry_line })
    page.lines = page.list.rows
    page.empty = VGA.Text.create(page, { kind = "small", colour = colours.quiet })
    page.empty:SetText(texts.nothing_to_post)
    page.empty:SetPoint("TOPLEFT")
    page.detail = CreateFrame("Frame", nil, page)
    page.detail_grid = VGA.Grid.create(page.detail, { columns = { "rest" }, row = 0, row_gap = 14, y = "top" })
    create_figures(page, texts)
    create_chart(page, texts)
    create_offers(page, texts)
    create_post_row(page, texts)
end

local function update_facts_layout(page, top, gap)
    VGA.FigureStrip.update(page.facts, { width = page.detail_width })
    return top + VGA.FigureStrip.read_height() + gap
end

local function update_chart_layout(page, top, gap, height)
    local pad = VGA.Scale.read_draft_size(12)
    page.chart:SetSize(page.detail_width, height)
    VGA.Group.update(page.chart)
    VGA.Choice.update(page.ranges)
    page.ranges:ClearAllPoints()
    page.ranges:SetPoint("TOPRIGHT", page.chart, "TOPRIGHT", -pad, -VGA.Scale.read_draft_size(8))
    local row, columns, gaps = {}, {}, {}
    for index, item in ipairs(page.legend) do
        item.mark:SetSize(VGA.Scale.read_draft_size(14), index <= 2 and 2 or VGA.Scale.read_draft_size(7))
        item.word:SetFontObject(VGA.Face.read_font("small"))
        row[#row + 1], row[#row + 2] = item.mark, item.word
        columns[#columns + 1], columns[#columns + 2] = 14, "auto"
        gaps[#gaps + 1], gaps[#gaps + 2] = 5, 14
    end
    page.legend_grid = page.legend_grid or VGA.Grid.create(page.chart, {})
    page.legend_grid.plan = { columns = columns, gaps = gaps, padding = { 8, 0, 0, { pixels = pad } }, row = { pixels = page.ranges:GetHeight() } }
    VGA.Grid.update(page.legend_grid, { rows = { row }, width = false, start = 0 })
    local graph_top = VGA.Scale.read_draft_size(16) + page.ranges:GetHeight()
    page.graph_width, page.graph_height = page.detail_width - 2 * pad, height - graph_top - VGA.Scale.read_draft_size(6)
    page.graph:ClearAllPoints()
    page.graph:SetPoint("TOPLEFT", page.chart, "TOPLEFT", pad, -graph_top)
    return top + height + gap
end

local function update_offers_layout(page, top, gap)
    update_offers(page)
    return top + read_offers_height() + gap
end

local function read_cells(row)
    local cells = {}
    for column, cell in ipairs(row) do cells[column] = cell or nil end
    return cells
end

local function update_post_layout(page, top, gap)
    local pad, height = VGA.Scale.read_draft_size(12), VGA.Scale.read_draft_size(50)
    page.post_group:SetSize(page.detail_width, height)
    VGA.Group.update(page.post_group)
    page.price_label:SetFontObject(VGA.Face.read_font("small"))
    VGA.MoneyField.update(page.price)
    VGA.Button.update(page.post)
    VGA.Choice.update(page.durations)
    VGA.Stepper.update(page.stepper)
    local needed = pad + math.ceil(page.price_label:GetStringWidth()) + VGA.Scale.read_draft_size(8) + page.price:GetWidth() + page.stepper:GetWidth() + page.durations:GetWidth() + page.post:GetWidth() + 4 * pad
    local fits = needed <= page.detail_width
    page.price_label:SetShown(fits)
    page.post_grid = page.post_grid or VGA.Grid.create(page.post_group, {})
    local tail = { "auto", "auto", "auto" }
    page.post_grid.plan = { columns = fits and { "auto", "auto", "rest", unpack(tail) } or { "auto", "rest", unpack(tail) }, gaps = fits and { 8, 0, 0, 12, 12 } or { 0, 0, 12, 12 }, padding = { 0, 12, 0, 12 }, row = 50 }
    local row = fits and { page.price_label, page.price, false, page.stepper, page.durations, page.post } or { page.price, false, page.stepper, page.durations, page.post }
    VGA.Grid.update(page.post_grid, { rows = { read_cells(row) }, width = page.detail_width or false, start = 0 })
    return top + height + gap
end

local function update_result_layout(page, top, gap)
    local height = VGA.Scale.read_draft_size(36)
    page.result_group:SetSize(page.detail_width, height)
    VGA.Group.update(page.result_group)
    local near = VGA.Scale.read_draft_size(4)
    page.result_grid = page.result_grid or VGA.Grid.create(page.result_group, { columns = { "auto", "auto", "auto", "auto", "auto" }, gaps = { 4, 4, 10, 10 }, padding = { 0, 0, 0, 12 }, row = 36 })
    VGA.Grid.update(page.result_grid, { rows = { { page.cost_text, page.cost_money, page.cost_more, page.after_cut, page.result } }, width = false, start = 0 })
    page.note:ClearAllPoints()
    page.note:SetPoint("TOPLEFT", page.result_group, "BOTTOMLEFT", near, -near)
    page.note:SetWidth(page.detail_width - 2 * near)
    return top + height + gap
end

local function update_detail_layout(page)
    local gap = VGA.Scale.read_draft_size(14)
    page.detail:ClearAllPoints()
    page.detail:SetPoint("TOPLEFT", page, "TOPLEFT", page.list_width + gap, 0)
    page.detail:SetPoint("BOTTOMRIGHT")
    local fixed = VGA.Scale.read_draft_size(52) + read_offers_height() + VGA.Scale.read_draft_size(50) + VGA.Scale.read_draft_size(36) + VGA.Scale.read_draft_size(34) + 5 * gap
    local top = update_facts_layout(page, 0, gap)
    top = update_chart_layout(page, top, gap, math.max(VGA.Scale.read_draft_size(140), page:GetHeight() - fixed))
    top = update_offers_layout(page, top, gap)
    top = update_post_layout(page, top, gap)
    update_result_layout(page, top, gap)
    VGA.Grid.update(page.detail_grid, { rows = { { page.facts }, { page.chart }, { page.offers_group }, { page.post_group }, { page.result_group } }, width = page.detail_width or false, start = 0 })
end

function addon.update_sell_page(page, width)
    page.entries = read_bag_items()
    if page.chosen then
        local kept
        for _, entry in ipairs(page.entries) do if entry.item == page.chosen.item then kept = entry end end
        page.chosen = kept
    end
    page.chosen = page.chosen or page.entries[1]
    page.list_width = math.floor(width * 0.36)
    page.detail_width = width - page.list_width - VGA.Scale.read_draft_size(14)
    page.empty:SetShown(#page.entries == 0)
    update_lines(page)
    update_detail_layout(page)
    update_detail(page)
    update_offers(page)
    if page.chosen and page.searched ~= page.chosen.item then
        page.searched = page.chosen.item
        render_search(page)
    end
end

function addon.read_sellable_count()
    return #read_bag_items()
end

local function update_results()
    if not (sell_page and sell_page:IsVisible() and sell_page.chosen) then return end
    local offers = update_offers(sell_page)
    update_live_price(sell_page, offers)
end

local function update_visit()
    if not sell_page then return end
    sell_page.searched, sell_page.live_proposed = nil, nil
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_SHOW" }) do pcall(events.RegisterEvent, events, name) end
events:SetScript("OnEvent", function(_, event)
    if event == "AUCTION_HOUSE_SHOW" then
        update_visit()
    else
        VGA.Safely.update("auctions offers", update_results)
    end
end)

addon.read_sellable_items = read_bag_items
