-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the bank as last seen, as the accepted draft draws it (manual/view/vga-bank-view.html, A, K1017): at every visit to a bank and every change while there, the contents of each page vga.ui's bank shows (addon.read_bank_pages) are kept for the character (the settings' store bank_kept, the character's state, K1195) - for each slot the item's link, picture, count and quality - with the time; a key in the stance keys' look - LibVGA's cell, the game's bank picture - made here for the work bar above the bars' widget, which places it (addon.create_bank_key, vga.ui/Workbar.lua, K1019, K1020), opens the kept bank in LibVGA's window with pages: in its sidebar each kept page under its name, on each LibVGA's slot page (VGA.SlotPage.create) of LibVGA's item cells, eight to a row as at the bank, each with its count and, under the mouse, the game's tooltip of its link, nothing to take or deposit; beneath the slots »Stand: … · zuletzt bei der Bank« with day and time; the player's gold in the status line. Before any visit the key is greyed, opens nothing, and its tooltip says to visit a bank once; after one its tooltip names when the bank was seen. The bank is read again a second after it opens, since the game may not have laid an empty bank's slots when it says the bank opened and an empty bank sends nothing after; a reading with no slot at all is never kept over the last, and a kept bank without a page counts as none, so the key never opens an empty window (K1323).

-- {K1323} {K1195} {K1142} {K1138} {K1136} {K1019} {K1017}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
VGA.Settings.create({ key = "bank_kept", state = true })
local PAGES = 9
local READ_AGAIN = 1
local PICTURES = { "Interface\\Icons\\Achievement_GuildPerk_MobileBanking", "Interface\\Icons\\INV_Misc_Bag_10" }
local window
local button
local at_bank

local function read_kept()
    local kept = VGA.Settings.check_store("bank_kept") and VGA.Settings.read_store("bank_kept") or nil
    return kept and kept.pages and kept.pages[1] and kept or nil
end

local function read_item(bag, slot)
    local found = C_Container.GetContainerItemInfo(bag, slot)
    if not found then return false end
    return { link = found.hyperlink, icon = found.iconFileID, count = found.stackCount, quality = found.quality }
end

local function read_page(entry)
    local size, items = C_Container.GetContainerNumSlots(entry.bag) or 0, {}
    for slot = 1, size do items[slot] = read_item(entry.bag, slot) end
    return { title = entry.title, size = size, items = items }
end

