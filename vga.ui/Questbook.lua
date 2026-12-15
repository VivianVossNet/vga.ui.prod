-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's quest book (K1398, after K1394 and K1396): the measured life of every quest of this character, kept per character in the settings' state store quest_book under the quest's ID and read by the window »Questlog« (manual/view/vga-questlog.html, K1397). An entry holds the quest's title, level and zone as the log tells them, its words and task as the figure offered them, its objectives with their counts, whether the log holds it, and its events in order, each with the time, the player's level, the map and the place: seen (in the log when the book first met it), accepted with the giver's kind and ID, step (an objective counted on, with its index and count), failed, handed in with experience and money, abandoned (the player's own abandoning, heard by a hook after the game's call) and gone - taken from the log by the game with neither a hand-in nor an abandoning, at QUEST_REMOVED or found missing at the first reading ten seconds after entering the world. A quest gone is told by LibVGA's toast (K1018) in the quest signs' silver. Hidden quests and tasks of the game are not kept. A drop objective's tally is kept with it (entry.tallies by the objective's index, addon.write_quest_tally, fed by Questtally.lua): per kind of creature its name, kills and drops, and the seconds between the first counted event and the last, a break of more than five minutes between two events left out. One task: measure and keep; it draws nothing but that toast. Since K1402 it keeps too, for every quest the log holds, its rewards - money, experience, the items given and to choose from - and its chain, read by addon.read_quest_reward and addon.read_quest_chain with the quest selected and the selection put back (addon.read_with_quest), shared with the quest info window; and lays the window »Questlog« anew at every event it keeps. Since K1406 it keeps too a reward item's picture and quality, whether a quest is repeatable (entry.again, by addon.read_quest_colour), and the quest's text as the game's quest view tells it - its description and objective, read once by GetQuestLogQuestText with the quest selected, again after ten seconds where the game gave none yet (entry.text).

-- {K1406} {K1402} {K1398} {K1397} {K1396} {K1394}

local _, addon = ...
local VGA = LibVGA
local STORE = "quest_book"
local WAIT = 1
local SETTLE = 10
local PAUSE = 300
local KINDS = { Creature = "creature", Vehicle = "creature", GameObject = "object", Item = "item" }
local entered
local chosen
local abandoned, handed, offered = {}, {}, {}

VGA.Settings.create({ key = STORE, state = true })

local function read_plain(value)
    if value == nil or (issecretvalue and issecretvalue(value)) then return nil end
    return value
end

local function read_place()
    local map = C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    local spot = map and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, "player")
    local x, y = nil, nil
    if spot and spot.GetXY then x, y = spot:GetXY() end
    return map, read_plain(x), read_plain(y)
end

local function read_giver()
    local guid = read_plain(UnitGUID("npc"))
    local kind, rest = (guid or ""):match("^(%a+)%-(.+)$")
    if not KINDS[kind] then return nil, nil end
    return KINDS[kind], tonumber(rest:match("^[^-]*%-[^-]*%-[^-]*%-[^-]*%-(%d+)"))
end

local function read_entry(id)
    return VGA.Settings.read_store(STORE)[id] or { events = {}, objectives = {} }
end

