-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's bank, as the accepted draft A draws it (manual/view/vga-bank.html, K0894): LibVGA's window with pages (VGA.Window.create_paged), in its sidebar every tab of the character's bank the player has bought, under its own name, and, while another can be bought - fewer bought than the most, as Forever's own bank decides (Camelot BankFrame, FetchNumPurchasedBankTabs against FetchMaxNumBankTabs), never C_Bank.CanPurchaseBankTab, which Forever's bank does not ask (K1325) -, »Reiter kaufen«; a tab's page its slots eight to a row and six high, as the game's bank lays a tab of 48, each LibVGA's container slot - the game's own item button in a holder carrying the tab's number, so taking, dropping, moving, splitting, a right click and the tooltip are the game's own (VGA.ContainerSlot.create, K0893) -, beneath them »Reagenzien einlagern«, which deposits as the game's own button does (C_Bank.AutoDepositItemsIntoBank); the page »Reiter kaufen« names the next tab, »Reiter 2 von 9«, and the game's own words for it, its cost in our coins and the gold »Kaufen«, off while the gold does not reach; the tab's row and the strip of cost and »Kaufen« each sized before the page lays them, as a frame never sized draws nothing it holds (K1327), within the width the window with pages gives its content, the game's words breaking over up to four lines, cost and »Kaufen« in the page's lower right corner, their foot on the foot of a tab page's content (K1330), the window never lower than the page needs, so in a bank without a tab they never run over the gold beneath (K1338), and a bank without a tab as high as one with its first tab of 48 slots, measured on Forever (K0891), so the window does not grow when the first tab is bought (K1342); »Kaufen« is LibVGA's button made of the game's own template for addons (BankPanelPurchaseButtonScriptTemplate, its attribute overrideBankType the character's bank), whose click shows the game's own question to buy: Forever keeps C_Bank.PurchaseBankTab for its own code and blocks an addon's call, so the confirm dialog of K0897 is gone (K1197); a bought tab is renamed from a cog, LibVGA's head button right of its page's heading, or a right click on it in the sidebar: LibVGA's confirm dialog with one field, the game's words for the name above it, Enter or the gold »Speichern« renaming through C_Bank.UpdateBankTabSettings with its icon and deposit flags as the game holds them, as Mainline's tab settings call it - Forever's own bank offers no renaming (K1328); a character without a tab opens on »Reiter kaufen«, never on an empty tab; once bought, the window turns to the new tab and »Reiter kaufen« offers the next or goes; the player's gold in the status line. In Forever a bought tab from the second on is a bag place of the bank (C_Bank.ShouldUsePlayerBagsInBank, Forever's own bank, read): its page carries above its slots LibVGA's container slot - the game's own item button - for the bank's bag slot (Enum.BagIndex.Characterbanktab, the tab's number), which takes and gives a bag by the game's own call as Forever's bank does, beside it while no bag lies there the hint »Leg eine Tasche in das neue Fach. Ihre Plätze erscheinen dann hier.«; with a bag its page shows the bag's slots and its sidebar entry the bag's name where the player has set none - a name the player set always wins (K1380); taking out a full bag and laying a larger one on a smaller are the game's to allow or refuse, measured before anything of ours is added; the window is as high as its tallest bought tab (K1378). The bag place is shown and sized to a slot by the bank, as the game's template starts hidden, a faint bag in it while empty; the hint wraps within its column; the tab page is laid by the width the window gives its content; »Reagenzien einlagern« stands fixed in the lower right corner of every tab page, where it stands on the first tab, by a second grid as wide as the page, the pages laid again once the content height is known (K1379). A tab the game counts as bought stands in the sidebar even before it has a name or its slots, and its page fills when the game fills its container, as Forever's own bank does on BAG_UPDATE for its chosen tab (K1377). Only what Forever offers is built, as measured (K0895): the character's bank, its tabs, their buying and the deposit; Forever offers no warband bank and no moving of gold into the character's. On a client without bank tabs the one page shows the old bank and its bag places under »Taschenplätze« (K0850). The game's bank window is veiled, never hidden, so the visit stays open; closing ours ends it through the game's close (K0835, K0890). Its tabs' slots are laid by LibVGA's slot page (VGA.SlotPage.create), which the bank kept from the last visit lays too; addon.read_bank_pages names the pages there are, each with its title and container, for that keeping (K1017).

