-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's list (K0631): rows of one height over any number of items, the scrolling body of LibVGA/Scroll.lua its frame and its bar; only as many rows are made as the room shows and one more, their height and the gap between them on whole screen pixels so every gap is even (K0829), and they are laid anew on the items in view whenever the list scrolls or its items change, so no window makes rows or a scroll bar of its own; a hairline between the rows as the draft's lists draw them (K0632). Heads made by VGA.SortHead.create (Sorthead.lua, K1136) sort the list by a click - ascending, a second click descending - after the reader the user gives for each key (list.sorters), a small arrow beside the chosen head, the list then laid anew (list.on_sort): every listing sorts by its column titles (K0655). The user gives a maker of one row and a filler that sets a row to an item, and may hear when the rows in view were laid (list.on_rows), to make a column of chips one width (VGA.List.read_rows_shown). A column title whose value needs explaining shows its explanation as a tooltip once the mouse has rested on it for a second - the text given, else the texts' head_tip_ and the column's key - and hides it when the mouse leaves (K0685). A list's columns are laid by VGA.Grid.read_columns: every column as wide as the widest it can hold - a title, the largest money of 9 999 gold - or the largest its owner names, as the flight master's dearest flight (K0969) -, a figure - and one, the name's, taking what is left, at least four draft pixels between any two, so no column runs into the next whatever it shows (VGA.Money.read_widest, VGA.Text.read_widest, K0686). Items its user names to stand last (list.read_last) stay after the others, whatever the list is sorted by, each part in its order - the bags' fixed items at the merchant's sell page (K0943). A list standing in a group beneath its column heads lies below the heads' band, its word for an empty list one row further down (VGA.List.update_in_group, K0798).

-- {K1163} {K1137} {K1136} {K0969} {K0943} {K0829} {K0798} {K0631} {K0632} {K0655} {K0685} {K0686}

local VGA = LibVGA
VGA.List = {}

local function update_rows(list)
    local step = list.row_height + list.gap
    local first = math.floor(list:GetVerticalScroll() / step) + 1
    local count = math.ceil(list:GetHeight() / step) + 1
    for slot = 1, count do list.rows[slot] = list.rows[slot] or list.create_row(list.content, slot) end
    for slot, row in ipairs(list.rows) do
        local index = first + slot - 1
        local item = slot <= count and list.items[index] or nil
        row:SetShown(item ~= nil)
        if item then
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", list.content, "TOPLEFT", 0, -(index - 1) * step)
            row:SetSize(list.width, list.row_height)
            row.index = index
            row.rule = row.rule or VGA.Hairline.create(row)
            row.rule:ClearAllPoints()
            row.rule:SetPoint("TOPLEFT", row, "TOPLEFT", 0, list.gap / 2)
            row.rule:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, list.gap / 2)
            row.rule:SetShown(index > 1)
            list.update_row(row, item, index)
        end
    end
    if list.on_rows then list.on_rows(list) end
end

VGA.List.PLAN = {
    { "create_row", "function" },
    { "update_row", "function" },
    { "items", "table" },
    { "width", "number" },
    { "room", "number" },
    { "row_height", "number" },
}

function VGA.List.create(parent, plan)
    local list = VGA.Scroll.create(parent)
    list.rows, list.items, list.gap = {}, {}, 2
    list.create_row, list.update_row = plan.create_row, plan.update_row
    list.on_scroll = update_rows
    return list
end

local function read_sorted(list, items)
    local read = list.sort_key and list.sorters and list.sorters[list.sort_key]
    if not read then return items end
    local sorted, falling = {}, list.sort_falling
    for index, item in ipairs(items) do sorted[index] = item end
    table.sort(sorted, function(one, other)
        local first, second = read(one), read(other)
        if first == nil or second == nil then return first ~= nil end
        if falling then return first > second end
        return first < second
    end)
    return sorted
end

local function read_parted(list, items)
    if not list.read_last then return items end
    local first, last = {}, {}
    for _, item in ipairs(items) do
        if list.read_last(item) then last[#last + 1] = item else first[#first + 1] = item end
    end
    for _, item in ipairs(last) do first[#first + 1] = item end
    return first
end

function VGA.List.update(list, plan)
    VGA.Plan.update_kept(list, plan, VGA.List.PLAN)
    local items, width, room, row_height = list.plan.items, list.plan.width, list.plan.room, list.plan.row_height
    items = read_parted(list, read_sorted(list, items))
    list.items, list.width, list.row_height = items, width, VGA.Scale.read_whole_pixels(row_height, list)
    list.gap = VGA.Scale.read_whole_pixels(list.gap or 0, list)
    list.on_scroll = nil
    VGA.Scroll.update(list, { width = width, room = room, length = math.max(#items * (row_height + list.gap) - list.gap, 0) })
    list.on_scroll = update_rows
    update_rows(list)
end

function VGA.List.read_rows_shown(list)
    local shown = {}
    for _, row in ipairs(list.rows) do
        if row:IsShown() then shown[#shown + 1] = row end
    end
    return shown
end

