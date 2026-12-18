-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' page Verkaufen as the accepted draft draws it (manual/view/vga-auctions.html »Seite Verkaufen«, K0603, K0617, K0619, K0632), every part in LibVGA's groups: at the left the bags' items the auction house takes in LibVGA's list (K0631) - picture, name in its quality's colour with the count and the required level beneath it (K0647), the market value at the right -, the chosen one ringed in gold on a faint gold ground; at the right the figures in LibVGA's figure strip (VGA.FigureStrip.create, K0869) - market value, lowest now, the seven days as a chip, the quantity on offer -, the graph in its group with its legend - median, seven-day mean, lowest to median, on offer - and the range 7, 30 or 90 days, the item's current offers in LibVGA's list under their heads, each sorting them (K0655) - the rating against the market as a chip, the quantity, the price each, the player's own marked -, the posting row - the price each in LibVGA's money field, the quantity in its stepper, the game's three durations in the hours its own texts name - 12, 24 or 48 only where it names none (K0973) -, the gold »Einstellen« -, the player's average cost and the result after the cut as a chip, and the note how the price is proposed and what the deposit is: one copper under the cheapest offer neither the player's own nor a bargain. Offers asked for as the game's own window asks (K0629), anew on every visit (K0625). The bags read for it are every bag the player carries, the reagent bag too, and the profession bags in the bag slots (K0738). Each bag item stands as LibVGA's item row in the bags' cell, a fixed item of the bags with their two blue corners and at the end of the list, never chosen first, as at the merchant (item.pinned, K0975). The offers' list is LibVGA's item table (K0862), each offer LibVGA's offer row (VGA.OfferRow, K1221); the bags' list stays LibVGA's plain list, having no sortable heads. »Einstellen« posts at once unless the price is suspect (K1221): where the price after the house's cut brings less than the vendor pays, or lies more than half below the market value, LibVGA's confirm dialog asks first - the item, its quantity and duration, the reason in red ahead, the price each as its amount, »Abbrechen« and »Trotzdem einstellen«, Enter cancelling (plan.safe) - and only its gold button posts; the vendor named alone where both hold (manual/view/vga-auction-guard.html). The selling flow, function 6 of K1221 as manual/view/vga-auction-sellflow.html draws it, the owner's choices of 6 December 2026 all as recommended: once an item is wholly out of the bags the choice moves to the row that took its place, or the one before where it was the last; posted in part, the choice stays on it (B, B2). The duration and the quantity each posted are remembered per item for the whole account (VGAAuctions.sell, the one store of them), taken again when the item is chosen, fewer where fewer are in the bags, and said quietly as »gemerkt: …« beside the quantity; the first time the whole stack and 24 hours, without the note; no price is remembered (C). The line under the posting row says what came of a post: in green with LibVGA's tick what was posted, in red in the game's own words what it refused - nothing moves on and nothing is remembered then -, and a deposit the player cannot pay is said so before anything is sent, as the game's own window does (I); the line goes back to the proposal at the player's next choice, step, price or duration. A post counts as done at the game's AUCTION_HOUSE_AUCTION_CREATED or once the bags hold fewer of it, refused at AUCTION_HOUSE_POST_ERROR with the last UI_ERROR_MESSAGE's words; which of these Forever sends is kept in measures.auction_post, not yet seen in the game. While the next item's offers are asked for, the offers' list says »Angebote werden geladen …«. The bags read anew keep the chosen item's search key, so its offers and the pulse stand, and a post asks its offers anew at once (K1514). Each row carries LibVGA's row actions (VGA.RowActions, a meta-object on the owner's word of 6 December 2026): the star makes the item a favourite, the eye hides it from this list, both unseen at rest and shown while the mouse is over the row, a full star staying shown in the ink, never gold (D, E). Favourites stand first in the bags' order under »Favoriten«, the rest under »Weitere«, the headings only where there is a favourite; on every visit the first item is chosen, the first favourite where there is one (E). Hidden items leave the list, its foot saying how many with »Zeigen«, which brings them back faded with »Ausgeblendete verbergen«; the side menu counts only what is listed; hiding touches neither the bags nor the tooltip nor the depot (F). Both are remembered per item for the whole account in VGAAuctions.sell, beside the duration and quantity. An empty list says why things may be missing, a list wholly hidden says so and offers »Ausgeblendete zeigen«, and while nothing is chosen the right side says what will stand there (G, H). The headings stand in rows of the list's one height, taller than the draft's. The bag click, function 7 of K1221 as manual/view/vga-auction-bagclick.html draws it, the owner's choices of 6 December 2026 as recommended: a right-click on an item in the bags while the house is open is the game's own gesture - its bags hand the item to its auction window by AuctionHouseFrame:SetPostItem, neither using nor equipping it -, and vga.ui follows that hand-over (hooksecurefunc, R1.3): an item the house takes is chosen on Verkaufen, the window turning there from any page, Kaufen keeping its search, the list rolled so the item shows (B); an item hidden there stands faded in its place, chosen, until another is chosen (C); what the house does not take the game itself refuses, and nothing turns (E). Measured in the game on 6 December 2026 with a probe since removed: the right-click reaches SetPostItem for a commodity, a piece of equipment and a soulbound piece alike, the last invalid; the game's own window, unseen, turns to its sell view; AUCTION_HOUSE_AUCTION_CREATED arrives on every post. Beneath the post line a quiet sentence says so: »Rechtsklick auf einen Gegenstand in den Taschen wählt ihn hier.« While the page stands, the pulse asks the chosen item's offers anew three seconds after their last answer (addon.update_sell_pulse, Auctionpulse.lua, K1351), never while an answer is outstanding or a posting runs; the proposed price follows every answer while the field still holds the proposal, a price the player gave standing (K1512). »Einstellen« is off where the game's own window would be - a price of nothing, too little money for the deposit -, the game's own words for the reason in red on the line beneath it (K1353); the house knows no price too low or too high, so the warnings warn and never bar.

-- {K1353} {K1351} {K1221} {K1146} {K1136} {K0975} {K0973} {K0869} {K0862} {K0802} {K0800} {K0798} {K0789} {K0785} {K0617} {K0619} {K0625} {K0628} {K0693} {K0629} {K0631} {K0632} {K0647} {K0648} {K0655} {K0738}

local _, addon = ...
local VGA = LibVGA
local PULSE_ITEM, PULSE_UNANSWERED = 3, 10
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
local WARN_SHARE = 0.5
local WARN = "|cffe2675a"
local QUIET = "|cff6f6c66"
local HIDDEN_ALPHA = 0.5
local FOOT = 34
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

local function read_kept_store()
    VGAAuctions = VGAAuctions or {}
    VGAAuctions.sell = VGAAuctions.sell or {}
    return VGAAuctions.sell
end

local function read_kept(item)
    return read_kept_store()[item]
end

local function write_kept(item, values)
    local store = read_kept_store()
    local kept = store[item] or {}
    for key, value in pairs(values) do kept[key] = value or nil end
    store[item] = next(kept) and kept or nil
end

local function read_name(item)
    return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(item) or tostring(item)
end

local function update_posted(page, way)
    local posting = page.posting
    if not posting then return end
    page.posting, page.refusal, page.searched = nil, nil, nil
    write_kept(posting.item, { duration = posting.duration, quantity = posting.quantity })
    page.said = { words = string.format(VGA.TEXTS.sell_posted, posting.quantity, posting.name, VGA.Money.read_words(posting.unit)), done = true, way = way }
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

local function read_duration_hours(index)
    local named = _G[DURATION_NAMES[index]]
    return tonumber(type(named) == "string" and named:match("%d+") or nil) or DURATIONS[index]
end

local function read_deposit(page, entry)
    local duration, quantity = page.duration or 2, page.quantity or 1
    if read_commodity(entry) then
        return C_AuctionHouse.CalculateCommodityDeposit and C_AuctionHouse.CalculateCommodityDeposit(entry.item, duration, quantity)
    end
    return C_AuctionHouse.CalculateItemDeposit and C_AuctionHouse.CalculateItemDeposit(entry.location, duration, quantity)
end

local function read_refusal(page, entry)
    if VGA.MoneyField.read_value(page.price) <= 0 then return _G["AUCTION_HOUSE_SELL_FRAME_ERROR_PRICE"] or VGA.TEXTS.sell_refused end
    local deposit = read_deposit(page, entry)
    if deposit and GetMoney() < deposit then return _G["AUCTION_HOUSE_SELL_FRAME_ERROR_DEPOSIT"] or VGA.TEXTS.sell_refused end
    return nil, deposit
end

local function update_note(page, entry)
    local said, near = page.said, VGA.Scale.read_draft_size(4)
    local done = said and said.done or false
    local room = done and VGA.Tick.read_room() or 0
    local refusal, deposit = read_refusal(page, entry)
    local ink = (refusal and colours.red) or (said and (said.done and colours.green or colours.red)) or colours.quiet
    VGA.Button.update(page.post, { enabled = refusal == nil })
    if refusal and not done then
        page.note:SetText(refusal)
    elseif said then
        page.note:SetText(said.words)
    else
        page.note:SetText(string.format(VGA.TEXTS.sell_note, deposit and VGA.Money.read_text(deposit, { kind = "small" }) or "–"))
    end
    page.note:SetTextColor(ink[1], ink[2], ink[3], 1)
    page.tick:SetSize(VGA.Tick.read_room(), VGA.Tick.read_room())
    VGA.Tick.update(page.tick, { kept = done })
    page.said_grid = page.said_grid or VGA.Grid.create(page.detail, {})
    page.said_grid.plan = { columns = { { pixels = room }, "rest" }, gaps = { 0 }, padding = { 0, { pixels = near }, 0, { pixels = near } }, row = 0, y = "top", fill = { [2] = true } }
    page.said_grid.plan.row_gap = 6
    VGA.Grid.update(page.said_grid, { rows = { { page.tick, page.note }, { [2] = page.bag_hint } }, width = page.detail_width or false, start = page.said_top or 0 })
end

local function read_cells(row)
    local cells = {}
    for column, cell in ipairs(row) do cells[column] = cell or nil end
    return cells
end

local function update_kept_word(page, entry)
    local kept = read_kept(entry.item)
    local texts = VGA.TEXTS
    page.kept_word:SetText(kept and string.format(texts.sell_kept, string.format(texts.hours_count, read_duration_hours(kept.duration or 2)), string.format(texts.pieces, kept.quantity or 1)) or "")
    if page.post_grid and page.post_row then VGA.Grid.update(page.post_grid, { rows = { read_cells(page.post_row) }, width = page.detail_width or false, start = 0 }) end
end

local function update_result_row(page)
    if not page.result_grid then return end
    VGA.Grid.update(page.result_grid, { rows = { { page.cost_text, page.cost_money, page.cost_more, page.after_cut, page.result } }, width = false, start = 0 })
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
    VGA.Chip.update(page.result, { kind = share >= 0 and "green" or "red", arrow = share >= 0 and "▲" or "▼", figure = VGA.Chip.read_share(share) })
    update_result_row(page)
end

function addon.read_week_trend(item)
    local _, median = addon.read_days(item, 8)
    local share = median[8] and median[1] and (median[8] - median[1]) / math.max(median[1], 1)
    if not share then return "grey", "≈", "–" end
    return share >= 0 and "green" or "red", share >= 0 and "▲" or "▼", VGA.Chip.read_share(share)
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

local function write_proposal(page, copper)
    page.offered = copper
    VGA.MoneyField.update(page.price, { copper = copper })
end

local function update_detail(page)
    local entry = page.chosen
    page.detail:SetShown(entry ~= nil)
    if not entry then return end
    local lowest = update_figures(page, entry)
    update_graph(page, entry)
    if page.laid_for ~= entry.item then
        local kept = read_kept(entry.item)
        page.laid_for, page.quantity, page.duration = entry.item, kept and kept.quantity, kept and kept.duration or 2
        VGA.Choice.update(page.durations, { chosen = page.duration })
    end
    page.quantity = math.min(page.quantity or entry.count, entry.count)
    VGA.Stepper.update(page.stepper, { number = page.quantity })
    if page.proposed ~= entry.item then
        page.proposed = entry.item
        local market = addon.read_market(entry.item)
        write_proposal(page, math.max(1, math.floor((lowest and lowest - 1) or market or 1)))
    end
    update_result(page, entry)
    update_note(page, entry)
    update_kept_word(page, entry)
end

local function read_heading(entry)
    return entry.heading
end

local function update_entry_line(line, entry)
    local page = sell_page
    local chosen, pad = page.chosen == entry, VGA.Scale.read_draft_size(12)
    line:SetAlpha(entry.hidden and HIDDEN_ALPHA or 1)
    local level = addon.read_item_level(entry.item)
    local sub = string.format(VGA.TEXTS.pieces, entry.count) .. ((level and level > 1) and (" · " .. VGA.TEXTS.level .. " " .. addon.read_level_text(level)) or "")
    VGA.Money.update(line.money, { copper = math.floor((addon.read_market(entry.item) or 0) + 0.5) })
    line.money:ClearAllPoints()
    line.money:SetPoint("RIGHT", line, "RIGHT", -(VGA.ItemRow.read_actions_width(line) + pad), 0)
    VGA.ItemRow.update(line, { item = { icon = entry.icon, id = entry.item, name = read_name(entry.item), quality = entry.quality, sub = sub, pinned = entry.pinned }, left = 0, right = page.list_width * 0.55 + VGA.Scale.read_draft_size(36) - VGA.ItemRow.read_actions_width(line) })
    VGA.ItemRow.update(line, { chosen = chosen or false, states = { entry.favourite == true, entry.hidden == true } })
    local before = page.entries[line.index - 1]
    line.rule:SetShown(line.index > 1 and not chosen and not (before and before.heading))
end

local function update_list_foot(page, room)
    local texts, foot = VGA.TEXTS, VGA.Scale.read_draft_size(FOOT)
    local all_hidden = #page.entries == 0 and page.hidden_count > 0
    local shown = page.hidden_count > 0 and not all_hidden
    page.hidden_word:SetShown(shown)
    page.hidden_word:SetText(string.format(texts.sell_hidden_count, page.hidden_count))
    page.hidden_button:SetShown(page.hidden_count > 0)
    VGA.Button.update(page.hidden_button, { kind = all_hidden and "plain" or "word", words = all_hidden and texts.sell_hidden_all_show or (page.hidden_shown and texts.sell_hidden_conceal or texts.sell_hidden_show) })
    page.empty:SetShown(#page.entries == 0)
    page.empty:SetText(all_hidden and string.format(texts.sell_all_hidden, page.hidden_count) or (texts.nothing_to_post .. "\n" .. QUIET .. texts.sell_nothing_why .. "|r"))
    page.empty:SetWidth(math.max(page.list_width - 2 * VGA.Scale.read_draft_size(20), 1))
    page.foot_grid = page.foot_grid or VGA.Grid.create(page.list_group, {})
    if #page.entries == 0 then
        page.foot_grid.plan = { columns = { "rest" }, padding = { 0, 20, 0, 20 }, row = 0, row_gap = 10, x = "middle", fill = { [1] = true } }
        local rows = all_hidden and { { page.empty }, { page.hidden_button } } or { { page.empty } }
        return VGA.Grid.update(page.foot_grid, { rows = rows, width = page.list_width, start = math.floor(room * 0.4) })
    end
    if not shown then return end
    page.foot_grid.plan = { columns = { "rest", "auto" }, gaps = { 8 }, padding = { 0, 12, 0, 12 }, row = FOOT, lines = "all" }
    VGA.Grid.update(page.foot_grid, { rows = { { page.hidden_word, page.hidden_button } }, width = page.list_width, start = room - foot - VGA.Hairline.read_margin() })
end

local function update_lines(page)
    local height = VGA.Scale.read_draft_size(40)
    local room = math.max(page:GetHeight(), height)
    local foot = (page.hidden_count > 0 and #page.entries > 0) and (VGA.Scale.read_draft_size(FOOT) + VGA.Hairline.read_margin()) or 0
    page.list_group:ClearAllPoints()
    page.list_group:SetPoint("TOPLEFT", page, "TOPLEFT")
    page.list_group:SetSize(page.list_width, room)
    VGA.Group.update(page.list_group)
    page.list:ClearAllPoints()
    page.list:SetPoint("TOPLEFT", page.list_group, "TOPLEFT")
    VGA.List.update(page.list, { items = page.entries, width = page.list_width, room = math.max(room - foot, height), row_height = height, heading = read_heading, heading_left = VGA.Scale.read_draft_size(12) })
    update_list_foot(page, room)
end

local function render_chosen(line)
    local page = sell_page
    local wanted = page.wanted
    page.chosen, page.chosen_place, page.laid_for, page.said, page.wanted, page.wanted_item = page.entries[line.index], line.index, nil, nil, nil, nil
    if wanted and wanted.hidden and page.chosen ~= wanted then return addon.update_sell_listing() end
    update_lines(page)
    update_detail(page)
    update_offers(page)
    render_search(page)
end

local function render_entry_tip(line)
    local entry = sell_page.entries[line.index]
    if entry then addon.render_item_tip(line, { bag = entry.bag, slot = entry.slot, id = entry.item }) end
end

local function render_kept_turned(line, index, on)
    local entry = sell_page.entries[line.index]
    if not (entry and entry.item) then return end
    write_kept(entry.item, index == 1 and { favourite = on } or { hidden = on })
    addon.update_sell_listing()
end

local function create_entry_line(parent, index)
    local texts = VGA.TEXTS
    local actions = { { pictures = { "StarLine", "StarFull" }, tips = { texts.sell_favourite_on, texts.sell_favourite_off }, on_change = render_kept_turned }, { pictures = { "EyeOpen", "EyeShut" }, tips = { texts.sell_hide, texts.sell_unhide }, on_change = render_kept_turned } }
    local line = VGA.ItemRow.create(parent, { choosable = true, cell = true, on_click = render_chosen, on_enter = render_entry_tip, on_leave = addon.update_item_tip_hidden, actions = actions })
    line.index = index
    line.money = VGA.Money.create(line, { colour = colours.ink })
    return line
end

local function render_step(stepper, step)
    local page = sell_page
    if not page.chosen then return end
    page.quantity = math.max(1, math.min(page.chosen.count, (page.quantity or 1) + step))
    VGA.Stepper.update(stepper, { number = page.quantity })
    page.said = nil
    update_note(page, page.chosen)
end

local function render_posted()
    local page = sell_page
    local entry = page.chosen
    if not entry then return end
    local unit, duration = VGA.MoneyField.read_value(page.price), page.duration or 2
    local deposit = read_deposit(page, entry)
    if deposit and GetMoney() < deposit then
        page.said = { words = string.format(VGA.TEXTS.sell_not_posted, _G["AUCTION_HOUSE_SELL_FRAME_ERROR_DEPOSIT"] or VGA.TEXTS.sell_refused) }
        return update_note(page, entry)
    end
    page.posting = { item = entry.item, name = read_name(entry.item), quantity = page.quantity or 1, duration = duration, unit = unit, count = entry.count }
    local commodity = read_commodity(entry)
    if commodity then
        C_AuctionHouse.PostCommodity(entry.location, duration, page.quantity or 1, unit)
    else
        C_AuctionHouse.PostItem(entry.location, duration, page.quantity or 1, nil, unit)
    end
end

local function read_warning(entry, unit)
    local texts = VGA.TEXTS
    local vendor = select(11, C_Item.GetItemInfo(entry.item)) or 0
    local kept = math.floor(unit * (1 - CUT))
    if vendor > 0 and kept < vendor then
        return WARN .. texts.warn_vendor_head .. "|r " .. string.format(texts.warn_vendor, VGA.Money.read_text(kept), VGA.Money.read_text(vendor))
    end
    local market = addon.read_market(entry.item)
    if market and market > 0 and unit < market * WARN_SHARE then
        local below = math.floor((1 - unit / market) * 100 + 0.5)
        return WARN .. string.format(texts.warn_market_head, below) .. "|r " .. string.format(texts.warn_market, VGA.Money.read_text(math.floor(market + 0.5)))
    end
end

local function render_post()
    local page = sell_page
    local entry = page.chosen
    if not entry then return end
    local texts = VGA.TEXTS
    local unit = VGA.MoneyField.read_value(page.price)
    if unit <= 0 then return end
    local warning = read_warning(entry, unit)
    if not warning then return render_posted() end
    local hours = string.format(texts.hours_count, read_duration_hours(page.duration or 2))
    VGA.Confirm.render({ title = "vga.auctions", icon = entry.icon, name = read_name(entry.item), meta = string.format(texts.pieces, page.quantity or 1) .. " · " .. hours, question = warning, label = texts.price_each, copper = unit, word = texts.post_anyway, safe = true, on_confirm = render_posted })
end

local function read_deal(unit, market)
    if not market or market <= 0 then return "grey", "≈", "–" end
    local share = (unit - market) / market
    local percent = VGA.Chip.read_share(share)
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
    VGA.OfferRow.update(line, { chip = { kind = kind, arrow = arrow, figure = figure }, quantity = offer.quantity, own = offer.own == true and VGA.TEXTS.yours or false, copper = offer.unit or 0, width = page.detail_width or false })
end

local function create_offer_line(parent)
    return VGA.OfferRow.create(parent)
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
    if page.offered and VGA.MoneyField.read_value(page.price) ~= page.offered then return end
    for _, offer in ipairs(offers) do
        if not offer.own and read_deal(offer.unit, page.market) ~= "gold" then
            write_proposal(page, math.max(1, offer.unit - 1))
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
    page.offers_none:SetText(VGA.TEXTS.offers_loading)
    entry.commodity = Enum.ItemCommodityStatus and C_AuctionHouse.GetItemCommodityStatus(entry.location) == Enum.ItemCommodityStatus.Commodity
    entry.key = C_AuctionHouse.GetItemKeyFromItem(entry.location)
    page.offers_sent = GetTime()
    addon.write_auction_query(function() write_offers_query(entry) end)
end

function addon.update_sell_post(page)
    if page.chosen then update_note(page, page.chosen) end
end

function addon.update_sell_pulse(now)
    local page = sell_page
    local entry = page and page:IsVisible() and not page.posting and page.chosen
    if not (entry and entry.key) then return end
    local sent, heard = page.offers_sent, page.offers_heard
    local waiting = sent and (not heard or heard < sent)
    if (waiting and now - sent < PULSE_UNANSWERED) or (not waiting and now - (heard or 0) < PULSE_ITEM) then return end
    page.offers_sent = now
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

local function create_post_row(page, texts)
    page.post_group = VGA.Group.create(page.detail)
    page.price_label = VGA.Text.create(page.post_group, { kind = "small", colour = colours.quiet })
    page.price_label:SetText(texts.price_each)
    local function render_price_changed()
        if not page.chosen then return end
        page.said = nil
        update_result(page, page.chosen)
        update_note(page, page.chosen)
    end
    page.price = VGA.MoneyField.create(page.post_group, { on_change = render_price_changed })
    page.stepper = VGA.Stepper.create(page.post_group, { on_step = render_step })
    page.kept_word = VGA.Text.create(page.post_group, { kind = "small", colour = colours.quiet })
    page.kept_word:SetJustifyH("RIGHT")
    page.kept_word:SetWordWrap(false)
    local labels = {}
    for index in ipairs(DURATIONS) do labels[index] = string.format(texts.hours_count, read_duration_hours(index)) end
    page.duration = 2
    local function render_duration(_, index)
        page.duration, page.said = index, nil
        if page.chosen then update_note(page, page.chosen) end
    end
    page.durations = VGA.Choice.create(page.post_group, { labels = labels, chosen = 2, on_choose = render_duration })
    page.post = VGA.Button.create(page.post_group, { words = texts.post, kind = "gold", on_click = render_post })
    page.result_group = VGA.Group.create(page.detail)
    page.cost_text = VGA.Text.create(page.result_group, { kind = "small", colour = colours.quiet })
    page.cost_money = VGA.Money.create(page.result_group, { colour = colours.quiet, kind = "small" })
    page.cost_more = VGA.Text.create(page.result_group, { kind = "small", colour = colours.quiet })
    page.after_cut = VGA.Text.create(page.result_group, { kind = "small", colour = colours.quiet })
    page.after_cut:SetText(texts.after_cut)
    page.result = VGA.Chip.create(page.result_group)
end

local function create_said_line(page)
    page.note = VGA.Text.create(page.detail, { kind = "small", colour = colours.quiet })
    page.note:SetJustifyH("LEFT")
    page.tick = VGA.Tick.create(page.detail)
    page.bag_hint = VGA.Text.create(page.detail, { kind = "small", colour = colours.quiet })
    page.bag_hint:SetJustifyH("LEFT")
    page.bag_hint:SetText(VGA.TEXTS.sell_bag_hint)
end

local function render_hidden_turned()
    local page = sell_page
    page.hidden_shown = not page.hidden_shown
    addon.update_sell_listing()
end

local function create_list_foot(page)
    page.empty = VGA.Text.create(page.list_group, { kind = "small", colour = colours.label })
    page.empty:SetJustifyH("CENTER")
    page.hidden_word = VGA.Text.create(page.list_group, { kind = "small", colour = colours.quiet })
    page.hidden_button = VGA.Button.create(page.list_group, { kind = "word", words = VGA.TEXTS.sell_hidden_show, on_click = render_hidden_turned })
    page.waits = VGA.Text.create(page, { kind = "small", colour = colours.quiet })
    page.waits:SetText(VGA.TEXTS.sell_detail_waits)
end

function addon.create_sell_page(page)
    local texts = VGA.TEXTS
    sell_page = page
    page.list_group = VGA.Group.create(page)
    page.list = VGA.List.create(page.list_group, { create_row = create_entry_line, update_row = update_entry_line })
    page.lines = page.list.rows
    create_list_foot(page)
    page.detail = CreateFrame("Frame", nil, page)
    page.detail_grid = VGA.Grid.create(page.detail, { columns = { "rest" }, row = 0, row_gap = 14, y = "top" })
    create_figures(page, texts)
    create_chart(page, texts)
    create_offers(page, texts)
    create_post_row(page, texts)
    create_said_line(page)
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

local function update_post_layout(page, top, gap)
    local pad, height = VGA.Scale.read_draft_size(12), VGA.Scale.read_draft_size(50)
    page.post_group:SetSize(page.detail_width, height)
    VGA.Group.update(page.post_group)
    page.price_label:SetFontObject(VGA.Face.read_font("small"))
    page.kept_word:SetFontObject(VGA.Face.read_font("small"))
    VGA.MoneyField.update(page.price)
    VGA.Button.update(page.post)
    VGA.Choice.update(page.durations)
    VGA.Stepper.update(page.stepper)
    local needed = pad + math.ceil(page.price_label:GetStringWidth()) + VGA.Scale.read_draft_size(8) + page.price:GetWidth() + page.stepper:GetWidth() + page.durations:GetWidth() + page.post:GetWidth() + 4 * pad
    local fits = needed <= page.detail_width
    page.price_label:SetShown(fits)
    page.post_grid = page.post_grid or VGA.Grid.create(page.post_group, {})
    local tail = { "auto", "auto", "auto" }
    page.post_grid.plan = { columns = fits and { "auto", "auto", "rest", unpack(tail) } or { "auto", "rest", unpack(tail) }, gaps = fits and { 8, 0, 8, 12, 12 } or { 0, 8, 12, 12 }, padding = { 0, 12, 0, 12 }, row = 50, x = fits and { "left", "left", "right" } or { "left", "right" }, cut = fits and { [3] = true } or { [2] = true } }
    page.post_row = fits and { page.price_label, page.price, page.kept_word, page.stepper, page.durations, page.post } or { page.price, page.kept_word, page.stepper, page.durations, page.post }
    VGA.Grid.update(page.post_grid, { rows = { read_cells(page.post_row) }, width = page.detail_width or false, start = 0 })
    return top + height + gap
end

local function update_result_layout(page, top, gap)
    local height = VGA.Scale.read_draft_size(36)
    page.result_group:SetSize(page.detail_width, height)
    VGA.Group.update(page.result_group)
    local near = VGA.Scale.read_draft_size(4)
    page.result_grid = page.result_grid or VGA.Grid.create(page.result_group, { columns = { "auto", "auto", "auto", "auto", "auto" }, gaps = { 4, 4, 10, 10 }, padding = { 0, 0, 0, 12 }, row = 36 })
    update_result_row(page)
    page.said_top = top + height + near
    if page.chosen then update_note(page, page.chosen) end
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

local function read_listed(page)
    local store, texts = read_kept_store(), VGA.TEXTS
    local favourites, others, listed, hidden = {}, {}, {}, 0
    for _, entry in ipairs(read_bag_items()) do
        local kept = store[entry.item]
        entry.favourite, entry.hidden = kept and kept.favourite or false, kept and kept.hidden or false
        if entry.hidden then hidden = hidden + 1 end
        local into = entry.favourite and favourites or others
        if not entry.hidden or page.hidden_shown or entry.item == page.wanted_item then into[#into + 1] = entry end
    end
    if hidden == 0 then page.hidden_shown = false end
    if #favourites > 0 then listed[1] = { heading = texts.sell_favourites } end
    for _, entry in ipairs(favourites) do listed[#listed + 1] = entry end
    if #favourites > 0 and #others > 0 then listed[#listed + 1] = { heading = texts.sell_others } end
    for _, entry in ipairs(others) do listed[#listed + 1] = entry end
    return listed, hidden
end

local function read_near_item(entries, place)
    for index = math.min(place, #entries), #entries do
        if entries[index] and entries[index].item then return entries[index] end
    end
    for index = math.min(place, #entries), 1, -1 do
        if entries[index].item then return entries[index] end
    end
end

local function update_chosen_entry(page)
    local kept
    if page.chosen then
        for _, entry in ipairs(page.entries) do if entry.item == page.chosen.item and (not entry.hidden or entry.item == page.wanted_item) then kept = entry end end
        if page.posting and page.posting.item == page.chosen.item and (kept and kept.count or 0) < page.posting.count then update_posted(page, "bags") end
    end
    if kept then kept.key, kept.commodity = page.chosen.key, page.chosen.commodity end
    page.chosen = kept or read_near_item(page.entries, page.chosen_place or 1)
    for place, entry in ipairs(page.entries) do if entry == page.chosen then page.chosen_place = place end end
    page.wanted = page.wanted_item and page.chosen and page.chosen.item == page.wanted_item and page.chosen or nil
    page.wanted_item = page.wanted and page.wanted_item or nil
end

local function update_chosen_seen(page)
    if not (page.reveal and page.chosen_place) then return end
    page.reveal = nil
    local list, row = page.list, page.list.row_height + page.list.gap
    local top, shown = (page.chosen_place - 1) * row, list:GetVerticalScroll()
    if top >= shown and top + row <= shown + list:GetHeight() then return end
    VGA.Scroll.update(list, { offset = top })
end

function addon.update_sell_page(page, width)
    page.entries, page.hidden_count = read_listed(page)
    update_chosen_entry(page)
    page.list_width = math.floor(width * 0.36)
    page.detail_width = width - page.list_width - VGA.Scale.read_draft_size(14)
    page.waits:SetShown(page.chosen == nil)
    page.waits_grid = page.waits_grid or VGA.Grid.create(page, {})
    page.waits_grid.plan = { columns = { { pixels = page.list_width + VGA.Scale.read_draft_size(14) }, "rest" }, row = 0, x = { "left", "middle" }, fill = { [2] = true } }
    VGA.Grid.update(page.waits_grid, { rows = { { [2] = page.waits } }, width = width, start = math.floor(page:GetHeight() * 0.4) })
    update_lines(page)
    update_chosen_seen(page)
    update_detail_layout(page)
    update_detail(page)
    update_offers(page)
    if page.chosen and page.searched ~= page.chosen.item then
        page.searched = page.chosen.item
        render_search(page)
    end
end

function addon.read_sellable_count()
    local count, store = 0, read_kept_store()
    for _, entry in ipairs(read_bag_items()) do
        if not (store[entry.item] and store[entry.item].hidden) then count = count + 1 end
    end
    return count
end

local function update_results()
    if not (sell_page and sell_page:IsVisible() and sell_page.chosen) then return end
    sell_page.offers_heard = GetTime()
    sell_page.offers_none:SetText(VGA.TEXTS.no_offers)
    local offers = update_offers(sell_page)
    update_live_price(sell_page, offers)
end

local function write_post_measure(event)
    local kept = VGA.Settings.read_store("measures").auction_post
    local seen = kept and (kept .. " ") or ""
    if not seen:find(event .. " ", 1, true) then VGA.Settings.write_store("measures", "auction_post", seen .. event) end
end

local function update_post_answer(event, message)
    local page = sell_page
    if not (page and page.posting) then return end
    write_post_measure(event)
    if event == "UI_ERROR_MESSAGE" then
        page.refusal = not (issecretvalue and issecretvalue(message)) and message or nil
        return
    end
    if event == "AUCTION_HOUSE_AUCTION_CREATED" then
        update_posted(page, event)
    else
        page.posting = nil
        page.said = { words = string.format(VGA.TEXTS.sell_not_posted, page.refusal or VGA.TEXTS.sell_refused) }
    end
    page.refusal = nil
    if page.chosen and page:IsVisible() then update_note(page, page.chosen) update_kept_word(page, page.chosen) end
end

local function render_bag_chosen(_, location)
    if not (sell_page and location and location.IsValid and location:IsValid() and C_AuctionHouse.IsSellItemValid(location, false)) then return end
    local item = C_Item.GetItemID(location)
    if not item then return end
    sell_page.wanted_item, sell_page.reveal, sell_page.said = item, true, nil
    addon.render_auction_page("sell", item)
end

local bag_hooked = false
local function update_bag_hooked()
    if bag_hooked or not (AuctionHouseFrame and AuctionHouseFrame.SetPostItem) then return end
    bag_hooked = true
    hooksecurefunc(AuctionHouseFrame, "SetPostItem", function(...) VGA.Safely.update("auctions bag chosen", render_bag_chosen, ...) end)
end

function addon.check_bag_sellable(bag, slot)
    if not (addon.check_auction_open and addon.check_auction_open()) then return false end
    local content = C_Container.GetContainerItemInfo(bag, slot)
    if not content or content.isBound then return false end
    local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
    return C_AuctionHouse.IsSellItemValid(location, false) == true
end

local function update_visit()
    if not sell_page then return end
    sell_page.searched, sell_page.offered, sell_page.posting, sell_page.said = nil, nil, nil, nil
    sell_page.chosen, sell_page.chosen_place, sell_page.laid_for, sell_page.hidden_shown = nil, nil, nil, false
    sell_page.wanted, sell_page.wanted_item, sell_page.reveal = nil, nil, nil
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_AUCTION_CREATED", "AUCTION_HOUSE_POST_ERROR", "UI_ERROR_MESSAGE" }) do pcall(events.RegisterEvent, events, name) end
events:SetScript("OnEvent", function(_, event, _, message)
    if event == "AUCTION_HOUSE_SHOW" then
        update_visit()
        VGA.Safely.update("auctions bag hooked", update_bag_hooked)
    elseif event == "AUCTION_HOUSE_AUCTION_CREATED" or event == "AUCTION_HOUSE_POST_ERROR" or event == "UI_ERROR_MESSAGE" then
        VGA.Safely.update("auctions post answer", update_post_answer, event, message)
    else
        VGA.Safely.update("auctions offers", update_results)
    end
end)

addon.read_sellable_items = read_bag_items
