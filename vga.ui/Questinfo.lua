-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's quest info window, for a maintainer alone (manual/view/vga-quest-info.html A, K1182, K1185): Shift and a left click on a quest in the tracker opens LibVGA's window with the quest's facts - its ID first, then its level, the map and the player's place, its kind, its objectives, its rewards as item IDs and money, its chain -, each one line, read from the game as it tells them and cut where too long; beneath them the newest note kept for this quest and how many there are, and an input for a new one. »Notiz speichern«, or Enter, keeps the note for the account under the quest's ID with the day, the map and the place (LibVGAAccount.quest_notes), never sent anywhere from here; »Ins Protokoll« writes the facts into LibVGA's debug log, where they can be marked and copied. Nothing opens without the maintainer's mode (VGA.Maintainer.check_on). A value that comes secret is written as »?«. A composition judged once and built as an object: one maker, one layer fed by a plan, holding no state of the tracker.

-- {K1185} {K1182}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local WIDTH = 420
local SIDE = 14
local GAP = 6
local NOTE_LINES = 3
local NOTE_MOST = 255
local FACTS = { "quest_info_id", "level", "quest_info_map", "quest_info_kind", "quest_info_goals", "quest_info_reward", "quest_info_chain" }
local shown

local function read_word(value)
    if issecretvalue and issecretvalue(value) then return "?" end
    if value == nil then return "–" end
    return tostring(value)
end

local function read_place()
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local spot = map and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, "player")
    local x, y = nil, nil
    if spot and spot.GetXY then x, y = spot:GetXY() end
    return map, x, y
end

local function read_place_words(map, x, y)
    if not map then return "–" end
    if issecretvalue and (issecretvalue(x) or issecretvalue(y)) or not (x and y) then return read_word(map) end
    return string.format("%s · %.1f / %.1f", read_word(map), x * 100, y * 100)
end

