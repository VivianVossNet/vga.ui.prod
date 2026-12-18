-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' page Kaufen, step 3c rethought and made calm (K0627: the gold »Suchen« beside the field, the path line always there, fine lines round the fields, a header over the results, »Suche läuft …« until the game answers) (manual/view/vga-auctions.html »Kaufen, neu gedacht« and »Die Ebenen, zu Ende gedacht«, K0603, K0621, K0622, K0624): one search field as Spotlight draws it - the lens, ✕ to empty it, ☆ to keep the search, gold when kept, a click on the gold star removing it again (K1322); a kept search holds its text, path, quality and levels, gold only where all of them match, a changed one kept beside the first, never over it, and chosen brings them all back, its title the text and the path's last level (K1515) -, the kept searches, up to eight for the account, in the window's sidebar under their own heading as the draft draws them (K0632); then the path - »Alle« and every level chosen, each a way back - and the next choice as LibVGA's segmented choice, »Alle« first, the quality from which on, as the game names and colours it, and on the same line the level from and to (K0638) with »Alle Stufen« or »Passend für meine Stufe ±2« as a segmented choice too, no pills (K0634); the levels run to the end - weapons to their sorts, armour to the places on the body by the game's inventory types, the chest with the robe, jewellery to its places, trade goods, recipes and bags to the game's own subclasses -, a chosen last level staying on the path with its siblings beside it;  the game's own obsolete classes - named »…(OBSOLETE)« by the game, as Jewelry and Generic in Forever - left out at every level (K0667); every opening of the window starting afresh - text, path, quality and levels reset, the list empty (K0666), and the purchase too: no »Bestätigen«, no price, the quantity back at one; the watched items stay (K0683) -; nothing listed until »Suchen« or Enter is pressed - setting a filter only sets it, ✕ only empties the field (K0661) -; a search takes the filters as they stand and runs through the game's own auction window as its engine, as NaowhForever does - its Buy mode, the category our node names in the game's words, the text, the levels and the qualities set there and its own SendBrowseQuery called, once the throttle is ready; a node standing for several of the game's categories - Ausrüstung, Handwerk, bundles - searched once in each, one after another, the answers merged; a node with no counterpart searched without a category (K0664), a named path the game's tree does not hold skipped, never searched without a category (K0667) -; only the answers after our query are shown, cut to our finer levels where the game's categories are coarser; buying always at the live price (K0662); empty text meaning everything in the path, the qualities from the chosen one on asked for, all by default as the game's own window does; the search, the path, the choice and the levels in one of LibVGA's groups, the results in another under their heads (K0632), in LibVGA's list, scrolling, as many as the game sends (K0631) - picture, name in its quality's colour, the required level - red above the player's (K0647) -, quantity, lowest price, market value, the lowest price against it as a chip -, an eye at the row's end watching the item (K0655); every column title sorting the results, a second click the other way (K0655); the columns laid by VGA.Grid.read_columns, each as wide as its widest content, never running into each other (K0686); where the path runs through Handwerk, Behälter or Quest, whose items have no level, the level fields, the level choice and the level column are hidden, the name taking the column's room, the row keeping its height, and the search asks for every level (K0687); the chosen ringed in gold on a faint gold ground, known by its item key so a fresh reading of the results keeps it (K0642); the gold »Kaufen« asks the game for the real price first and turns into »Bestätigen«, so nothing is bought by one click; »Kaufen« and »Bestätigen« shown off and taking no click while the player's money does not cover the price, weighed again whenever the money changes (K0683); every query sent only when the game's throttle is ready, a refused one sent once more a second later (K0629). Every result opens in place, as the game's own auction house opens its rows (K1225): each row is LibVGA's offer fold (VGA.OfferFold), closed with its chevron pointing right; a click opens it - one at a time, a second click closes it - and asks the game once for the item's offers, »Angebote werden geladen …« standing until it answers; beneath the row its offer lines (vga.ui/Auctionsteps.lua), which are the price steps too, and the whole purchase in the open row - the bar beneath the list with the quantity, »Kaufen« and the status line is gone (manual/view/vga-auction-open-buy.html, Entwurf 2). A commodity's price line, clicked, chooses every piece not the player's own up to and with that line and rings it, as the game's own window does (AggregateCommoditySearchResultsByMaxPrice, K1365) - opening the row still starts the quantity at one, the owner on 6 December 2026: »das muss ja mit 1 starten - immer« -; the stepper runs the quantity through the lines, the last reached ringed, a line only partly taken told »6 von 80«; »Kaufen« asks the real price - the button off, »Der echte Preis wird abgefragt …« - then »Bestätigen« stands in its place and buys; an item's line, chosen, shows the stepper too, from one up to the line's offers not the player's own, and buys that many of its cheapest auctions not the player's, one »Bestätigen« for each, since the game takes PlaceBid only on a click - the line words »1 von 2: price«, each next auction quoted after the last is bought, one line at the end saying how many for how much (K1317) -, and where an offer has gone since, says so and takes none. One message line beneath the buying line says what blocks or warns: the gold missing, the price risen since the list was read, the last pieces 25 % dearer, a failed purchase, an offer gone, less on offer than chosen. Changing the quantity, choosing another line or closing the row gives a quote back where the game allows it (C_AuctionHouse.CancelCommoditiesPurchase, not yet seen in the game). After a purchase the row stays open, its offers read again, a green line says what was bought for how much, and »Kaufen« is off until a line is chosen. The results list is LibVGA's item table (K0862): its columns, sorters and heads a plan filled once, a path without levels laying the level column without width and its head hidden. A purchase lowers the list's quantity of the item by what was bought, counted from the larger of what the list and the open offers name, so a row never leaves while an offer is known; where that was its last piece, the row leaves the list at once and LibVGA's toast tells the purchase with the item's picture, since the line that told it is gone (K1350); it stays out, whatever a later answer still names, until the house is opened again (K1513). While the page stands, the pulse keeps it fresh (addon.update_buy_pulse, called by Auctionpulse.lua, K1351): the open item's offers asked anew three seconds after their last answer, the list's search sent again ten seconds after its last - silently, gathered apart and laid in one piece, the open item's row kept -, never while an answer is outstanding, never between »Kaufen« and its purchase. A shift-click on an item in the bags while Kaufen stands open puts its name into the search, as the game's own window takes it: the game hands the item's name to its auction window's search (ChatFrameUtil.InsertLink, AuctionHouseFrame:SetSearchText) unless a chat line is open, and vga.ui follows that hand-over (hooksecurefunc, R1.3); the search is started by Enter, as in the game's window; on another page nothing is written (K1383). Since K1501 the next of several auctions is quoted when the game tells AUCTION_HOUSE_PURCHASE_COMPLETED, as Forever's own buyout waits for, or ITEM_PURCHASED; a quantity still being typed is taken before the press of the button; it names the item of the auction it is buying for the ledger (addon.read_bid_item).

-- {K1501} {K1383} {K1368} {K1365} {K1351} {K1350} {K1322} {K1317} {K1225} {K1221} {K1146} {K0911} {K0862} {K0802} {K0800} {K0798} {K0795} {K0792} {K0789} {K0785} {K0777} {K0621} {K0622} {K0624} {K0627} {K0629} {K0631} {K0632} {K0634} {K0638} {K0642} {K0647} {K0648} {K0649} {K0655} {K0660} {K0661} {K0662} {K0664} {K0666} {K0667} {K0683} {K0686} {K0687}

