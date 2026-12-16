-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's list (K0631): rows of one height over any number of items, the scrolling body of LibVGA/Scroll.lua its frame and its bar; only as many rows are made as the room shows and one more, their height and the gap between them on whole screen pixels so every gap is even (K0829), and they are laid anew on the items in view whenever the list scrolls or its items change, so no window makes rows or a scroll bar of its own; an item its user asks to reveal is scrolled to the list's middle once, at that laying (reveal, K1429); a hairline between the rows as the draft's lists draw them (K0632). Heads made by VGA.SortHead.create (Sorthead.lua, K1136) sort the list by a click - ascending, a second click descending - after the reader the user gives for each key (list.sorters), a small arrow beside the chosen head, the list then laid anew (list.on_sort): every listing sorts by its column titles (K0655). The user gives a maker of one row and a filler that sets a row to an item, and may hear when the rows in view were laid (list.on_rows), to make a column of chips one width (VGA.List.read_rows_shown). A column title whose value needs explaining shows its explanation as a tooltip once the mouse has rested on it for a second - the text given, else the texts' head_tip_ and the column's key - and hides it when the mouse leaves (K0685). A list's columns are laid by VGA.Grid.read_columns: every column as wide as the widest it can hold - a title, the largest money of 9 999 gold - or the largest its owner names, as the flight master's dearest flight (K0969) -, a figure - and one, the name's, taking what is left, at least four draft pixels between any two, so no column runs into the next whatever it shows (VGA.Money.read_widest, VGA.Text.read_widest, K0686). Items its user names to stand last (list.read_last) stay after the others, whatever the list is sorted by, each part in its order - the bags' fixed items at the merchant's sell page (K0943). A list standing in a group beneath its column heads lies below the heads' band, its word for an empty list one row further down (VGA.List.update_in_group, K0798). One item may stand open (list.plan.open, K1225): its user names how the open item is found, the frame that stands in its place and that frame's height; the frame takes the item's place, the rows after it move down by what it adds and the scroll length grows by as much - Kaufen's open result (VGA.OfferFold). A list told no open item lays as before. An item may be a heading (list.plan.heading, K1250): its user names a reader that gives a heading's words for such an item and nothing for the others; in that row's place the list lays LibVGA's list heading (VGA.ListHeading), in from the left by list.plan.heading_left, and no row - the sell list's »Favoriten« and »Weitere«. Given a reader whether a heading stands open (list.plan.heading_open, K1407), the heading folds as LibVGA's accordion label, its count read by list.plan.heading_count, and a click on it is handed to list.plan.on_heading with its item; the user leaves a closed heading's items out of the list - the quest log's zones.

-- {K1429} {K1407} {K1250} {K1225} {K1163} {K1137} {K1136} {K0969} {K0943} {K0829} {K0798} {K0631} {K0632} {K0655} {K0685} {K0686}

local VGA = LibVGA
VGA.List = {}

local function read_open_index(list)
    local open = list.open
    if not open then return nil end
    for index, item in ipairs(list.items) do
        if open.check(item) then return index end
    end
    return nil
end

local function read_row_top(list, index, step)
    local top = (index - 1) * step
    if list.open_index and index > list.open_index then top = top + list.open_height - list.row_height end
    return top
end

local function read_first_row(list, step)
    local scrolled = list:GetVerticalScroll()
    local first = math.floor(scrolled / step) + 1
    if list.open_index and first > list.open_index then
        first = math.max(list.open_index, math.floor((scrolled - list.open_height + list.row_height) / step) + 1)
    end
    return first
end

local function update_open_place(list, step)
    local open = list.open
    if not open then return end
    local index = list.open_index
    open.frame:SetShown(index ~= nil)
    if not index then return end
    open.frame:SetParent(list.content)
    open.frame:ClearAllPoints()
    open.frame:SetPoint("TOPLEFT", list.content, "TOPLEFT", 0, -read_row_top(list, index, step))
    open.frame:SetSize(list.width, list.open_height)
end

