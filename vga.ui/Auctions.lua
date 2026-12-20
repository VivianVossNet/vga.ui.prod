-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' data, the first step of the auction window (manual/view/vga-auctions.html, K0603, K0609): whenever the auction house opens, the game's whole list of auctions is asked for - a second after opening and only once the throttle is ready, so the game's own window's first search goes first instead of being cut off and leaving the house broken for the visit, as NaowhForever warns (K0663) - - at most once in fifteen minutes, as the game allows -, read in slices so the frame never stalls, and every item's day kept per realm - its name from GetRealmName, else the normalised name, else the player's full name, a list kept under an empty name moved to it (K0610) -: its lowest unit buyout, the median unit buyout over all pieces offered, and how many are offered; ninety days are kept; an item's market value is the median of the last seven daily medians a whole reading wrote. A day keeps the time it was last written: an answer of the house between two readings (vga.ui/Auctionanswers.lua) writes today's lowest and quantity into it by addon.write_fresh_price, the reading's median staying, and the lowest of the others' offers where the answer tells the player's own apart - false where only the player offers, nothing where unknown; a whole reading writes the day anew and leaves it unknown (addon.read_others_lowest, K1466) -, and a day only such answers wrote counts in no market value nor in the history's graph (K1262). Bid-only auctions are left out. Since K1537 the realm's merged days, which Tinkerbox lays into its addon before the game starts (TinkerboxPrices, each item's days as text read only when asked), stand beside the character's own: an own day of a whole reading wins, an own day only fresh answers wrote keeps the realm's median, and every day the realm told and the character did not counts as told - so a new character sees the realm's market value, days and graph at once; nothing of them is written into VGAAuctions. Every query of the window goes through addon.write_auction_query, which waits in line while the throttle is busy and sends in turn whenever any message of the throttle finds it ready, as Auctionator's queue does (K0656, K0693), one message at a time, and sends again at the next ready signal what the game dropped. An item's required level is read for every list of the window, loaded where the game does not know it yet, shown red above the player's level (addon.read_item_level, K0647). Every item in the window's lists shows the game's item tooltip on hover, compared with what the player wears (addon.render_item_tip, K0648), a little right of the cursor and following it (K0650). Watched items are kept per realm beside the days (addon.check_watched, addon.write_watched, addon.read_watched, K0655), each with its buy threshold - the player's own, else the market value less 10 % (addon.read_threshold, addon.write_threshold, K1221); a whole reading read tells the watched items found below it (Watchtoast.lua). The game's auction addon is loaded by the game at the opening, never earlier: loaded at login, its first-load bids query went out with no house open and left the first opening's throttle never ready (K0674, superseding K0668's preload). Every query - a search, the offers of an item chosen on Verkaufen, the player's auctions, the whole-house reading - waits in line while the throttle is busy and goes out in turn as it turns ready, one at a time, since the game drops an addon's query sent while busy without a word: an item chosen on Verkaufen right after another query showed »Gerade kein Angebot« until the page was laid anew (K0693). Every measuring line is gone for the release - the timeline, the messages heard, the throttle's counts, the realm's names; the count of offers read is kept in the store for the window's head, and what earlier versions measured is cleared from the saved variables at login (K0690). The workarounds laid while the cause of the empty first searches was sought - the poll, the calls written with their callers, the kick's favourite, the bids query skipped, the interaction timed - are gone again: the cause was vga.ui's own window closing the house at its first opening (K0681, K0682). A reading counts as read only when its answer has been read whole, its time kept then; the fifteen minutes run from the asking. When no answer comes within a minute, the head says so and the reading is asked again, three times a visit at most; a whole list another addon asked for is read along when the last reading is fifteen minutes old (K1108). Since K1543 an item of the browse list shows its tooltip by the house's sample link of its key (C_AuctionHouse.GetItemKeySampleLink), as Forever's own auction house does, so a weapon or armour with a random suffix shows its stats, »of the Bear« apart from »of the Owl«; the bare key, which shows the base item and the game's note that the group may differ, only where the house gives no link.

