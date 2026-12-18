-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' ledger, the second step (K0608, K0611): what each item the player holds has cost, per realm - loot at nothing, marked as found; a merchant's piece at his price over his stack; an auction bought outright at its bid; a bulk purchase at the total the game named for it -; the cost the weighted average of the bought pieces still held; a sale read from the mail's invoice, its proceeds the bid plus deposit less the cut as the game's mail frame counts them (K1463), the bid, deposit and cut kept with the event so the proceeds can be checked, its gain against that average, kept by day for thirty days; a mail is known again by its subject - for a sale with the invoice's bid and count - and the moment it expires, read from its header's days left within two seconds, so a mail read again later, its gold taken, counts once and two equal sales count twice (K1464); a sale kept before its bid was kept is taken out of its day's sums once and marked unknown, and repaired from its mail - the same item and count, read within thirty-one days of the mail's end - while that still lies in the mailbox, counting again in its day (K1465); pieces gone otherwise - used, sold to a merchant, destroyed - taken out when bags and bank hold fewer than at the last look, bought pieces before found ones; pieces posted to the auction house are not counted as gone, and a rise - a purchase fetched from the mail - changes nothing. Every purchase, sale and expired auction is kept besides as one event of thirty days - when, the item, the way, how many, the money, and for a sale the cost of its bought pieces and how many were found -, the expired ones read from the mail whose subject - the header's fourth answer, after the sender (K1464) - is the game's AUCTION_EXPIRED_MAIL_SUBJECT, its item from the mail's first attachment (addon.read_ledger_events, K0684). The holdings are counted by the game's C_Item.GetItemCount, the global GetItemCount only where it is missing, as Forever has no global one (K0913). Since K1501 an auction bought outright is written when the game tells AUCTION_HOUSE_PURCHASE_COMPLETED - Forever's own buyout waits for it - or ITEM_PURCHASED, whichever comes first; where the game gives no auction by its number, the buy page names the item it is buying (addon.read_bid_item).

-- {K1501} {K1465} {K1464} {K1463} {K0913} {K0758} {K0608} {K0611} {K0684}

local _, addon = ...
local VGA = LibVGA
local BOUGHT = { ITEM_PURCHASED = true, AUCTION_HOUSE_PURCHASE_COMPLETED = true }
local KEEP_DAYS = 30
local DAY_SECONDS = 86400
local MAIL_SLACK = 2
local pending = {}

local MAIL_DAYS = 31

local function update_sale_day(sales, event, sign)
    local key = math.floor(event.at / DAY_SECONDS)
    local day = sales[key] or { proceeds = 0, cost = 0, found = 0 }
    day.proceeds, day.cost = day.proceeds + sign * (event.money or 0), day.cost + sign * (event.cost or 0)
    day.found = day.found + sign * (event.found or 0)
    sales[key] = day
end

local function update_old_sales(ledger)
    if ledger.bids_kept then return end
    for _, event in ipairs(ledger.events) do
        if event.way == "sale" and not event.bid and event.at then
            update_sale_day(ledger.sales, event, -1)
            event.unknown = true
        end
    end
    ledger.bids_kept = true
end

local function read_ledger()
    local store = addon.read_auction_store()
    store.ledger = store.ledger or { holdings = {}, sales = {}, invoices = {}, bids_kept = true }
    store.ledger.events = store.ledger.events or {}
    update_old_sales(store.ledger)
    return store.ledger
end

local function read_unknown_sale(item_id, count, expiry)
    local since = expiry - MAIL_DAYS * DAY_SECONDS
    for _, event in ipairs(read_ledger().events) do
        if event.unknown and event.item == item_id and event.count == count and event.at >= since then return event end
    end
    return nil
end

local function write_repaired(event, invoice)
    event.money, event.bid, event.deposit, event.cut, event.unknown = invoice.bid + invoice.deposit - invoice.cut, invoice.bid, invoice.deposit, invoice.cut, nil
    update_sale_day(read_ledger().sales, event, 1)
end

