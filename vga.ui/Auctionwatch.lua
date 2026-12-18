-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.auctions' page Beobachtet (K0655): every item watched by the eye on Kaufen in LibVGA's list in one of LibVGA's groups under sortable heads - picture, name in its quality's colour, required level, today's lowest, the market value, the lowest against it as a chip, and the eye, whose click lets the item go -; a quiet line where nothing is watched. Beside each its buy threshold in LibVGA's money field, »Kaufen unter« - the market value less 10 % until the player types one of his own, kept per realm (addon.read_threshold, addon.write_threshold) -, today's lowest or a quiet »keins«, and the lowest against the threshold as a chip, »Zur Schwelle«: gold at 15 % below and more, green below, grey above; the market value's columns gave way to it, as the accepted draft draws the page (manual/view/vga-auctions.html »Seite Beobachtet und der Hinweis«, K1221). A click on a row opens it in place, through LibVGA's list's open slot: the same row, and LibVGA's price history (VGA.PriceHistory) beneath it, 120 draft pixels high, its range the one Kaufen remembers; a second click closes it, a click on another row moves it - no offers, no buying (K1524). The notice is Watchtoast.lua's.

-- {K1524} {K1221} {K1146} {K0798} {K0789} {K0785} {K0655} {K0686}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local BARGAIN = -0.15
local HISTORY = 120
local HISTORY_AFTER = 8
local watch_page

local function read_name(row) return row.name end
local function read_level(row) return addon.read_item_level(row.item) end
local function read_lowest(row) return row.lowest end
local function read_threshold(row) return row.threshold end

local function read_threshold_share(row)
    return row.threshold and row.lowest and row.threshold > 0 and row.lowest / row.threshold or nil
end

function addon.read_threshold_chip(lowest, threshold)
    if not (lowest and threshold and threshold > 0) then return nil end
    local share = (lowest - threshold) / threshold
    local figure = VGA.Chip.read_share(share)
    if share <= BARGAIN then return { kind = "gold", arrow = "▼", figure = figure } end
    if share < 0 then return { kind = "green", arrow = "▼", figure = figure } end
    return { kind = "grey", arrow = "▲", figure = figure }
end

local function read_eye_room()
    return VGA.Scale.read_size(2)
end

local function read_field_room()
    local probe = watch_page.probe_field
    VGA.MoneyField.update(probe)
    return probe:GetWidth()
end

