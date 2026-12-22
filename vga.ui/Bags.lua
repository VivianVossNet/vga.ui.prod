-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's bags as the accepted drafts draw them (manual/view/vga-reference.html §3, vga-windows.html A, vga-rewards.html): a dialog of the template, always framed, the backpack and its bags as one grid of ten columns in the game's order, no sorted sections; beneath it every special bag - a profession's bag in one of the four places, the reagent bag in its own - as an area set apart, its name in small capitals above it, a quiver or an ammunition pouch always last; at its head a search field, »Taschen durchsuchen«, and the segmented filters - Alle as a word, then as icons with their word as tooltip: Ausrüstung a breastplate, Verbrauch a bottle, Handwerk a hammer, Quest a question mark, Plunder - the poor, grey items - a teddy -, what does not match darkened whole in its place - icon and edges together, through the frame's own alpha, since the game's item button narrows SetAlpha to its icon and border - so nothing moves; each slot in the template's inset metal, our edge laid over the game's slot, three pixels wide with gently rounded corners - an item's quality from uncommon up in its colour, a new one too, a quest item in gold, an empty slot in the metal's grey -, a quest item with a small gold question mark in its lower left corner, a little in from the icon's edge - an item that starts a quest not yet taken instead with an exclamation mark, in LibVGA's orange so it is seen at once (LibVGA's sign »offer« in orange, Media/Sign/OfferOrange.tga, K0857, made from the gold one by tools/questmark/questmark.py, K0851; K0846 misread the owner and is undone), in the middle of its slot, two thirds as high, vaulted like the leader's crown, a thin black rim and a soft shadow below to the right (Media/Sign/OfferGold.tga, manual/view/vga-queststart.html, K0761) -, a kept corner for our rarity's gem once vga.data brings it; an item new for five minutes - stamped when the game first calls it new, kept over a reload - brighter, without a glow behind it, its edge its quality's, every three seconds a shimmer running once round its rim that ends in a star flashing at its corner, until its five minutes are over; at the foot, in the status line LibVGA's dialog owns, the slots in use of all and the money with the accepted coins (K0784). The game's own bags open and close as ever - B, the bag bar, a merchant, the mailbox -, kept under a hidden parent before they show, so they never appear and never clear their new items, while ours follow them and sound as they did; the bank stays the game's. At the filters' right end a button with the sorting arrows opens the settings on the tab »Taschen«, where the order is chosen (Bagsettings.lua); their size, place and pin are Bagplace.lua's. Using, dragging, selling and the tooltip are the game's own item buttons'. Right of the sorting button the button »Aufräumen« pushes every item together from the top left (vga.ui/Bagtidy.lua, K0644). Alt and a right click on an item pins it to the end of the bags or loosens it again - the hearthstone and the tools always stand there, each fixed item carrying two small blue rounded corners, at its upper right and its lower left (addon.write_bag_pin, manual/view/vga-bags-pin.html, K0898, K0899). An item that would be an upgrade carries a small green arrow pointing up in its upper right corner, vaulted like the crown, a thin black rim and a soft shadow (Media/UpgradeArrow.tga, K0762; before a green dot, vga.ui/Rating.lua, K0723). A quest item whose quests are all handed in shows a red »X« where its gold question mark stands, told by addon.check_item_spent, the bags laid anew when a quest is handed in (QUEST_TURNED_IN, K1590).

-- {K1590} {K1198} {K1163} {K1159} {K1154} {K1142} {K1136} {K0899} {K0898} {K0857} {K0851} {K0846} {K0802} {K0793} {K0789} {K0784} {K0783} {K0777} {K0762} {K0761} {K0258} {K0259} {K0303} {K0403} {K0405} {K0406} {K0407} {K0409} {K0410} {K0411} {K0412} {K0413} {K0414} {K0644} {K0723}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local COLUMNS = 10
local SLOT = 38
local GAP = 4
local PAD = 12
local FRESH_SECONDS = 300
local FILTERS = { false, { [2] = true, [4] = true }, { [0] = true }, { [3] = true, [5] = true, [7] = true, [9] = true }, { [12] = true } }
local QUEST_FILTER = 5
local SECTION_TOP = 8
local AMMO_FAMILIES = 3
local SECTION_GAP = 6
local JUNK_FILTER = 6
local bags
local hidden = CreateFrame("Frame")
hidden:Hide()
local watched = {}