-- {K1380} {K1379} {K1378} {K1377} {K1342} {K1338} {K1330} {K1328} {K1327} {K1325} {K1198} {K1197} {K1163} {K1154} {K1146} {K1142} {K1139} {K1138} {K1136} {K1017} {K0897} {K0896} {K0895} {K0894} {K0893} {K0891} {K0890} {K0873} {K0860} {K0850} {K0838} {K0836} {K0835} {K0830} {K0831} {K0832}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local CELL = 36
local COLUMNS = 8
local GAP = 6
local ROW_GAP = 10
local BANK = -1
local BANK_BAGS = 7
local TABS = 9
local TAB_SLOTS = 48
local BUY_TEMPLATE = "BankPanelPurchaseButtonScriptTemplate"
local OFFER_ROW = 34
local OFFER_LINES = 4
local window

local function read_kind()
    return Enum and Enum.BankType and Enum.BankType.Character
end

local function check_tabbed()
    return Enum and Enum.BagIndex and Enum.BagIndex.CharacterBankTab_1 ~= nil and C_Bank ~= nil
end

local function read_tab_bag(index)
    return Enum.BagIndex["CharacterBankTab_" .. index]
end

local function check_bag_place(index)
    return index > 1 and C_Bank.ShouldUsePlayerBagsInBank and C_Bank.ShouldUsePlayerBagsInBank() and Enum.BagIndex.Characterbanktab ~= nil or false
end

local function read_bag_name(index)
    if not check_bag_place(index) then return nil end
    local bag = C_Container.GetContainerItemInfo(Enum.BagIndex.Characterbanktab, index)
    return bag and bag.itemName or nil
end

local function read_tab_data(bag)
    for _, tab in ipairs(C_Bank.FetchPurchasedBankTabData and C_Bank.FetchPurchasedBankTabData(read_kind()) or {}) do
        if tab.ID == bag then return tab end
    end
end

local function read_bought_tabs()
    local tabs = C_Bank.FetchPurchasedBankTabData and C_Bank.FetchPurchasedBankTabData(read_kind()) or {}
    local named = {}
    for index = 1, TABS do
        local bag = read_tab_bag(index)
        for _, tab in ipairs(tabs) do
            if bag and tab.ID == bag then named[index] = tab.name ~= "" and tab.name or read_bag_name(index) or string.format(VGA.TEXTS.bank_tab, index) end
        end
        named[index] = named[index] or (C_Container.GetContainerNumSlots(bag or BANK) or 0) > 0 and string.format(VGA.TEXTS.bank_tab, index) or nil
    end
    return named
end

local function read_bank_bag(index)
    local first = (Enum and Enum.BagIndex and Enum.BagIndex.BankBag_1) or ((NUM_BAG_SLOTS or 4) + 1)
    return first + index - 1
end

local function read_bag_cell(index, parent)
    window.bag_cells[index] = window.bag_cells[index] or VGA.Cell.create(parent, { kind = "slot" })
    return window.bag_cells[index]
end

local function read_slot(bag, slot, parent)
    window.holders[bag] = window.holders[bag] or VGA.ContainerSlot.create_holder(parent, { bag = bag })
    local holder = window.holders[bag]
    holder.slots[slot] = holder.slots[slot] or VGA.ContainerSlot.create(holder, { slot = slot })
    return holder.slots[slot]
end

local SLOTS = { columns = COLUMNS, cell = CELL, gap = GAP }

local function read_slots_width()
    return VGA.SlotPage.read_width(SLOTS)
end

local function update_slots(page, bag)
    local cells = {}
    for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
        local button = read_slot(bag, slot, page.slots)
        VGA.ContainerSlot.update(button, { bag = bag, slot = slot, new = false, dim = false, upgrade = false, pinned = false, empty = false })
        cells[slot] = button
    end
    VGA.SlotPage.update(page, { cells = cells })
end

local function update_bags(page)
    local bought = GetNumBankSlots and GetNumBankSlots() or 0
    local row = {}
    for index = 1, BANK_BAGS do
        local cell = read_bag_cell(index, page.bags)
        local inventory = C_Container.ContainerIDToInventoryID and C_Container.ContainerIDToInventoryID(read_bank_bag(index))
        VGA.Cell.update(cell, { size = VGA.Scale.read_draft_size(CELL), shows = { picture = inventory and GetInventoryItemTexture and GetInventoryItemTexture("player", inventory), unusable = index > bought } })
        cell:Show()
        row[index] = cell
    end
    VGA.Grid.update(page.bags_grid, { rows = { row }, width = false, start = 0 })
    local _, height = VGA.Grid.read_size(page.bags_grid)
    page.bags:SetSize(BANK_BAGS * VGA.Scale.read_draft_size(CELL + GAP) - VGA.Scale.read_draft_size(GAP), height or 0)
