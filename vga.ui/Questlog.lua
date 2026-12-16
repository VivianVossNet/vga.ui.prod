-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's window »Questlog« as manual/view/vga-questlog-round2.html draws B (K1406, after the first round K1397), a composition judged once and built as if many (K1399): LibVGA's window of a fixed size, 780 by 520 draft pixels of body; at its left LibVGA's search bar - the field »Quest suchen« beside the choice Offen, Erledigt, eight draft pixels apart, Offen the start, Erledigt every quest the log no longer holds, handed in, gone or failed (K1423) -, beneath it in red the count of quests gone without cause while there is one, and LibVGA's list in a group, the quests of the quest book (Questbook.lua, K1398) under their zones as the list's folding headings - LibVGA's accordion label with the zone's count, a click folding it and its quests left out (K1407), at every opening the player's zone alone unfolded (K1423) -, the quests the log holds first, then the newest; each row LibVGA's item row with the quest's level as its figure alone (K1424) or, as the settings choose, a framed chip, in the colours chosen there - ours, the game's or white -, a quest done or handed in with LibVGA's green tick in its place (K1421, manual/view/vga-questlog-options.html) and its name in yellow, sky blue for a repeatable quest. At its right the chosen quest's page in LibVGA's scrolling body, first the quest on aged parchment as manual/view/vga-questlog-paper.html draws B (K1408, K1422) - LibVGA's fold card on ground paper without a head (K1409) -: the title in the parchment's ink, the level on a dark chip, the zone and chain as small labels and, for a quest the log no longer holds, its state with its day; the quest's objective in bold, three lines of the game's quest text with »Ganzen Text lesen« to unfold it whole, kept in the window's plan; and after a fine line the rewards - the items given as LibVGA's cells, experience and money, »Eins nach Wahl:« and the items to choose from. Beneath it LibVGA's fold cards (K1407): »Nächster Schritt« in gold - the open objectives as the quest tracker shows them, each LibVGA's objective row with its bead in the quest's colour, its count and the bar beneath (K1410), every block apart from its neighbours - an objective 16 draft pixels below the last, the tally's line and Questie's badge 8 below the bar, the table's head 12 below the line above it and its rows 8 below it (K1411) -, beneath a drop objective its tally (minutes, creatures and the best source, then each kind of creature with kills, drops and chance, the best in gold) or Questie's chances, or, all done or none to do, whom to go to, the quest's own objective or »Bereit zur Abgabe« -, for a quest no longer held »Ziele« with all its objectives, fulfilled where it was handed in (K1428); and folded »Geber und Reihe« - its quests before and after LibVGA's gold link buttons: one in the book chosen in the list, its filter and zone open and the list scrolled to it, one never taken shown on the page by what Questie knows, its state »nie angenommen« (K1429) - and »Verlauf«, each event with its day, time and place, their folding kept in the window's plan. The foot tells the count of quests and »Nur dieser Charakter« and offers »Quest abbrechen« where the game allows it, abandoning after LibVGA's confirm dialog by the game's own sequence (K1402); left of it, for a quest the log holds that may be shared, in a group and out of a fight, the game's own share button - the game's quest window opened at the chosen quest by its own ShowQuest, veiled by LibVGA's veil with its ShareButton kept, at our window's scale above it and laid by a grid on our foot, as the trade window shows the game's gold field -, since the game blocks QuestLogPushQuest from an addon (K1412, K1413); it is closed and unveiled when the quest cannot be shared or our window closes. Made by one maker and laid by one layer from a plan - the book, the filter, the search, the chosen quest, the folds -; it reads nothing of the game itself. Opened and closed by addon.update_questlog_shown - with a quest's ID opened at that quest, as the tracker's click on a quest's name does, and closed where it shows that quest already -: by the button in the quest tracker's head (K1400) and by the key of the game's quest log, taken over out of a fight to a button of ours (SetOverrideBindingClick on TOGGLEQUESTLOG, K1401), so that the game's quest log on its map does not open beside ours; with »Karte des Spiels« on (the setting game_map) the key and the click stay the game's. While our book has not measured a part of the page, Questie's facts stand in its place where Questie is installed (Questiefacts.lua, K1403) - the giver, the hand-in and the chain in »Geber und Reihe«, beneath a drop objective without our tally the creatures with Questie's chance, the hand-in as the next step, the rewards where the game gave none -, the page that uses them marked once, by LibVGA's framed chip »DATEN: QUESTIE« at the foot's left before »29 Quests · Nur dieser Charakter«, no card carrying it (K1404, K1426). With »Weitere Karten« off on the settings page »Quests«, where its group »Questlog« also sets the level's form and colours (K1421), the page shows the quest's text and its map alone. One task: show the quest book. Beneath »Nächster Schritt«, in a fold card of its own »Ort« as wide as the page and 140 draft pixels high, as manual/view/vga-questlog-map.html B draws it (K1417, after A of K1414), the quest's place as LibVGA's map excerpt (K1415), the minimap's tiles alone at every depth (K1418): for a quest the log holds, the game's pictures about the middle of its area as C_QuestLog.GetQuestsOnMap names it on the player's map, the next waypoint's or a map the book met it on, the area as the excerpt's tiles with no sign in it (K0967, K0968) - Questie's places of the objective's sources, else the game's point as three by three tiles, centred on the game's area or the middle of Questie's places (K1416) -, 1000 yards of the continent across, one scale as the minimap's (K1419); done or without an area, about Questie's hand-in; the »?« at Questie's hand-in, silver until done, gold then; the player's arrow while in that zone; the zone's name; a click on it opens our world map there (K1430).