local read_draft = VGA.Scale.read_draft_size

local function read_last_bag()
    return Constants and Constants.InventoryConstants and Constants.InventoryConstants.NumBagSlots or NUM_BAG_SLOTS or 4
end

local function read_final_bag()
    local reagent = Constants and Constants.InventoryConstants and Constants.InventoryConstants.NumReagentBagSlots or 0
    return read_last_bag() + reagent
end

local function read_bag_slots()
    local used, total = 0, 0
    for bag = 0, read_final_bag() do
        local size = C_Container.GetContainerNumSlots(bag) or 0
        total = total + size
        for slot = 1, size do
            if C_Container.GetContainerItemInfo(bag, slot) then used = used + 1 end
        end
    end
    return used, total
end

local function read_category(item)
    local _, _, _, _, _, class = C_Item.GetItemInfoInstant(item.itemID)
    return class
end

local function check_match(bag, slot, item)
    local filter, wanted = bags.filter.chosen, bags.wanted
    if filter == 1 and wanted == "" then return true end
    if not item then return false end
    if filter == QUEST_FILTER and not VGA.ContainerSlot.check_quest(bag, slot, item) then return false end
    if filter == JUNK_FILTER and item.quality ~= 0 then return false end
    if filter > 1 and filter < QUEST_FILTER and not FILTERS[filter][read_category(item) or -1] then return false end
    local name = item.itemName or C_Item.GetItemNameByID(item.itemID) or ""
    return wanted == "" or string.find(name:lower(), wanted, 1, true) ~= nil
end

local function check_fresh(bag, slot, item)
    local key, now = bag .. ":" .. slot, time()
    if not item then
        VGA.Settings.write_store("bag_fresh", key, nil)
        return false
    end
    local stamp = VGA.Settings.read_store("bag_fresh")[key]
    if stamp and stamp.link ~= item.hyperlink then stamp = nil end
    if not stamp and C_NewItems.IsNewItem(bag, slot) == true then stamp = { link = item.hyperlink, at = now } end
    stamp = stamp and now - stamp.at < FRESH_SECONDS and stamp or nil
    VGA.Settings.write_store("bag_fresh", key, stamp)
    return stamp ~= nil
end

local function update_slot(button, bag, slot)
    local found = C_Container.GetContainerItemInfo(bag, slot)
    local new = check_fresh(bag, slot, found)
    VGA.ContainerSlot.update(button, { bag = bag, slot = slot, new = new or false, dim = not check_match(bag, slot, found), upgrade = found ~= nil and addon.check_item_upgrade(found.hyperlink) or false, pinned = addon.check_bag_pinned(found) or false, spent = found ~= nil and VGA.ContainerSlot.check_quest(bag, slot, found) and addon.check_item_spent(found.itemID) or false, empty = false })
    button.vga_new = new
    button.vga_at = new and VGA.Settings.read_store("bag_fresh")[bag .. ":" .. slot].at or nil
    return found ~= nil
end

local function update_stale(button)
    button.vga_new = false
    VGA.Shimmer.delete(button)
end

local function update_shimmer()
    local phase, side = VGA.Shimmer.read_phase(), read_draft(SLOT)
    for _, button in ipairs(bags.slots) do
        if button.vga_new and button.vga_at and time() - button.vga_at >= FRESH_SECONDS then
            update_stale(button)
        elseif button:IsShown() and button.vga_new then
            VGA.Shimmer.update_phase(button, phase, side)
        end
    end
end

local function update_shimmer_safely()
    VGA.Safely.update("bags shimmer", update_shimmer)
end

local function check_ammo(bag)
    local _, family = C_Container.GetContainerNumFreeSlots(bag)
    return family ~= nil and bit.band(family, AMMO_FAMILIES) ~= 0
end