end

local function update_buying(page, width)
    local texts, bought, full = VGA.TEXTS, 0, false
    if GetNumBankSlots then bought, full = GetNumBankSlots() end
    local cost = not full and GetBankSlotCost and GetBankSlotCost(bought + 1) or nil
    page.next:SetText(cost and texts.next_slot or texts.no_more_slots)
    page.cost:SetShown(cost ~= nil)
    VGA.Money.update(page.cost, { copper = cost or 0 })
    VGA.Button.update(page.buy)
    VGA.Button.update(page.buy, { enabled = (cost ~= nil) or false })
    VGA.Grid.update(page.buying_grid, { rows = { { page.next, page.cost, page.buy } }, width = width or false, start = 0 })
    local _, height = VGA.Grid.read_size(page.buying_grid)
    page.buying:SetSize(width, height or 0)
end

local function update_old_page(page)
    local width = page:GetWidth()
    VGA.Safely.update("bank slots", update_slots, page, BANK)
    VGA.Safely.update("bank bags", update_bags, page)
    VGA.Safely.update("bank buying", update_buying, page, width)
    VGA.Section.update(page.places, { heading = VGA.TEXTS.bank_bags, rows = { { page.bags }, { page.buying } }, width = width })
    VGA.Grid.update(page.grid, { rows = { { page.slots }, { page.places } }, width = width or false, start = 0 })
    local _, height = VGA.Grid.read_size(page.grid)
    return height
end

local function read_bag_place(page)
    page.bag_place = page.bag_place or VGA.ContainerSlot.create(VGA.ContainerSlot.create_holder(page.bag_row, { bag = Enum.BagIndex.Characterbanktab }), { slot = page.index })
    return page.bag_place
end

local function update_bag_row(page, width)
    local placed = check_bag_place(page.index)
    page.bag_row:SetShown(placed)
    if not placed then return end
    local place, size = read_bag_place(page), VGA.Scale.read_draft_size(CELL)
    place:SetSize(size, size)
    place:Show()
    VGA.ContainerSlot.update(place, { bag = Enum.BagIndex.Characterbanktab, slot = page.index, new = false, dim = false, upgrade = false, pinned = false, empty = "TabBags" })
    local empty = (C_Container.GetContainerNumSlots(read_tab_bag(page.index)) or 0) == 0
    page.bag_hint:SetText(VGA.TEXTS.bank_bag_hint)
    page.bag_hint:SetShown(empty)
    VGA.Grid.update(page.bag_grid, { rows = { { place, page.bag_hint } }, width = width or false, start = 0 })
    local _, height = VGA.Grid.read_size(page.bag_grid)
    page.bag_row:SetSize(width, height or 0)
end

local function update_tab_page(page)
    local width = window.page_width
    VGA.Safely.update("bank slots", update_slots, page, read_tab_bag(page.index))
    VGA.Safely.update("bank bag place", update_bag_row, page, width)
    VGA.Button.update(page.deposit)
    VGA.Button.update(page.deposit, { enabled = (C_Bank.DoesBankTypeSupportAutoDeposit == nil or C_Bank.DoesBankTypeSupportAutoDeposit(read_kind())) or false })
    local rows = check_bag_place(page.index) and { { page.bag_row }, { page.slots } } or { { page.slots } }
    VGA.Grid.update(page.grid, { rows = rows, width = width or false, start = 0 })
    local _, upper = VGA.Grid.read_size(page.grid)
    local below, foot = (upper or 0) + VGA.Grid.read_length(ROW_GAP), page.deposit:GetHeight()
    VGA.Grid.update(page.foot_grid, { rows = { { page.deposit } }, width = width or false, start = math.max(below, (window.content or 0) - foot) })
    return below + foot
end

local function check_buyable(kind)
    local bought = C_Bank.FetchNumPurchasedBankTabs and C_Bank.FetchNumPurchasedBankTabs(kind) or 0
    local most = C_Bank.FetchMaxNumBankTabs and C_Bank.FetchMaxNumBankTabs(kind) or TABS
    return bought < most