local function read_kind(id)
    local log, words = C_QuestLog, {}
    local tag = log.GetQuestTagInfo and log.GetQuestTagInfo(id)
    if tag and tag.tagName then words[#words + 1] = read_word(tag.tagName) end
    if log.IsRepeatableQuest and log.IsRepeatableQuest(id) == true then words[#words + 1] = VGA.TEXTS.quest_info_repeatable end
    local group = log.GetSuggestedGroupSize and log.GetSuggestedGroupSize(id)
    if type(group) == "number" and group > 1 then words[#words + 1] = VGA.TEXTS.quest_info_group .. " " .. group end
    return #words > 0 and table.concat(words, " · ") or "–"
end

local function read_goals(id)
    local words = {}
    for _, goal in ipairs(C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives(id) or {}) do words[#words + 1] = read_word(goal.text) end
    return #words > 0 and table.concat(words, " · ") or "–"
end

local function read_items(count, read)
    local ids = {}
    for index = 1, type(count) == "number" and count or 0 do ids[#ids + 1] = read_word((select(6, read(index)))) end
    return ids
end

local function read_reward(id)
    local words = {}
    local money = _G["GetQuestLogRewardMoney"] and _G["GetQuestLogRewardMoney"](id)
    if type(money) == "number" and money > 0 then words[#words + 1] = VGA.Money.read_text(money) end
    local given, chosen = _G["GetQuestLogRewardInfo"], _G["GetQuestLogChoiceInfo"]
    local items = given and read_items(_G["GetNumQuestLogRewards"] and _G["GetNumQuestLogRewards"](id), given) or {}
    if #items > 0 then words[#words + 1] = table.concat(items, ", ") end
    local choices = chosen and read_items(_G["GetNumQuestLogChoices"] and _G["GetNumQuestLogChoices"](id), chosen) or {}
    if #choices > 0 then words[#words + 1] = "1/" .. #choices .. ": " .. table.concat(choices, ", ") end
    return #words > 0 and table.concat(words, " · ") or "–"
end

local function read_chain(id, map)
    local lines = _G["C_QuestLine"]
    local line = map and lines and lines.GetQuestLineInfo and lines.GetQuestLineInfo(id, map)
    if not line then return "–" end
    return read_word(line.questLineName) .. " (" .. read_word(line.questLineID) .. ")"
end

local function read_facts(id)
    local log = C_QuestLog
    local map, x, y = read_place()
    if log.SetSelectedQuest then log.SetSelectedQuest(id) end
    return {
        read_word(id), read_word(log.GetQuestDifficultyLevel and log.GetQuestDifficultyLevel(id)), read_place_words(map, x, y),
        read_kind(id), read_goals(id), read_reward(id), read_chain(id, map),
    }, map, x, y
end

local function read_notes(id)
    return LibVGAAccount and LibVGAAccount.quest_notes and LibVGAAccount.quest_notes[id] or {}
end

function addon.write_quest_note(id, words)
    if not id or words == nil or words == "" then return end
    local map, x, y = read_place()
    LibVGAAccount = LibVGAAccount or {}
    LibVGAAccount.quest_notes = LibVGAAccount.quest_notes or {}
    local notes = LibVGAAccount.quest_notes[id] or {}
    notes[#notes + 1] = { text = words, at = time(), map = map, x = type(x) == "number" and x or nil, y = type(y) == "number" and y or nil }
    LibVGAAccount.quest_notes[id] = notes
end

local function create_window(plan)
    local texts = VGA.TEXTS
    local window = VGA.Window.create({ name = "VGAQuestInfo", title = "", note = texts.quest_note_local, buttons = {
        { words = texts.quest_to_log, kind = "plain", on_click = plan.on_log },
        { words = texts.quest_note_save, kind = "gold", on_click = plan.on_save },
    } })
    window.facts = {}
    for index in ipairs(FACTS) do window.facts[index] = VGA.Text.create(window.body, { kind = "small", colour = colours.ink, across = "LEFT" }) end
    window.heading = VGA.Text.create(window.body, { kind = "caption", colour = colours.quiet, across = "LEFT" })
    window.newest = VGA.Text.create(window.body, { kind = "small", colour = colours.label, across = "LEFT" })
    window.newest:SetWordWrap(true)
    window.newest:SetMaxLines(NOTE_LINES)
    window.input = VGA.Input.create(window.body, { hint = texts.quest_note_hint, most = NOTE_MOST, on_enter = plan.on_save })
    window.grid = VGA.Grid.create(window.body, { columns = { "rest" }, padding = { SIDE, SIDE, SIDE, SIDE }, row = 0, row_gap = GAP, y = "top" })
    return window
end

local function update_notes(window, id, inner)
    local texts, notes = VGA.TEXTS, read_notes(id)
    local newest = notes[#notes]
    VGA.Text.update(window.heading, { words = VGA.Text.read_capitals(texts.quest_notes) .. (#notes > 0 and " · " .. #notes or ""), width = inner })
    VGA.Text.update(window.newest, { words = newest and (date("%d.%m.%Y", newest.at) .. " · " .. newest.text) or texts.quest_note_none, width = inner })
end

local function update_window(window, plan)
    local texts, inner = VGA.TEXTS, VGA.Scale.read_draft_size(WIDTH - 2 * SIDE)
    local rows = {}
    for index, key in ipairs(FACTS) do
        VGA.Text.update(window.facts[index], { words = texts[key] .. ":  " .. plan.facts[index], width = inner })
        window.facts[index]:SetWordWrap(false)
        rows[index] = { window.facts[index] }
    end
    update_notes(window, plan.id, inner)
    VGA.Input.update(window.input, { words = "", width = inner })
    for _, part in ipairs({ window.heading, window.newest, window.input }) do rows[#rows + 1] = { part } end
    VGA.Grid.update(window.grid, { rows = rows, width = VGA.Scale.read_draft_size(WIDTH), start = 0 })
    local _, height = VGA.Grid.read_size(window.grid)
    window:SetSize(VGA.Scale.read_draft_size(WIDTH), VGA.Window.read_frame_height(window) + height)
    VGA.Window.update(window)
    VGA.Window.update(window, { title = plan.title, placed = true })
end

local function render_logged()
    local lines = { read_word(shown.title) }
    for index, key in ipairs(FACTS) do lines[#lines + 1] = VGA.TEXTS[key] .. ": " .. shown.facts[index] end
    VGA.DebugWindow.render({ message = table.concat(lines, "\n") })
end

local function render_saved()
    local words = shown.window.input:GetText()
    if not words or words:match("^%s*$") then return end
    addon.write_quest_note(shown.id, words:match("^%s*(.-)%s*$"))
    update_window(shown.window, shown)
end

local function render_logged_safely()
    VGA.Safely.update("quest info log", render_logged)
end

local function render_saved_safely()
    VGA.Safely.update("quest note", render_saved)
end

function addon.render_quest_info(id)
    if not (id and VGA.Maintainer.check_on()) then return end
    shown = shown or {}
    shown.window = shown.window or create_window({ on_log = render_logged_safely, on_save = render_saved_safely })
    shown.id, shown.title = id, C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(id) or ""
    shown.facts = read_facts(id)
    update_window(shown.window, shown)
    shown.window:Show()
    shown.window:Raise()
end