local _, addon = ...
local VGA = LibVGA
local PULSE_ITEM, PULSE_LIST, PULSE_UNANSWERED = 3, 10, 10
local colours = VGA.COLOURS
local SAVED = 8
local LEVEL_NEAR = 2
local CRUMBS = 5
local LEVEL_CAP = 60
local QUALITIES = { "PoorQuality", "CommonQuality", "UncommonQuality", "RareQuality", "EpicQuality", "LegendaryQuality", "ArtifactQuality" }
local ARMOUR_SLOTS = { "IndexHeadType", "IndexShoulderType", "IndexChestType", "IndexWaistType", "IndexLegsType", "IndexFeetType", "IndexWristType", "IndexHandType" }
local CLOTH_SLOTS = { "IndexHeadType", "IndexShoulderType", "IndexChestType", "IndexWaistType", "IndexLegsType", "IndexFeetType", "IndexWristType", "IndexHandType", "IndexCloakType" }
local JEWELLERY_SLOTS = { "IndexNeckType", "IndexFingerType", "IndexTrinketType", "IndexHoldableType" }
local buy_page
local update_results
local write_next_chain
local filters

local function read_class(class) return function() return C_Item.GetItemClassInfo(class) or tostring(class) end end
local function read_sub(class, sub) return function() return C_Item.GetItemSubClassInfo(class, sub) or tostring(sub) end end
local function read_word(key) return function() return VGA.TEXTS[key] end end

local function read_inventory_type(name)
    return Enum.InventoryType and Enum.InventoryType[name]
end

local function read_slot(name)
    return function() return C_Item.GetItemInventorySlotInfo and C_Item.GetItemInventorySlotInfo(read_inventory_type(name)) or name end
end

local function read_name(global) return function() return _G[global] end end

