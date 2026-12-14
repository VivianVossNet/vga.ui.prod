-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's item column, a meta-object (K0860) made once for every window that sets one side's items and gold beside another's - the trade's two sides first (K1389), the owner on 14 December 2026 choosing it as LibVGA's object so the post may take it later -, as the UX adviser's counter-draft the owner took draws a side (manual/view/vga-trade-ux.html »Vorschlag«, K1391): one card, LibVGA's group, everything on one left edge ten draft pixels in; at its top the heading in the bold face, written as it is said, with LibVGA's chip at its right, »Angenommen« in green where the side accepted, the card then accented green; beneath it, between two hairlines, the gold line, its word at the left and at its right LibVGA's money or an empty room of a size its owner names, where a field of the game's is laid (plan.room); beneath that a fixed number of LibVGA's item rows in cells, lit under the mouse, without lines between them, an empty one showing only its dashed cell and, on the first empty row alone, its owner's quiet words; and last, after a hairline, one more row apart (plan.kept), its words its own when empty - the trade's »Wird nicht gehandelt«. Its owner names once how many rows, whether the row apart and the room are there, what a click on a row and its tooltip do (plan.on_click(column, index), plan.tip(column, index, tip)), and at each laying the words, the badge, the gold, the items - one per row, the row apart last, nil for an empty one - and the width; the column takes the height its parts need. One task: show one side's offer.

-- {K1391} {K1389} {K1388} {K1163} {K0874} {K0860}

local VGA = LibVGA
VGA.ItemColumn = {}
local colours = VGA.COLOURS
local HEAD = 34
local LINE = 32
local ROW = 34
local PAD = 10
local ROOM = 4
local ROWS = 6

VGA.ItemColumn.PLAN = {
    { "rows", "number" },
    { "kept", "boolean" },
    { "room", "table" },
    { "on_click", "function" },
    { "tip", "function" },
    { "heading", "string" },
    { "kept_word", "string" },
    { "money_word", "string" },
    { "empty_word", "string" },
    { "badge", "table|false" },
    { "copper", "number" },
    { "items", "table" },
    { "accepted", "boolean" },
    { "width", "number" },
}

local function render_row_clicked(row)
    local column = row.vga_column
    if column.vga_item_column.on_click then column.vga_item_column.on_click(column, row.vga_index) end
end

local function update_row_tip(row, tip)
    local column = row.vga_column
    if not (column.vga_item_column.tip and column.plan.items and column.plan.items[row.vga_index]) then return false end
    return column.vga_item_column.tip(column, row.vga_index, tip)
end

local function create_row(column, index)
    local row = VGA.ItemRow.create(column.card, { cell = true, lit = true, on_click = render_row_clicked, tip = update_row_tip })
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.vga_column, row.vga_index = column, index
    return row
end

local function create_money(column, room)
    if not room then
        column.money = VGA.Money.create(column.gold_line, { kind = "small" })
        return column.money
    end
    column.room = CreateFrame("Frame", nil, column.gold_line)
    column.room.vga_size = room
    return column.room
end

local function create_spacer(column)
    return CreateFrame("Frame", nil, column.card)
end

