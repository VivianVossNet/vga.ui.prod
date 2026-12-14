-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's window »Questlog« as manual/view/vga-questlog.html draws A with the warning line (K1397), a composition judged once and built as if many (K1399): LibVGA's window of a fixed size, 780 by 520 draft pixels of body; at its left LibVGA's search bar - the field »Quest suchen« beside the choice Alle, Laufend, Fertig, Weg, as the bar lays them -, beneath it in red the count of quests gone without cause while there is one, and LibVGA's list in a group, the quests of the quest book (Questbook.lua, K1398) under their zones as the list's headings, the quests the log holds first, then the newest; each row LibVGA's item row with the quest's sign - the silver »?« while it runs, the gold »?« once it is ready -, its title, and at its right its level and state, a quest gone in red, one handed in or abandoned greyed. At its right the chosen quest's page in LibVGA's scrolling body: title, level, zone and the day it was accepted, the task as the figure gave it, »Ziele« - each objective as the game words it and beneath a drop objective its tally: minutes, creatures and the best source, then each kind of creature with kills, drops and chance, the best in gold -, and »Verlauf«, each event with its day, time and place. The foot tells the count of quests and »Nur dieser Charakter«. Made by one maker and laid by one layer from a plan - the book, the filter, the search, the chosen quest -; it reads nothing of the game itself. Opened and closed by addon.update_questlog_shown - with a quest's ID opened at that quest, as the tracker's click on a quest's name does, and closed where it shows that quest already -: by the button in the quest tracker's head (K1400) and by the key of the game's quest log, taken over out of a fight to a button of ours (SetOverrideBindingClick on TOGGLEQUESTLOG, K1401), so that the game's quest log on its map does not open beside ours; with »Karte des Spiels« on (the setting game_map) the key and the click stay the game's. One task: show the quest book.

-- {K1401} {K1400} {K1399} {K1398} {K1397}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local WIDTH, HEIGHT, LEFT, ROW, SIDE, GAP = 780, 520, 330, 34, 14, 10
local FILTERS = { "all", "running", "done", "away" }
local SIGNS = { running = "silver", ready = "gold" }
local RED = { gone = true, failed = true }
local COMMAND = "TOGGLEQUESTLOG"
local questlog
local toggle = CreateFrame("Button", "VGAQuestlogToggle")

local function read_state(entry)
    if not entry.held then return entry.state or "gone" end
    if entry.state == "failed" then return "failed" end
    local done = #entry.objectives > 0
    for _, objective in ipairs(entry.objectives) do done = done and objective.done end
    return done and "ready" or "running"
end

