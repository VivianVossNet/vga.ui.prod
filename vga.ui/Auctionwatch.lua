-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' page Beobachtet (K0655): every item watched by the eye on Kaufen in LibVGA's list in one of LibVGA's groups under sortable heads - picture, name in its quality's colour, required level, today's lowest, the market value, the lowest against it as a chip, and the eye, whose click lets the item go -; a quiet line where nothing is watched. The buy threshold and the notice of the accepted draft follow.

-- {K1146} {K0798} {K0789} {K0785} {K0655} {K0686}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local watch_page

local function read_name(row) return row.name end
local function read_level(row) return addon.read_item_level(row.item) end
local function read_lowest(row) return row.lowest end
local function read_market(row) return row.market end

local function read_deal_share(row)
    return row.market and row.lowest and row.market > 0 and row.lowest / row.market or nil
end

local function read_eye_room()
    return VGA.Scale.read_size(2)
end

local function read_rows()
    local rows = {}
    for _, item in ipairs(addon.read_watched()) do
        local market, lowest = addon.read_market(item)
        local name, _, quality, _, _, _, _, _, _, icon = C_Item.GetItemInfo(item)
        rows[#rows + 1] = { item = item, name = name or tostring(item), quality = quality, icon = icon or 134400, market = market, lowest = lowest }
    end
    return rows
end

local function update_watch_row(line, row)
    local page = watch_page
    line.row = row
    local columns, x = page.table.columns, page.table.pad
    VGA.ItemRow.update(line, { item = { icon = row.icon, id = row.item, name = row.name, quality = row.quality }, left = x, right = x + columns.rights[1] })
    line.level:SetText(addon.read_level_text(addon.read_item_level(row.item)))
    VGA.Money.update(line.lowest, { copper = math.floor((row.lowest or 0) + 0.5) })
    line.lowest:SetShown(row.lowest ~= nil)
    VGA.Money.update(line.market, { copper = math.floor((row.market or 0) + 0.5) })
    line.market:SetShown(row.market ~= nil)
    local kind, arrow, figure = addon.read_deal(row.lowest or 0, row.market)
    VGA.Chip.update(line.chip, { kind = kind or "grey", arrow = arrow or false, figure = figure or "" })
    VGA.Eye.update(line.eye)
    VGA.Eye.update(line.eye, { on = true })
    VGA.Grid.update_columns(line, columns, x, { { line.level, 2 }, { line.lowest, 3, "right" }, { line.market, 4, "right" }, { line.chip, 5 }, { line.eye, 6, "right" } })
end

local function render_unwatched(line)
    if not line.row then return end
    addon.write_watched(line.row.item, nil)
    addon.update_watch_page(watch_page, watch_page.full_width)
end

local function render_row_tip(line)
    if line.row then addon.render_item_tip(line, { id = line.row.item }) end
end

local function create_watch_row(parent)
    local line = VGA.ItemRow.create(parent, { on_enter = render_row_tip, on_leave = addon.update_item_tip_hidden })
    line.level = VGA.Text.create(line, { kind = "figures_small", colour = colours.label })
    line.lowest = VGA.Money.create(line, { colour = colours.ink })
    line.market = VGA.Money.create(line, { colour = colours.quiet })
    line.chip = VGA.Chip.create(line)
    local function render_eye_turned() render_unwatched(line) end
    line.eye = VGA.Eye.create(line, { on_change = render_eye_turned, tips = { VGA.TEXTS.watch_on, VGA.TEXTS.watch_off } })
    return line
end

local function render_watch_sorted()
    addon.update_watch_page(watch_page, watch_page.full_width)
end

function addon.create_watch_page(page)
    local texts = VGA.TEXTS
    watch_page = page
    local columns = {
        { key = "item", word = texts.item, sort = read_name, inset = "icon" },
        { key = "level", word = texts.level, sort = read_level, least = "60" },
        { key = "lowest_now", word = texts.lowest_now, sort = read_lowest, least = "money", x = "right" },
        { key = "market_value", word = texts.market_value, sort = read_market, least = "money", x = "right" },
        { key = "to_market", word = texts.to_market, sort = read_deal_share, least = "chip" },
        { key = "eye", least = read_eye_room },
    }
    page.table = VGA.ItemTable.create(page, { columns = columns, create_row = create_watch_row, update_row = update_watch_row, empty = texts.watched_empty, on_sort = render_watch_sorted })
    page.list, page.heads, page.empty, page.group = page.table.list, page.table.heads, page.table.empty, page.table
    page.lines = page.list.rows
end

function addon.update_watch_page(page, width)
    page.full_width = width
    page.table:ClearAllPoints()
    page.table:SetPoint("TOPLEFT", page, "TOPLEFT")
    local least = VGA.Scale.read_draft_size(28) + 3 * VGA.Scale.read_draft_size(40)
    VGA.ItemTable.update(page.table, { items = read_rows(), width = width, height = math.max(page:GetHeight(), least) })
end