local function write_event(event)
    local events, oldest = read_ledger().events, time() - KEEP_DAYS * DAY_SECONDS
    event.at = time()
    events[#events + 1] = event
    while events[1] and events[1].at < oldest do table.remove(events, 1) end
end

function addon.read_ledger_events()
    return read_ledger().events
end

local function read_holding(item_id)
    local holdings = read_ledger().holdings
    holdings[item_id] = holdings[item_id] or { bought = 0, cost = 0, found = 0 }
    return holdings[item_id]
end

function addon.write_bought(item_id, count, total, way)
    if not item_id or not count or count <= 0 then return end
    local holding = read_holding(item_id)
    holding.bought, holding.cost, holding.way = holding.bought + count, holding.cost + (total or 0), way
    write_event({ item = item_id, way = way, count = count, money = total or 0 })
end

function addon.write_found(item_id, count)
    if not item_id or not count or count <= 0 then return end
    local holding = read_holding(item_id)
    holding.found = holding.found + count
end

local function update_taken(holding, count)
    local from_bought = math.min(holding.bought, count)
    local average = holding.bought > 0 and holding.cost / holding.bought or 0
    holding.bought, holding.cost = holding.bought - from_bought, holding.cost - average * from_bought
    holding.found = math.max(0, holding.found - (count - from_bought))
    return average, from_bought
end

function addon.read_holdings()
    return read_ledger().holdings, read_ledger().sales
end

function addon.read_cost(item_id)
    local holding = read_ledger().holdings[item_id]
    if not holding or holding.bought <= 0 then return nil, holding and holding.found or 0 end
    return holding.cost / holding.bought, holding.found, holding.bought
end

local function read_day()
    return math.floor(time() / DAY_SECONDS)
end

local function update_old_days(days, today)
    for old, day in pairs(days) do
        if (type(day) == "number" and day or old) < today - KEEP_DAYS then days[old] = nil end
    end
end

local function write_sale(item_id, count, invoice)
    local holding = read_holding(item_id)
    local average, from_bought = update_taken(holding, count)
    local ledger, today = read_ledger(), read_day()
    local proceeds = invoice.bid + invoice.deposit - invoice.cut
    local day = ledger.sales[today] or { proceeds = 0, cost = 0, found = 0 }
    day.proceeds, day.cost = day.proceeds + proceeds, day.cost + average * from_bought
    day.found = day.found + (count - from_bought)
    ledger.sales[today] = day
    write_event({ item = item_id, way = "sale", count = count, money = proceeds, cost = average * from_bought, found = count - from_bought, bid = invoice.bid, deposit = invoice.deposit, cut = invoice.cut })
    update_old_days(ledger.sales, today)
end

local function read_expiry(days)
    return math.floor(time() + (days or 0) * DAY_SECONDS + 0.5)
end

local function check_mail_seen(invoices, stem, expiry)
    for shift = -MAIL_SLACK, MAIL_SLACK do
        if invoices[stem .. "|" .. (expiry + shift)] then return true end
    end
    return false
end

local function write_mail_seen(invoices, stem, expiry)
    invoices[stem .. "|" .. expiry] = read_day()
    update_old_days(invoices, read_day())
end

local function read_expired_pattern()
    local subject = AUCTION_EXPIRED_MAIL_SUBJECT
    return subject and ("^" .. subject:gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0"):gsub("%%s", "(.+)") .. "$")
end

local function write_expired(index, subject, expiry)
    local pattern, invoices, stem = read_expired_pattern(), read_ledger().invoices, "expired|" .. tostring(subject)
    if not (pattern and subject and subject:match(pattern)) or check_mail_seen(invoices, stem, expiry) then return end
    local _, item_id, _, count = GetInboxItem(index, 1)
    if not item_id then return end
    write_mail_seen(invoices, stem, expiry)
    write_event({ item = item_id, way = "expired", count = count or 1, money = 0 })
end

local function write_invoice(index, subject, expiry)
    local kind, name, _, bid, _, deposit, cut, _, _, _, count = GetInboxInvoiceInfo(index)
    local item_id = kind == "seller" and name and C_Item.GetItemInfoInstant(name)
    local invoices, stem = read_ledger().invoices, table.concat({ "sale", tostring(subject), tostring(bid), tostring(count) }, "|")
    if not item_id or check_mail_seen(invoices, stem, expiry) then return end
    write_mail_seen(invoices, stem, expiry)
    local invoice, unknown = { bid = bid or 0, deposit = deposit or 0, cut = cut or 0 }, read_unknown_sale(item_id, count or 1, expiry)
    if unknown then return write_repaired(unknown, invoice) end
    write_sale(item_id, count or 1, invoice)
end

local function update_invoices()
    for index = 1, (GetInboxNumItems and GetInboxNumItems() or 0) do
        local _, _, _, subject, _, _, days = GetInboxHeaderInfo(index)
        local expiry = read_expiry(days)
        write_expired(index, subject, expiry)
        write_invoice(index, subject, expiry)
    end
end

local function update_reconciled()
    local holdings, count = read_ledger().holdings, C_Item and C_Item.GetItemCount or GetItemCount
    for item_id, holding in pairs(holdings) do
        local held = count(item_id, true)
        if holding.seen and held < holding.seen then update_taken(holding, holding.seen - held) end
        holding.seen = held
        if holding.bought + holding.found <= 0 then holdings[item_id] = nil end
    end
end

local function update_posted(location, quantity)
    local item_id = location and C_Item and C_Item.GetItemID and C_Item.GetItemID(location)
    local holding = item_id and read_ledger().holdings[item_id]
    if holding and holding.seen then holding.seen = holding.seen - (quantity or 1) end
end

local function update_loot(message)
    local link = message:match("(|Hitem:.-|h.-|h)")
    local count = message:match("|h|?r?x(%d+)")
    if not link or not LOOT_ITEM_SELF or not message:find(LOOT_ITEM_SELF:match("^([^%%]+)") or "\0", 1, true) then return end
    addon.write_found(C_Item.GetItemInfoInstant(link), tonumber(count) or 1)
end

local function update_merchant_bought(index, quantity)
    local offer = C_MerchantFrame and C_MerchantFrame.GetItemInfo and C_MerchantFrame.GetItemInfo(index)
    local link = GetMerchantItemLink(index)
    if not (offer and link) then return end
    local stack = math.max(offer.stackCount or 1, 1)
    local count = quantity or stack
    addon.write_bought(C_Item.GetItemInfoInstant(link), count, offer.price / stack * count, "merchant")
end

local function update_bid(auction_id, amount)
    local offer = C_AuctionHouse.GetAuctionInfoByID and C_AuctionHouse.GetAuctionInfoByID(auction_id)
    if offer and offer.buyoutAmount and amount >= offer.buyoutAmount then
        pending.item = { offer.itemKey and offer.itemKey.itemID, offer.quantity or 1, amount }
    elseif not (offer and offer.buyoutAmount) and addon.read_bid_item and addon.read_bid_item(auction_id) then
        pending.item = { addon.read_bid_item(auction_id), 1, amount }
    end
end

local function update_commodity_start(item_id, quantity)
    pending.commodity = { item_id, quantity }
end

local function update_event(event, first, second)
    if event == "COMMODITY_PRICE_UPDATED" and pending.commodity then
        pending.commodity[3] = second
    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" and pending.commodity and pending.commodity[3] then
        addon.write_bought(pending.commodity[1], pending.commodity[2], pending.commodity[3], "commodity")
        pending.commodity = nil
    elseif BOUGHT[event] and pending.item then
        addon.write_bought(pending.item[1], pending.item[2], pending.item[3], "auction")
        pending.item = nil
    elseif event == "CHAT_MSG_LOOT" then
        update_loot(first or "")
    elseif event == "MAIL_INBOX_UPDATE" then
        update_invoices()
    elseif event == "BAG_UPDATE_DELAYED" then
        update_reconciled()
    end
end

local function create_hooks()
    if BuyMerchantItem then hooksecurefunc("BuyMerchantItem", function(index, quantity) VGA.Safely.update("ledger merchant", update_merchant_bought, index, quantity) end) end
    if C_AuctionHouse and C_AuctionHouse.PlaceBid then hooksecurefunc(C_AuctionHouse, "PlaceBid", function(id, amount) VGA.Safely.update("ledger bid", update_bid, id, amount) end) end
    if C_AuctionHouse and C_AuctionHouse.PostItem then hooksecurefunc(C_AuctionHouse, "PostItem", function(location, _, quantity) VGA.Safely.update("ledger post", update_posted, location, quantity) end) end
    if C_AuctionHouse and C_AuctionHouse.PostCommodity then hooksecurefunc(C_AuctionHouse, "PostCommodity", function(location, _, quantity) VGA.Safely.update("ledger post", update_posted, location, quantity) end) end
    if C_AuctionHouse and C_AuctionHouse.StartCommoditiesPurchase then hooksecurefunc(C_AuctionHouse, "StartCommoditiesPurchase", function(id, quantity) VGA.Safely.update("ledger commodity", update_commodity_start, id, quantity) end) end
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "COMMODITY_PRICE_UPDATED", "COMMODITY_PURCHASE_SUCCEEDED", "ITEM_PURCHASED", "AUCTION_HOUSE_PURCHASE_COMPLETED", "CHAT_MSG_LOOT", "MAIL_INBOX_UPDATE", "BAG_UPDATE_DELAYED" }) do
    pcall(events.RegisterEvent, events, name)
end
events:SetScript("OnEvent", function(_, event, first, second)
    if event == "PLAYER_LOGIN" then
        VGA.Safely.update("ledger hooks", create_hooks)
    else
        VGA.Safely.update("ledger " .. event, update_event, event, first, second)
    end
end)
