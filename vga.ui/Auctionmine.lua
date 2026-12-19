-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' page Meine Auktionen as the accepted draft draws it (manual/view/vga-auctions.html, page »Meine Auktionen«, K0688): the player's own auctions asked of the game whenever the page is shown (C_AuctionHouse.QueryOwnedAuctions, answered by OWNED_AUCTIONS_UPDATED); in one of LibVGA's groups four figures - active, undercut in red, the value of the active ones, price each times quantity, »Verkauft – im Postfach«: the sold rows' price each times quantity less the house's cut, the gold waiting in the mailbox (K1516); a sold auction's buyoutAmount is the whole sale, so its price each is that over its quantity and the sum adds it once (K1528) -; then the auctions in LibVGA's list under sortable heads, its columns by VGA.Grid.read_columns (K0686) - the item's picture and name in its quality's colour, the quantity, the price each - an owned auction's buyoutAmount as the game gives it, by the piece (K1463) -, the state - undercut by how much as a red chip where another player's offer lies below it - the lowest of the others' offers the house's last answer today told (addon.read_others_lowest), else the lowest the one place for prices holds where it lies below all of the player's own offers of the item, the player's own stacks never undercutting each other (K1466) - (K1262), the cheapest as a green chip, sold and in the mailbox in quiet words -, the time left in hours, and one button: »Neu einstellen« where undercut, which withdraws it and opens Verkaufen with the item chosen once it is back in the bags, »Zurückziehen« where it is the cheapest, asking once as »Alles zurücksetzen« does; the game's deposit is lost on either; a note beneath as the draft's. The page fills LibVGA's ledger page (VGA.LedgerPage.create, K0870): its figure strip (K0869) with the four figures, its item table (K0862) with the auctions, its note. The auctions are asked for at every opening too, three seconds after it and patient until the throttle is ready, and every answer counts the undercut ones for the sidebar's red count beside »Meine Auktionen«, as the draft shows it (K0689). Between the figures and the list a line tells how old the state is and offers »Jetzt prüfen«, which checks every offered item afresh at the house (vga.ui/Auctionfresh.lua, K1221); its answers go into that place like every other.

-- {K1528} {K1466} {K1463} {K1262} {K1221} {K1163} {K1146} {K0870} {K0869} {K0862} {K0802} {K0798} {K0789} {K0785} {K0688} {K0689}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local SOLD = 1
local HOUR = 3600
local CUT = 0.05
local RED = VGA.COLOURS.red
local mine_page

local function read_state(auction, beaten)
    if auction.status == SOLD then return "sold" end
    local each = auction.buyoutAmount or 0
    if beaten and each > 0 and beaten < each then return "undercut", (each - beaten) / each end
    return "cheapest"
end

local function read_own_least(owned)
    local least = {}
    for _, auction in ipairs(owned) do
        local item = auction.itemKey and auction.itemKey.itemID
        if item and auction.status ~= SOLD and auction.buyoutAmount then least[item] = math.min(least[item] or auction.buyoutAmount, auction.buyoutAmount) end
    end
    return least
end

local function read_beaten(item, own)
    local others = addon.read_others_lowest(item)
    if others ~= nil then return others or nil end
    local lowest = select(2, addon.read_market(item))
    if lowest and own and lowest < own then return lowest end
    return nil
end

local function read_each(auction, state)
    local amount = auction.buyoutAmount or 0
    if state ~= "sold" then return amount end
    return amount / math.max(auction.quantity or 1, 1)
end