-- {K1543} {K1537} {K1466} {K1262} {K1221} {K1166} {K1159} {K1108} {K0787} {K0609} {K0610} {K0629} {K0638} {K0639} {K0641} {K0646} {K0647} {K0648} {K0649} {K0650} {K0652} {K0655} {K0656} {K0663} {K0668} {K0674} {K0682} {K0690} {K0693}

local _, addon = ...
local VGA = LibVGA
local THRESHOLD_SHARE = 0.9
local SCAN_DELAY = 1
local SCAN_SECONDS = 15 * 60
local ANSWER_SECONDS = 60
local TRIES = 3
local SLICE = 500
local KEEP_DAYS = 90
local MARKET_DAYS = 7
local DAY_SECONDS = 86400
local scan = { reading = false, done = 0, total = 0, tries = 0 }
local shared = {}

local function read_day()
    return math.floor(time() / DAY_SECONDS)
end

local function read_realm()
    local named = GetRealmName and GetRealmName()
    if named and named ~= "" then return named end
    local normalised = GetNormalizedRealmName and GetNormalizedRealmName()
    if normalised and normalised ~= "" then return normalised end
    local _, own = UnitFullName("player")
    return (own and own ~= "") and own or "?"
end

local function read_store()
    VGAAuctions = VGAAuctions or {}
    local realm = read_realm()
    if VGAAuctions[""] and realm ~= "?" then
        VGAAuctions[realm], VGAAuctions[""] = VGAAuctions[realm] or VGAAuctions[""], nil
    end
    VGAAuctions[realm] = VGAAuctions[realm] or { items = {} }
    return VGAAuctions[realm]
end

local function read_shared_days(item_id)
    local realm = _G["TinkerboxPrices"] and _G["TinkerboxPrices"][read_realm()]
    local text = realm and realm[item_id]
    if not text then return nil end
    if shared[item_id] then return shared[item_id] end
    local days = {}
    for day, least, median, quantity in text:gmatch("(%d+):(%d*):(%d*):(%d*):%d*") do
        days[tonumber(day)] = { tonumber(least), tonumber(median), tonumber(quantity), tonumber(day) * DAY_SECONDS }
    end
    shared[item_id] = days
    return days
end

local function read_item_days(item_id)
    local own, realm = read_store().items[item_id], read_shared_days(item_id)
    if not realm then return own end
    local days = {}
    for day, figures in pairs(realm) do days[day] = figures end
    for day, figures in pairs(own or {}) do
        local told = days[day]
        days[day] = (figures[2] or not told) and figures or { figures[1], told[2], figures[3], figures[4], figures[5] }
    end
    return days
end

local function check_cheaper(one, other)
    return one[1] < other[1]
end

local function read_day_figures(offers)
    table.sort(offers, check_cheaper)
    local quantity = 0
    for _, offer in ipairs(offers) do quantity = quantity + offer[2] end
    local half, counted = quantity / 2, 0
    for _, offer in ipairs(offers) do
        counted = counted + offer[2]
        if counted >= half then return offers[1][1], offer[1], quantity end
    end
    return offers[1][1], offers[1][1], quantity
end

local function update_old_days(item, today)
    for day in pairs(item) do
        if day < today - KEEP_DAYS then item[day] = nil end
    end
end

local function write_days(found)
    local store, today = read_store(), read_day()
    for item_id, offers in pairs(found) do
        local item = store.items[item_id] or {}
        local least, median, quantity = read_day_figures(offers)
        item[today] = { least, median, quantity, time() }
        update_old_days(item, today)
        store.items[item_id] = item
    end
end

function addon.write_fresh_price(item_id, lowest, quantity, others)
    local store, today = read_store(), read_day()
    local item = store.items[item_id] or {}
    local day = item[today] or {}
    day[1], day[3], day[4], day[5] = lowest, quantity, time(), others
    item[today] = day
    update_old_days(item, today)
    store.items[item_id] = item
end

local function write_offers_read()
    local store = read_store()
    store.offers, store.scanned = scan.total, time()
    scan.unanswered = false
    if addon.render_watch_toasts then VGA.Safely.update("auctions watch toasts", addon.render_watch_toasts, false) end
    if addon.update_prices_heard then VGA.Safely.update("auctions prices heard", addon.update_prices_heard, false) end