local function check_special(bag)
    if bag > read_last_bag() or check_ammo(bag) then return true end
    return bag > 0 and IsInventoryItemProfessionBag ~= nil and IsInventoryItemProfessionBag("player", C_Container.ContainerIDToInventoryID(bag)) == true
end

local function read_groups()
    local main, special, ammo = { 0 }, {}, {}
    for bag = 1, read_final_bag() do
        if (C_Container.GetContainerNumSlots(bag) or 0) > 0 then
            if check_ammo(bag) then
                ammo[#ammo + 1] = bag
            elseif check_special(bag) then
                special[#special + 1] = bag
            else
                main[#main + 1] = bag
            end
        end
    end
    for _, bag in ipairs(ammo) do special[#special + 1] = bag end
    return main, special
end

local function update_label(holder)
    holder.label:SetFontObject(VGA.Face.read_font("small"))
    holder.label:SetText(VGA.Text.read_capitals(C_Container.GetBagName(holder:GetID()) or ""))
    holder.label:Show()
end

local function render_pin(button, mouse)
    if mouse ~= "RightButton" or not IsAltKeyDown() then return end
    local item = C_Container.GetContainerItemInfo(button:GetParent():GetID(), button:GetID())
    if not item then return end
    addon.write_bag_pin(item.itemID)
    VGA.Module.update("bags")
end

local function create_slot(holder, slot)
    local button = VGA.ContainerSlot.create(holder, { slot = slot })
    button:HookScript("OnClick", function(self, mouse) VGA.Safely.update("bag pin", render_pin, self, mouse) end)
    return button
end

local function read_entries(group)
    local entries = {}
    for _, bag in ipairs(group) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            entries[#entries + 1] = { bag = bag, slot = slot, item = C_Container.GetContainerItemInfo(bag, slot) }
        end
    end
    return addon.update_bag_order(entries)
end

local function read_slot_rows(group, counted)
    local size, rows = read_draft(SLOT), { {} }
    for place, entry in ipairs(read_entries(group)) do
        local holder = bags.holders[entry.bag]
        holder.slots[entry.slot] = holder.slots[entry.slot] or create_slot(holder, entry.slot)
        local button = holder.slots[entry.slot]
        counted.index = counted.index + 1
        bags.slots[counted.index] = button
        button:SetSize(size, size)
        button:Show()
        if update_slot(button, entry.bag, entry.slot) then counted.used = counted.used + 1 end
        local row = math.floor((place - 1) / COLUMNS) + 1
        rows[row] = rows[row] or {}
        rows[row][(place - 1) % COLUMNS + 1] = button
    end
    return rows
end

local function create_slot_grid()
    local columns = {}
    for column = 1, COLUMNS do columns[column] = SLOT end
    return VGA.Grid.create(bags.grid, { columns = columns, gap = GAP, row = SLOT, row_gap = GAP, y = "top" })
end

local function update_hidden_slots()
    for bag, holder in pairs(bags.holders) do
        holder.label:Hide()
        for slot = (C_Container.GetContainerNumSlots(bag) or 0) + 1, #holder.slots do holder.slots[slot]:Hide() end
    end
end

local function update_grid()
    local counted = { index = 0, used = 0 }
    local main, special = read_groups()
    update_hidden_slots()
    local sections = { { bags.slot_grid, read_slot_rows(main, counted) } }
    for _, bag in ipairs(special) do
        local holder = bags.holders[bag]
        update_label(holder)
        sections[#sections + 1] = { holder.label_grid, { { holder.label } } }
        sections[#sections + 1] = { holder.slot_grid, read_slot_rows({ bag }, counted) }
    end
    for extra = counted.index + 1, #bags.slots do bags.slots[extra] = nil end
    VGA.Grid.update_sections(sections)
    return counted.index, counted.used, VGA.Grid.read_sections_height(sections)
end

local function update_lines(tools_height, grid_height)
    bags.tools_line:ClearAllPoints()
    bags.tools_line:SetPoint("TOPLEFT", bags.body, "TOPLEFT", 0, -tools_height)
    bags.tools_line:SetPoint("TOPRIGHT", bags.body, "TOPRIGHT", 0, -tools_height)
    return tools_height + 1 + grid_height
end

local function update_bags()
    if not bags or not bags:IsShown() then return end
    VGA.Window.update(bags)
    local pad, size, gap = read_draft(PAD), read_draft(SLOT), read_draft(GAP)
    local inner = COLUMNS * size + (COLUMNS - 1) * gap
    local count, used, slots_height = update_grid()
    local grid_height = slots_height + 2 * pad
    VGA.Input.update(bags.field, { width = inner })
    VGA.Choice.update(bags.filter)
    VGA.Choice.update(bags.tidy)
    VGA.Choice.update(bags.sort)
    VGA.Grid.update_sections({ { bags.field_grid, { { bags.field } } }, { bags.tool_grid, { { bags.filter, nil, bags.sort, bags.tidy } } } }, inner + 2 * pad)
    local tools_height = pad + bags.field:GetHeight() + read_draft(8) + VGA.Scale.read_size(2) + pad
    bags.grid:ClearAllPoints()
    bags.grid:SetPoint("TOPLEFT", bags.body, "TOPLEFT", pad, -(tools_height + 1 + pad))
    bags.grid:SetSize(inner, grid_height - 2 * pad)
    VGA.Window.update(bags, { note = string.format(VGA.TEXTS.slots_used, used, count), money = GetMoney() })
    local body_height = update_lines(tools_height, grid_height)
    bags:SetSize(inner + 2 * pad + 2 * VGA.Scale.read_size(-4), VGA.Window.read_frame_height(bags) + body_height)
    addon.update_bag_place(bags)
    addon.update_bag_tips()
end

local function update_bags_safely()
    VGA.Safely.update("bags", update_bags)
end

local function render_tidy()
    VGA.Choice.update(bags.tidy, { chosen = 0 })
    local main, special = read_groups()
    local groups = { main }
    for _, bag in ipairs(special) do groups[#groups + 1] = { bag } end
    addon.render_bag_tidy(groups)
end

local function render_sorting()
    VGA.Choice.update(bags.sort, { chosen = 0 })
    VGA.SettingsWindow.render({ key = "bags" })
end

local function write_filter()
    update_bags_safely()
end

local function write_wanted(field)
    bags.wanted = (field:GetText() or ""):lower():match("^%s*(.-)%s*$")
    update_bags_safely()
end

local function create_field()
    return VGA.Input.create(bags.body, { hint = VGA.TEXTS.search_bags, picture = "Search", most = 40, on_change = write_wanted })
end

local function check_ours(frame)
    local bag = frame:GetID()
    return frame == ContainerFrameCombinedBags or (bag ~= nil and bag >= 0 and bag <= read_final_bag())
end

local function check_wanted()
    for _, frame in ipairs(watched) do
        if frame:IsShown() and frame:GetParent() == hidden then return true end
    end
    return false
end

local function update_from_game()
    bags.pending = false
    local wanted = check_wanted()
    if wanted ~= bags:IsShown() then bags:SetShown(wanted) end
end

local function update_from_game_soon()
    if not bags or bags.pending then return end
    bags.pending = true
    C_Timer.After(0, update_from_game)
end

local function update_game_parent(frame)
    if frame:IsShown() then return end
    frame:SetParent(check_ours(frame) and hidden or UIParent)
end

local function update_game_frames()
    for _, frame in ipairs(watched) do update_game_parent(frame) end
end

local function update_opened()
    PlaySound(SOUNDKIT.IG_BACKPACK_OPEN)
    update_bags_safely()
end

local function update_closed()
    PlaySound(SOUNDKIT.IG_BACKPACK_CLOSE)
    if check_wanted() and CloseAllBags then CloseAllBags() end
    if C_NewItems and C_NewItems.ClearAll then C_NewItems.ClearAll() end
end

local function create_watch()
    local frames = { ContainerFrameCombinedBags }
    for index = 1, NUM_CONTAINER_FRAMES or 13 do frames[#frames + 1] = _G["ContainerFrame" .. index] end
    for _, frame in ipairs(frames) do
        if frame then
            watched[#watched + 1] = frame
            update_game_parent(frame)
            if frame.SetBagID then hooksecurefunc(frame, "SetBagID", update_game_parent) end
            hooksecurefunc(frame, "Show", update_from_game_soon)
            hooksecurefunc(frame, "Hide", update_from_game_soon)
        end
    end
    if ContainerFrame_SetFullScreenFrame then hooksecurefunc("ContainerFrame_SetFullScreenFrame", update_game_frames) end
end

local function update_on_event()
    if bags and bags:IsShown() then update_bags_safely() end
end

local function create_bags()
    local texts = VGA.TEXTS
    bags = VGA.Window.create({ name = "VGABags", title = texts.bags, band = true, money = true })
    addon.create_bag_place(bags)
    bags:Hide()
    bags.wanted = ""
    bags.slots, bags.holders = {}, {}
    bags.field = create_field()
    bags.filter = VGA.Choice.create(bags.body, { labels = {
        texts.filter_all,
        { icon = "FilterArmour", tip = texts.equipment },
        { icon = "FilterBottle", tip = texts.consumables },
        { icon = "FilterHammer", tip = texts.crafting },
        { icon = "FilterQuest", tip = texts.quest_items },
        { icon = "FilterJunk", tip = texts.junk },
    }, chosen = 1, on_choose = write_filter })
    bags.tools_line = VGA.Hairline.create(bags.body)
    bags.field_grid = VGA.Grid.create(bags.body, { columns = { "auto" }, row = 0, padding = { PAD, PAD, 0, PAD }, y = "top" })
    bags.tool_grid = VGA.Grid.create(bags.body, { columns = { "auto", "rest", "auto", "auto" }, gaps = { 0, 0, 6 }, row = 0, padding = { 8, PAD, 0, PAD }, x = { "left", "left", "left", "left" }, y = { "top", "top", "middle", "top" } })
    bags.grid = CreateFrame("Frame", nil, bags.body)
    bags.slot_grid = create_slot_grid()
    for bag = 0, read_final_bag() do
        local holder = VGA.ContainerSlot.create_holder(bags.grid, { bag = bag })
        holder.label = VGA.Text.create(holder, { kind = "small", colour = colours.quiet })
        holder.label_grid = VGA.Grid.create(bags.grid, { columns = { "auto" }, row = 0, padding = { SECTION_TOP, 0, SECTION_GAP, 0 }, y = "top" })
        holder.slot_grid = create_slot_grid()
        bags.holders[bag] = holder
    end
    bags:HookScript("OnShow", update_opened)
    bags:SetScript("OnHide", update_closed)
    bags:SetScript("OnUpdate", update_shimmer_safely)
    create_watch()
    bags.sort = VGA.Choice.create(bags.body, { labels = { { icon = "Sort", tip = texts.sort_tip } }, chosen = 0, on_choose = render_sorting })
    bags.tidy = VGA.Choice.create(bags.body, { labels = { { icon = "Tidy", tip = texts.tidy_tip } }, chosen = 0, on_choose = render_tidy })
    VGA.Module.create({ key = "bags", update = update_bags, title = texts.bags, icon = "TabBags", tab = addon.create_bags_page })
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "BAG_UPDATE_DELAYED", "ITEM_LOCK_CHANGED", "BAG_UPDATE_COOLDOWN", "BAG_NEW_ITEMS_UPDATED", "PLAYER_MONEY", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_SPECIALIZATION_CHANGED", "QUEST_TURNED_IN" }) do
    pcall(events.RegisterEvent, events, name)
end
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        VGA.Safely.update("bags login", create_bags)
    else
        update_on_event()
    end
end)
local function read_bag_slot(bag, slot)
    local holder = bags and bags.holders[bag]
    local button = holder and holder.slots[slot]
    if button and button:IsVisible() then return button end
    return nil
end

addon.read_bag_slots = read_bag_slots
addon.read_bag_slot = read_bag_slot
addon.read_final_bag = read_final_bag

