-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the loot as a dialog in the bags' look, as the accepted draft draws variant B (manual/view/vga-loot.html, K0700): LibVGA's dialog with the bags' head - the mark, the title naming what is looted, else »Beute« - and a foot with the bag slots still free; beneath the head every loot slot as one row of LibVGA's list - the item's picture in a slot with the bags' edge in its quality's colour, a quest item's in gold, its count in the slot, beside it the name in its quality's colour, rare and epic in the brighter colours vga.auctions uses so they read on the dark ground, and below it what it is - its kind and sort, »Geld«, or »Questgegenstand« in gold -; the whole row the click that takes it, a modified click linking it as everywhere, the game's tooltip of the slot on hover, the row lit as the template's rows are; a slot taken keeps its place, greyed, so nothing moves under the pointer; the dialog one size for six rows, more scrolling, compact since K0704 - each row one line, the picture small, the name beside it and its kind at the right, both in the bags' small face, the title in the bold face of the body, not the large one of a full dialog, a long name ending in »…« before the close button (K0707) - and as large as the bags' tab chooses for it, Klein, Mittel or Groß; opened with its first row under the pointer and closed with the loot - after a quick loot (the game's autoloot) it stays a moment longer, every taken row greyed, so what was looted can be seen: one second by default, 0, 1 or 2 on the bags' settings page (the setting loot_linger, VGA.Settings.KEYS.loot_linger, K0906). The game's own loot frame hears nothing.

-- {K1159} {K1136} {K1132} {K0911} {K0906} {K0802} {K0793} {K0789} {K0786} {K0785} {K0784} {K0783} {K0700} {K0704} {K0707}

local VGA = LibVGA
local colours = VGA.COLOURS
local ROWS = 6
local ROW = 40
local WIDTH = 240
local PAD = 12
local ICON = 26
local MONEY = 2
local loot

local function read_kind(entry, link)
    local texts = VGA.TEXTS
    if entry.coin then return texts.money_kind end
    if entry.quest then return texts.quest_item, colours.gold end
    local kind, sort
    if link then kind, sort = select(6, C_Item.GetItemInfo(link)) end
    if not kind then return "" end
    return sort and sort ~= kind and (kind .. " · " .. sort) or kind
end

local function read_copper(slot)
    if not GetLootSourceInfo then return nil end
    local sources, copper = { GetLootSourceInfo(slot) }, 0
    for index = 2, #sources, 2 do copper = copper + (sources[index] or 0) end
    return copper > 0 and copper or nil
end