local function read_rows()
    local rows, house = {}, C_AuctionHouse
    local owned = house.GetOwnedAuctions and house.GetOwnedAuctions() or {}
    local own = read_own_least(owned)
    for _, auction in ipairs(owned) do
        local item = auction.itemKey and auction.itemKey.itemID
        local name, _, quality, _, _, _, _, _, _, icon = C_Item.GetItemInfo(item or 0)
        local state, share = read_state(auction, read_beaten(item, own[item]))
        rows[#rows + 1] = { auction = auction, item = item, name = name or tostring(item), quality = quality, icon = icon or 134400, each = read_each(auction, state), state = state, share = share }
    end
    return rows
end

local function read_hours(auction)
    if auction.status == SOLD or not auction.timeLeftSeconds then return "–" end
    return string.format(VGA.TEXTS.hours_count, math.ceil(auction.timeLeftSeconds / HOUR))
end

local function update_state(line, row)
    local texts = VGA.TEXTS
    line.chip:SetShown(row.state ~= "sold")
    line.sold:SetShown(row.state == "sold")
    if row.state == "undercut" then
        VGA.Chip.update(line.chip, { kind = "red", arrow = "▼", figure = (string.format(texts.undercut_by, math.floor(row.share * 100 + 0.5))) or "" })
    elseif row.state == "cheapest" then
        VGA.Chip.update(line.chip, { kind = "green", arrow = "◆", figure = texts.cheapest_own or "" })
    end
end

local function update_action(line, row)
    local texts = VGA.TEXTS
    line.action:SetShown(row.state ~= "sold")
    VGA.Button.update(line.action, { words = row.state == "undercut" and texts.repost or texts.withdraw, ask = row.state == "cheapest" and texts.withdraw_sure or false })
end

local function update_mine_row(line, row)
    local page = mine_page
    local columns, x = page.ledger.table.columns, page.ledger.table.pad
    line.row = row
    VGA.ItemRow.update(line, { item = { icon = row.icon, id = row.item, name = row.name, quality = row.quality }, left = x, right = x + columns.rights[1] })
    line.quantity:SetText(row.auction.quantity or 1)
    VGA.Money.update(line.price, { copper = math.floor(row.each + 0.5) })
    update_state(line, row)
    line.left:SetText(read_hours(row.auction))
    update_action(line, row)
    VGA.Grid.update_columns(line, columns, x, { { line.quantity, 2 }, { line.price, 3, "right" }, { line.chip, 4 }, { line.sold, 4 }, { line.left, 5 }, { line.action, 6, "right" } })
end

local function render_action(button)
    local row = button:GetParent().row
    if not (row and C_AuctionHouse.CancelAuction) then return end
    C_AuctionHouse.CancelAuction(row.auction.auctionID)
    if row.state == "undercut" and addon.render_auction_page then addon.render_auction_page("sell", row.item) end
end

local function render_row_tip(line)
    if line.row then addon.render_item_tip(line, { id = line.row.item }) end
end

local function create_mine_row(parent)
    local line = VGA.ItemRow.create(parent, { on_enter = render_row_tip, on_leave = addon.update_item_tip_hidden })
    line.quantity = VGA.Text.create(line, { kind = "figures_small", colour = colours.ink })
    line.price = VGA.Money.create(line, { colour = colours.ink, kind = "small" })
    line.chip = VGA.Chip.create(line)
    line.sold = VGA.Text.create(line, { kind = "small", colour = colours.quiet })
    line.sold:SetText(VGA.TEXTS.sold_mailbox)
    line.left = VGA.Text.create(line, { kind = "figures_small", colour = colours.quiet })
    line.action = VGA.Button.create(line, { words = VGA.TEXTS.withdraw, kind = "metal", on_click = render_action })
    return line
end

local function read_sort_name(row) return row.name end
local function read_sort_quantity(row) return row.auction.quantity or 1 end
local function read_sort_each(row) return row.each end
local function read_sort_state(row) return row.state == "undercut" and 1 + row.share or (row.state == "cheapest" and 0.5 or 0) end
local function read_sort_left(row) return row.auction.timeLeftSeconds or 0 end

local function render_mine()
    addon.update_mine_page(mine_page, mine_page.full_width)
end

local function read_state_room(sheet)
    local texts = VGA.TEXTS
    return math.max(VGA.Chip.read_widest(), VGA.ItemTable.read_text_width(sheet, texts.sold_mailbox), VGA.ItemTable.read_text_width(sheet, string.format(texts.undercut_by, 100)) + VGA.Scale.read_size(0))
end

local function read_left_room(sheet)
    return VGA.ItemTable.read_text_width(sheet, string.format(VGA.TEXTS.hours_count, 48))
end

local function read_action_room()
    local texts, probe, widest = VGA.TEXTS, mine_page.probe_button, 0
    for _, word in ipairs({ texts.repost, texts.withdraw, texts.withdraw_sure }) do
        probe.text:SetText(word)
        VGA.Button.update(probe)
        widest = math.max(widest, probe:GetWidth())
    end
    return widest
end

local function read_auctions_plan(texts)
    local columns = {
        { key = "item", word = texts.item, sort = read_sort_name, inset = "icon" },
        { key = "quantity", word = texts.quantity, sort = read_sort_quantity, least = "99999" },
        { key = "price_each", word = texts.price_each, sort = read_sort_each, least = "money_small", x = "right" },
        { key = "state", word = texts.state, sort = read_sort_state, least = read_state_room },
        { key = "time_left_short", word = texts.time_left_short, sort = read_sort_left, least = read_left_room },
        { key = "action", least = read_action_room },
    }
    return { columns = columns, create_row = create_mine_row, update_row = update_mine_row, empty = texts.mine_empty, on_sort = render_mine }
end

local function read_strip_plan(texts)
    return { figures = { { word = texts.active, kind = "text", font = "title" }, { word = texts.undercut, kind = "text", font = "title", colour = RED }, { word = texts.value_active, kind = "money" }, { word = texts.sold_waiting, kind = "money" } } }
end

function addon.create_mine_page(page)
    local texts = VGA.TEXTS
    mine_page = page
    page.ledger = VGA.LedgerPage.create(page, { strip = read_strip_plan(texts), table = read_auctions_plan(texts), note = texts.mine_note })
    page.probe_button = VGA.Button.create(page, { words = texts.repost, kind = "metal", on_click = render_mine })
    page.probe_button:Hide()
    page.fresh = addon.create_fresh_line(page)
    page.list = page.ledger.table.list
    page.lines = page.list.rows
end

local function update_sums(page, rows)
    local active, undercut, value, waiting = 0, 0, 0, 0
    for _, row in ipairs(rows) do
        if row.state ~= "sold" then active, value = active + 1, value + row.each * (row.auction.quantity or 1) end
        if row.state == "sold" then waiting = waiting + math.floor((row.auction.buyoutAmount or 0) * (1 - CUT)) end
        if row.state == "undercut" then undercut = undercut + 1 end
    end
    local figures = page.ledger.strip.figures
    figures[1].value:SetText(active)
    figures[2].value:SetText(undercut)
    VGA.Money.update(figures[3].value, { copper = value or 0 })
    VGA.Money.update(figures[4].value, { copper = waiting })
end

function addon.update_mine_page(page, width)
    page.full_width = width
    local rows = read_rows()
    update_sums(page, rows)
    addon.update_fresh_line(page.fresh, width)
    VGA.LedgerPage.update(page.ledger, { items = rows, width = width, room = page:GetHeight(), between = { page.fresh } })
end

function addon.write_mine_query()
    local house = C_AuctionHouse
    if not house.QueryOwnedAuctions then return end
    local price = Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0
    addon.write_auction_query(function() house.QueryOwnedAuctions({ { sortOrder = price, reverseSort = false } }) end)
end

local function update_undercut_count()
    local undercut = 0
    for _, row in ipairs(read_rows()) do
        if row.state == "undercut" then undercut = undercut + 1 end
    end
    if addon.update_own_count then addon.update_own_count(undercut) end
end

function addon.update_mine_shown()
    update_undercut_count()
    if mine_page and mine_page:IsVisible() then addon.update_mine_page(mine_page, mine_page.full_width) end
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "OWNED_AUCTIONS_UPDATED", "AUCTION_CANCELED" }) do pcall(events.RegisterEvent, events, name) end
events:SetScript("OnEvent", function(_, event)
    if event == "OWNED_AUCTIONS_UPDATED" then VGA.Safely.update("auctions own count", update_undercut_count) end
    if not (mine_page and mine_page:IsVisible()) then return end
    if event == "AUCTION_CANCELED" then return VGA.Safely.update("auctions own query", addon.write_mine_query) end
    VGA.Safely.update("auctions own", addon.update_mine_page, mine_page, mine_page.full_width)
end)