function VGA.ItemColumn.create(parent, plan)
    local column = CreateFrame("Frame", nil, parent)
    column.vga_item_column = { rows = plan.rows or ROWS }
    column.vga_item_column.on_click, column.vga_item_column.tip = plan.on_click, plan.tip
    column.card = VGA.Group.create(column)
    column.card:SetAllPoints(column)
    column.head = CreateFrame("Frame", nil, column.card)
    column.heading = VGA.Text.create(column.head, { kind = "bold", colour = colours.ink })
    column.badge = VGA.Chip.create(column.head)
    column.head_grid = VGA.Grid.create(column.head, { columns = { "rest", "auto" }, gap = 6, padding = { 0, PAD, 0, PAD }, x = { "left", "right" }, cut = { true } })
    column.gold_line = CreateFrame("Frame", nil, column.card)
    column.money_word = VGA.Text.create(column.gold_line, { kind = "small", colour = colours.quiet })
    column.gold_lines = { VGA.Hairline.create(column.gold_line), VGA.Hairline.create(column.gold_line) }
    column.gold_grid = VGA.Grid.create(column.gold_line, { columns = { "rest", "auto" }, padding = { 0, PAD, 0, PAD }, x = { "left", "right" } })
    column.money_part = create_money(column, plan.room)
    column.rows = {}
    for index = 1, column.vga_item_column.rows do column.rows[index] = create_row(column, index) end
    column.gaps = { create_spacer(column), create_spacer(column) }
    if plan.kept then
        column.apart_line = VGA.Hairline.create(column.card)
        column.rows[#column.rows + 1] = create_row(column, #column.rows + 1)
        column.gaps[3], column.gaps[4] = create_spacer(column), create_spacer(column)
    end
    column.grid = VGA.Grid.create(column.card, { columns = { "rest" }, row = 0, y = "top" })
    return column
end

local function update_head(column, kept, width)
    column.heading:SetFontObject(VGA.Face.read_font("bold"))
    column.heading:SetText(kept.heading or "")
    local badge = kept.badge
    if badge then VGA.Chip.update(column.badge, { kind = badge.kind, arrow = false, figure = badge.word }) end
    column.badge:SetShown(badge and true or false)
    local height = VGA.Scale.read_draft_size(HEAD)
    VGA.Grid.update(column.head_grid, { rows = { { column.heading, column.badge } }, width = width, row = { pixels = height }, start = 0 })
    column.head:SetSize(width, height)
end

local function update_line_across(line, frame, point)
    line:ClearAllPoints()
    line:SetPoint(point .. "LEFT", frame, point .. "LEFT")
    line:SetPoint(point .. "RIGHT", frame, point .. "RIGHT")
end

local function update_gold(column, kept, width)
    column.money_word:SetFontObject(VGA.Face.read_font("small"))
    column.money_word:SetText(kept.money_word or "")
    if column.money then VGA.Money.update(column.money, { copper = kept.copper or 0 }) end
    if column.room then column.room:SetSize(column.room.vga_size[1], column.room.vga_size[2]) end
    local height = VGA.Scale.read_draft_size(LINE)
    VGA.Grid.update(column.gold_grid, { rows = { { column.money_word, column.money_part } }, width = width, row = { pixels = height }, start = 0 })
    column.gold_line:SetSize(width, height)
    update_line_across(column.gold_lines[1], column.gold_line, "TOP")
    update_line_across(column.gold_lines[2], column.gold_line, "BOTTOM")
end

local function read_first_empty(kept, rows)
    for index = 1, rows do
        if not (kept.items and kept.items[index]) then return index end
    end
    return nil
end

local function read_row_item(kept, index, words)
    local item = kept.items and kept.items[index]
    if item then return item end
    return { name = words or "", empty = true }
end

local function update_row(column, kept, index, width, words)
    local row, pad = column.rows[index], VGA.Scale.read_draft_size(PAD)
    row:SetSize(width, VGA.Scale.read_draft_size(ROW))
    VGA.ItemRow.update(row, { item = read_row_item(kept, index, words), left = pad, right = width - pad })
    row:Show()
    return { row }
end

local function update_gap(gap, width)
    gap:SetSize(width, VGA.Scale.read_draft_size(ROOM))
    return { gap }
end

function VGA.ItemColumn.update(column, plan)
    VGA.Plan.update_kept(column, plan, VGA.ItemColumn.PLAN)
    local kept = column.plan
    local width, rows = kept.width, column.vga_item_column.rows
    VGA.Group.update(column.card, { accent = kept.accepted == true and colours.green or false })
    update_head(column, kept, width)
    update_gold(column, kept, width)
    local first = read_first_empty(kept, rows)
    local laid = { { column.head }, { column.gold_line }, update_gap(column.gaps[1], width) }
    for index = 1, rows do laid[#laid + 1] = update_row(column, kept, index, width, index == first and kept.empty_word or nil) end
    laid[#laid + 1] = update_gap(column.gaps[2], width)
    if column.apart_line then
        laid[#laid + 1] = update_gap(column.gaps[3], width)
        laid[#laid + 1] = update_row(column, kept, #column.rows, width, kept.kept_word)
        laid[#laid + 1] = update_gap(column.gaps[4], width)
    end
    VGA.Grid.update(column.grid, { rows = laid, width = width, start = 0 })
    if column.apart_line then update_line_across(column.apart_line, column.gaps[3], "TOP") end
    column:SetSize(width, select(2, VGA.Grid.read_size(column.grid)))
end