end

local function read_offer()
    local kind = read_kind()
    local offer = C_Bank.FetchNextPurchasableBankTabData and C_Bank.FetchNextPurchasableBankTabData(kind) or {}
    local most = C_Bank.FetchMaxNumBankTabs and C_Bank.FetchMaxNumBankTabs(kind) or TABS
    local next_tab = (C_Bank.FetchNumPurchasedBankTabs and C_Bank.FetchNumPurchasedBankTabs(kind) or 0) + 1
    local body = offer.purchasePromptBody or ""
    return { offer = offer, meta = string.format(VGA.TEXTS.bank_tab_of, next_tab, most), words = body:match("^(.-)|n") or body, ready = offer.canAfford == true and check_buyable(kind) }
end

local function update_offer_page(page)
    local read, width, gap = read_offer(), window.page_width, VGA.Scale.read_size(0)
    VGA.ItemRow.update(page.offer, { item = { icon = VGA.MEDIA .. "TabBank", name = read.meta, sub = read.words, sub_lines = OFFER_LINES, quality = 1 }, left = 0, right = width })
    page.offer:SetSize(width, VGA.ItemRow.read_height(page.offer, VGA.Scale.read_draft_size(OFFER_ROW)))
    VGA.Money.update(page.cost, { copper = read.offer.tabCost or 0 })
    page.buy:SetAttribute("overrideBankType", read_kind())
    VGA.Button.update(page.buy)
    VGA.Button.update(page.buy, { enabled = read.ready or false })
    VGA.Grid.update(page.buying_grid, { rows = { { page.cost, page.buy } }, start = 0 })
    local wide, high = VGA.Grid.read_size(page.buying_grid)
    page.buying:SetSize(wide or 0, high or 0)
    local room = (window.content or 0) - page.offer:GetHeight() - (high or 0)
    VGA.Grid.update(page.grid, { rows = { { page.offer }, { { { page.buying, "right" } } } }, width = width or false, start = 0, row_gap = { pixels = math.max(gap, room) } })
    return page.offer:GetHeight() + gap + (high or 0)
end

local function read_buy_word()
    return BANKSLOTPURCHASE or VGA.TEXTS.bank_tab_buy
end

local function update_sidebar_old()
    for index = 1, TABS do VGA.Sidebar.update_entry(window.sidebar, "tab" .. index, { title = "", shown = false }) end
    VGA.Sidebar.update_entry(window.sidebar, "buy", { title = read_buy_word(), shown = false })
    VGA.Sidebar.update_entry(window.sidebar, "bank", { title = VGA.TEXTS.bank, shown = true })
    VGA.PagedWindow.update(window, { chosen = "bank" })
end

local function update_sidebar_tabs()
    VGA.Sidebar.update_entry(window.sidebar, "bank", { title = VGA.TEXTS.bank, shown = false })
    local named = read_bought_tabs()
    for index = 1, TABS do
        local key = "tab" .. index
        VGA.PagedWindow.update(window, { titles = { [key] = named[index] or "" } })
        VGA.Sidebar.update_entry(window.sidebar, key, { title = named[index] or "", shown = named[index] ~= nil })
    end
    local bought = C_Bank.FetchNumPurchasedBankTabs and C_Bank.FetchNumPurchasedBankTabs(read_kind()) or 0
    if VGA.PagedWindow.read_page(window) == "buy" and window.bought and bought > window.bought then VGA.PagedWindow.update(window, { chosen = "tab" .. bought }) end
    window.bought = bought
    local can = check_buyable(read_kind())
    VGA.Sidebar.update_entry(window.sidebar, "buy", { title = read_buy_word(), shown = can and true or false })
    local chosen = VGA.PagedWindow.read_page(window)
    if chosen ~= "buy" and not named[tonumber((chosen or ""):match("%d+") or 0) or 0] then VGA.PagedWindow.update(window, { chosen = named[1] and "tab1" or "buy" }) end
end

local function update_page(key)
    local page = window.pages[key]
    if key == "buy" then return update_offer_page(page) end
    if key == "bank" then return update_old_page(page) end
    return update_tab_page(page)
end

