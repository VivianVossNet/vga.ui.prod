-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's merchant window, as the accepted draft draws it (manual/view/vga-npc-windows.html, K0830, K0831): LibVGA's window with pages - Kaufen, Verkaufen, Rückkauf in the menu bar with the accepted flat icons -, each page LibVGA's list page (VGA.ListPage.create, K0871), its heads sorting by name, stock or amount, and price (K0909) with its tools made and laid here - LibVGA's search bar above Kaufen (VGA.SearchBar.create, K0873), »Plunder verkaufen« above Verkaufen, none above Rückkauf -, every ware, every item of the bags with a price and every item sold back as LibVGA's item row, its tooltip only over picture and name (K0786), its price in our coins in the figure face; a click buys one, a shift-click asks the amount in vga.ui's own dialog (K0757); a click on an item of the bags sells it - an item fixed at the end of the bags shows there the bags' two blue corners, so it is not sold by mistake (item.pinned, K0901) -, »Plunder verkaufen« sells every poor item; a click on an item sold buys it back. The foot carries »Alles reparieren« with its cost where the merchant repairs - repair has no page of its own (K0830) - and the player's gold. The game's merchant window is veiled, never hidden, so the visit stays open as the game keeps it (VGA.GameVeil.update); closing ours ends the visit (K0832). At every opening it keeps for the account whether this merchant repairs, by the figure's number, so the talk can say so before the window opens (VGA.Account's store repairers, K0848). A ware sold in a bundle shows no figure on its picture and no »je Kauf … Stück« beneath it, since a click buys one piece (K0941, K0942); its second line is its kind, as every ware's. Its price is that one piece's, the bundle's price parted by its count (as the game's own merchant shows it), rounded up to a whole copper, and the price column sorts by it; only Shift's split dialog, which buys whole bundles, keeps the bundle's price - the owner on 6 December 2026: »wir müssen entweder 1 anzeigen (acuh im preis entsprechend) oder eben 5stk verkaufen«, and chose one piece (K0942); not yet seen in the game. The sell page lists the newest item first, by how long it has been carried (addon.read_held_since), the one carried longest last, and the bags' fixed items after all the others, whatever column it is sorted by (K0943).

-- {K1195} {K1163} {K1154} {K1146} {K1138} {K1136} {K0943} {K0942} {K0941} {K0911} {K0909} {K0901} {K0873} {K0860} {K0871} {K0848} {K0839} {K0838} {K0836} {K0832} {K0830} {K0831} {K0757} {K0786}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local WIDTH, HEIGHT = 640, 470
local HEADS = { buy = { "head_ware", "head_stock", "price" }, sell = { "head_from_bags", "head_amount", "head_sale" }, buyback = { "head_sold_last", "head_amount", "price" } }
local POOR = 0
local TOOLS_GAP = 8
local SEARCH_SHARE = 0.6
local window
local read_stock

local function read_texts()
    return VGA.TEXTS
end

local function read_ware(index)
    local found = C_MerchantFrame and C_MerchantFrame.GetItemInfo and C_MerchantFrame.GetItemInfo(index)
    if type(found) == "table" then return found end
    if not GetMerchantItemInfo then return nil end
    local name, texture, price, stack, available, usable = GetMerchantItemInfo(index)
    return name and { name = name, texture = texture, price = price, stackCount = stack, numAvailable = available, isUsable = usable }
end

local function read_kind(link)
    local kind = link and select(7, C_Item.GetItemInfo(link))
    return type(kind) == "string" and kind or nil
end

local function read_ware_line(link)
    return read_kind(link) or ""
end

local function read_link_quality(link)
    return link and select(3, C_Item.GetItemInfo(link)) or 1
end

local function read_wares(tools)
    local wares, wanted = {}, (tools.input:GetText() or ""):lower()
    for index = 1, (GetMerchantNumItems and GetMerchantNumItems() or 0) do
        local ware = read_ware(index)
        local fits = ware and (wanted == "" or ware.name:lower():find(wanted, 1, true)) and (tools.choice.chosen ~= 2 or ware.isUsable ~= false)
        if fits then
            local link = GetMerchantItemLink and GetMerchantItemLink(index)
            wares[#wares + 1] = { index = index, name = ware.name, icon = ware.texture, price = ware.price, each = math.ceil((ware.price or 0) / math.max(1, ware.stackCount or 1)), bundle = ware.stackCount or 1, stock = ware.numAvailable, quality = read_link_quality(link), link = link, sub = read_ware_line(link) }
        end
    end
    return wares
end

local function read_sale_before(one, other)
    if (one.pinned == true) ~= (other.pinned == true) then return other.pinned == true end
    if one.held ~= other.held then return one.held > other.held end
    if one.bag ~= other.bag then return one.bag < other.bag end
    return one.slot < other.slot
end

local function read_bag_sales()
    local sales = {}
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local found = C_Container.GetContainerItemInfo(bag, slot)
            local price = found and found.hyperlink and select(11, C_Item.GetItemInfo(found.hyperlink))
            if price and price > 0 and not found.hasNoValue then sales[#sales + 1] = { bag = bag, slot = slot, held = addon.read_held_since(found.hyperlink), name = C_Item.GetItemInfo(found.hyperlink) or "", icon = found.iconFileID, price = price * found.stackCount, count = found.stackCount, quality = found.quality, link = found.hyperlink, sub = read_kind(found.hyperlink) or "", pinned = addon.check_bag_pinned(found) } end
        end
    end
    table.sort(sales, read_sale_before)
    return sales
end

local function read_buybacks()
    local backs = {}
    for index = 1, (GetNumBuybackItems and GetNumBuybackItems() or 0) do
        local name, icon, price, count = GetBuybackItemInfo(index)
        if name then backs[#backs + 1] = { index = index, name = name, icon = icon, price = price, count = count, link = GetBuybackItemLink and GetBuybackItemLink(index), sub = VGA.TEXTS.buy_it_back } end
    end
    return backs
end

local function render_bought_amount(owner, amount)
    if BuyMerchantItem then BuyMerchantItem(owner:GetID(), amount) end
end

local function render_row_clicked(row)
    local item = row.item
    if not item then return end
    if item.bag then return C_Container.UseContainerItem(item.bag, item.slot) end
    if row.page_key == "buyback" then return BuybackItem(item.index) end
    if IsShiftKeyDown and IsShiftKeyDown() and StackSplitFrame and StackSplitFrame.OpenStackSplitFrame then
        row.price = item.price
        return StackSplitFrame:OpenStackSplitFrame(GetMerchantItemMaxStack and GetMerchantItemMaxStack(item.index) or 20, row, "BOTTOMLEFT", "TOPLEFT", item.bundle)
    end
    BuyMerchantItem(item.index, 1)
end

local function update_row_tip(row, tip)
    local item = row.item
    if not item then return false end
    if item.bag then tip:SetBagItem(item.bag, item.slot)
    elseif row.page_key == "buyback" then tip:SetBuybackItem(item.index)
    else tip:SetMerchantItem(item.index) end
    return true
end

local function create_row_for(page_key)
    return function(parent)
        local row = VGA.ItemRow.create(parent, { choosable = true, cell = true, on_click = render_row_clicked, tip = update_row_tip })
        row.page_key = page_key
        row.stock = VGA.Text.create(row, { kind = "figures_small", colour = colours.ink })
        row.money = VGA.Money.create(row, { colour = colours.ink, kind = "small" })
        row.SplitStack = render_bought_amount
        return row
    end
end

local function read_name_sort(item)
    return (item.name or ""):lower()
end

local function read_amount_sort(item)
    if item.stock then return item.stock < 0 and math.huge or item.stock end
    return item.count or 0
end

local function read_price_sort(item)
    return item.each or item.price or 0
end

local function update_row(row, item)
    local sheet = row:GetParent():GetParent():GetParent()
    local columns = sheet.columns
    row.item = item
    row:SetID(item.index or 0)
    VGA.ItemRow.update(row, { item = { icon = item.icon, id = item.link, name = item.name, quality = item.quality, sub = item.sub, count = item.count, pinned = item.pinned }, left = sheet.pad, right = sheet.pad + columns.rights[1] })
    VGA.ItemRow.update(row, { chosen = false })
    row.stock:SetText(read_stock(item))
    VGA.Money.update(row.money, { copper = item.each or item.price or 0 })
    VGA.Grid.update_columns(row, columns, sheet.pad, { { row.stock, 2, "right" }, { row.money, 3, "right" } })
end

function read_stock(item)
    if item.stock then return item.stock < 0 and "∞" or tostring(item.stock) end
    return tostring(item.count or 1)
end

local function render_junk_sold()
    for _, sale in ipairs(read_bag_sales()) do
        if sale.quality == POOR then C_Container.UseContainerItem(sale.bag, sale.slot) end
    end
end

local function render_page_changed()
    if window and window:IsShown() then addon.update_merchant() end
end

local function create_buy_tools(parent)
    local texts = read_texts()
    return VGA.SearchBar.create(parent, { hint = texts.wares_search, labels = { texts.all_kinds, texts.usable }, on_search = render_page_changed, on_choose = render_page_changed, gap = TOOLS_GAP, share = SEARCH_SHARE, y = "top" })
end

local function update_buy_tools(listing, width)
    VGA.SearchBar.update(listing.tools, { width = width })
    return { listing.tools }
end

local function create_sell_tools(parent)
    return { junk = VGA.Button.create(parent, { words = read_texts().sell_junk, kind = "gold", on_click = render_junk_sold }) }
end

local function update_sell_tools(listing)
    VGA.Button.update(listing.tools.junk)
    return { listing.table.empty, listing.tools.junk }
end

local TOOLS = { buy = { create_buy_tools, update_buy_tools }, sell = { create_sell_tools, update_sell_tools } }

local function read_pinned(item)
    return item.pinned == true
end

local function create_page(page, key)
    local texts = read_texts()
    page.key = key
    local words = HEADS[key]
    local columns = { { key = words[1] .. "_" .. key, word = texts[words[1]], sort = read_name_sort }, { key = words[2] .. "_" .. key, word = texts[words[2]], least = 56, x = "right", sort = read_amount_sort }, { key = words[3] .. "_" .. key, word = texts[words[3]], least = "money", x = "right", sort = read_price_sort } }
    local sheet = { columns = columns, create_row = create_row_for(key), update_row = update_row, empty = key == "buyback" and texts.nothing_sold or "", read_last = key == "sell" and read_pinned or nil }
    local grid, made = { columns = { "rest" }, row_gap = 16, y = "top" }, TOOLS[key]
    local tools = made and { grid = { columns = { "rest", "auto" }, gap = TOOLS_GAP, y = "top" }, create = made[1], update = made[2] }
    page.listing = VGA.ListPage.create(page, { table = sheet, grid = grid, leave = made and { 22, 16 }, tools = tools })
end

local function read_page_items(page)
    if page.key == "buy" then return read_wares(page.listing.tools) end
    if page.key == "sell" then return read_bag_sales() end
    return read_buybacks()
end

local function update_foot()
    local texts, cost, can = read_texts(), 0, CanMerchantRepair and CanMerchantRepair()
    if can and GetRepairAllCost then cost = GetRepairAllCost() or 0 end
    local repair = window.foot.buttons[1]
    VGA.Button.update(repair, { words = cost > 0 and texts.repair_all or texts.repair_none, enabled = (can and cost > 0) or false })
    VGA.Window.update(window, { note = texts.repair_note, money = cost, status_note = texts.gold_label, status_money = GetMoney() })
end

function addon.update_merchant()
    if not (window and window:IsShown()) then return end
    local height = VGA.Scale.read_draft_size(HEIGHT)
    VGA.PagedWindow.update(window, { width = VGA.Scale.read_draft_size(WIDTH), height = height })
    local band = VGA.PagedWindow.read_band(window)
    update_foot()
    local page = window.pages[VGA.PagedWindow.read_page(window)]
    VGA.ListPage.update(page.listing, { items = read_page_items(page), width = window.page_width, room = height - VGA.Window.read_frame_height(window) - band })
end

local function render_repair()
    local cost = GetRepairAllCost and GetRepairAllCost() or 0
    if RepairAllItems then RepairAllItems() end
    if addon.render_repaired then addon.render_repaired(cost) end
    addon.update_merchant()
end

local function render_closed()
    VGA.GameVeil.update_ended(MerchantFrame, { close = CloseMerchant })
end

local function render_window_closed()
    VGA.Safely.update("merchant closed", render_closed)
end

local function create_page_maker(key)
    return function(page) create_page(page, key) end
end

local function read_plan(texts)
    local entries = { { key = "buy", title = texts.buy, icon = "TabBuy" }, { key = "sell", title = texts.sell, icon = "TabSell" }, { key = "buyback", title = texts.buyback, icon = "TabBuyback" } }
    local pages = {}
    for index, entry in ipairs(entries) do pages[index] = { key = entry.key, title = entry.title, build = create_page_maker(entry.key) } end
    return { name = "VGAMerchantWindow", title = texts.merchant, groups = { { title = texts.merchant, entries = entries } }, pages = pages, note = texts.repair_note, money = true, status = true, buttons = { { words = texts.repair_all, kind = "plain", on_click = render_repair } }, on_page = addon.update_merchant }
end

local function create_window()
    window = VGA.PagedWindow.create(read_plan(read_texts()))
    VGA.Window.update(window, { on_close = render_window_closed })
end

local function write_repairer()
    local id = VGA.Figure.read_id()
    if not id then return end
    VGA.Account.write_store("repairers", id, (CanMerchantRepair and CanMerchantRepair()) and true or false)
end

local function update_opened()
    write_repairer()
    if not window then create_window() end
    VGA.GameVeil.update(MerchantFrame, { veiled = true })
    VGA.Window.update(window, { title = VGA.Figure.read_title(read_texts().merchant) })
    VGA.PagedWindow.update(window, { chosen = "buy" })
    VGA.Window.update(window, { placed = true })
    window:Show()
    VGA.PagedWindow.update(window, { page = "buy" })
    addon.update_merchant()
end

local function update_closed()
    if window and window:IsShown() then window:Hide() end
end

local HEARD = { MERCHANT_SHOW = update_opened, MERCHANT_CLOSED = update_closed, MERCHANT_UPDATE = addon.update_merchant, BAG_UPDATE_DELAYED = addon.update_merchant, PLAYER_MONEY = addon.update_merchant, UPDATE_INVENTORY_DURABILITY = addon.update_merchant }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "MERCHANT_SHOW", "MERCHANT_CLOSED", "MERCHANT_UPDATE", "BAG_UPDATE_DELAYED", "PLAYER_MONEY", "UPDATE_INVENTORY_DURABILITY" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("merchant " .. event, HEARD[event]) end)
