-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's quest list, a meta-object made on the owner's word (K1452) of what the Questlog's window had built (K1406, K1407, K1423): the quests of a quest book under their zones as LibVGA's list in a group - each zone a folding heading, LibVGA's accordion label with its count, a click folding it and its quests left out; within a zone the quests the log holds first, then the newest -; each quest LibVGA's item row as its user reads it (read_item), chosen on a click; with ticks, LibVGA's tick box at each row's right - ticked unless the quest is hidden -, a quest hidden greyed, its owner told of every turn. Made once for the Questlog and the world map's quest bar. One task: list a quest book's quests by zone. A zone's quests stand in the plan's order: newest, the last touched first, the Questlog's; easy, from low to high level; hard, from high to low (K1455). Since K1541 it tells its user the quest under the mouse (on_hover, false when it leaves) and holds lit the quests named (lit), as a row under the mouse.

-- {K1541} {K1455} {K1452} {K1423} {K1407} {K1406}

local VGA = LibVGA
VGA.QuestList = {}
local ROW, PAD, TICK_GAP = 34, 12, 10

function VGA.QuestList.read_newest(entry)
    local last = entry.events and entry.events[#entry.events]
    return last and last.at or 0
end

local function check_wanted(entry, kept)
    local held = (kept.filter == "open") == (entry.held == true)
    local search = (kept.search or ""):lower()
    return held and (search == "" or (entry.title or ""):lower():find(search, 1, true) ~= nil)
end

local function check_harder(first, second, order)
    local low, high = first.entry.level or 0, second.entry.level or 0
    if order == "hard" then return low > high end
    return low < high
end

local function check_before(first, second)
    if first.zone ~= second.zone then return first.zone < second.zone end
    if first.entry.held ~= second.entry.held then return first.entry.held == true end
    local order = first.quests.plan.order
    if order ~= "newest" and (first.entry.level or 0) ~= (second.entry.level or 0) then return check_harder(first, second, order) end
    return VGA.QuestList.read_newest(first.entry) > VGA.QuestList.read_newest(second.entry)
end

local function read_items(quests)
    local kept, found, items, heading = quests.plan, {}, {}, nil
    for id, entry in pairs(kept.book or {}) do
        if check_wanted(entry, kept) then found[#found + 1] = { id = id, entry = entry, zone = entry.zone or "", quests = quests } end
    end
    table.sort(found, check_before)
    for _, item in ipairs(found) do
        if not heading or heading.heading ~= item.zone then
            heading = { heading = item.zone, count = 0, quests = quests }
            items[#items + 1] = heading
        end
        heading.count = heading.count + 1
        if kept.open[item.zone] then items[#items + 1] = item end
    end
    return items
end

local function read_heading(item)
    return item.heading
end

local function read_heading_open(item)
    return item.quests.plan.open[item.heading] == true
end

local function read_heading_count(item)
    return tostring(item.count)
end

local function check_revealed(item)
    return item.id ~= nil and item.id == item.quests.plan.chosen
end

local function render_heading(item)
    local open = item.quests.plan.open
    open[item.heading] = not open[item.heading]
    VGA.QuestList.update(item.quests)
end

local function render_chosen(line)
    local quests = line.quests
    if quests and quests.on_choose then quests.on_choose(line.quest) end
end

local function render_ticked(box, on)
    local line = box:GetParent()
    local quests = line.quests
    quests.plan.hidden[line.quest] = (not on) or nil
    if quests.on_tick then quests.on_tick(line.quest, on) end
    VGA.QuestList.update(quests)
end

local function render_row_lit(line, lit)
    local quests = line.quests
    if quests and quests.on_hover then quests.on_hover(lit and line.quest or false) end
end

local function create_row(parent)
    local line = VGA.ItemRow.create(parent, { choosable = true, lit = true, on_click = render_chosen, on_lit = render_row_lit })
    line.tick = VGA.CheckBox.create(line, { on = true, on_change = render_ticked })
    line.tick:SetPoint("RIGHT", line, "RIGHT", -VGA.Scale.read_draft_size(PAD), 0)
    return line
end

local function update_row(line, item)
    local quests, kept = item.quests, item.quests.plan
    local hidden = kept.hidden[item.id] == true
    local room = quests.ticks and VGA.CheckBox.read_size() + VGA.Scale.read_draft_size(TICK_GAP) or 0
    local shown = quests.read_item(item.entry)
    shown.taken = shown.taken or hidden
    line.quest, line.quests = item.id, quests
    VGA.ItemRow.update(line, { item = shown, left = 0, right = kept.width - VGA.Scale.read_draft_size(PAD) - room })
    VGA.ItemRow.update(line, { chosen = kept.chosen == item.id, lighted = kept.lit ~= false and kept.lit[item.id] == true })
    line.tick:SetShown(quests.ticks == true)
    if quests.ticks then VGA.CheckBox.update(line.tick, { on = not hidden }) end
end

VGA.QuestList.PLAN = {
    { "read_item", "function" },
    { "on_choose", "function" },
    { "on_tick", "function" },
    { "on_hover", "function" },
    { "ticks", "boolean" },
    { "bare", "boolean" },
    { "book", "table" },
    { "filter", "string" },
    { "search", "string" },
    { "order", "string" },
    { "open", "table" },
    { "hidden", "table" },
    { "chosen", "number|false" },
    { "lit", "table|false" },
    { "reveal", "boolean" },
    { "width", "number" },
    { "room", "number" },
}

function VGA.QuestList.create(parent, plan)
    local quests = VGA.Group.create(parent)
    quests.read_item, quests.on_choose, quests.on_tick, quests.on_hover, quests.ticks = plan.read_item, plan.on_choose, plan.on_tick, plan.on_hover, plan.ticks
    VGA.Group.update(quests, { bare = plan.bare })
    quests.list = VGA.List.create(quests, { create_row = create_row, update_row = update_row })
    quests.grid = VGA.Grid.create(quests, { columns = { "rest" }, row = 0, y = "top" })
    VGA.Plan.update_kept(quests, { filter = "open", search = "", order = "newest", open = {}, hidden = {}, chosen = false, lit = false, reveal = false }, VGA.QuestList.PLAN)
    return quests
end

function VGA.QuestList.update(quests, plan)
    VGA.Plan.update_kept(quests, plan, VGA.QuestList.PLAN)
    local kept = quests.plan
    if not (kept.width and kept.room) then return end
    quests:SetSize(kept.width, kept.room)
    VGA.Group.update(quests)
    VGA.List.update(quests.list, { items = read_items(quests), width = kept.width, room = kept.room, row_height = VGA.Scale.read_draft_size(ROW), heading = read_heading, heading_open = read_heading_open, heading_count = read_heading_count, on_heading = render_heading, reveal = kept.reveal and check_revealed or false })
    kept.reveal = false
    VGA.Grid.update(quests.grid, { rows = { { quests.list } }, width = kept.width, start = 0 })
end