local function update_row_laid(list, row, item, index, step)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", list.content, "TOPLEFT", 0, -read_row_top(list, index, step))
    row:SetSize(list.width, list.row_height)
    row.index = index
    row.rule = row.rule or VGA.Hairline.create(row)
    row.rule:ClearAllPoints()
    row.rule:SetPoint("TOPLEFT", row, "TOPLEFT", 0, list.gap / 2)
    row.rule:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, list.gap / 2)
    row.rule:SetShown(index > 1)
    list.update_row(row, item, index)
end

local function read_heading_plan(list, item, words)
    local kept = list.plan
    local open = kept.heading_open and kept.heading_open(item)
    local count = kept.heading_count and kept.heading_count(item)
    return { words = words, left = kept.heading_left or 0, width = list.width, height = list.row_height, open = open, count = count, item = item, on_click = kept.on_heading }
end

local function update_heading_laid(list, slot, index, item, words, step)
    local heading = list.headings[slot]
    if heading then heading:SetShown(words ~= nil) end
    if not words then return end
    heading = heading or VGA.ListHeading.create(list.content)
    list.headings[slot] = heading
    heading:Show()
    heading:ClearAllPoints()
    heading:SetPoint("TOPLEFT", list.content, "TOPLEFT", 0, -read_row_top(list, index, step))
    VGA.ListHeading.update(heading, read_heading_plan(list, item, words))
end

local function update_rows(list)
    local step = list.row_height + list.gap
    local first = read_first_row(list, step)
    local count = math.ceil(list:GetHeight() / step) + 1
    for slot = 1, count do list.rows[slot] = list.rows[slot] or list.create_row(list.content, slot) end
    for slot, row in ipairs(list.rows) do
        local index = first + slot - 1
        local item = slot <= count and index ~= list.open_index and list.items[index] or nil
        local words = item and list.plan.heading and list.plan.heading(item) or nil
        row:SetShown(item ~= nil and words == nil)
        update_heading_laid(list, slot, index, item, words, step)
        if item and not words then update_row_laid(list, row, item, index, step) end
    end
    update_open_place(list, step)
    if list.on_rows then list.on_rows(list) end
end

VGA.List.PLAN = {
    { "create_row", "function" },
    { "update_row", "function" },
    { "items", "table" },
    { "width", "number" },
    { "room", "number" },
    { "row_height", "number" },
    { "open", "table|false" },
    { "heading", "function" },
    { "heading_left", "number" },
    { "heading_open", "function" },
    { "heading_count", "function" },
    { "on_heading", "function" },
    { "reveal", "function|false" },
}

function VGA.List.create(parent, plan)
    local list = VGA.Scroll.create(parent)
    list.rows, list.headings, list.items, list.gap = {}, {}, {}, 2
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

local function update_revealed(list, room)
    local reveal = list.plan.reveal
    if not reveal then return end
    list.plan.reveal = false
    for index, item in ipairs(list.items) do
        if reveal(item) then return VGA.Scroll.update(list, { offset = (index - 1) * (list.row_height + list.gap) - (room - list.row_height) / 2 }) end
    end
end

function VGA.List.update(list, plan)
    VGA.Plan.update_kept(list, plan, VGA.List.PLAN)
    local items, width, room, row_height = list.plan.items, list.plan.width, list.plan.room, list.plan.row_height
    items = read_parted(list, read_sorted(list, items))
    list.items, list.width, list.row_height = items, width, VGA.Scale.read_whole_pixels(row_height, list)
    list.gap = VGA.Scale.read_whole_pixels(list.gap or 0, list)
    if list.open and list.open ~= list.plan.open then list.open.frame:Hide() end
    list.open = list.plan.open or nil
    list.open_index = read_open_index(list)
    list.open_height = list.open_index and VGA.Scale.read_whole_pixels(list.open.height, list) or list.row_height
    local more = list.open_height - list.row_height
    list.on_scroll = nil
    VGA.Scroll.update(list, { width = width, room = room, length = math.max(#items * (row_height + list.gap) - list.gap + more, 0) })
    update_revealed(list, room)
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