end

local function update_slice()
    local last = math.min(scan.done + SLICE, scan.total)
    for index = scan.done, last - 1 do
        local _, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, item_id = C_AuctionHouse.GetReplicateItemInfo(index)
        if item_id and buyout and buyout > 0 and count and count > 0 then
            scan.found[item_id] = scan.found[item_id] or {}
            local offers = scan.found[item_id]
            offers[#offers + 1] = { buyout / count, count }
        end
    end
    scan.done = last
    if scan.done < scan.total then
        C_Timer.After(0, function() VGA.Safely.update("auctions slice", update_slice) end)
        return
    end
    write_days(scan.found)
    scan.reading, scan.found = false, nil
    write_offers_read()
end

local function check_list_wanted()
    if scan.reading then return false end
    local scanned = read_store().scanned
    return scan.asked or not scanned or time() - scanned >= SCAN_SECONDS
end

local function update_list()
    if not check_list_wanted() then return end
    scan.asked, scan.reading = false, true
    scan.done, scan.total, scan.found = 0, C_AuctionHouse.GetNumReplicateItems(), {}
    update_slice()
end

local function check_replicate_due()
    local asked = read_store().asked
    if scan.reading or not scan.open or scan.tries >= TRIES then return false end
    return not asked or time() - asked >= SCAN_SECONDS or (scan.unanswered and time() - asked >= ANSWER_SECONDS)
end

local write_replicate

local function update_unanswered()
    local asked = read_store().asked
    if not scan.asked or not asked or time() - asked < ANSWER_SECONDS then return end
    scan.asked, scan.unanswered = false, true
    if scan.open then addon.write_auction_query(write_replicate) end
end

function write_replicate()
    if not check_replicate_due() then return end
    read_store().asked, scan.asked, scan.tries = time(), true, scan.tries + 1
    C_AuctionHouse.ReplicateItems()
    C_Timer.After(ANSWER_SECONDS, function() VGA.Safely.update("auctions unanswered", update_unanswered) end)
end

local function update_opened()
    scan.open, scan.tries = true, 0
    C_Timer.After(SCAN_DELAY, function() addon.write_auction_query(write_replicate) end)
end

function addon.read_item_level(item_id)
    local level = select(5, C_Item.GetItemInfo(item_id))
    if level == nil and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(item_id) end
    return level
end

function addon.read_level_text(level)
    if not level or level < 1 then return "–" end
    local own = UnitLevel("player") or 1
    return level > own and ("|cffe2675a" .. level .. "|r") or tostring(level)
end

local function read_key_link(key)
    if not C_AuctionHouse.GetItemKeySampleLink then return nil end
    return C_AuctionHouse.GetItemKeySampleLink(key)
end

function addon.render_item_tip(owner, item)
    VGA.PointerTip.update(GameTooltip, owner)
    local link = item.key and read_key_link(item.key)
    if item.bag then
        GameTooltip:SetBagItem(item.bag, item.slot)
    elseif link then
        GameTooltip:SetHyperlink(link)
    elseif item.key and GameTooltip.SetItemKey then
        GameTooltip:SetItemKey(item.key.itemID, item.key.itemLevel or 0, item.key.itemSuffix or 0)
    else
        GameTooltip:SetItemByID(item.id)
    end
    GameTooltip:Show()
    if GameTooltip_ShowCompareItem then GameTooltip_ShowCompareItem(GameTooltip) end
end

function addon.update_item_tip_hidden()
    GameTooltip:Hide()
end

local function read_watched_store()
    local store = read_store()
    store.watched = store.watched or {}
    return store.watched
end

function addon.check_watched(item_id)
    return read_watched_store()[item_id] == true
end

function addon.write_watched(item_id, on)
    read_watched_store()[item_id] = on or nil
    if not on then addon.write_threshold(item_id, nil) end
end

local function read_threshold_store()
    local store = read_store()
    store.thresholds = store.thresholds or {}
    return store.thresholds
end

function addon.read_threshold(item_id)
    local kept = read_threshold_store()[item_id]
    if kept then return kept end
    local market = addon.read_market(item_id)
    return market and math.floor(market * THRESHOLD_SHARE + 0.5)
end

function addon.write_threshold(item_id, copper)
    read_threshold_store()[item_id] = copper
end

function addon.read_watched()
    local found = {}
    for item_id in pairs(read_watched_store()) do found[#found + 1] = item_id end
    return found
end

local function check_lower(one, other)
    return one < other
end

function addon.read_market(item_id)
    local item = read_item_days(item_id)
    if not item then return nil end
    local days, medians = {}, {}
    for day in pairs(item) do days[#days + 1] = day end
    table.sort(days, check_lower)
    for index = #days, 1, -1 do
        local median = item[days[index]][2]
        if median and #medians < MARKET_DAYS then medians[#medians + 1] = median end
    end
    table.sort(medians, check_lower)
    local latest = item[days[#days]]
    return medians[math.ceil(#medians / 2)], latest[1], latest[3], read_day() - days[#days]
end

function addon.read_others_lowest(item_id)
    local item = read_store().items[item_id]
    local day = item and item[read_day()]
    if not day then return nil end
    return day[5]
end

function addon.read_days(item_id, count)
    local item, today = read_item_days(item_id) or {}, read_day()
    local least, median, quantity = {}, {}, {}
    for index = 1, count do
        local day = item[today - count + index]
        if day and day[2] then least[index], median[index], quantity[index] = day[1], day[2], day[3] end
    end
    return least, median, quantity
end

addon.read_auction_store = read_store

function addon.read_next_scan()
    local asked = read_store().asked or read_store().scanned
    return asked and asked + SCAN_SECONDS
end

function addon.check_auction_unanswered()
    return scan.unanswered == true
end

function addon.read_auction_scan()
    return scan.reading, scan.done, scan.total
end

local query = {}

local function check_query_ready()
    return not C_AuctionHouse.IsThrottledMessageSystemReady or C_AuctionHouse.IsThrottledMessageSystemReady()
end

function addon.write_auction_query(send)
    query.waiting = query.waiting or {}
    if not check_query_ready() then
        query.waiting[#query.waiting + 1] = send
        return
    end
    query.last = send
    send()
end

local function check_query_waiting()
    return (query.waiting and #query.waiting > 0) or query.dropped ~= nil
end

local function update_query_ready()
    local send = query.dropped or table.remove(query.waiting or {}, 1)
    query.dropped = nil
    if send then addon.write_auction_query(send) end
end

local function update_query_dropped()
    query.dropped = query.last
end

local THROTTLE_MESSAGES = { "AUCTION_HOUSE_THROTTLED_MESSAGE_QUEUED", "AUCTION_HOUSE_THROTTLED_MESSAGE_SENT", "AUCTION_HOUSE_THROTTLED_MESSAGE_RESPONSE_RECEIVED" }

local heard = CreateFrame("Frame")
for _, name in ipairs(THROTTLE_MESSAGES) do pcall(heard.RegisterEvent, heard, name) end
heard:SetScript("OnEvent", function()
    if check_query_waiting() and check_query_ready() then VGA.Safely.update("auctions query ready", update_query_ready) end
end)

local function update_measures_cleared()
    for key in pairs(VGA.Settings.read_store("measures")) do
        if key:find("^auction_") or key:find("^ledger_") then VGA.Settings.write_store("measures", key, nil) end
    end
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "REPLICATE_ITEM_LIST_UPDATE", "AUCTION_HOUSE_THROTTLED_SYSTEM_READY", "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED" }) do
    pcall(events.RegisterEvent, events, name)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        VGA.Safely.update("auctions measures cleared", update_measures_cleared)
    elseif event == "AUCTION_HOUSE_SHOW" then
        query.waiting, query.dropped = {}, nil
        VGA.Safely.update("auctions opened", update_opened)
    elseif event == "AUCTION_HOUSE_CLOSED" then
        scan.open = false
    elseif event == "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then
        VGA.Safely.update("auctions query ready", update_query_ready)
    elseif event == "AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED" then
        VGA.Safely.update("auctions query dropped", update_query_dropped)
    else
        VGA.Safely.update("auctions list", update_list)
    end
end)