local function read_laid_keys()
    local keys = { window.tabbed and "tab1" or "bank" }
    if window.tabbed then
        for index in pairs(read_bought_tabs()) do keys[#keys + 1] = "tab" .. index end
    end
    return keys
end

local function update_pages(keys)
    local height = 0
    for _, key in ipairs(keys) do height = math.max(height, update_page(key) or 0) end
    return height
end

local function update_size()
    local keys = read_laid_keys()
    local height = update_pages(keys)
    if window.tabbed and not next(read_bought_tabs()) then height = height + VGA.SlotPage.read_height(SLOTS, TAB_SLOTS) end
    if window.tabbed and check_buyable(read_kind()) then
        keys[#keys + 1] = "buy"
        height = math.max(height, update_page("buy") or 0)
    end
    window.content = height
    update_pages(keys)
    local band = VGA.PagedWindow.read_heading_height(window) + 2 * VGA.Scale.read_size(-2)
    window:SetHeight(VGA.Window.read_frame_height(window) + band + height + VGA.Scale.read_size(0))
end

function addon.read_bank_pages()
    local found = {}
    if not check_tabbed() then return { { title = VGA.TEXTS.bank, bag = BANK } } end
    local named = read_bought_tabs()
    for index = 1, TABS do
        if named[index] then found[#found + 1] = { title = named[index], bag = read_tab_bag(index) } end
    end
    return found
end

addon.bank_slot_plan = SLOTS

function addon.update_bank()
    if not (window and window:IsShown()) then return end
    VGA.Safely.update("bank tabs", window.tabbed and update_sidebar_tabs or update_sidebar_old)
    VGA.PagedWindow.update(window, { width = VGA.PagedWindow.read_width(window, read_slots_width()) })
    VGA.Window.update(window, { status_note = VGA.TEXTS.gold_label, status_money = GetMoney and GetMoney() or 0 })
    VGA.PagedWindow.update(window, { heading_button_shown = (VGA.PagedWindow.read_page(window) or ""):match("^tab%d+$") ~= nil and window.tabbed or false })
    update_size()
    update_page(VGA.PagedWindow.read_page(window))
end

local function render_slot_bought()
    if PurchaseSlot then PurchaseSlot() end
end

local function render_deposit()
    C_Bank.AutoDepositItemsIntoBank(read_kind())
end

local function read_columns(count)
    local columns = {}
    for index = 1, count do columns[index] = CELL end
    return columns
end

local function create_slots(page)
    VGA.SlotPage.create(page, SLOTS)
    page.grid = VGA.Grid.create(page, { columns = { "auto" }, row = 0, row_gap = ROW_GAP, y = "top", x = "right" })
end

local function create_old_page(page)
    local texts = VGA.TEXTS
    create_slots(page)
    page.places = VGA.Section.create(page, { kind = "caption", gap = 10 })
    page.bags = CreateFrame("Frame", nil, page.places)
    page.bags_grid = VGA.Grid.create(page.bags, { columns = read_columns(BANK_BAGS), gap = GAP, row = CELL, y = "top" })
    page.buying = CreateFrame("Frame", nil, page.places)
    page.next = VGA.Text.create(page.buying, { kind = "small", colour = colours.quiet })
    page.cost = VGA.Money.create(page.buying, { colour = colours.ink, kind = "small" })
    page.buy = VGA.Button.create(page.buying, { words = texts.buy_slot, kind = "gold", on_click = render_slot_bought })
    page.buying_grid = VGA.Grid.create(page.buying, { columns = { "rest", "auto", "auto" }, gap = GAP, row = 0 })
end

local function create_tab_page_maker(index)
    return function(page)
        page.index = index
        create_slots(page)
        page.deposit = VGA.Button.create(page, { words = VGA.TEXTS.bank_deposit, kind = "plain", on_click = render_deposit })
        page.foot_grid = VGA.Grid.create(page, { columns = { "rest" }, row = 0, y = "top", x = "right" })
        page.bag_row = CreateFrame("Frame", nil, page)
        page.bag_grid = VGA.Grid.create(page.bag_row, { columns = { CELL, "rest" }, gap = 12, row = CELL, y = "middle", fill = { [2] = true } })
        page.bag_hint = VGA.Text.create(page.bag_row, { kind = "small", colour = colours.quiet })
        page.bag_hint:SetJustifyH("LEFT")
        page.bag_hint:SetWordWrap(true)
        page.bag_row:Hide()
    end
end

local function create_offer_page(page)
    page.offer = VGA.ItemRow.create(page, {})
    page.buying = CreateFrame("Frame", nil, page)
    page.cost = VGA.Money.create(page.buying, { colour = colours.ink })
    page.buy = VGA.Button.create(page.buying, { words = VGA.TEXTS.buy, kind = "gold", template = BUY_TEMPLATE })
    page.buying_grid = VGA.Grid.create(page.buying, { columns = { "auto", "auto" }, gap = GAP, row = 0 })
    page.grid = VGA.Grid.create(page, { columns = { "rest" }, row = 0, row_gap = 14, y = "top" })
end

local function read_plan(texts)
    local entries, pages = { { key = "bank", title = texts.bank, icon = "TabBank" } }, { { key = "bank", title = texts.bank, build = create_old_page } }
    for index = 1, TABS do
        local title = string.format(texts.bank_tab, index)
        entries[#entries + 1] = { key = "tab" .. index, title = title, icon = "TabBank" }
        pages[#pages + 1] = { key = "tab" .. index, title = title, build = create_tab_page_maker(index) }
    end
    entries[#entries + 1] = { key = "buy", title = read_buy_word(), icon = "TabBuy" }
    pages[#pages + 1] = { key = "buy", title = read_buy_word(), build = create_offer_page }
    return entries, pages
end

local function render_closed()
    VGA.GameVeil.update_ended(BankFrame, { close = C_Bank and C_Bank.CloseBankFrame or CloseBankFrame })
end

local function render_rename(_, key)
    local index = tonumber((key or ""):match("^tab(%d+)$") or "")
    local bag = index and read_tab_bag(index)
    local tab = bag and read_tab_data(bag)
    if not tab then return end
    local function write_name(words)
        if words and words ~= "" then C_Bank.UpdateBankTabSettings(read_kind(), bag, words, tab.icon, tab.depositFlags) end
    end
    VGA.Confirm.render({ title = VGA.TEXTS.bank_tab_rename, question = CHARACTER_BANK_TAB_NAME_PROMPT or VGA.TEXTS.bank_tab_name, input = { words = tab.name or "" }, word = VGA.TEXTS.save, on_confirm = write_name })
end

local function render_window_closed()
    VGA.Safely.update("bank closed", render_closed)
end

local function render_page_chosen()
    addon.update_bank()
end

local function create_window()
    local texts = VGA.TEXTS
    local entries, pages = read_plan(texts)
    window = VGA.PagedWindow.create({ name = "VGABankWindow", title = texts.bank, groups = { { title = texts.bank, entries = entries } }, pages = pages, status = true, on_page = render_page_chosen, on_menu = render_rename, heading_button = { picture = "MenuCog", words = texts.bank_tab_rename, on_click = render_rename } })
    window.bag_cells, window.holders = {}, {}
    VGA.Window.update(window, { on_close = render_window_closed })
end

local function update_opened()
    if not window then create_window() end
    VGA.GameVeil.update(BankFrame, { veiled = true })
    window.tabbed = check_tabbed()
    VGA.PagedWindow.update(window, { chosen = window.tabbed and "tab1" or "bank" })
    VGA.Window.update(window, { placed = true })
    window:Show()
    addon.update_bank()
    VGA.PagedWindow.update(window, { page = VGA.PagedWindow.read_page(window) })
end

local function update_closed()
    if window and window:IsShown() then window:Hide() end
end

local function update_bag_filled(bag)
    if not (window and window.tabbed) then return end
    for index = 1, TABS do
        if read_tab_bag(index) == bag then return addon.update_bank() end
    end
end

local HEARD = { BAG_UPDATE = update_bag_filled, BAG_CONTAINER_UPDATE = addon.update_bank, BANKFRAME_OPENED = update_opened, BANKFRAME_CLOSED = update_closed, PLAYERBANKSLOTS_CHANGED = addon.update_bank, PLAYERBANKBAGSLOTS_CHANGED = addon.update_bank, BAG_UPDATE_DELAYED = addon.update_bank, PLAYER_MONEY = addon.update_bank, BANK_TABS_CHANGED = addon.update_bank, BANK_TAB_SETTINGS_UPDATED = addon.update_bank }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "BAG_UPDATE", "BAG_CONTAINER_UPDATE", "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED", "PLAYERBANKBAGSLOTS_CHANGED", "BAG_UPDATE_DELAYED", "PLAYER_MONEY", "BANK_TABS_CHANGED", "BANK_TAB_SETTINGS_UPDATED" })
events:SetScript("OnEvent", function(_, event, first) VGA.Safely.update("bank " .. event, HEARD[event], first) end)