local function read_entries()
    local entries = {}
    for slot = 1, GetNumLootItems() do
        local icon, name, count, _, quality, _, quest = GetLootSlotInfo(slot)
        if icon then
            local coin = GetLootSlotType(slot) == MONEY
            entries[#entries + 1] = { slot = slot, icon = icon, name = name or "", count = count or 0, quality = quality, quest = quest, coin = coin, copper = coin and read_copper(slot) or nil }
        end
    end
    return entries
end

local function read_item(entry)
    local link = not entry.coin and GetLootSlotLink and GetLootSlotLink(entry.slot)
    local sub, ink = read_kind(entry, link)
    return { icon = entry.icon, id = link and C_Item.GetItemInfoInstant(link), name = entry.name, quality = entry.quality, count = entry.count, sub = sub, sub_colour = ink, quest = entry.quest == true, taken = entry.taken == true, money = entry.copper }
end

local function update_loot_row(row, entry)
    row.entry = entry
    VGA.ItemRow.update(row, { item = read_item(entry), left = VGA.Scale.read_draft_size(PAD), right = VGA.Scale.read_draft_size(WIDTH - PAD) })
end

local function update_loot_tip(row, tip)
    if not (row.entry and not row.entry.taken) then return false end
    tip:SetLootItem(row.entry.slot)
    return true
end

local function render_taken(row)
    local entry = row.entry
    if not entry or entry.taken then return end
    if IsModifiedClick() and GetLootSlotLink and HandleModifiedItemClick(GetLootSlotLink(entry.slot)) then return end
    LootSlot(entry.slot)
end

local function create_loot_row(parent)
    local row = VGA.ItemRow.create(parent, { cell = true, lit = true, on_click = render_taken, tip = update_loot_tip })
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    return row
end

local function read_free_slots()
    local free = 0
    for bag = 0, NUM_BAG_SLOTS or 4 do free = free + (C_Container.GetContainerNumFreeSlots(bag) or 0) end
    return free
end

local function update_loot_layout()
    loot:SetScale(VGA.Scale.read_size_step("loot"))
    VGA.Window.update(loot)
    loot.title:SetFontObject(VGA.Face.read_font("bold"))
    local inner, row = VGA.Scale.read_size(-4), VGA.Scale.read_draft_size(ROW)
    local width = VGA.Scale.read_draft_size(WIDTH)
    loot:SetSize(width + 2 * inner, VGA.Window.read_frame_height(loot) + ROWS * row)
    loot.list:ClearAllPoints()
    loot.list:SetPoint("TOPLEFT", loot.body, "TOPLEFT")
    VGA.List.update(loot.list, { items = loot.entries or {}, width = width, room = ROWS * row, row_height = row })
    VGA.Window.update(loot, { note = string.format(VGA.TEXTS.slots_free, read_free_slots()) })
end

local function update_loot_place()
    local scale = loot:GetEffectiveScale()
    local x, y = GetCursorPosition()
    local inner, head = VGA.Scale.read_size(-4), VGA.Scale.read_size(4)
    loot:ClearAllPoints()
    loot:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale - inner - VGA.Scale.read_draft_size(PAD + ICON / 2), y / scale + inner + head + VGA.Scale.read_draft_size(ROW) / 2)
end

local function create_loot()
    loot = VGA.Window.create({ name = "VGALootWindow", title = VGA.TEXTS.loot, foot = true })
    loot.list = VGA.List.create(loot.body, { create_row = create_loot_row, update_row = update_loot_row })
    loot:SetScript("OnHide", function() if CloseLoot then CloseLoot() end end)
    loot:Hide()
    if LootFrame then LootFrame:UnregisterAllEvents() end
end

local function update_loot_opened(auto)
    if not loot then create_loot() end
    loot.auto, loot.visit = auto == true, (loot.visit or 0) + 1
    loot.entries = read_entries()
    local unit = UnitExists("target") and UnitIsDead("target") and UnitName("target")
    VGA.Window.update(loot, { title = unit or VGA.TEXTS.loot })
    update_loot_layout()
    update_loot_place()
    loot:Show()
end

local function update_slot_taken(slot)
    if not (loot and loot.entries) then return end
    for _, entry in ipairs(loot.entries) do
        if entry.slot == slot then entry.taken = true end
    end
    update_loot_layout()
end

local function render_lingered(visit)
    if loot.visit == visit then loot:Hide() end
end

local function update_loot_closed()
    if not loot then return end
    local linger = VGA.Settings.read("loot_linger")
    if not (loot.auto and linger > 0 and loot:IsShown()) then return loot:Hide() end
    local visit = loot.visit
    C_Timer.After(linger, function() VGA.Safely.update("loot lingered", render_lingered, visit) end)
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "LOOT_OPENED", "LOOT_SLOT_CLEARED", "LOOT_CLOSED" }) do pcall(events.RegisterEvent, events, name) end
events:SetScript("OnEvent", function(_, event, first)
    if event == "PLAYER_LOGIN" then
        VGA.Safely.update("loot", create_loot)
    elseif event == "LOOT_OPENED" then
        VGA.Safely.update("loot opened", update_loot_opened, first)
    elseif event == "LOOT_SLOT_CLEARED" then
        VGA.Safely.update("loot taken", update_slot_taken, first)
    else
        VGA.Safely.update("loot closed", update_loot_closed)
    end
end)