local function write_event(id, kind, more)
    local entry = read_entry(id)
    local event = more or {}
    event.kind, event.at, event.level = kind, time(), UnitLevel("player")
    event.map, event.x, event.y = read_place()
    entry.events[#entry.events + 1] = event
    if kind ~= "step" then entry.state = kind end
    entry.held = kind == "seen" or kind == "accepted" or kind == "step" or kind == "failed"
    VGA.Settings.write_store(STORE, id, entry)
    if addon.update_questlog then addon.update_questlog() end
end

local function render_gone(id)
    local title = read_entry(id).title or ""
    VGA.Toast.render({ head = VGA.TEXTS.quest_title, line = string.format(VGA.TEXTS.quest_toast_gone, title), picture = VGA.MEDIA .. VGA.Sign.read_picture("question", "silver"), kind = "quest" })
end

local function write_gone(id)
    write_event(id, "gone")
    render_gone(id)
end

local function write_removed(id)
    local entry = VGA.Settings.read_store(STORE)[id]
    if not entry or not entry.held or handed[id] then return end
    if abandoned[id] then return write_event(id, "abandoned") end
    write_gone(id)
end

local function write_objectives(entry, id)
    local stepped = {}
    for index, objective in ipairs(C_QuestLog.GetQuestObjectives(id) or {}) do
        local kept = entry.objectives[index] or {}
        local have = read_plain(objective.numFulfilled) or 0
        if kept.have and have > kept.have then stepped[#stepped + 1] = { index = index, have = have } end
        entry.objectives[index] = { text = read_plain(objective.text), kind = read_plain(objective.type), have = have, need = read_plain(objective.numRequired), done = objective.finished == true }
    end
    return stepped
end

local function read_reward_items(count, read)
    local items = {}
    for index = 1, read_plain(count) or 0 do
        local name, picture, number, quality, _, item = read(index)
        items[index] = { id = read_plain(item), name = read_plain(name), count = read_plain(number) or 1, picture = read_plain(picture), quality = read_plain(quality) }
    end
    return items
end

local function read_reward_whole(reward)
    for _, list in ipairs({ reward.items, reward.choices }) do
        for _, item in ipairs(list) do
            if not item.name then return false end
        end
    end
    return true
end

local function read_reward_selected(id)
    local count, choices = _G["GetNumQuestLogRewards"], _G["GetNumQuestLogChoices"]
    local money, experience = _G["GetQuestLogRewardMoney"], _G["GetQuestLogRewardXP"]
    local reward = { money = money and read_plain(money(id)), experience = experience and read_plain(experience()) }
    reward.items = count and _G["GetQuestLogRewardInfo"] and read_reward_items(count(id), _G["GetQuestLogRewardInfo"]) or {}
    reward.choices = choices and _G["GetQuestLogChoiceInfo"] and read_reward_items(choices(id, true), _G["GetQuestLogChoiceInfo"]) or {}
    reward.whole, reward.at = read_reward_whole(reward), time()
    return reward
end

function addon.read_with_quest(id, read)
    local log = C_QuestLog
    if not (log.SetSelectedQuest and log.GetSelectedQuest) then return nil end
    local kept = log.GetSelectedQuest()
    log.SetSelectedQuest(id)
    local done, answer = pcall(read, id)
    log.SetSelectedQuest(kept or 0)
    return done and answer or nil
end

function addon.read_quest_reward(id)
    return addon.read_with_quest(id, read_reward_selected)
end

function addon.read_quest_chain(id, map)
    local lines = _G["C_QuestLine"]
    local line = map and lines and lines.GetQuestLineInfo and lines.GetQuestLineInfo(id, map)
    if not (line and read_plain(line.questLineID)) then return nil end
    return { id = line.questLineID, name = read_plain(line.questLineName) }
end

local function read_text_selected()
    local description, objective = GetQuestLogQuestText()
    return { description = read_plain(description), objective = read_plain(objective), at = time() }
end

local function write_text(entry, id)
    local text = entry.text
    if not GetQuestLogQuestText or (text and (text.description or time() - (text.at or 0) < SETTLE)) then return end
    entry.text = addon.read_with_quest(id, read_text_selected) or text
end

local function write_reward(entry, id)
    local reward = entry.reward
    if reward and (reward.whole or time() - (reward.at or 0) < SETTLE) then return end
    entry.reward = addon.read_quest_reward(id) or reward
    entry.chain = entry.chain or addon.read_quest_chain(id, (read_place()))
end

local function write_log_entry(log, zone)
    local id = log.questID
    local entry = read_entry(id)
    local met = entry.held or handed[id]
    entry.title, entry.level, entry.zone = read_plain(log.title) or entry.title, read_plain(log.level), zone
    entry.again = addon.read_quest_colour(id, read_plain(log.frequency)) == "blue"
    local stepped = write_objectives(entry, id)
    write_reward(entry, id)
    write_text(entry, id)
    VGA.Settings.write_store(STORE, id, entry)
    if not met then write_event(id, "seen") end
    for _, step in ipairs(stepped) do write_event(id, "step", step) end
    if entry.state ~= "failed" and C_QuestLog.IsFailed and C_QuestLog.IsFailed(id) then write_event(id, "failed") end
end

local function read_log()
    local found, zone = {}, nil
    for index = 1, C_QuestLog.GetNumQuestLogEntries() or 0 do
        local log = C_QuestLog.GetInfo(index)
        if log and log.isHeader then
            zone = read_plain(log.title)
        elseif log and log.questID and not log.isHidden and not log.isTask then
            found[log.questID] = true
            write_log_entry(log, zone)
        end
    end
    return found
end

local function write_missing(found)
    if not entered or time() - entered < SETTLE then return end
    entered = nil
    for id, entry in pairs(VGA.Settings.read_store(STORE)) do
        if entry.held and not found[id] then write_gone(id) end
    end
end

local function update_log()
    write_missing(read_log())
end

local function update_offered()
    local id = GetQuestID and GetQuestID()
    if not id or id == 0 then return end
    offered[id] = { words = read_plain(GetQuestText and GetQuestText()), task = read_plain(GetObjectiveText and GetObjectiveText()) }
end

local function update_accepted(first, second)
    local id = second or first
    local kind, giver = read_giver()
    local entry = read_entry(id)
    local told = offered[id] or {}
    entry.words, entry.task = told.words or entry.words, told.task or entry.task
    entry.title = C_QuestLog.GetTitleForQuestID and read_plain(C_QuestLog.GetTitleForQuestID(id)) or entry.title
    VGA.Settings.write_store(STORE, id, entry)
    handed[id], abandoned[id], offered[id] = nil, nil, nil
    write_event(id, "accepted", { giver_kind = kind, giver = giver })
end

local function update_handed(id, experience, money)
    handed[id] = true
    write_event(id, "handed", { experience = read_plain(experience), money = read_plain(money) })
end

local function update_removed(id)
    C_Timer.After(WAIT, function() VGA.Safely.update("quest book removed", write_removed, id) end)
end

local function update_entered()
    entered = time()
end

local function update_chosen()
    chosen = C_QuestLog.GetAbandonQuest and C_QuestLog.GetAbandonQuest()
end

local function update_abandoned()
    if chosen then abandoned[chosen] = true end
end

local function update_tally_time(tally)
    local now = time()
    tally.first = tally.first or now
    if tally.last and now - tally.last <= PAUSE then tally.seconds = tally.seconds + now - tally.last end
    tally.last = now
end

function addon.write_quest_tally(id, index, creature, kills, drops)
    local entry = read_entry(id)
    entry.tallies = entry.tallies or {}
    local tally = entry.tallies[index] or { seconds = 0, kinds = {} }
    local kind = tally.kinds[creature.id] or { name = creature.name, kills = 0, drops = 0 }
    kind.name, kind.kills, kind.drops = kind.name or creature.name, kind.kills + kills, kind.drops + drops
    tally.kinds[creature.id], entry.tallies[index] = kind, tally
    update_tally_time(tally)
    VGA.Settings.write_store(STORE, id, entry)
end

function addon.read_quest_book()
    return VGA.Settings.read_store(STORE)
end

function addon.read_quests_gone()
    local count = 0
    for _, entry in pairs(VGA.Settings.read_store(STORE)) do
        if entry.state == "gone" then count = count + 1 end
    end
    return count
end

if C_QuestLog.SetAbandonQuest and C_QuestLog.AbandonQuest then
    hooksecurefunc(C_QuestLog, "SetAbandonQuest", function() VGA.Safely.update("quest book chosen", update_chosen) end)
    hooksecurefunc(C_QuestLog, "AbandonQuest", function() VGA.Safely.update("quest book abandoned", update_abandoned) end)
end

local HEARD = { PLAYER_ENTERING_WORLD = update_entered, QUEST_LOG_UPDATE = update_log, QUEST_DETAIL = update_offered, QUEST_ACCEPTED = update_accepted, QUEST_TURNED_IN = update_handed, QUEST_REMOVED = update_removed }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_ENTERING_WORLD", "QUEST_LOG_UPDATE", "QUEST_DETAIL", "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED" })
events:SetScript("OnEvent", function(_, event, first, second, third) VGA.Safely.update("quest book " .. event, HEARD[event], first, second, third) end)