local function read_newest(entry)
    local last = entry.events[#entry.events]
    return last and last.at or 0
end

local function check_wanted(entry, plan)
    local state = read_state(entry)
    local kept = plan.filter == "all" or (plan.filter == "running" and entry.held) or (plan.filter == "done" and state == "handed") or (plan.filter == "away" and not entry.held and state ~= "handed")
    local search = (plan.search or ""):lower()
    return kept and (search == "" or (entry.title or ""):lower():find(search, 1, true) ~= nil)
end

local function check_before(first, second)
    if first.zone ~= second.zone then return first.zone < second.zone end
    if first.entry.held ~= second.entry.held then return first.entry.held == true end
    return read_newest(first.entry) > read_newest(second.entry)
end

local function read_items(plan)
    local found, items = {}, {}
    for id, entry in pairs(plan.book) do
        if check_wanted(entry, plan) then found[#found + 1] = { id = id, entry = entry, zone = entry.zone or "" } end
    end
    table.sort(found, check_before)
    for index, item in ipairs(found) do
        if index == 1 or found[index - 1].zone ~= item.zone then items[#items + 1] = { heading = item.zone } end
        items[#items + 1] = item
    end
    return items
end

local function read_heading(item)
    return item.heading
end

local function read_day(at)
    return date("%d.%m.", at)
end

local function read_note(entry)
    local state, texts = read_state(entry), VGA.TEXTS
    local words = texts["questlog_state_" .. state]
    if not entry.held then words = words .. " " .. read_day(read_newest(entry)) end
    return (entry.level and entry.level .. " · " or "") .. words, RED[state] and colours.red or colours.quiet
end

local function render_chosen(line)
    questlog.on_choose(line.quest)
end

local function create_row(parent)
    local line = VGA.ItemRow.create(parent, { choosable = true, lit = true, on_click = render_chosen })
    line.note = VGA.Text.create(line, { kind = "small", colour = colours.quiet, across = "RIGHT", lines = 1 })
    line.grid = VGA.Grid.create(line, { columns = { "rest" }, padding = { 0, 12, 0, 0 }, row = ROW, x = "right" })
    return line
end

local function update_row(line, item)
    local entry, pad, width = item.entry, VGA.Scale.read_draft_size(12), questlog.list_width
    local state = read_state(entry)
    local words, colour = read_note(entry)
    line.quest = item.id
    VGA.Text.update(line.note, { words = words, colour = colour, width = 0 })
    VGA.Grid.update(line.grid, { rows = { { line.note } }, width = width, start = 0 })
    local picture = SIGNS[state] and VGA.MEDIA .. VGA.Sign.read_picture("question", SIGNS[state]) or false
    VGA.ItemRow.update(line, { item = { icon = picture, name = entry.title or "", taken = not entry.held and not RED[state] }, left = 0, right = width - line.note:GetStringWidth() - 2 * pad })
    VGA.ItemRow.update(line, { chosen = questlog.plan.chosen == item.id })
end

local function read_text(pool, plan)
    pool.used = pool.used + 1
    local text = pool.texts[pool.used] or VGA.Text.create(pool.parent, { kind = "small", across = "LEFT" })
    pool.texts[pool.used] = text
    VGA.Text.update(text, { kind = plan.kind or "small", colour = plan.colour or colours.ink, words = plan.words, lines = plan.lines or 1, across = "LEFT", width = plan.width or 0, shown = true })
    return text
end

local function update_pool_rest(pool)
    for index = pool.used + 1, #pool.texts do VGA.Text.update(pool.texts[index], { shown = false }) end
    pool.used = 0
end

local function read_tally_figures(tally)
    local kills, best, kinds = 0, nil, {}
    for _, kind in pairs(tally.kinds) do
        kills = kills + kind.kills
        kinds[#kinds + 1] = kind
        if kind.drops > 0 and (not best or kind.drops / math.max(kind.kills, 1) > best.drops / math.max(best.kills, 1)) then best = kind end
    end
    table.sort(kinds, function(first, second) return first.kills > second.kills end)
    return kills, best, kinds
end

local function read_kind_row(pool, kind, best)
    local texts = VGA.TEXTS
    local colour = kind == best and colours.gold or colours.label
    local chance = kind.drops > 0 and string.format(texts.questlog_one_in, math.max(1, math.floor(kind.kills / kind.drops + 0.5))) or "–"
    return { read_text(pool, { words = kind.name or texts.questlog_unknown, colour = colour }), read_text(pool, { words = tostring(kind.kills), colour = colour }), read_text(pool, { words = tostring(kind.drops), colour = colour }), read_text(pool, { words = chance, colour = colour }) }
end

local function read_tally_rows(pool, tally, rows)
    local texts = VGA.TEXTS
    local kills, best, kinds = read_tally_figures(tally)
    local minutes = math.floor(tally.seconds / 60 + 0.5)
    local sum = best and string.format(texts.questlog_tally, minutes, kills, best.name or texts.questlog_unknown) or string.format(texts.questlog_tally_none, minutes, kills)
    rows[#rows + 1] = { read_text(pool, { words = sum }) }
    local head = {}
    for index, key in ipairs({ "questlog_kind", "questlog_kills", "questlog_drops", "questlog_chance" }) do head[index] = read_text(pool, { kind = "caption", colour = colours.quiet, words = VGA.Text.read_capitals(texts[key]) }) end
    rows[#rows + 1] = head
    for _, kind in ipairs(kinds) do rows[#rows + 1] = read_kind_row(pool, kind, best) end
end

local function read_goal_rows(pool, entry)
    local rows = {}
    for index, objective in ipairs(entry.objectives) do
        rows[#rows + 1] = { read_text(pool, { words = objective.text or "", colour = objective.done and colours.green or colours.ink }) }
        local tally = entry.tallies and entry.tallies[index]
        if tally then read_tally_rows(pool, tally, rows) end
    end
    return rows
end

local function read_place_words(event)
    if not (event.x and event.y) then return "" end
    return string.format("%.1f / %.1f", event.x * 100, event.y * 100)
end

local function read_life_rows(pool, entry)
    local texts, rows = VGA.TEXTS, {}
    for _, event in ipairs(entry.events) do
        local words = texts["questlog_event_" .. event.kind] or event.kind
        if event.kind == "step" then words = string.format(words, event.index or 0, event.have or 0) end
        rows[#rows + 1] = { read_text(pool, { words = date("%d.%m. %H:%M", event.at), colour = colours.label }), read_text(pool, { words = words }), read_text(pool, { words = string.format(texts.questlog_level, event.level or 0) .. " · " .. read_place_words(event), colour = colours.label }) }
    end
    return rows
end

local function read_head_rows(page, entry, inner)
    local texts = VGA.TEXTS
    local first = entry.events[1]
    local sub = (entry.level and string.format(texts.questlog_level, entry.level) .. " · " or "") .. (entry.zone or "") .. (first and " · " .. read_day(first.at) or "")
    local rows = { { read_text(page, { kind = "title", colour = colours.gold, words = entry.title or "", width = inner }) }, { read_text(page, { colour = colours.quiet, words = sub, width = inner }) } }
    if entry.task or entry.words then rows[#rows + 1] = { read_text(page, { kind = "body", colour = colours.label, words = entry.task or entry.words, lines = 4, width = inner }) } end
    rows[#rows + 1] = { read_text(page, { kind = "caption", colour = colours.quiet, words = VGA.Text.read_capitals(texts.questlog_goals), width = inner }) }
    return rows
end

local function update_box(box, rows, inner)
    VGA.Grid.update(box.grid, { rows = rows, width = inner, start = 0 })
    local _, height = VGA.Grid.read_size(box.grid)
    box:SetSize(inner, height)
    box:SetShown(#rows > 0)
    update_pool_rest(box)
    return #rows > 0 and { box } or nil
end

local function read_page_rows(page, entry, inner)
    local caption = VGA.Text.read_capitals(VGA.TEXTS.questlog_life)
    if not entry then
        update_box(page.goals, {}, inner)
        update_box(page.life, {}, inner)
        return { { read_text(page, { colour = colours.quiet, words = VGA.TEXTS.questlog_none, width = inner }) } }
    end
    local rows = read_head_rows(page, entry, inner)
    rows[#rows + 1] = update_box(page.goals, read_goal_rows(page.goals, entry), inner)
    rows[#rows + 1] = { read_text(page, { kind = "caption", colour = colours.quiet, words = caption, width = inner }) }
    rows[#rows + 1] = update_box(page.life, read_life_rows(page.life, entry), inner)
    return rows
end

local function update_page(page, entry, width, room)
    local inner = width - 2 * VGA.Scale.read_draft_size(SIDE)
    local rows = read_page_rows(page, entry, inner)
    update_pool_rest(page)
    VGA.Group.update(page.goals.group)
    VGA.Grid.update(page.grid, { rows = rows, width = width, start = 0 })
    local _, length = VGA.Grid.read_size(page.grid)
    VGA.Scroll.update(page.scroll, { width = width, room = room, length = length })
end

local function create_box(content, plan)
    local box = CreateFrame("Frame", nil, content)
    box.parent, box.texts, box.used = box, {}, 0
    box.grid = VGA.Grid.create(box, plan)
    return box
end

local function create_page(window)
    local page = { texts = {}, used = 0 }
    page.scroll = VGA.Scroll.create(window.body)
    page.parent = page.scroll.content
    page.grid = VGA.Grid.create(page.parent, { columns = { "rest" }, padding = { 0, SIDE, SIDE, SIDE }, row = 0, row_gap = GAP, y = "top" })
    page.goals = create_box(page.parent, { columns = { "rest", "auto", "auto", "auto" }, gap = 14, padding = { GAP, 12, GAP, 12 }, row = 0, row_gap = 6, x = { "left", "right", "right", "right" }, cut = { true } })
    page.goals.group = VGA.Group.create(page.goals)
    page.goals.group:SetAllPoints(page.goals)
    page.life = create_box(page.parent, { columns = { "auto", "auto", "rest" }, gap = 12, row = 0, row_gap = 4, cut = { [3] = true } })
    return page
end

local function create_questlog(plan)
    local texts = VGA.TEXTS
    local labels = {}
    for index, key in ipairs(FILTERS) do labels[index] = texts["questlog_" .. key] end
    local window = VGA.Window.create({ name = "VGAQuestlog", title = texts.questlog_title, foot = true, note = "" })
    window.on_choose = plan.on_choose
    window.tools = VGA.SearchBar.create(window.body, { hint = texts.questlog_search, labels = labels, on_search = plan.on_search, on_choose = plan.on_filter })
    window.warning = VGA.Text.create(window.body, { kind = "small", colour = colours.red, across = "LEFT", lines = 1 })
    window.group = VGA.Group.create(window.body)
    window.list = VGA.List.create(window.group, { create_row = create_row, update_row = update_row })
    window.page = create_page(window)
    window.grid = VGA.Grid.create(window.body, { columns = { LEFT - 2 * SIDE, "rest" }, gap = SIDE, padding = { SIDE, 0, SIDE, SIDE }, row = 0, y = "top" })
    window.group.grid = VGA.Grid.create(window.group, { columns = { "rest" }, row = 0, y = "top" })
    window.plan = {}
    return window
end

local function read_gone(book)
    local count, all = 0, 0
    for _, entry in pairs(book) do
        all = all + 1
        if entry.state == "gone" then count = count + 1 end
    end
    return count, all
end

local function update_left(window, width, room)
    local texts, gap = VGA.TEXTS, VGA.Scale.read_draft_size(GAP)
    local gone, all = read_gone(window.plan.book)
    local stack = { window.tools }
    VGA.SearchBar.update(window.tools, { width = width })
    VGA.Text.update(window.warning, { words = string.format(texts.questlog_gone, gone), width = width, shown = gone > 0 })
    if gone > 0 then stack[2] = window.warning end
    local taken = window.tools:GetHeight() + gap + (gone > 0 and VGA.Text.read_height(window.warning) + gap or 0)
    window.list_width = width
    window.group:SetSize(width, room - taken)
    VGA.Group.update(window.group)
    VGA.List.update(window.list, { items = read_items(window.plan), width = width, room = room - taken, row_height = VGA.Scale.read_draft_size(ROW), heading = read_heading, heading_left = VGA.Scale.read_draft_size(12) })
    VGA.Grid.update(window.group.grid, { rows = { { window.list } }, width = width, start = 0 })
    stack[#stack + 1] = window.group
    VGA.Window.update(window, { note = string.format(texts.questlog_count, all) .. " · " .. texts.questlog_own })
    return { stack = stack, gap = GAP }
end

local function update_questlog(window, plan)
    for key, value in pairs(plan) do window.plan[key] = value end
    local width, side = VGA.Scale.read_draft_size(WIDTH), VGA.Scale.read_draft_size(SIDE)
    local room, left = VGA.Scale.read_draft_size(HEIGHT) - 2 * side, VGA.Scale.read_draft_size(LEFT) - 2 * side
    local body = VGA.Window.read_body_width(width)
    window:SetSize(width, VGA.Window.read_frame_height(window) + VGA.Scale.read_draft_size(HEIGHT))
    VGA.Window.update(window)
    local stack = update_left(window, left, room)
    update_page(window.page, window.plan.book[window.plan.chosen], body - left - 2 * side, room)
    VGA.Grid.update(window.grid, { rows = { { stack, window.page.scroll } }, width = body, start = 0 })
    VGA.Window.update(window, { placed = true })
end

local function render_questlog(plan)
    VGA.Safely.update("questlog", update_questlog, questlog, plan)
end

local function render_chosen_quest(id)
    render_questlog({ chosen = id })
end

local function render_searched(input)
    render_questlog({ search = input:GetText() or "" })
end

local function render_filtered(_, index)
    render_questlog({ filter = FILTERS[index] or "all" })
end

function addon.render_questlog(id)
    questlog = questlog or create_questlog({ on_choose = render_chosen_quest, on_search = render_searched, on_filter = render_filtered })
    render_questlog({ book = addon.read_quest_book(), filter = questlog.plan.filter or "all", search = questlog.plan.search or "", chosen = id or questlog.plan.chosen or false })
    questlog:Show()
end

function addon.update_questlog_shown(id)
    if questlog and questlog:IsShown() and (not id or questlog.plan.chosen == id) then return questlog:Hide() end
    addon.render_questlog(id)
end

local function render_key()
    VGA.Safely.update("questlog key", addon.update_questlog_shown)
end

local function update_key()
    if InCombatLockdown() then return end
    ClearOverrideBindings(toggle)
    if VGA.Settings.read("game_map") then return end
    for _, key in ipairs({ GetBindingKey(COMMAND) }) do SetOverrideBindingClick(toggle, false, key, "VGAQuestlogToggle") end
end

toggle:SetScript("OnClick", render_key)
local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN", "UPDATE_BINDINGS", "PLAYER_REGEN_ENABLED" })
events:SetScript("OnEvent", function() VGA.Safely.update("questlog key taken", update_key) end)