local function read_chain(prefix, step)
    local chain = {}
    for index, part in ipairs(prefix) do chain[index] = part end
    chain[#chain + 1] = step
    return chain
end

local WEAPONS, ARMOUR = read_name("AUCTION_CATEGORY_WEAPONS"), read_name("AUCTION_CATEGORY_ARMOR")
local ONE_HAND, TWO_HAND, RANGED = read_name("AUCTION_SUBCATEGORY_ONE_HANDED"), read_name("AUCTION_SUBCATEGORY_TWO_HANDED"), read_name("AUCTION_SUBCATEGORY_RANGED")
local CONSUMABLES, CONTAINERS = read_name("AUCTION_CATEGORY_CONSUMABLES"), read_name("AUCTION_CATEGORY_CONTAINERS")
local TRADE_GOODS, RECIPES, GEMS = read_name("AUCTION_CATEGORY_TRADE_GOODS"), read_name("AUCTION_CATEGORY_RECIPES"), read_name("AUCTION_CATEGORY_GEMS")
local ENHANCEMENT, QUEST, MISCELLANEOUS = read_name("AUCTION_CATEGORY_ITEM_ENHANCEMENT"), read_name("AUCTION_CATEGORY_QUEST_ITEMS"), read_name("AUCTION_CATEGORY_MISCELLANEOUS")
local WEAPON_PLACE = { [15] = ONE_HAND, [7] = ONE_HAND, [0] = ONE_HAND, [4] = ONE_HAND, [13] = ONE_HAND, [19] = ONE_HAND, [8] = TWO_HAND, [1] = TWO_HAND, [5] = TWO_HAND, [6] = TWO_HAND, [10] = TWO_HAND, [2] = RANGED, [18] = RANGED, [3] = RANGED, [16] = RANGED }

local function read_weapon_chain(sub)
    return { WEAPONS, WEAPON_PLACE[sub], read_sub(2, sub) }
end

local function create_slots(class, sub, names, prefix)
    local nodes = {}
    for _, name in ipairs(names) do
        local classes = { { class, sub, read_inventory_type(name) } }
        if name == "IndexChestType" then classes[2] = { class, sub, read_inventory_type("IndexRobeType") } end
        nodes[#nodes + 1] = { word = read_slot(name), classes = classes, blizzard = { read_chain(prefix, read_slot(name)) } }
    end
    return nodes
end

local function create_subs(class, subs, read_sub_chain)
    local nodes = {}
    for _, sub in ipairs(subs) do nodes[#nodes + 1] = { word = read_sub(class, sub), classes = { { class, sub } }, blizzard = { read_sub_chain(sub) } } end
    return nodes
end

local function create_armour(sub, names)
    local prefix = { ARMOUR, read_sub(4, sub) }
    return { word = read_sub(4, sub), classes = { { 4, sub } }, blizzard = { prefix }, children = create_slots(4, sub, names, prefix) }
end

local function create_group(word, class, subs, whole)
    local classes, chains = {}, {}
    for index, sub in ipairs(subs) do
        classes[index] = { class, sub }
        chains[index] = read_weapon_chain(sub)
    end
    return { word = word, classes = classes, blizzard = whole and { whole } or chains, children = create_subs(class, subs, read_weapon_chain) }
end

local function create_weapons()
    return { word = read_class(2), classes = { { 2 } }, blizzard = { { WEAPONS } }, children = {
        create_group(read_word("one_hand"), 2, { 15, 7, 0, 4, 13 }, { WEAPONS, ONE_HAND }),
        create_group(read_word("two_hand"), 2, { 8, 1, 5 }),
        create_group(read_word("poles_staves"), 2, { 6, 10 }),
        create_group(read_word("ranged"), 2, { 2, 18, 3, 19 }),
        { word = read_sub(2, 16), classes = { { 2, 16 } }, blizzard = { read_weapon_chain(16) } },
    } }
end

local function create_equipment()
    local jewellery = { ARMOUR, read_sub(4, 0) }
    return { word = read_word("equipment"), picture = "FilterArmour", classes = { { 2 }, { 4 } }, blizzard = { { WEAPONS }, { ARMOUR } }, children = {
        create_weapons(),
        { word = read_class(4), classes = { { 4, 1 }, { 4, 2 }, { 4, 3 }, { 4, 4 } }, blizzard = { { ARMOUR } }, children = {
            create_armour(1, CLOTH_SLOTS), create_armour(2, ARMOUR_SLOTS), create_armour(3, ARMOUR_SLOTS), create_armour(4, ARMOUR_SLOTS),
        } },
        { word = read_word("jewellery"), classes = { { 4, 0 } }, blizzard = { jewellery }, children = create_slots(4, 0, JEWELLERY_SLOTS, jewellery) },
        { word = read_sub(4, 6), classes = { { 4, 6 } }, blizzard = { read_chain(jewellery, read_sub(4, 6)) } },
    } }
end

local function read_consumable(sub)
    return { CONSUMABLES, read_sub(0, sub) }
end

local function create_filters()
    return {
        create_equipment(),
        { word = read_word("craft_level"), levelless = true, picture = "FilterHammer", classes = { { 7 }, { 9 }, { 5 }, { 3 }, { 8 } }, blizzard = { { TRADE_GOODS }, { RECIPES }, { GEMS }, { ENHANCEMENT } }, children = {
            { word = read_class(7), classes = { { 7 } }, sub_of = 7, blizzard = { { TRADE_GOODS } } }, { word = read_class(9), classes = { { 9 } }, sub_of = 9, blizzard = { { RECIPES } } },
            { word = read_class(5), classes = { { 5 } }, blizzard = { { MISCELLANEOUS, read_sub(15, 1) } } }, { word = read_class(3), classes = { { 3 } }, blizzard = { { GEMS } } },
            { word = read_class(8), classes = { { 8 } }, blizzard = { { ENHANCEMENT } } },
        } },
        { word = read_word("consumables"), picture = "FilterBottle", classes = { { 0 } }, blizzard = { { CONSUMABLES } }, children = {
            { word = read_sub(0, 1), classes = { { 0, 1 } }, blizzard = { read_consumable(1) } }, { word = read_word("elixirs"), classes = { { 0, 2 }, { 0, 3 } }, blizzard = { read_consumable(2), read_consumable(3) } },
            { word = read_sub(0, 5), classes = { { 0, 5 } }, blizzard = { read_consumable(5) } }, { word = read_sub(0, 7), classes = { { 0, 7 } }, blizzard = { read_consumable(7) } },
            { word = read_sub(0, 4), classes = { { 0, 4 } }, blizzard = { read_consumable(4) } }, { word = read_word("misc"), classes = { { 0, 0 }, { 0, 6 }, { 0, 8 } }, blizzard = { read_consumable(0), read_consumable(6), read_consumable(8) } },
        } },
        { word = read_word("containers"), levelless = true, picture = "TabBags", classes = { { 1 }, { 11 } }, blizzard = { { CONTAINERS }, {} }, children = {
            { word = read_word("bags_kind"), classes = { { 1 } }, sub_of = 1, blizzard = { { CONTAINERS } } }, { word = read_class(11), classes = { { 11 } }, blizzard = { {} } },
        } },
        { word = read_word("quest_items"), levelless = true, picture = "FilterQuest", classes = { { 12 } }, blizzard = { { QUEST } } },
        { word = read_word("misc"), picture = "FilterJunk", classes = { { 15 }, { 13 }, { 6 } }, blizzard = { { MISCELLANEOUS }, {} }, children = {
            { word = read_sub(15, 0), classes = { { 15, 0 } }, blizzard = { { MISCELLANEOUS, read_sub(15, 0) } } }, { word = read_sub(15, 1), classes = { { 15, 1 } }, blizzard = { { MISCELLANEOUS, read_sub(15, 1) } } },
            { word = read_sub(15, 2), classes = { { 15, 2 } }, blizzard = { { MISCELLANEOUS, read_sub(15, 2) } } }, { word = read_sub(15, 5), classes = { { 15, 5 } }, blizzard = { { MISCELLANEOUS, read_sub(15, 5) } } },
            { word = read_sub(15, 3), classes = { { 15, 3 } }, blizzard = { { MISCELLANEOUS, read_sub(15, 3) } } }, { word = read_class(13), classes = { { 13 } }, blizzard = { {} } },
            { word = read_class(6), classes = { { 6 } }, blizzard = { {} } }, { word = read_sub(15, 4), classes = { { 15, 4 } }, blizzard = { { MISCELLANEOUS, read_sub(15, 4) } } },
        } },
    }
end

local function read_filters()
    filters = filters or create_filters()
    return filters
end

local function read_children(node)
    if node.children == nil and node.sub_of then
        local subs = C_AuctionHouse.GetAuctionItemSubClasses and C_AuctionHouse.GetAuctionItemSubClasses(node.sub_of) or {}
        local prefix = node.blizzard[1]
        node.children = #subs > 1 and create_subs(node.sub_of, subs, function(sub) return read_chain(prefix, read_sub(node.sub_of, sub)) end) or false
    end
    return node.children or nil
end

local function read_current(nodes)
    local current = {}
    for _, node in ipairs(nodes) do
        if not tostring(node.word()):upper():find("OBSOLETE", 1, true) then current[#current + 1] = node end
    end
    return current
end

local function read_saved()
    VGAAuctions = VGAAuctions or {}
    VGAAuctions.saved = VGAAuctions.saved or {}
    for index, saved in ipairs(VGAAuctions.saved) do
        if type(saved) == "string" then VGAAuctions.saved[index] = { text = saved } end
    end
    return VGAAuctions.saved
end

local function read_path_places(path)
    local places, nodes = {}, read_current(read_filters())
    for _, node in ipairs(path) do
        for index, candidate in ipairs(nodes) do
            if candidate == node then places[#places + 1] = index end
        end
        nodes = read_current(read_children(node) or {})
    end
    return table.concat(places, ".")
end

local function read_place_nodes(places)
    local path, nodes = {}, read_current(read_filters())
    for place in tostring(places or ""):gmatch("%d+") do
        local node = nodes[tonumber(place)]
        if not node then break end
        path[#path + 1] = node
        nodes = read_current(read_children(node) or {})
    end
    return path
end

local function check_commodity(page)
    local row = page.chosen
    if not row then return false end
    if row.known.isCommodity == nil then
        local known = C_AuctionHouse.GetItemKeyInfo(row.key)
        row.known.isCommodity = known and known.isCommodity
    end
    return row.known.isCommodity and true or false
end

local function read_buy_cost(page)
    if page.confirming and page.pending then return page.pending.price end
    if not page.line then return nil end
    if check_commodity(page) then
        local takes = addon.read_taken(page.offers, page.quantity or 1)
        return addon.read_taken_sum(page.offers, takes)
    end
    local line = page.offers[page.line]
    return line and line.unit * (page.quantity or 1)
end

local function update_purchase_reset(page)
    if page.confirming and check_commodity(page) and C_AuctionHouse.CancelCommoditiesPurchase then C_AuctionHouse.CancelCommoditiesPurchase() end
    page.confirming, page.pending, page.asking, page.listed = false, nil, false, nil
end

local function read_class_filters(page)
    local node = page.path[#page.path]
    local found = {}
    for _, class in ipairs(node and node.classes or {}) do found[#found + 1] = { classID = class[1], subClassID = class[2], inventoryType = class[3] } end
    return found
end

local function read_level_cap()
    return GetMaxPlayerLevel and GetMaxPlayerLevel() or LEVEL_CAP
end

local function read_level(field, fallback)
    return tonumber(field:GetText()) or fallback
end

local function check_class_match(item_id, classes)
    if #classes == 0 then return true end
    local _, _, _, _, _, class_id, sub_id = C_Item.GetItemInfoInstant(item_id)
    local slot = C_Item.GetItemInventoryTypeByID and C_Item.GetItemInventoryTypeByID(item_id)
    if not class_id then return true end
    for _, wanted in ipairs(classes) do
        if wanted.classID == class_id and (wanted.subClassID == nil or wanted.subClassID == sub_id) and (wanted.inventoryType == nil or wanted.inventoryType == slot) then return true end
    end
    return false
end

local function check_levelless(page)
    for _, node in ipairs(page.path or {}) do
        if node.levelless then return true end
    end
    return false
end

local function read_query(page)
    local node, levelless = page.path[#page.path], check_levelless(page)
    return { raw = page.search_text, classes = read_class_filters(page), quality = page.quality_least or 0, chains = node and node.blizzard or { {} },
        least = levelless and 1 or read_level(page.least, 1), most = levelless and read_level_cap() or read_level(page.most, read_level_cap()) }
end

local function read_quality_filters(query)
    local found = {}
    for quality, name in ipairs(QUALITIES) do
        local value = Enum.AuctionHouseFilter and Enum.AuctionHouseFilter[name]
        if value and quality - 1 >= query.quality then found[#found + 1] = value end
    end
    return found
end

local function read_chain_path(chain)
    local path, level = {}, AuctionCategories or {}
    for _, read in ipairs(chain) do
        local name, found = read(), nil
        for index, category in ipairs(level) do
            if name and category.name == name then found = index end
        end
        if not found then return nil end
        path[#path + 1] = found
        level = level[found].subCategories or {}
    end
    return path
end

local function read_engine()
    if not AuctionHouseFrame and C_AddOns and C_AddOns.LoadAddOn then C_AddOns.LoadAddOn("Blizzard_AuctionHouseUI") end
    return AuctionHouseFrame
end

local function write_engine_query(page, query, index)
    local house = read_engine()
    if not house then return end
    local path = read_chain_path(query.chains[index])
    if not path then return write_next_chain(page) end
    house:SetDisplayMode(AuctionHouseFrameDisplayMode.Buy)
    house:GetCategoriesList():SetSelectedCategory(path[1], path[2], path[3])
    if house.SearchBar and house.SearchBar.SetSearchText then house.SearchBar:SetSearchText(query.raw) end
    page.engine_sent = true
    house:SendBrowseQuery(query.raw, query.least > 1 and query.least or 0, query.most < read_level_cap() and query.most or 0, read_quality_filters(query))
end

local function update_refreshed(page)
    local open = page.chosen_key
    if open and not page.gathered[open] then page.gathered[open] = page.collected[open] end
    page.collected, page.gathered, page.refreshing = page.gathered, nil, false
end

function write_next_chain(page)
    local index, query = (page.chain_index or 0) + 1, page.query
    if index > #query.chains then
        if page.refreshing then update_refreshed(page) end
        page.answered, page.list_heard = true, GetTime()
        if page.list_sent and addon.write_pulse_measure then addon.write_pulse_measure("list", page.list_heard - page.list_sent) end
        return update_results(page)
    end
    page.chain_index = index
    addon.write_auction_query(function() write_engine_query(page, query, index) end)
end

local function render_search(page, text)
    page.search_text = text or page.input:GetText() or ""
    page.query, page.engine_sent, page.answered, page.collected, page.chain_index = read_query(page), false, false, {}, 0
    page.refreshing, page.gathered, page.list_sent = false, nil, GetTime()
    update_purchase_reset(page)
    page.chosen, page.chosen_key, page.offers, page.line = nil, nil, {}, nil
    page.none:SetText(VGA.TEXTS.searching)
    update_results(page)
    write_next_chain(page)
end

local function read_search_plan(page)
    return { text = page.input:GetText() or "", places = read_path_places(page.path), quality = page.quality_least or 0, least = read_level(page.least, 1), most = read_level(page.most, read_level_cap()) }
end

local function check_same_search(one, other)
    local cap = read_level_cap()
    return one.text == other.text and (one.places or "") == (other.places or "") and (one.quality or 0) == (other.quality or 0) and (one.least or 1) == (other.least or 1) and (one.most or cap) == (other.most or cap)
end

local function check_saved(plan)
    for _, saved in ipairs(read_saved()) do
        if check_same_search(saved, plan) then return true end
    end
    return false
end

local function update_field(page)
    local text = page.input:GetText() or ""
    local saved = text ~= "" and check_saved(read_search_plan(page))
    local star = saved and colours.gold or colours.quiet
    page.star.picture:SetTexture(VGA.MEDIA .. (saved and "StarFull" or "StarLine"))
    page.star.picture:SetVertexColor(star[1], star[2], star[3], 1)
end

local function render_save()
    local page = buy_page
    local text = page.input:GetText()
    if not text or text == "" then return end
    local plan = read_search_plan(page)
    local kept = check_saved(plan)
    local saved = read_saved()
    for index = #saved, 1, -1 do
        if check_same_search(saved[index], plan) then table.remove(saved, index) end
    end
    if not kept then table.insert(saved, 1, plan) end
    while #saved > SAVED do table.remove(saved) end
    update_field(page)
    if addon.update_saved_searches then addon.update_saved_searches() end
end

local function render_search_changed()
    update_field(buy_page)
end

local function render_search_entered()
    render_search(buy_page)
end

local function create_input(page)
    return VGA.Input.create(page, { hint = VGA.TEXTS.search_hint, picture = "Search", clear = true, most = 60, on_change = render_search_changed, on_enter = render_search_entered })
end

local function read_key_text(key)
    return table.concat({ key.itemID or 0, key.itemLevel or 0, key.itemSuffix or 0, key.battlePetSpeciesID or 0 }, ":")
end

local function write_collected(page)
    page.collected = page.collected or {}
    local into = page.refreshing and page.gathered or page.collected
    for _, result in ipairs(C_AuctionHouse.GetBrowseResults and C_AuctionHouse.GetBrowseResults() or {}) do
        local key = read_key_text(result.itemKey)
        if not (page.sold_out and page.sold_out[key]) then into[key] = result end
    end
end

local function read_result_rows()
    local page, rows = buy_page, {}
    if not page.query then return rows end
    for _, result in pairs(page.collected or {}) do
        local known = C_AuctionHouse.GetItemKeyInfo(result.itemKey)
        if known and check_class_match(known.itemID, page.query.classes) then
            rows[#rows + 1] = { key = result.itemKey, known = known, quantity = result.totalQuantity, price = result.minPrice }
        end
    end
    return rows
end

local function update_result_row(fold, row)
    local page = buy_page
    local line = fold.row
    local market = addon.read_market(row.known.itemID)
    local columns, x = page.table.columns, page.table.pad
    fold.result = row
    VGA.OfferFold.update(fold, { open = fold == page.fold })
    VGA.ItemRow.update(line, { item = { icon = row.known.iconFileID, id = row.known.itemID, name = row.known.itemName, quality = row.known.quality }, left = x + VGA.OfferFold.read_inset(), right = x + columns.rights[1] })
    fold.level:SetText(addon.read_level_text(addon.read_item_level(row.known.itemID)))
    fold.level:SetShown(not page.levelless)
    fold.quantity:SetText(row.quantity)
    VGA.Money.update(fold.price, { copper = row.price or 0 })
    VGA.Money.update(fold.market, { copper = math.floor((market or 0) + 0.5) })
    fold.market:SetShown(market ~= nil)
    local kind, arrow, figure = addon.read_deal(row.price, market)
    VGA.Chip.update(fold.chip, { kind = kind or "grey", arrow = arrow or false, figure = figure or "" })
    VGA.Eye.update(fold.eye)
    VGA.Eye.update(fold.eye, { on = (addon.check_watched(row.known.itemID)) or false })
    VGA.Grid.update_columns(line, columns, x, { { fold.level, 2 }, { fold.quantity, 3 }, { fold.price, 4, "right" }, { fold.market, 5, "right" }, { fold.chip, 6 }, { fold.eye, 7, "right" } })
    line.item = { key = row.key, id = row.known.itemID }
end

local function update_more_offers(page)
    local row = page.chosen
    if not (row and not row.known.isCommodity and not page.more_asked and C_AuctionHouse.HasFullItemSearchResults and C_AuctionHouse.RequestMoreItemSearchResults) then return end
    if C_AuctionHouse.HasFullItemSearchResults(row.key) then return end
    local bottom, seen = page.fold:GetBottom(), page.list:GetBottom()
    if not (bottom and seen and page.fold:IsShown()) or bottom < seen then return end
    page.more_asked = true
    addon.write_auction_query(function() C_AuctionHouse.RequestMoreItemSearchResults(row.key) end)
end

local function update_chip_column(list)
    local chips = {}
    for _, line in ipairs(VGA.List.read_rows_shown(list)) do chips[#chips + 1] = line.chip end
    VGA.Chip.update_widths(chips)
    if buy_page and buy_page.fold then update_more_offers(buy_page) end
end

local function read_sort_name(row) return row.known.itemName end
local function read_sort_level(row) return addon.read_item_level(row.known.itemID) end
local function read_sort_quantity(row) return row.quantity end
local function read_sort_price(row) return row.price end
local function read_sort_market(row) return addon.read_market(row.known.itemID) end

local function read_sort_deal(row)
    local market = addon.read_market(row.known.itemID)
    return market and market > 0 and row.price / market or nil
end

local function read_level_room(sheet)
    if buy_page.levelless then return 0 end
    return VGA.ItemTable.read_text_width(sheet, "60")
end

local function read_eye_room()
    return VGA.Scale.read_size(2)
end

local function read_fold_heads(page)
    local texts = VGA.TEXTS
    if check_commodity(page) then return { texts.to_first, texts.quantity, false, texts.price_each } end
    return { texts.to_first, texts.offers_count, texts.level, texts.price }
end

local function read_fold_lines(page)
    local lines, offers = {}, page.offers or {}
    local first = offers[1] and offers[1].unit or 0
    local commodity = check_commodity(page)
    local takes, last = {}, page.line
    if commodity and page.line then takes, last = addon.read_taken(offers, page.quantity or 1) end
    for index, offer in ipairs(offers) do
        local part = commodity and index == last and (takes[index] or 0) < addon.read_line_free(offer) or false
        local quantity = part and string.format(VGA.TEXTS.part_of, takes[index], offer.quantity) or offer.quantity
        lines[index] = { chip = addon.read_step_chip(offer.unit, first), quantity = quantity, own = offer.own > 0 and VGA.TEXTS.yours or false, copper = offer.unit, level = offer.level or false, chosen = index == last, part = part }
    end
    return lines
end

local function read_line_words(page)
    local line = page.offers[page.line]
    local free = line and line.auctions and #line.auctions or 0
    if free == 1 then return VGA.TEXTS.line_single end
    return string.format(VGA.TEXTS.line_cheapest, free)
end

local function read_item_progress(page)
    if (page.quantity or 1) == 1 then return read_line_words(page) .. ": " end
    return string.format(VGA.TEXTS.part_of, (page.taken or 0) + 1, page.quantity) .. ": "
end

local function read_fold_words(page)
    local texts, money = VGA.TEXTS, VGA.Money.read_text
    if page.done then return page.done end
    if page.asking then return texts.price_asked end
    if not page.line then return false end
    local commodity, quantity = check_commodity(page), page.quantity or 1
    if page.confirming and page.pending then
        if not commodity then return read_item_progress(page) .. money(page.pending.price) end
        return string.format(texts.price_quoted, money(page.pending.price), money(math.floor(page.pending.price / quantity + 0.5)))
    end
    if not commodity and quantity == 1 then return read_line_words(page) end
    local cost = read_buy_cost(page) or 0
    return string.format(texts.up_to_here, quantity, money(cost), money(math.floor(cost / quantity + 0.5)))
end

local function read_fold_message(page)
    local words = VGA.Money.read_words
    if page.message then return page.message, page.alarm or false end
    local cost = read_buy_cost(page)
    if cost and cost > GetMoney() then return string.format(VGA.TEXTS.money_short, words(cost - GetMoney())), false end
    if not (page.confirming and page.pending and check_commodity(page)) then return false, false end
    local listed, total = page.listed or 0, page.pending.price
    if listed > 0 and total > listed then return string.format(VGA.TEXTS.price_risen_words, words(total - listed), words(total), words(listed)), true end
    local dear = addon.read_dear_words(page.offers, (addon.read_taken(page.offers, page.quantity or 1)))
    return dear or false, dear ~= nil
end

local function read_fold_button(page)
    local cost = read_buy_cost(page)
    local ready = not page.asking and not page.done and cost ~= nil and cost <= GetMoney()
    return { words = page.confirming and VGA.TEXTS.confirm or VGA.TEXTS.buy_now, enabled = ready, confirm = page.confirming or false }
end

local function read_chosen_history(days)
    local chosen = buy_page and buy_page.chosen
    if not chosen then return {}, {}, {} end
    return addon.read_days(chosen.known.itemID, days)
end

local function render_history_open(open)
    VGAAuctions = VGAAuctions or {}
    VGAAuctions.history_open = open or nil
    update_results(buy_page)
end

local function render_history_range(range)
    VGAAuctions = VGAAuctions or {}
    VGAAuctions.history_range = range
end

local function update_fold(page)
    local fold = page.fold
    if not page.chosen then return VGA.OfferFold.update(fold, { open = false }) end
    local message, alarm = read_fold_message(page)
    update_result_row(fold, page.chosen)
    VGA.OfferFold.update(fold, { open = true, width = page.table:GetWidth(), row_height = page.list.row_height or VGA.Scale.read_draft_size(40), heads = read_fold_heads(page), lines = read_fold_lines(page),
        loading = page.loading or false, words = read_fold_words(page), done = page.done ~= nil, stepper = (check_commodity(page) or page.line ~= nil) and (page.quantity or 1) or false,
        button = read_fold_button(page), message = message, alarm = alarm, read_history = read_chosen_history, history_open = (VGAAuctions and VGAAuctions.history_open) == true,
        history_copper = addon.read_market(page.chosen.known.itemID) or false, on_history = render_history_open, history_range = VGAAuctions and VGAAuctions.history_range or 2, on_range = render_history_range })
end

local function check_open(item)
    return buy_page.chosen_key ~= nil and read_key_text(item.key) == buy_page.chosen_key
end

local function update_results_table(page)
    local sheet = page.table
    page.levelless = check_levelless(page)
    page.heads[2]:SetShown(not page.levelless)
    sheet.heads[2] = not page.levelless and page.heads[2] or nil
    update_fold(page)
    local open = page.chosen and { check = check_open, frame = page.fold, height = VGA.OfferFold.read_height(page.fold) } or false
    VGA.ItemTable.update(sheet, { items = page.rows, width = sheet:GetWidth(), height = sheet:GetHeight(), open = open })
end

function update_results(page)
    page.rows = read_result_rows()
    local found
    for _, row in ipairs(page.rows) do
        if read_key_text(row.key) == page.chosen_key then found = row end
    end
    if page.chosen_key and found then page.chosen = found end
    update_results_table(page)
    if page.answered then page.none:SetText(VGA.TEXTS.no_results) end
    page.none:SetShown(page.query ~= nil and #page.rows == 0)
end

local function render_results_sorted()
    update_results(buy_page)
end

local function update_fresh_choice(page)
    update_purchase_reset(page)
    page.done, page.message, page.alarm, page.taken, page.spent = nil, nil, false, 0, 0
end

local function render_open(fold)
    local page, row = buy_page, fold.result
    if not row then return end
    update_fresh_choice(page)
    page.line, page.wanted, page.quantity, page.bought, page.more_asked = nil, nil, 1, nil, false
    if page.chosen_key == read_key_text(row.key) then
        page.chosen, page.chosen_key, page.offers, page.loading = nil, nil, {}, false
        return update_results(page)
    end
    page.chosen, page.chosen_key, page.offers, page.loading = row, read_key_text(row.key), {}, true
    page.offers_sent = GetTime()
    check_commodity(page)
    update_results(page)
    addon.write_offers_query(row)
end

local function read_free_up_to(offers, number)
    local sum = 0
    for index = 1, number do sum = sum + addon.read_line_free(offers[index]) end
    return sum
end

local function render_line(_, number)
    local page = buy_page
    local offer = page.offers and page.offers[number]
    if not offer then return end
    update_fresh_choice(page)
    if check_commodity(page) then
        local up_to = read_free_up_to(page.offers, number)
        if up_to == 0 then return update_results(page) end
        page.quantity = up_to
        local _, last = addon.read_taken(page.offers, up_to)
        page.line = last
    else
        page.line, page.wanted, page.quantity = number, { unit = offer.unit, level = offer.level }, 1
    end
    update_results(page)
end

local function update_item_wanted(page, wanted)
    local line = page.line and page.offers[page.line]
    if not line then return end
    update_fresh_choice(page)
    page.quantity = math.max(1, math.min(math.max(addon.read_line_free(line), 1), wanted))
    update_results(page)
end

local function update_wanted(page, wanted)
    if page.chosen and not check_commodity(page) then return update_item_wanted(page, wanted) end
    if not (page.chosen and check_commodity(page)) then return end
    update_fresh_choice(page)
    local most = math.max(addon.read_offered(page.offers or {}), 1)
    page.quantity = math.max(1, math.min(most, wanted))
    local _, last = addon.read_taken(page.offers or {}, page.quantity)
    page.line = last
    update_results(page)
end

local function render_step(_, step)
    update_wanted(buy_page, (buy_page.quantity or 1) + step)
end

local function render_end(_, side)
    update_wanted(buy_page, side < 0 and 1 or math.huge)
end

function addon.read_bid_item(auction_id)
    local page = buy_page
    local pending = page and page.pending
    if not (pending and pending.auction == auction_id and page.chosen) then return nil end
    return page.chosen.known.itemID
end

local function render_confirmed(page, row)
    local commodity = check_commodity(page)
    page.bought = { quantity = commodity and (page.quantity or 1) or 1, price = page.pending.price }
    if commodity then
        C_AuctionHouse.ConfirmCommoditiesPurchase(row.known.itemID, page.quantity or 1)
    else
        C_AuctionHouse.PlaceBid(page.pending.auction, page.pending.price)
    end
    page.confirming, page.pending = false, nil
    update_results(page)
end

local function render_buy()
    local page, row = buy_page, buy_page.chosen
    if not (row and page.line) or page.asking or page.done then return end
    if page.confirming and page.pending then return render_confirmed(page, row) end
    page.message, page.alarm = nil, false
    if check_commodity(page) then
        page.listed = read_buy_cost(page)
        page.asking = true
        C_AuctionHouse.StartCommoditiesPurchase(row.known.itemID, page.quantity or 1)
    else
        page.asking = true
        addon.write_offers_query(row)
    end
    update_results(page)
end

local function read_wanted_index(page)
    local wanted = page.wanted
    if not wanted then return nil end
    for index, offer in ipairs(page.offers) do
        if offer.unit == wanted.unit and offer.level == wanted.level then return index end
    end
    return nil
end

local function update_item_quote(page)
    page.line = read_wanted_index(page)
    if not page.asking then return end
    page.asking = false
    local offer = page.line and page.offers[page.line]
    local auction = offer and offer.auctions[1]
    if not auction then
        if (page.taken or 0) > 0 then page.done = string.format(VGA.TEXTS.bought_line, page.taken, page.chosen.known.itemName or "", VGA.Money.read_text(page.spent or 0)) end
        page.line, page.wanted, page.quantity = nil, nil, 1
        page.message, page.alarm = VGA.TEXTS.offer_gone, false
        return
    end
    page.pending, page.confirming = { auction = auction, price = offer.unit }, true
end

local function update_quantity_cut(page)
    if not page.line then return end
    local offered = addon.read_offered(page.offers)
    if offered == 0 then
        page.line = nil
        return
    end
    if (page.quantity or 1) > offered then
        update_purchase_reset(page)
        page.quantity = offered
        page.message, page.alarm = string.format(VGA.TEXTS.fewer_offered, offered), false
    end
    local _, last = addon.read_taken(page.offers, page.quantity)
    page.line = last
end

local function update_offers_heard(commodity)
    local page = buy_page
    if not (page and page.chosen) or check_commodity(page) ~= commodity then return end
    page.offers = commodity and addon.read_commodity_lines(page.chosen.known.itemID) or addon.read_item_lines(page.chosen.key)
    local awaited = page.offers_sent and (page.offers_heard or 0) < page.offers_sent
    page.loading, page.more_asked, page.offers_heard = false, false, GetTime()
    if awaited and addon.write_pulse_measure then addon.write_pulse_measure("item", page.offers_heard - page.offers_sent) end
    if commodity then update_quantity_cut(page) else update_item_quote(page) end
    update_results(page)
end

local function update_commodity_price(total)
    local page = buy_page
    if not (page and page.chosen and page.asking and check_commodity(page)) then return end
    page.pending, page.confirming, page.asking = { price = total }, true, false
    update_results(page)
end

local function update_item_next(page)
    page.taken, page.spent = (page.taken or 0) + 1, (page.spent or 0) + page.bought.price
    if page.taken >= (page.quantity or 1) then
        page.bought = { quantity = page.taken, price = page.spent }
        return false
    end
    page.bought, page.asking = nil, true
    addon.write_offers_query(page.chosen)
    update_results(page)
    return true
end

local function check_sold_out(page, quantity)
    local result = page.collected and page.collected[page.chosen_key]
    if not result then return false end
    local offered = 0
    for _, line in ipairs(page.offers or {}) do offered = offered + (line.quantity or 0) end
    result.totalQuantity = math.max(result.totalQuantity or 0, offered) - quantity
    if result.totalQuantity > 0 then return false end
    page.collected[page.chosen_key] = nil
    page.sold_out = page.sold_out or {}
    page.sold_out[page.chosen_key] = true
    return true
end

local function render_sold_out(page)
    VGA.Toast.render({ head = VGA.TEXTS.auctions, line = page.done, picture = page.chosen.known.iconFileID or 134400, kind = "other" })
    page.chosen, page.chosen_key, page.offers, page.loading, page.done = nil, nil, {}, false, nil
    update_results(page)
end

local function update_bought()
    local page = buy_page
    if not (page and page.chosen and page.bought) then return end
    if not check_commodity(page) and update_item_next(page) then return end
    local bought = page.bought
    page.done = string.format(VGA.TEXTS.bought_line, bought.quantity, page.chosen.known.itemName or "", VGA.Money.read_text(bought.price))
    page.bought, page.line, page.wanted, page.quantity, page.taken, page.spent = nil, nil, nil, 1, 0, 0
    if check_sold_out(page, bought.quantity) then return render_sold_out(page) end
    addon.write_offers_query(page.chosen)
    update_results(page)
end

local function check_pulse_due(sent, heard, gap, now)
    if sent and (not heard or heard < sent) then return now - sent >= PULSE_UNANSWERED end
    return now - (heard or 0) >= gap
end

local function write_list_pulse(page, now)
    page.refreshing, page.gathered, page.chain_index, page.list_sent = true, {}, 0, now
    write_next_chain(page)
end

function addon.update_buy_pulse(now)
    local page = buy_page
    if not (page and page:IsVisible() and page.query) or page.asking or page.confirming or page.bought then return end
    if page.chosen and not page.loading and check_pulse_due(page.offers_sent, page.offers_heard, PULSE_ITEM, now) then
        page.offers_sent = now
        addon.write_offers_query(page.chosen)
    end
    if page.answered and check_pulse_due(page.list_sent, page.list_heard, PULSE_LIST, now) then write_list_pulse(page, now) end
end

local function update_failed()
    local page = buy_page
    if not (page and page.chosen and (page.bought or page.asking)) then return end
    page.bought, page.asking, page.confirming, page.pending = nil, false, false, nil
    page.message, page.alarm = VGA.TEXTS.buy_failed, true
    addon.write_offers_query(page.chosen)
    update_results(page)
end

local function read_choice(page)
    local depth = #page.path
    if depth == 0 then return read_current(read_filters()), 1 end
    local below = read_children(page.path[depth])
    if below then return read_current(below), depth + 1 end
    local parent = page.path[depth - 1]
    return read_current(parent and read_children(parent) or read_filters()), depth
end

local function update_choice(page, top)
    local nodes, level = read_choice(page)
    local labels, chosen = { VGA.TEXTS.all_kinds }, 1
    for index, node in ipairs(nodes) do
        labels[index + 1] = node.word()
        if page.path[level] == node then chosen = index + 1 end
    end
    page.kind_nodes, page.kind_level = nodes, level
    VGA.Choice.update(page.kind_choice, { labels = labels, chosen = chosen })
    VGA.Choice.update(page.kind_choice, { most = page.width })
    page.kind_choice:ClearAllPoints()
    page.kind_choice:SetPoint("TOPLEFT", page.area, "TOPLEFT", 0, -top)
    return page.kind_choice:GetHeight()
end

local function update_crumbs(page, top)
    local words = { VGA.TEXTS.all_kinds }
    for index = 2, CRUMBS do
        local node = page.path[index - 1]
        if not node then break end
        words[index] = node.word()
    end
    VGA.Crumbs.update(page.crumbs, { words = words, top = top })
    return select(2, VGA.Crumbs.read_size(page.crumbs))
end

local function render_crumb(_, index)
    local page = buy_page
    for level = #page.path, index, -1 do page.path[level] = nil end
    addon.update_buy_page(page, page.full_width)
end

local function render_kind(_, index)
    local page = buy_page
    for level = #page.path, page.kind_level, -1 do page.path[level] = nil end
    if index > 1 then page.path[page.kind_level] = page.kind_nodes[index - 1] end
    addon.update_buy_page(page, page.full_width)
end

local function render_quality(_, index)
    local page = buy_page
    page.quality_least = index - 1
    addon.update_buy_page(page, page.full_width)
end

local function render_level()
    local page = buy_page
    local least, most = read_level(page.least, 1), read_level(page.most, read_level_cap())
    if page.levels_sent == least .. "-" .. most then return end
    page.levels_sent = least .. "-" .. most
    addon.update_buy_page(page, page.full_width)
end

local function read_level_range()
    local cap, own = read_level_cap(), UnitLevel("player") or 1
    return math.max(1, own - LEVEL_NEAR), math.min(cap, own + LEVEL_NEAR)
end

local function render_level_choice(_, index)
    local page = buy_page
    local least, most = read_level_range()
    page.least:SetText(tostring(index == 2 and least or 1))
    page.most:SetText(tostring(index == 2 and most or read_level_cap()))
    render_level()
end

local function create_level_field(page)
    return VGA.Input.create(page, { numeric = true, most = 2, centred = true, on_leave = render_level })
end

local function read_quality_labels(texts)
    local labels = { texts.all_kinds }
    for quality = 1, 4 do
        local colour = VGA.Item.read_quality_colour(quality)
        labels[#labels + 1] = string.format("|cff%02x%02x%02x%s|r", math.floor(colour[1] * 255), math.floor(colour[2] * 255), math.floor(colour[3] * 255), _G["ITEM_QUALITY" .. quality .. "_DESC"] or tostring(quality))
    end
    return labels
end

local function create_filters_row(page, texts)
    page.path = {}
    page.kind_choice = VGA.Choice.create(page, { labels = { texts.all_kinds }, chosen = 1, on_choose = render_kind, natural = true })
    page.crumbs = VGA.Crumbs.create(page, { area = page.area, count = CRUMBS, on_choose = render_crumb })
    page.quality_word = VGA.Text.create(page.area, { kind = "small", colour = colours.label })
    page.quality_word:SetText(texts.quality_from)
    page.quality_least = 0
    page.quality_choice = VGA.Choice.create(page, { labels = read_quality_labels(texts), chosen = 1, on_choose = render_quality, natural = true })
    page.level_word = VGA.Text.create(page.area, { kind = "small", colour = colours.label })
    page.level_word:SetText(texts.level)
    page.level_to = VGA.Text.create(page.area, { kind = "small", colour = colours.label })
    page.level_to:SetText(texts.level_to)
    page.least, page.most = create_level_field(page), create_level_field(page)
    page.least:SetText("1")
    page.level_choice = VGA.Choice.create(page, { labels = { texts.levels_all, texts.levels_near }, chosen = 1, on_choose = render_level_choice, natural = true })
    page.filter_grid = VGA.Grid.create(page.area, { columns = { "auto", "auto", "auto", "auto", "auto", "auto", "auto" }, row = 0 })
end

local function read_level_chosen(page)
    local least, most = read_level_range()
    return read_level(page.least, 1) == least and read_level(page.most, read_level_cap()) == most and 2 or 1
end

local function update_quality_row(page)
    page.quality_word:SetFontObject(VGA.Face.read_font("small"))
    VGA.Choice.update(page.quality_choice, { chosen = page.quality_least + 1, most = page.width / 2 })
end

local function read_filter_gaps()
    local gap = { pixels = VGA.Scale.read_size(-4) }
    return { gap, gap, 24, gap, gap, gap, { pixels = 2 * gap.pixels } }
end

local function update_levels(page, top)
    local cap = read_level_cap()
    if page.most:GetText() == "" then page.most:SetText(tostring(cap)) end
    page.level_word:SetFontObject(VGA.Face.read_font("small"))
    page.level_to:SetFontObject(VGA.Face.read_font("small"))
    VGA.Input.update(page.least, { width = VGA.Input.read_width(page.least) })
    VGA.Input.update(page.most, { width = VGA.Input.read_width(page.most) })
    VGA.Choice.update(page.level_choice, { chosen = read_level_chosen(page) })
    local shown = not check_levelless(page)
    for _, part in ipairs({ page.level_word, page.least, page.level_to, page.most, page.level_choice }) do part:SetShown(shown) end
    local row = { page.quality_word, page.quality_choice, page.level_word, page.least, page.level_to, page.most, page.level_choice }
    VGA.Grid.update(page.filter_grid, { padding = { { pixels = top }, 0, 0, 0 }, gaps = read_filter_gaps(), rows = { row }, width = false, start = 0 })
    local _, height = VGA.Grid.read_size(page.filter_grid)
    return height - top
end

local function render_line_tip(line)
    if line.item then addon.render_item_tip(line, line.item) end
end

local function create_line(parent, index)
    local fold = VGA.OfferFold.create(parent, { row = { on_enter = render_line_tip, on_leave = addon.update_item_tip_hidden }, on_open = render_open, on_line = render_line, on_step = render_step, on_end = render_end, on_buy = render_buy })
    local line = fold.row
    fold.index = index
    fold.quantity = VGA.Text.create(line, { kind = "figures_small", colour = colours.quiet })
    fold.level = VGA.Text.create(line, { kind = "figures_small", colour = colours.label })
    fold.price = VGA.Money.create(line, { colour = colours.ink })
    fold.market = VGA.Money.create(line, { colour = colours.quiet })
    fold.chip = VGA.Chip.create(line)
    local function render_watched(_, on) if line.item then addon.write_watched(line.item.id, on) end end
    fold.eye = VGA.Eye.create(line, { on_change = render_watched, tips = { VGA.TEXTS.watch_on, VGA.TEXTS.watch_off } })
    fold.hover = line.hover
    return fold
end

function addon.update_buy_visit()
    local page = buy_page
    if not page then return end
    update_purchase_reset(page)
    page.query, page.search_text, page.engine_sent, page.answered, page.collected, page.sold_out = nil, nil, false, false, nil, nil
    page.chosen, page.chosen_key, page.rows, page.offers, page.loading = nil, nil, {}, {}, false
    page.line, page.wanted, page.quantity, page.done, page.message, page.alarm, page.bought = nil, nil, 1, nil, nil, false, nil
    page.path, page.quality_least, page.levels_sent = {}, 0, nil
    VGA.OfferFold.update(page.fold, { open = false, words = false, message = false, stepper = 1, button = { words = VGA.TEXTS.buy_now, enabled = false, confirm = false } })
    VGA.Input.update(page.input, { words = "" })
    update_field(page)
    page.least:SetText("1")
    page.most:SetText(tostring(read_level_cap()))
end

function addon.read_buy_text()
    return buy_page and buy_page.input:GetText()
end

function addon.read_saved_searches()
    return read_saved()
end

function addon.read_saved_title(saved)
    local path = read_place_nodes(saved.places)
    local node = path[#path]
    return saved.text .. (node and (" · " .. node.word()) or "")
end

function addon.render_saved_search(saved)
    local page = buy_page
    page.path, page.quality_least = read_place_nodes(saved.places), saved.quality or 0
    page.least:SetText(tostring(saved.least or 1))
    page.most:SetText(tostring(saved.most or read_level_cap()))
    VGA.Input.update(page.input, { words = saved.text })
    if page.full_width then addon.update_buy_page(page, page.full_width) end
    update_field(page)
    render_search(page, saved.text)
end

function addon.create_buy_page(page)
    local texts = VGA.TEXTS
    buy_page = page
    page.top_group = VGA.Group.create(page)
    page.area = CreateFrame("Frame", nil, page)
    page.search_grid = VGA.Grid.create(page.area, { columns = { "rest", "auto" }, row = 0, x = { "left", "right" }, y = "top" })
    page.stack = VGA.Grid.create(page, { columns = { "rest" }, row = 0, row_gap = 14, y = "top" })
    page.input = create_input(page)
    page.star = VGA.IconButton.create(page.input, { picture = "StarLine", on_click = render_save })
    local function render_search_clicked() page.input:ClearFocus() render_search(page) end
    page.search_button = VGA.Button.create(page, { words = texts.search, kind = "gold", on_click = render_search_clicked })
    create_filters_row(page, texts)
    local columns = {
        { key = "item", word = texts.item, sort = read_sort_name, inset = "icon" },
        { key = "level", word = texts.level, sort = read_sort_level, least = read_level_room },
        { key = "quantity", word = texts.quantity, sort = read_sort_quantity, least = "99999" },
        { key = "price_each", word = texts.price_each, sort = read_sort_price, least = "money", x = "right" },
        { key = "market_value", word = texts.market_value, sort = read_sort_market, least = "money", x = "right" },
        { key = "to_market", word = texts.to_market, sort = read_sort_deal, least = "chip" },
        { key = "eye", least = read_eye_room },
    }
    page.table = VGA.ItemTable.create(page, { columns = columns, create_row = create_line, update_row = update_result_row, empty = texts.no_results, on_sort = render_results_sorted, on_rows = update_chip_column })
    page.list, page.none, page.results_group = page.table.list, page.table.empty, page.table
    page.heads = { unpack(page.table.heads, 1, #columns - 1) }
    page.lines = page.list.rows
    page.fold = create_line(page.list.content, 0)
    page.fold:Hide()
    page.stepper, page.buy, page.status = page.fold.stepper, page.fold.button, page.fold.words
    page.rows, page.offers, page.quantity = {}, {}, 1
end

local function update_search_field(page)
    local pad, mark = VGA.Scale.read_size(-2), VGA.Scale.read_size(0)
    VGA.Button.update(page.search_button)
    VGA.Input.update(page.input, { room = mark + pad, width = page.width - page.search_button:GetWidth() - pad })
    VGA.Grid.update(page.search_grid, { gap = { pixels = pad }, rows = { { page.input, page.search_button } }, width = page.width or false, start = 0 })
    page.star:SetSize(mark, mark)
    page.star:ClearAllPoints()
    page.star:SetPoint("RIGHT", page.input, "RIGHT", -pad, 0)
    update_field(page)
    return page.input:GetHeight()
end

local function update_top(page, width)
    local gap, inset, apart = VGA.Scale.read_size(-4), VGA.Scale.read_draft_size(10), VGA.Scale.read_draft_size(14)
    page.area:ClearAllPoints()
    page.area:SetPoint("TOPLEFT", page, "TOPLEFT", page.pad, -inset)
    page.area:SetSize(page.width, 1)
    local top = update_search_field(page) + gap
    top = top + update_crumbs(page, top) + gap
    top = top + update_choice(page, top) + gap
    page.level_word:SetFontObject(VGA.Face.read_font("small"))
    page.quality_word:SetFontObject(VGA.Face.read_font("small"))
    update_quality_row(page)
    top = top + update_levels(page, top)
    page.top_group:SetSize(width, top + 2 * inset)
    VGA.Group.update(page.top_group)
    local below = top + 2 * inset + apart
    page.results_group:SetSize(width, math.max(page:GetHeight() - below, VGA.Scale.read_draft_size(120)))
    local rows = { { page.top_group }, { page.results_group } }
    VGA.Grid.update(page.stack, { rows = rows, width = width or false, start = 0 })
end

function addon.update_buy_page(page, width)
    page.full_width = width
    page.pad = VGA.Scale.read_draft_size(12)
    page.width = width - 2 * page.pad
    update_top(page, width)
    page.none:SetFontObject(VGA.Face.read_font("body"))
    update_results(page)
end

local function update_commodities_heard()
    update_offers_heard(true)
end

local function update_items_heard()
    update_offers_heard(false)
end

local function render_item_searched(_, text)
    if not (buy_page and buy_page:IsVisible() and type(text) == "string") then return end
    VGA.Input.update(buy_page.input, { words = text })
    update_field(buy_page)
end

local search_hooked = false
local function update_search_hooked()
    if search_hooked or not (AuctionHouseFrame and AuctionHouseFrame.SetSearchText) then return end
    search_hooked = true
    hooksecurefunc(AuctionHouseFrame, "SetSearchText", function(...) VGA.Safely.update("auctions item searched", render_item_searched, ...) end)
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "COMMODITY_PRICE_UPDATED", "COMMODITY_PRICE_UNAVAILABLE", "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "COMMODITY_PURCHASE_SUCCEEDED", "ITEM_PURCHASED", "AUCTION_HOUSE_PURCHASE_COMPLETED", "COMMODITY_PURCHASE_FAILED", "AUCTION_HOUSE_SHOW_ERROR", "PLAYER_MONEY" }) do
    pcall(events.RegisterEvent, events, name)
end
local FAILED = { COMMODITY_PURCHASE_FAILED = true, COMMODITY_PRICE_UNAVAILABLE = true, AUCTION_HOUSE_SHOW_ERROR = true }
events:SetScript("OnEvent", function(_, event, _, second)
    if event == "AUCTION_HOUSE_SHOW" then return VGA.Safely.update("auctions search hooked", update_search_hooked) end
    if not (buy_page and buy_page:IsVisible()) then return end
    if event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then
        if not buy_page.engine_sent then return end
        buy_page.engine_sent = false
        write_collected(buy_page)
        VGA.Safely.update("auctions results", update_results, buy_page)
        VGA.Safely.update("auctions next search", write_next_chain, buy_page)
    elseif event == "COMMODITY_PRICE_UPDATED" then
        VGA.Safely.update("auctions price", update_commodity_price, second)
    elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
        VGA.Safely.update("auctions offers", update_commodities_heard)
    elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then
        VGA.Safely.update("auctions item offers", update_items_heard)
    elseif FAILED[event] then
        VGA.Safely.update("auctions failed", update_failed)
    elseif event == "PLAYER_MONEY" then
        VGA.Safely.update("auctions money", update_results, buy_page)
    else
        VGA.Safely.update("auctions bought", update_bought)
    end
end)