local function read_rows()
    local rows = {}
    for _, item in ipairs(addon.read_watched()) do
        local _, lowest = addon.read_market(item)
        local name, _, quality, _, _, _, _, _, _, icon = C_Item.GetItemInfo(item)
        rows[#rows + 1] = { item = item, name = name or tostring(item), quality = quality, icon = icon or 134400, threshold = addon.read_threshold(item), lowest = lowest }
    end
    return rows
end

local function update_row_chip(line)
    local chip = addon.read_threshold_chip(line.row.lowest, line.row.threshold)
    line.chip:SetShown(chip ~= nil)
    if chip then VGA.Chip.update(line.chip, chip) end
end

local function render_threshold_changed(field)
    local line = field:GetParent()
    if not line.row then return end
    line.row.threshold = VGA.MoneyField.read_value(field)
    addon.write_threshold(line.row.item, line.row.threshold)
    update_row_chip(line)
end

local function update_watch_row(line, row)
    local page = watch_page
    line.row = row
    local columns, x = page.table.columns, page.table.pad
    VGA.ItemRow.update(line, { item = { icon = row.icon, id = row.item, name = row.name, quality = row.quality }, left = x, right = x + columns.rights[1] })
    line.level:SetText(addon.read_level_text(addon.read_item_level(row.item)))
    VGA.MoneyField.update(line.threshold)
    VGA.MoneyField.update(line.threshold, { copper = row.threshold or 0 })
    VGA.Money.update(line.lowest, { copper = math.floor((row.lowest or 0) + 0.5) })
    line.lowest:SetShown(row.lowest ~= nil)
    line.none:SetShown(row.lowest == nil)
    update_row_chip(line)
    VGA.Eye.update(line.eye)
    VGA.Eye.update(line.eye, { on = true })
    VGA.Grid.update_columns(line, columns, x, { { line.level, 2 }, { line.threshold, 3 }, { line.lowest, 4, "right" }, { line.none, 4, "right" }, { line.chip, 5 }, { line.eye, 6, "right" } })
end

local function render_unwatched(line)
    if not line.row then return end
    addon.write_watched(line.row.item, nil)
    addon.update_watch_page(watch_page, watch_page.full_width)
end

local function render_row_tip(line)
    if line.row then addon.render_item_tip(line, { id = line.row.item }) end
end

local function render_row_clicked(line)
    local page = watch_page
    if not line.row then return end
    page.opened = page.opened ~= line.row.item and line.row.item or nil
    addon.update_watch_page(page, page.full_width)
end

local function render_history_range(range)
    VGAAuctions = VGAAuctions or {}
    VGAAuctions.history_range = range
end

local function read_open_days(days)
    if not watch_page.opened then return {}, {}, {} end
    return addon.read_days(watch_page.opened, days)
end

local function create_watch_row(parent)
    local line = VGA.ItemRow.create(parent, { on_click = render_row_clicked, on_enter = render_row_tip, on_leave = addon.update_item_tip_hidden })
    line.level = VGA.Text.create(line, { kind = "figures_small", colour = colours.label })
    line.threshold = VGA.MoneyField.create(line, { on_change = render_threshold_changed })
    line.lowest = VGA.Money.create(line, { colour = colours.ink })
    line.none = VGA.Text.create(line, { kind = "small", colour = colours.quiet })
    line.none:SetText(VGA.TEXTS.none_offered)
    line.chip = VGA.Chip.create(line)
    local function render_eye_turned() render_unwatched(line) end
    line.eye = VGA.Eye.create(line, { on_change = render_eye_turned, tips = { VGA.TEXTS.watch_on, VGA.TEXTS.watch_off } })
    return line
end

local function create_watch_open(page)
    local open = { frame = CreateFrame("Frame", nil, page) }
    open.line = create_watch_row(open.frame)
    open.history = VGA.PriceHistory.create(open.frame, { read = read_open_days })
    open.grid = VGA.Grid.create(open.frame, { row = 0, y = "top" })
    open.frame:Hide()
    return open
end

local function check_open(row)
    return row.item == watch_page.opened
end

local function read_open_row(rows, item)
    for _, row in ipairs(rows) do
        if row.item == item then return row end
    end
end

local function update_watch_open(page, rows, width)
    local row = read_open_row(rows, page.opened)
    page.opened = row and row.item or nil
    if not row then return false end
    local open, pad = page.open, page.table.pad
    local line_height = page.list.row_height or VGA.Scale.read_draft_size(40)
    local height = VGA.Scale.read_draft_size(HISTORY)
    open.line:SetSize(width, line_height)
    update_watch_row(open.line, row)
    VGA.PriceHistory.update(open.history, { width = width - 2 * pad, height = height, range = VGAAuctions and VGAAuctions.history_range or 2, on_range = render_history_range })
    VGA.Grid.update(open.grid, { columns = { { pixels = pad }, "rest" }, rows = { { open.line }, { [2] = open.history.frame } }, width = width, start = 0 })
    return { check = check_open, frame = open.frame, height = line_height + height + VGA.Scale.read_draft_size(HISTORY_AFTER) }
end

local function render_watch_sorted()
    addon.update_watch_page(watch_page, watch_page.full_width)
end

function addon.create_watch_page(page)
    local texts = VGA.TEXTS
    watch_page = page
    page.probe_field = VGA.MoneyField.create(page, {})
    page.probe_field:Hide()
    local columns = {
        { key = "item", word = texts.item, sort = read_name, inset = "icon" },
        { key = "level", word = texts.level, sort = read_level, least = "60" },
        { key = "buy_below", word = texts.buy_below, sort = read_threshold, least = read_field_room },
        { key = "lowest_now", word = texts.lowest_now, sort = read_lowest, least = "money", x = "right" },
        { key = "to_threshold", word = texts.to_threshold, sort = read_threshold_share, least = "chip" },
        { key = "eye", least = read_eye_room },
    }
    page.table = VGA.ItemTable.create(page, { columns = columns, create_row = create_watch_row, update_row = update_watch_row, empty = texts.watched_empty, on_sort = render_watch_sorted })
    page.list, page.heads, page.empty, page.group = page.table.list, page.table.heads, page.table.empty, page.table
    page.lines = page.list.rows
    page.open = create_watch_open(page)
end

function addon.update_watch_page(page, width)
    page.full_width = width
    page.table:ClearAllPoints()
    page.table:SetPoint("TOPLEFT", page, "TOPLEFT")
    local least = VGA.Scale.read_draft_size(28) + 3 * VGA.Scale.read_draft_size(40)
    local rows = read_rows()
    local open = update_watch_open(page, rows, width)
    VGA.ItemTable.update(page.table, { items = rows, width = width, height = math.max(page:GetHeight(), least), open = open })
end