-- {K1452} {K1436} {K1431} {K1430} {K1429} {K1428} {K1426} {K1424} {K1423} {K1422} {K1421} {K1419} {K1418} {K1417} {K1416} {K1414} {K1411} {K1410} {K1409} {K1408} {K1407} {K1406} {K1404} {K1403} {K1402} {K1401} {K1400} {K1399} {K1398} {K1397}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local WIDTH, HEIGHT, LEFT, SIDE, GAP, CELL, SPACING = 780, 520, 330, 14, 10, 30, 3
local ROOM = { apart = 16, head = 12, under = 8 }
local MAP_HEIGHT, MAP_YARDS = 140, 1000
local FILTERS = { "open", "closed" }
local TOOLS_GAP = 8
local DONE = { ready = true, handed = true }
local CARDS = { "sheet", "next", "place", "who", "life" }
local RED = { gone = true, failed = true }
local COMMAND = "TOGGLEQUESTLOG"
local OVER_STRATA = "FULLSCREEN"
local questlog
local toggle = CreateFrame("Button", "VGAQuestlogToggle")
VGA.Settings.create({ key = "questlog_level", default = "bare" })
VGA.Settings.create({ key = "questlog_colours", default = "vga" })
VGA.Settings.create({ key = "questlog_more", default = true })

local function read_state(entry)
    if not entry.held then return entry.state or "gone" end
    if entry.state == "failed" then return "failed" end
    local done = #entry.objectives > 0
    for _, objective in ipairs(entry.objectives) do done = done and objective.done end
    return done and "ready" or "running"
end

local function read_day(at)
    return date("%d.%m.", at)
end

local function read_level_colour(level)
    local chosen = VGA.Settings.read("questlog_colours")
    if chosen == "white" then return colours.level_white end
    if chosen == "game" then return VGA.Unit.read_game_level_colour(level, GetQuestDifficultyColor) end
    return VGA.Unit.read_house_level_colour(level)
end

local function read_level(entry)
    if not entry.level then return nil end
    return { figure = tostring(entry.level), colour = read_level_colour(entry.level) }
end

local function read_row_level(entry, state)
    local level = read_level(entry)
    if not level then return nil end
    level.bare, level.done = VGA.Settings.read("questlog_level") == "bare", DONE[state] == true
    return level
end

function addon.read_quest_item(entry)
    local state = read_state(entry)
    return { name = entry.title or "", colour = entry.again and colours.sky or colours.level_yellow, level = read_row_level(entry, state), taken = not entry.held and not RED[state] }
end

local function read_text(pool, plan)
    pool.used = pool.used + 1
    local text = pool.texts[pool.used] or VGA.Text.create(pool.parent, { kind = "small", across = "LEFT" })
    pool.texts[pool.used] = text
    VGA.Text.update(text, { kind = plan.kind or "small", colour = plan.colour or colours.ink, words = plan.words, lines = plan.lines or 1, spacing = plan.spacing or 0, across = "LEFT", width = plan.width or 0, shown = true })
    return text
end

local function render_linked(button)
    questlog.on_link(button.quest)
end

local function read_link(pool, link)
    pool.links, pool.links_used = pool.links or {}, (pool.links_used or 0) + 1
    local button = pool.links[pool.links_used] or VGA.Button.create(pool.parent, { kind = "link", words = link.name, on_click = render_linked })
    pool.links[pool.links_used] = button
    VGA.Button.update(button, { words = link.name })
    button.quest = link.id
    button:Show()
    return button
end

local function read_objective(pool, plan)
    pool.objectives, pool.objectives_used = pool.objectives or {}, (pool.objectives_used or 0) + 1
    local row = pool.objectives[pool.objectives_used] or VGA.ObjectiveRow.create(pool.parent)
    pool.objectives[pool.objectives_used] = row
    VGA.ObjectiveRow.update(row, plan)
    row:Show()
    return row
end

local function read_chip(pool, plan)
    pool.chips, pool.chips_used = pool.chips or {}, (pool.chips_used or 0) + 1
    local chip = pool.chips[pool.chips_used] or VGA.Chip.create(pool.parent)
    pool.chips[pool.chips_used] = chip
    VGA.Chip.update(chip, { kind = plan.kind or "source", arrow = false, framed = plan.framed ~= false, figure = plan.figure or VGA.TEXTS.data .. ": QUESTIE", colour = plan.colour or false, ground = plan.ground or false })
    chip:Show()
    return chip
end