local function write_kept()
    if not (at_bank and addon.read_bank_pages) then return end
    local pages, laid = {}, false
    for _, entry in ipairs(addon.read_bank_pages()) do
        pages[#pages + 1] = read_page(entry)
        laid = laid or pages[#pages].size > 0
    end
    if not laid then return end
    VGA.Settings.write_store("bank_kept", "at", time())
    VGA.Settings.write_store("bank_kept", "pages", pages)
    addon.update_bank_kept_button()
end

local function read_stamp(kept)
    return date("%d.%m. %H:%M", kept.at)
end

local function read_cell(page, slot)
    page.kept_cells[slot] = page.kept_cells[slot] or VGA.Cell.create(page.slots, { kind = "slot", item = true })
    return page.kept_cells[slot]
end

local function update_kept_page(page, kept_page, kept)
    local cells = {}
    for slot = 1, kept_page.size do
        local cell, item = read_cell(page, slot), kept_page.items[slot]
        VGA.Cell.update(cell, { size = VGA.Scale.read_draft_size(addon.bank_slot_plan.cell), shows = item and { picture = item.icon, count = item.count, quality = item.quality, link = item.link } or {} })
        cells[slot] = cell
    end
    for slot = kept_page.size + 1, #page.kept_cells do page.kept_cells[slot]:Hide() end
    VGA.SlotPage.update(page, { cells = cells })
    page.stamp:SetFontObject(VGA.Face.read_font("small"))
    page.stamp:SetText(string.format(VGA.TEXTS.bank_kept_at, read_stamp(kept)))
    VGA.Grid.update(page.grid, { rows = { { page.slots }, { page.stamp } }, width = (page:GetWidth()) or false, start = 0 })
    local _, height = VGA.Grid.read_size(page.grid)
    return height or 0
end

local function update_window()
    local kept = read_kept()
    if not (window and window:IsShown() and kept) then return end
    for index = 1, PAGES do
        local kept_page = kept.pages[index]
        VGA.Sidebar.update_entry(window.sidebar, "kept" .. index, { title = kept_page and kept_page.title or "", shown = kept_page ~= nil })
        VGA.PagedWindow.update(window, { titles = { ["kept" .. index] = kept_page and kept_page.title or "" } })
    end
    if not kept.pages[tonumber((VGA.PagedWindow.read_page(window) or ""):match("%d+") or 0) or 0] then VGA.PagedWindow.update(window, { chosen = "kept1" }) end
    VGA.PagedWindow.update(window, { width = VGA.PagedWindow.read_width(window, VGA.SlotPage.read_width(addon.bank_slot_plan)) })
    VGA.Window.update(window, { status_note = VGA.TEXTS.gold_label, status_money = GetMoney and GetMoney() or 0 })
    local chosen = VGA.PagedWindow.read_page(window)
    local index = tonumber(chosen:match("%d+"))
    local height = update_kept_page(window.pages[chosen], kept.pages[index], kept)
    local band = VGA.PagedWindow.read_heading_height(window) + 2 * VGA.Scale.read_size(-2)
    window:SetHeight(VGA.Window.read_frame_height(window) + band + height + VGA.Scale.read_size(0))
end

local function create_kept_page(page)
    page.kept_cells = {}
    VGA.SlotPage.create(page, addon.bank_slot_plan)
    page.stamp = VGA.Text.create(page, { kind = "small", colour = colours.quiet })
    page.grid = VGA.Grid.create(page, { columns = { "auto" }, row = 0, row_gap = 10, y = "top", x = "right" })
end

local function render_page_chosen()
    update_window()
end

local function create_window()
    local texts = VGA.TEXTS
    local entries, pages = {}, {}
    for index = 1, PAGES do
        entries[index] = { key = "kept" .. index, title = texts.bank, icon = "TabBank" }
        pages[index] = { key = "kept" .. index, title = texts.bank, build = create_kept_page }
    end
    window = VGA.PagedWindow.create({ name = "VGABankKeptWindow", title = texts.bank_kept_title, groups = { { title = texts.bank, entries = entries } }, pages = pages, status = true, on_page = render_page_chosen })
end

local function render_kept()
    if not read_kept() then return end
    if window and window:IsShown() then return window:Hide() end
    if not window then create_window() end
    VGA.PagedWindow.update(window, { chosen = VGA.PagedWindow.read_page(window) or "kept1" })
    VGA.Window.update(window, { placed = true })
    window:Show()
    update_window()
    VGA.PagedWindow.update(window, { page = VGA.PagedWindow.read_page(window) })
end

local function render_button_tip(self)
    local kept = read_kept()
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(VGA.TEXTS.bank_view, colours.gold[1], colours.gold[2], colours.gold[3])
    GameTooltip:AddLine(kept and string.format(VGA.TEXTS.bank_view_kept, read_stamp(kept)) or VGA.TEXTS.bank_view_none, 1, 1, 1, true)
    GameTooltip:Show()
end

local function render_button_tip_hidden(self)
    if GameTooltip:GetOwner() == self then GameTooltip:Hide() end
end

local function read_picture()
    for _, picture in ipairs(PICTURES) do
        if not C_Texture or not C_Texture.GetFileIDFromPath or C_Texture.GetFileIDFromPath(picture) then return picture end
    end
    return PICTURES[#PICTURES]
end

function addon.update_bank_kept_button(size)
    if not button then return end
    VGA.Cell.update(button, { size = size, shows = { picture = button.picture_file, unusable = read_kept() == nil } })
end

function addon.create_bank_key(parent)
    button = VGA.Cell.create(parent, { kind = "slot", name = "VGABankKeptButton" })
    button.picture_file = read_picture()
    button:SetScript("OnClick", function() VGA.Safely.update("bank kept", render_kept) end)
    button:SetScript("OnEnter", render_button_tip)
    button:SetScript("OnLeave", render_button_tip_hidden)
    addon.update_bank_kept_button()
    return button
end

local function update_opened()
    at_bank = true
    write_kept()
    C_Timer.After(READ_AGAIN, function() VGA.Safely.update("bank kept again", write_kept) end)
end

local function update_closed()
    write_kept()
    at_bank = false
end

local HEARD = { BANKFRAME_OPENED = update_opened, BANKFRAME_CLOSED = update_closed, PLAYERBANKSLOTS_CHANGED = write_kept, BAG_UPDATE_DELAYED = write_kept, BANK_TABS_CHANGED = write_kept }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED", "BAG_UPDATE_DELAYED", "BANK_TABS_CHANGED" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("bank kept " .. event, HEARD[event]) end)
