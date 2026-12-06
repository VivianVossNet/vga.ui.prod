-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's item table, a meta-object (K0860, K0862) as the accepted drafts draw a list of items under sortable column heads (manual/view/vga-auctions.html, vga-npc-windows.html): one group owning LibVGA's list (VGA.List.create), a sort head over every column that names one, the words shown while it is empty, and the probes that measure a column's widest money, chip or text. Its owner feeds it a plan once - its columns, each { key, word, sort, tip, least, x, inset - »icon« or draft pixels }, its row's maker and layer, the empty words, what a new sort or a new set of rows asks of it, the gap between columns in draft pixels where it is not LibVGA's least - and its items, width and height at each laying; every column is as wide as its head and the least its owner names (draft pixels, »money«, »money_small«, »chip«, a text sample, or a measure of its own), one column the rest. The rows read the columns it laid from table.columns and table.pad. A click on a sort head sorts by that column's reader (column.sort) and lays the list again itself with the items it was last given, unless its owner asks a new sort of the game (plan.on_sort); every column with a head carries its reader (K0909). One task: lay a sortable list of items. One item may stand open in its list, handed on as the list's open place (plan.open, VGA.List, K1225).

-- {K1225} {K1198} {K1163} {K1146} {K1138} {K1137} {K1136} {K0909} {K0862} {K0860} {K0631} {K0632}

local VGA = LibVGA
VGA.ItemTable = {}
local colours = VGA.COLOURS
local HEAD = 28
local ROW = 40
local PAD = 12
local ICON = 26

local function render_sorted(sheet)
    if sheet.plan.width then VGA.ItemTable.update(sheet) end
end

VGA.ItemTable.PLAN = {
    { "columns", "table" },
    { "create_row", "function" },
    { "update_row", "function" },
    { "empty", "string" },
    { "gap", "number" },
    { "head", "number" },
    { "pad", "number|function" },
    { "row", "number" },
    { "on_rows", "function" },
    { "on_sort", "function" },
    { "read_last", "function" },
    { "items", "table" },
    { "width", "number" },
    { "height", "number" },
    { "open", "table|false" },
}

function VGA.ItemTable.create(parent, plan)
    local sheet = VGA.Group.create(parent)
    sheet.plan = plan
    sheet.list = VGA.List.create(sheet, { create_row = plan.create_row, update_row = plan.update_row })
    sheet.list.on_sort, sheet.list.on_rows, sheet.list.sorters = plan.on_sort or function() render_sorted(sheet) end, plan.on_rows, {}
    sheet.list.read_last = plan.read_last
    sheet.heads = {}
    for index, column in ipairs(plan.columns) do
        if column.sort then sheet.list.sorters[column.key] = column.sort end
        if column.word then sheet.heads[index] = VGA.SortHead.create(sheet, { list = sheet.list, words = VGA.Text.read_capitals(column.word), key = column.key, tip = column.tip }) end
    end
    sheet.empty = VGA.Text.create(sheet, { kind = "small", colour = colours.quiet })
    sheet.empty:SetText(plan.empty or "")
    return sheet
end

local function read_money_room()
    return VGA.Money.read_widest()
end

local function read_small_money_room()
    return VGA.Money.read_widest("small")
end

local MEASURES = { money = read_money_room, money_small = read_small_money_room, chip = VGA.Chip.read_widest }

function VGA.ItemTable.read_text_width(_, words)
    return math.ceil(VGA.Text.read_sample_width(VGA.Face.read_font("small"), words))
end

local function read_least(sheet, least)
    if least == nil or least == false then return nil end
    if type(least) == "number" then return VGA.Scale.read_draft_size(least) end
    if type(least) == "function" then return least(sheet) end
    if MEASURES[least] then return MEASURES[least]() end
    return VGA.ItemTable.read_text_width(sheet, least)
end

local function read_sizes(sheet)
    local sizes = {}
    for index, column in ipairs(sheet.plan.columns) do
        local least, head = read_least(sheet, column.least), sheet.heads[index]
        sizes[index] = least and math.max(least, head and head:GetWidth() or 0) or false
    end
    return sizes
end

local function read_pad(plan)
    if type(plan.pad) == "function" then return plan.pad() end
    return VGA.Scale.read_draft_size(plan.pad or PAD)
end

local function update_heads(sheet, head)
    local cells, icon = {}, VGA.Scale.read_draft_size(ICON) + VGA.Scale.read_size(-4)
    for index, column in ipairs(sheet.plan.columns) do
        local heading = sheet.heads[index]
        local inset = column.inset == "icon" and icon or (type(column.inset) == "number" and VGA.Scale.read_draft_size(column.inset) or nil)
        if heading then cells[#cells + 1] = { heading, index, column.x or "left", inset } end
    end
    VGA.Grid.update_columns(sheet, sheet.columns, sheet.pad, cells, { top = 0, height = head })
end

local function update_list_placed(sheet, head, row)
    sheet.list:ClearAllPoints()
    sheet.list:SetPoint("TOPLEFT", sheet, "TOPLEFT", 0, -head)
    sheet.empty:ClearAllPoints()
    sheet.empty:SetPoint("TOP", sheet, "TOP", 0, -(head + row))
end

function VGA.ItemTable.update(sheet, plan)
    VGA.Plan.update_kept(sheet, plan, VGA.ItemTable.PLAN)
    local kept = sheet.plan
    local items, width, height = kept.items, kept.width, kept.height
    sheet.pad = read_pad(kept)
    for index, column in ipairs(kept.columns) do
        if sheet.heads[index] then VGA.SortHead.update(sheet.heads[index], { right = column.x == "right" }) end
    end
    sheet.columns = VGA.Grid.read_columns(width - 2 * sheet.pad, read_sizes(sheet), kept.gap)
    local head = VGA.Scale.read_whole_pixels(VGA.Scale.read_draft_size(kept.head or HEAD), sheet)
    local row = VGA.Scale.read_draft_size(kept.row or ROW)
    sheet:SetSize(width, height)
    VGA.Group.update(sheet)
    update_heads(sheet, head)
    update_list_placed(sheet, head, row)
    VGA.List.update(sheet.list, { items = items, width = width, room = height - head, row_height = row, open = kept.open or false })
    sheet.empty:SetShown(#items == 0)
end