local function read_cell(pool, item)
    pool.cells, pool.cells_used = pool.cells or {}, (pool.cells_used or 0) + 1
    local cell = pool.cells[pool.cells_used] or VGA.Cell.create(pool.parent, { kind = "slot", item = true })
    pool.cells[pool.cells_used] = cell
    local found = C_Item and item.id and C_Item.GetItemIconByID
    local quality = C_Item and item.id and C_Item.GetItemQualityByID
    VGA.Cell.update(cell, { size = VGA.Scale.read_draft_size(CELL), shows = { picture = item.picture or found and found(item.id), quality = item.quality or quality and quality(item.id), count = item.count, link = item.id and "item:" .. item.id } })
    cell:Show()
    return cell
end

local function update_pool_rest(pool)
    for index = pool.used + 1, #pool.texts do VGA.Text.update(pool.texts[index], { shown = false }) end
    for index = (pool.chips_used or 0) + 1, #(pool.chips or {}) do pool.chips[index]:Hide() end
    for index = (pool.cells_used or 0) + 1, #(pool.cells or {}) do pool.cells[index]:Hide() end
    for index = (pool.objectives_used or 0) + 1, #(pool.objectives or {}) do pool.objectives[index]:Hide() end
    for index = (pool.links_used or 0) + 1, #(pool.links or {}) do pool.links[index]:Hide() end
    pool.used, pool.chips_used, pool.cells_used, pool.objectives_used, pool.links_used = 0, 0, 0, 0, 0
end

local function check_more_kills(first, second)
    return first.kills > second.kills
end

local function read_tally_figures(tally)
    local kills, best, kinds = 0, nil, {}
    for _, kind in pairs(tally.kinds) do
        kills = kills + kind.kills
        kinds[#kinds + 1] = kind
        if kind.drops > 0 and (not best or kind.drops / math.max(kind.kills, 1) > best.drops / math.max(best.kills, 1)) then best = kind end
    end
    table.sort(kinds, check_more_kills)
    return kills, best, kinds
end

local function read_kind_row(pool, kind, best)
    local texts = VGA.TEXTS
    local colour = kind == best and colours.gold or colours.label
    local chance = kind.drops > 0 and string.format(texts.questlog_one_in, math.max(1, math.floor(kind.kills / kind.drops + 0.5))) or "–"
    return { read_text(pool, { words = kind.name or texts.questlog_unknown, colour = colour }), read_text(pool, { words = tostring(kind.kills), colour = colour }), read_text(pool, { words = tostring(kind.drops), colour = colour }), read_text(pool, { words = chance, colour = colour }) }
end

local function write_gap(rows, gap)
    rows.gaps = rows.gaps or {}
    rows.gaps[#rows + 1] = gap
end

local function read_tally_rows(pool, tally, rows)
    local texts = VGA.TEXTS
    local kills, best, kinds = read_tally_figures(tally)
    local minutes = math.floor(tally.seconds / 60 + 0.5)
    local sum = best and string.format(texts.questlog_tally, minutes, kills, best.name or texts.questlog_unknown) or string.format(texts.questlog_tally_none, minutes, kills)
    write_gap(rows, ROOM.under)
    rows[#rows + 1] = { read_text(pool, { words = sum }) }
    write_gap(rows, ROOM.head)
    local head = {}
    for index, key in ipairs({ "questlog_kind", "questlog_kills", "questlog_drops", "questlog_chance" }) do head[index] = read_text(pool, { kind = "caption", colour = colours.quiet, words = VGA.Text.read_capitals(texts[key]) }) end
    rows[#rows + 1] = head
    write_gap(rows, ROOM.under)
    for _, kind in ipairs(kinds) do rows[#rows + 1] = read_kind_row(pool, kind, best) end
end

local function read_questie_drop(facts, objective)
    if not (facts and objective.kind == "item" and objective.text) then return nil end
    for _, drop in ipairs(facts.drops or {}) do
        if drop.name and #drop.sources > 0 and objective.text:find(drop.name, 1, true) then return drop end
    end
    return nil
end

local function read_questie_rows(pool, drop, rows)
    local texts = VGA.TEXTS
    write_gap(rows, ROOM.head)
    rows[#rows + 1] = { read_text(pool, { kind = "caption", colour = colours.quiet, words = VGA.Text.read_capitals(texts.questlog_kind) }), read_text(pool, { words = "" }), read_text(pool, { words = "" }), read_text(pool, { kind = "caption", colour = colours.quiet, words = VGA.Text.read_capitals(texts.questlog_chance) }) }
    write_gap(rows, ROOM.under)
    for index, source in ipairs(drop.sources) do
        local colour = index == 1 and colours.gold or colours.label
        rows[#rows + 1] = { read_text(pool, { words = source.name or texts.questlog_unknown, colour = colour }), read_text(pool, { words = "" }), read_text(pool, { words = "" }), read_text(pool, { words = string.format("%.0f %%", source.chance), colour = colour }) }
    end
end

local function read_figure_words(figure)
    local map = figure.map and C_Map.GetMapInfo(figure.map)
    local place = figure.x and string.format("%.1f / %.1f", figure.x * 100, figure.y * 100) or ""
    return (figure.name or "?") .. (map and map.name and " · " .. map.name or "") .. (place ~= "" and " " .. place or "")
end

local function read_goal_rows(pool, entry, facts, inner)
    local rows, level = {}, read_level(entry)
    local colour, font, handed = level and level.colour or colours.quiet, VGA.Face.read_font("body"), entry.state == "handed"
    for index, objective in ipairs(entry.objectives) do
        if not (entry.held and objective.done) then
            if #rows > 0 then write_gap(rows, ROOM.apart) end
            local need = objective.need or 0
            rows[#rows + 1] = { read_objective(pool, { words = addon.render_objective_text(objective.text), have = handed and need or objective.have or 0, need = need, done = handed or objective.done == true, colour = colour, font = font, width = inner }) }
            local tally, drop = entry.tallies and entry.tallies[index], read_questie_drop(facts, objective)
            if tally then read_tally_rows(pool, tally, rows) elseif drop then read_questie_rows(pool, drop, rows) end
        end
    end
    return rows
end

local function read_step_rows(pool, entry, facts, inner)
    local rows = read_goal_rows(pool, entry, facts, inner)
    if #rows > 0 or not entry.held then return rows, false end
    local texts, taker = VGA.TEXTS, facts and facts.taker
    if taker then
        rows[1] = { read_text(pool, { kind = "body", words = string.format(texts.questlog_go_to, taker.name or "?"), width = inner }) }
        rows[2] = { read_text(pool, { colour = colours.quiet, words = read_figure_words(taker), width = inner }) }
        return rows, true
    end
    local objective = #entry.objectives == 0 and entry.text and entry.text.objective
    rows[1] = { read_text(pool, { kind = "body", words = objective or texts.questlog_ready, lines = 3, width = inner }) }
    return rows, false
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

local function read_who_rows(pool, facts)
    local texts, rows, lines = VGA.TEXTS, {}, {}
    if not facts then return rows end
    if facts.giver then lines[#lines + 1] = { texts.questlog_from, read_figure_words(facts.giver) } end
    if facts.taker then lines[#lines + 1] = { texts.questlog_to, read_figure_words(facts.taker) } end
    for index, line in ipairs(lines) do rows[index] = { read_text(pool, { colour = colours.quiet, words = line[1] }), read_text(pool, { words = line[2] }) } end
    for index, link in ipairs(facts.before or {}) do rows[#rows + 1] = { read_text(pool, { colour = colours.quiet, words = index == 1 and texts.questlog_before or "" }), read_link(pool, link) } end
    if facts.after then rows[#rows + 1] = { read_text(pool, { colour = colours.quiet, words = texts.questlog_after }), read_link(pool, facts.after) } end
    return rows
end

local function read_text_rows(card, entry, inner, rows)
    local texts, text, whole = VGA.TEXTS, entry.text or {}, questlog.plan.folds.text == true
    local pool, description = card.box, text.description or entry.task or entry.words
    if text.objective then rows[#rows + 1] = { read_text(pool, { kind = "bold", colour = colours.parchment_ink, words = text.objective, lines = 4, spacing = VGA.Scale.read_draft_size(SPACING), width = inner }) } end
    card.more:SetShown(description ~= nil)
    if not description then return end
    rows[#rows + 1] = { read_text(pool, { kind = "body", colour = colours.parchment_ink, words = description, lines = whole and 12 or 3, width = inner }) }
    VGA.Button.update(card.more, { words = whole and texts.questlog_less or texts.questlog_more })
    rows[#rows + 1] = { card.more }
end

local function update_cells(box, items)
    local cells = {}
    for index, item in ipairs(items) do
        if index > 6 then break end
        cells[index] = read_cell(box, item)
    end
    VGA.Grid.update(box.grid, { rows = { cells }, width = false, start = 0 })
    local width, height = VGA.Grid.read_size(box.grid)
    box:SetSize(math.max(width, 1), math.max(height, 1))
    box:SetShown(#cells > 0)
    update_pool_rest(box)
    return #cells > 0 and box or nil
end

local function read_questie_reward(entry, facts)
    return not entry.reward and facts and (facts.experience or facts.money) and true or false
end

local function read_reward_rows(card, entry, facts)
    local texts, rows, words = VGA.TEXTS, {}, {}
    local pool, reward = card.box, entry.reward or (read_questie_reward(entry, facts) and { experience = facts.experience, money = facts.money }) or {}
    rows[#rows + 1] = { update_cells(card.given, reward.items or {}) }
    if (reward.experience or 0) > 0 then words[1] = string.format(texts.questlog_experience, reward.experience) end
    if (reward.money or 0) > 0 then words[#words + 1] = VGA.Money.read_text(reward.money, { kind = "small" }) end
    if #words > 0 then rows[#rows + 1] = { read_text(pool, { colour = colours.parchment_ink, words = table.concat(words, "  ·  ") }) } end
    local choices = update_cells(card.chosen, reward.choices or {})
    if choices then
        rows[#rows + 1] = { read_text(pool, { colour = colours.parchment_ink, words = string.format(texts.questlog_choice, "") }) }
        rows[#rows + 1] = { choices }
    end
    for index = #rows, 1, -1 do
        if #rows[index] == 0 then table.remove(rows, index) end
    end
    return rows
end

local function read_meta_row(pool, entry)
    local texts, row, ink = VGA.TEXTS, {}, colours.parchment_ink
    local level = read_level(entry)
    if level then row[1] = read_chip(pool, { kind = "grey", framed = false, figure = level.figure, colour = level.colour, ground = ink }) end
    if entry.zone then row[#row + 1] = read_chip(pool, { kind = "grey", framed = false, figure = entry.zone, colour = ink }) end
    if entry.chain and entry.chain.name then row[#row + 1] = read_chip(pool, { kind = "grey", framed = false, figure = string.format(texts.questlog_chain, entry.chain.name), colour = ink }) end
    if entry.held then return row end
    local state = read_state(entry)
    row[#row + 1] = read_chip(pool, { kind = RED[state] and "red" or "grey", framed = false, figure = texts["questlog_state_" .. state] .. (#entry.events > 0 and " " .. read_day(VGA.QuestList.read_newest(entry)) or ""), colour = not RED[state] and ink or false })
    return row
end

local function update_box(box, rows, inner)
    VGA.Grid.update(box.grid, { rows = rows, row_gaps = rows.gaps or false, width = inner, start = 0 })
    local _, height = VGA.Grid.read_size(box.grid)
    box:SetSize(inner, height)
    box:SetShown(#rows > 0)
    update_pool_rest(box)
    return height
end

local function read_map_pictures(canvas)
    return addon.read_map_pictures(canvas, questlog.map_continent)
end

local function read_map_marks(map, continent, taker, complete)
    local marks, texts = {}, VGA.TEXTS
    local across, down
    if taker and taker.map then across, down = addon.read_map_world_point(taker.map, taker.x, taker.y, continent) end
    if across then marks[1] = { kind = complete and "QuestTurn" or "QuestTurnOpen", across = across, down = down, card = { taker.name or texts.map_quest_turn, texts.map_quest_turn } } end
    local here = C_Map.GetBestMapForUnit("player")
    local spot = here == map and C_Map.GetPlayerMapPosition(here, "player")
    local x, y
    if spot then x, y = addon.read_map_world_point(here, spot.x, spot.y, continent) end
    if x then marks[#marks + 1] = { kind = "Me", across = x, down = y, facing = GetPlayerFacing and GetPlayerFacing() or 0 } end
    return marks
end

local function render_map_clicked(excerpt)
    addon.render_world_map_at(questlog.map_continent, excerpt.plan.across, excerpt.plan.down)
end

local function read_map_plan(id, entry, facts, width)
    local complete = C_QuestLog.IsComplete and C_QuestLog.IsComplete(id) == true
    local map, x, y, game = addon.read_quest_centre(id, entry, facts, complete)
    local plane = map and x and addon.read_map_plane(map)
    if not plane then return nil end
    local across, down = addon.read_map_world_point(map, x, y, plane.continent)
    local zone, yards = C_Map.GetMapInfo(map), C_Map.GetMapWorldSize(plane.continent.id)
    if (yards or 0) <= 0 then return nil end
    questlog.map_continent = plane.continent
    return {
        width = width, height = VGA.Scale.read_draft_size(MAP_HEIGHT), ground = colours.group_ground, aspect = plane.aspect, across = across, down = down,
        zoom = width * yards / (MAP_YARDS * plane.aspect), read_pictures = read_map_pictures,
        area = addon.read_quest_area(id, facts, plane.continent, { across, down, game }, complete), grid = addon.read_map_grid(plane.continent),
        marks = read_map_marks(map, plane.continent, facts and facts.taker, complete), words = zone and zone.name or false, on_click = render_map_clicked,
    }
end

local function read_place_rows(card, entry, facts, inner)
    local plan = entry.held and read_map_plan(questlog.plan.chosen, entry, facts, inner)
    card.map:SetShown(plan and true or false)
    if not plan then return {} end
    VGA.MapExcerpt.update(card.map, plan)
    return { { card.map } }
end

local function read_sheet_rows(card, entry, inner, facts)
    local rows = { { read_text(card.box, { kind = "title", colour = colours.parchment_ink, words = entry.title or "", width = inner }) } }
    update_box(card.meta, { read_meta_row(card.meta, entry) }, inner)
    rows[2] = { card.meta }
    read_text_rows(card, entry, inner, rows)
    local rewards = read_reward_rows(card, entry, facts)
    card.line:SetShown(#rewards > 0)
    card.line:SetWidth(inner)
    if #rewards > 0 then rows[#rows + 1] = { card.line } end
    for _, row in ipairs(rewards) do rows[#rows + 1] = row end
    return rows
end

local function update_card(page, key, rows, plan)
    local card = page.cards[key]
    card:SetShown(#rows > 0)
    plan.height = update_box(card.box, rows, plan.width - 2 * VGA.Scale.read_draft_size(SIDE))
    if #rows == 0 then return nil end
    VGA.FoldCard.update(card, plan)
    return { card }
end

local function read_cards(page, entry, inner, facts)
    local texts, folds = VGA.TEXTS, questlog.plan.folds
    local body, cards = inner - 2 * VGA.Scale.read_draft_size(SIDE), {}
    cards[1] = update_card(page, "sheet", read_sheet_rows(page.cards.sheet, entry, body, facts), { word = false, ground = "paper", paper = "aged", width = inner })
    local more = VGA.Settings.read("questlog_more")
    local steps, went = read_step_rows(page.cards.next.box, entry, facts, body)
    if not more then steps = {} end
    cards[#cards + 1] = update_card(page, "next", steps, { word = entry.held and texts.questlog_next or texts.questlog_goals, accent = entry.held and colours.gold or false, width = inner })
    cards[#cards + 1] = update_card(page, "place", read_place_rows(page.cards.place, entry, facts, body), { word = texts.questlog_place, width = inner })
    local who = more and read_who_rows(page.cards.who.box, facts) or {}
    cards[#cards + 1] = update_card(page, "who", who, { word = texts.questlog_questie_head, open = folds.who == true, width = inner })
    cards[#cards + 1] = update_card(page, "life", more and read_life_rows(page.cards.life.box, entry) or {}, { word = texts.questlog_life, open = folds.life == true, width = inner })
    page.questie = (more and went) or #who > 0 or read_questie_reward(entry, facts)
    return cards
end

local function update_cards_hidden(page)
    for _, key in ipairs(CARDS) do
        page.cards[key]:Hide()
        update_box(page.cards[key].box, {}, 0)
    end
    page.cards.place.map:Hide()
end

local function read_page_rows(page, entry, inner, facts)
    if not entry then
        update_cards_hidden(page)
        update_box(page.cards.sheet.meta, {}, inner)
        return { { read_text(page, { colour = colours.quiet, words = VGA.TEXTS.questlog_none, width = inner }) } }
    end
    return read_cards(page, entry, inner, facts)
end

local function update_pools_started(page)
    local sheet = page.cards.sheet
    local pools = { page, sheet.meta, sheet.given, sheet.chosen }
    for _, key in ipairs(CARDS) do pools[#pools + 1] = page.cards[key].box end
    for _, pool in ipairs(pools) do pool.used, pool.chips_used, pool.cells_used, pool.objectives_used, pool.links_used = 0, 0, 0, 0, 0 end
    page.questie = false
end

local function update_page(page, entry, width, room, facts)
    local inner = width - 2 * VGA.Scale.read_draft_size(SIDE)
    update_pools_started(page)
    local rows = read_page_rows(page, entry, inner, facts)
    update_pool_rest(page)
    VGA.Grid.update(page.grid, { rows = rows, width = width, start = 0 })
    local _, length = VGA.Grid.read_size(page.grid)
    VGA.Scroll.update(page.scroll, { width = width, room = room, length = length })
end

local function create_pool(box, plan)
    box.parent, box.texts, box.used = box, {}, 0
    box.grid = VGA.Grid.create(box, plan)
    return box
end

local function create_box(content, plan)
    return create_pool(CreateFrame("Frame", nil, content), plan)
end

local BOXES = {
    place = { columns = { "rest" }, row = 0 },
    next = { columns = { "rest", "auto", "auto", "auto" }, gap = 14, row = 0, row_gap = 6, x = { "left", "right", "right", "right" }, cut = { true } },
    sheet = { columns = { "rest" }, row = 0, row_gap = 8 },
    who = { columns = { "auto", "rest" }, gap = 10, row = 0, row_gap = 4, cut = { [2] = true } },
    life = { columns = { "auto", "auto", "rest" }, gap = 12, row = 0, row_gap = 4, cut = { [3] = true } },
}

local CELLS = { columns = { "auto", "auto", "auto", "auto", "auto", "auto" }, gap = 8, row = 0 }

local function render_card_toggled(card)
    questlog.plan.folds[card.key] = not questlog.plan.folds[card.key]
    questlog.on_choose(questlog.plan.chosen)
end

local function render_text_toggled()
    questlog.plan.folds.text = not questlog.plan.folds.text
    questlog.on_choose(questlog.plan.chosen)
end

local function create_card(page, key)
    local card = VGA.FoldCard.create(page.parent, { on_toggle = render_card_toggled })
    card.key = key
    card.box = create_pool(card.body, BOXES[key])
    if key == "place" then card.map = VGA.MapExcerpt.create(card.body) end
    if key ~= "sheet" then return card end
    card.meta = create_box(card.body, { columns = { "auto", "auto", "auto", "auto" }, gap = 6, row = 0 })
    card.more = VGA.Button.create(card.body, { kind = "ink", words = VGA.TEXTS.questlog_more, on_click = render_text_toggled })
    card.line = VGA.Hairline.create(card.body, { kind = "paper" })
    card.given = create_box(card.body, CELLS)
    card.chosen = create_box(card.body, CELLS)
    return card
end

local function create_page(window)
    local page = { texts = {}, used = 0, cards = {} }
    page.scroll = VGA.Scroll.create(window.body)
    page.parent = page.scroll.content
    page.grid = VGA.Grid.create(page.parent, { columns = { "rest" }, padding = { 0, SIDE, SIDE, SIDE }, row = 0, row_gap = GAP, y = "top" })
    for _, key in ipairs(CARDS) do page.cards[key] = create_card(page, key) end
    return page
end

local function check_shared(window, id)
    local log, entry = C_QuestLog, window.plan.book[id]
    if not (entry and entry.held == true and QuestLogPopupDetailFrame) or InCombatLockdown() then return false end
    return log.IsPushableQuest and log.IsPushableQuest(id) == true and IsInGroup() == true or false
end

local function update_share_ended(window)
    local popup = QuestLogPopupDetailFrame
    if not (popup and window.share_strata) then return end
    VGA.GameVeil.update_ended(popup)
    VGA.GameVeil.update(popup, { kept = false })
    popup:SetFrameStrata(window.share_strata)
    popup:SetScale(1)
    window.share_strata = nil
end

local function update_share_placed(window, popup)
    local share, abandon, foot = popup.ShareButton, window.foot.buttons[1], window.foot
    popup:SetScale(window:GetEffectiveScale() / UIParent:GetEffectiveScale())
    popup:SetFrameStrata(OVER_STRATA)
    local across, down = share:GetLeft() - popup:GetLeft(), popup:GetTop() - share:GetTop()
    local left = abandon:GetLeft() - foot:GetLeft() - VGA.Scale.read_draft_size(GAP) - share:GetWidth()
    local top = foot:GetTop() - (abandon:GetTop() + abandon:GetBottom()) / 2 - share:GetHeight() / 2
    VGA.Grid.update(window.share_grid, { rows = { { popup } }, padding = { { pixels = top - down }, 0, 0, { pixels = left - across } }, width = false })
end

local function update_share(window, id)
    local popup = QuestLogPopupDetailFrame
    if not check_shared(window, id) then return update_share_ended(window) end
    if popup.questID ~= id or not popup:IsShown() then popup:ShowQuest(id) end
    window.share_strata = window.share_strata or popup:GetFrameStrata()
    VGA.GameVeil.update(popup, { kept = popup.ShareButton, veiled = true })
    update_share_placed(window, popup)
end

local function render_share_ended()
    update_share_ended(questlog)
end

local function create_questlog(plan)
    local texts = VGA.TEXTS
    local labels = {}
    for index, key in ipairs(FILTERS) do labels[index] = texts["questlog_" .. key] end
    local window = VGA.Window.create({ name = "VGAQuestlog", title = texts.questlog_title, note = "", buttons = {
        { words = texts.questlog_abandon, kind = "plain", on_click = plan.on_abandon },
    } })
    window.on_choose, window.on_link = plan.on_choose, plan.on_link
    window.tools = VGA.SearchBar.create(window.body, { hint = texts.questlog_search, labels = labels, on_search = plan.on_search, on_choose = plan.on_filter, gap = TOOLS_GAP })
    window.warning = VGA.Text.create(window.body, { kind = "small", colour = colours.red, across = "LEFT", lines = 1 })
    window.quests = VGA.QuestList.create(window.body, { read_item = addon.read_quest_item, on_choose = plan.on_choose })
    window.plan = { folds = {}, open = {} }
    window.page = create_page(window)
    window.grid = VGA.Grid.create(window.body, { columns = { LEFT - 2 * SIDE, "rest" }, gap = SIDE, padding = { SIDE, 0, SIDE, SIDE }, row = 0, y = "top" })
    window.share_grid = VGA.Grid.create(window.foot, { columns = { "auto" }, row = 0, x = "left", y = "top" })
    VGA.Window.update(window, { on_close = render_share_ended })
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
    VGA.SearchBar.update(window.tools, { width = width, chosen = window.plan.filter == "closed" and 2 or 1 })
    VGA.Text.update(window.warning, { words = string.format(texts.questlog_gone, gone), width = width, shown = gone > 0 })
    if gone > 0 then stack[2] = window.warning end
    local taken = window.tools:GetHeight() + gap + (gone > 0 and VGA.Text.read_height(window.warning) + gap or 0)
    local kept = window.plan
    VGA.QuestList.update(window.quests, { book = kept.book, filter = kept.filter, search = kept.search, open = kept.open, chosen = kept.chosen, reveal = kept.reveal == true, width = width, room = room - taken })
    kept.reveal = false
    stack[#stack + 1] = window.quests
    VGA.Window.update(window, { note = string.format(texts.questlog_count, all) .. " · " .. texts.questlog_own })
    return { stack = stack, gap = GAP }
end

local function update_acts(window, id)
    local log, entry = C_QuestLog, window.plan.book[id]
    local held = entry and entry.held == true
    window.foot.buttons[1]:SetShown(held and log.CanAbandonQuest and log.CanAbandonQuest(id) == true or false)
end

local function update_questlog(window, plan)
    for key, value in pairs(plan) do window.plan[key] = value end
    update_acts(window, window.plan.chosen)
    local width, side = VGA.Scale.read_draft_size(WIDTH), VGA.Scale.read_draft_size(SIDE)
    local room, left = VGA.Scale.read_draft_size(HEIGHT) - 2 * side, VGA.Scale.read_draft_size(LEFT) - 2 * side
    local body = VGA.Window.read_body_width(width)
    window:SetSize(width, VGA.Window.read_frame_height(window) + VGA.Scale.read_draft_size(HEIGHT))
    VGA.Window.update(window)
    local stack = update_left(window, left, room)
    local chosen = window.plan.chosen
    update_page(window.page, window.plan.book[chosen] or (chosen and addon.read_questie_entry(chosen)), body - left - 2 * side, room, window.plan.questie)
    VGA.Window.update(window, { badge = window.page.questie and { kind = "source", word = VGA.TEXTS.data .. ": QUESTIE", framed = true } or false })
    VGA.Grid.update(window.grid, { rows = { { stack, window.page.scroll } }, width = body, start = 0 })
    VGA.Window.update(window, { placed = true })
    update_share(window, window.plan.chosen)
end

local function render_questlog(plan)
    local chosen = plan.chosen
    if chosen == nil then chosen = questlog.plan.chosen end
    plan.questie = addon.read_questie_quest(chosen) or false
    VGA.Safely.update("questlog", update_questlog, questlog, plan)
end

local function render_chosen_quest(id)
    render_questlog({ chosen = id })
end

local function render_link(id)
    local entry = questlog.plan.book[id]
    if not entry then return render_questlog({ chosen = id }) end
    questlog.plan.open[entry.zone or ""] = true
    render_questlog({ chosen = id, filter = entry.held and "open" or "closed", reveal = true })
end

local function render_searched(input)
    render_questlog({ search = input:GetText() or "" })
end

local function render_filtered(_, index)
    render_questlog({ filter = FILTERS[index] or "open" })
end

local function read_abandon_items()
    C_QuestLog.SetAbandonQuest()
    local names = {}
    for _, item in ipairs(C_QuestLog.GetAbandonQuestItems and C_QuestLog.GetAbandonQuestItems() or {}) do names[#names + 1] = C_Item.GetItemNameByID(item) or tostring(item) end
    return table.concat(names, ", ")
end

local function read_abandoned()
    C_QuestLog.SetAbandonQuest()
    C_QuestLog.AbandonQuest()
    return true
end

local function render_abandoned()
    addon.read_with_quest(questlog.asked, read_abandoned)
end

local function render_abandon()
    local texts, id = VGA.TEXTS, questlog.plan.chosen
    local entry, items = questlog.plan.book[id] or {}, addon.read_with_quest(id, read_abandon_items) or ""
    local question = string.format(texts.questlog_abandon_ask, entry.title or "") .. (items ~= "" and " " .. string.format(texts.questlog_abandon_items, items) or "")
    questlog.asked = id
    VGA.Confirm.render({ title = texts.questlog_abandon, question = question, word = texts.questlog_abandon, safe = true, on_confirm = render_abandoned })
end

local function render_abandon_safely()
    VGA.Safely.update("questlog abandon", render_abandon)
end

local function write_option(key, value)
    VGA.Settings.write(key, value)
    addon.update_questlog()
end

local function write_level_form(_, index)
    write_option("questlog_level", index == 2 and "bare" or "framed")
end

local function write_level_colours(_, index)
    write_option("questlog_colours", ({ "vga", "game", "white" })[index])
end

local function write_more_cards(_, on)
    write_option("questlog_more", on)
end

function addon.create_questlog_rows(page)
    local texts, read = VGA.TEXTS, VGA.Settings.read
    local chosen = ({ vga = 1, game = 2, white = 3 })[read("questlog_colours")] or 1
    local members = {
        VGA.Row.create(page, { label = texts.questlog_level_form, control = VGA.Choice, plan = { labels = { texts.questlog_framed, texts.questlog_bare }, chosen = read("questlog_level") == "bare" and 2 or 1, on_choose = write_level_form } }),
        VGA.Row.create(page, { label = texts.questlog_colours, control = VGA.Choice, plan = { labels = { texts.level_vga, texts.questlog_game, texts.questlog_white }, chosen = chosen, on_choose = write_level_colours } }),
        VGA.Row.create(page, { label = texts.questlog_more_cards, tip = texts.questlog_next .. " · " .. texts.questlog_questie_head .. " · " .. texts.questlog_life, control = VGA.Switch, plan = { on = read("questlog_more"), on_change = write_more_cards } }),
    }
    local rows = { VGA.Row.create(page, { label = texts.questlog_title, kind = "heading", members = members }) }
    for _, member in ipairs(members) do rows[#rows + 1] = member end
    return rows
end

function addon.update_questlog()
    if questlog and questlog:IsShown() then render_questlog({ book = addon.read_quest_book() }) end
end

function addon.render_questlog(id)
    questlog = questlog or create_questlog({ on_choose = render_chosen_quest, on_link = render_link, on_search = render_searched, on_filter = render_filtered, on_abandon = render_abandon_safely })
    if not questlog:IsShown() then questlog.plan.open = { [GetZoneText and GetZoneText() or ""] = true } end
    render_questlog({ book = addon.read_quest_book(), filter = questlog.plan.filter or "open", search = questlog.plan.search or "", chosen = id or questlog.plan.chosen or false })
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
