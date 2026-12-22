-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: what Questie knows of a quest, read for the window »Questlog« while our own quest book has not measured it (K1403, manual/view/vga-questlog-questie.html A): the giver and the hand-in, each with its name, map and place; the chain, the quests before and the one after, each by its ID and name, to be clicked (K1429); a quest never taken as the Questlog shows it - its name, level and zone - (addon.read_questie_entry); every drop objective's item with the creatures dropping it and Questie's chance, the best first, vendors and objects left out; the experience and the money; the quests an item serves, for the bags' mark of a quest item whose quests are all handed in (addon.read_questie_item_quests, Questie's relatedQuests, K1590). Read from Questie's own modules as installed - QuestieDB (GetQuest, GetNPC, GetItem, QueryQuestSingle, QueryItemSingle, GetItemDroprate), ZoneDB (GetUiMapIdByAreaId) and QuestXP -, only where Questie is installed and ready, at the moment the page is laid; nothing of it is kept or sent anywhere. A chance is Questie's figure in per cent, its sign dropped - the server tables mark a quest-only drop with a minus. One task: read Questie's knowledge of one quest. It reads too the places of the objective's sources - its creatures and objects and the creatures its items drop from, at most 300 -, the quest's area on the Questlog's map excerpt (K1416).

-- {K1590} {K1429} {K1416} {K1403}

local _, addon = ...
local PLACES = 300

local function read_modules()
    local loader = QuestieLoader
    if not (loader and Questie and Questie.API and Questie.API.isReady) then return nil end
    return { db = loader:ImportModule("QuestieDB"), zones = loader:ImportModule("ZoneDB"), xp = loader:ImportModule("QuestXP") }
end

local function read_figure(modules, id)
    local npc = id and modules.db:GetNPC(id)
    if not npc then return nil end
    for area, spots in pairs(npc.spawns or {}) do
        local spot = spots[1]
        if spot then return { name = npc.name, map = modules.zones:GetUiMapIdByAreaId(area), x = spot[1] / 100, y = spot[2] / 100 } end
    end
    return { name = npc.name }
end

local function read_link(modules, id)
    local name = id and id ~= 0 and modules.db.QueryQuestSingle(id, "name")
    return name and { id = id, name = name } or nil
end

local function read_links(modules, ids)
    local links = {}
    for _, id in ipairs(ids or {}) do links[#links + 1] = read_link(modules, id) end
    return #links > 0 and links or nil
end

local function write_spawns(modules, spawns, places)
    for area, spots in pairs(spawns or {}) do
        local map = modules.zones:GetUiMapIdByAreaId(area)
        for _, spot in ipairs(map and spots or {}) do
            if #places < PLACES and spot[1] >= 0 then places[#places + 1] = { map = map, x = spot[1] / 100, y = spot[2] / 100 } end
        end
    end
end

local function read_spawns(modules, kind, id)
    local found = kind == "monster" and modules.db:GetNPC(id) or kind == "object" and modules.db:GetObject(id) or nil
    return found and found.spawns
end

local function write_item_places(modules, item, places)
    for _, source in ipairs(item and item.Sources or {}) do
        if not source.Vendor then write_spawns(modules, read_spawns(modules, source.Type, source.Id), places) end
    end
end

local function read_places(modules, quest)
    local places = {}
    for _, objective in ipairs(quest.ObjectiveData or {}) do
        write_spawns(modules, read_spawns(modules, objective.Type, objective.Id), places)
        if objective.Type == "item" then write_item_places(modules, modules.db:GetItem(objective.Id), places) end
    end
    return places
end

local function check_higher(first, second)
    return first.chance > second.chance
end

local function read_sources(modules, item_id, item)
    local sources = {}
    for _, source in ipairs(item.Sources or {}) do
        local rate = source.Type == "monster" and not source.Vendor and modules.db.GetItemDroprate(item_id, source.Id)
        local npc = rate and modules.db:GetNPC(source.Id)
        if npc then sources[#sources + 1] = { name = npc.name, chance = math.abs(rate[1]) } end
    end
    table.sort(sources, check_higher)
    return sources
end

local function read_drops(modules, quest)
    local drops = {}
    for _, objective in ipairs(quest.ObjectiveData or {}) do
        local item = objective.Type == "item" and modules.db:GetItem(objective.Id)
        if item then drops[#drops + 1] = { item = objective.Id, name = item.name, sources = read_sources(modules, objective.Id, item) } end
    end
    return drops
end

local function read_reward(modules, id, facts)
    if not modules.xp then return end
    facts.experience = modules.xp.GetQuestLogRewardXP and modules.xp:GetQuestLogRewardXP(id)
    facts.money = modules.xp.GetQuestRewardMoney and modules.xp.GetQuestRewardMoney(id)
end

local function read_facts(modules, id)
    local quest = modules.db.GetQuest(id)
    if not quest then return nil end
    local starts, finisher = quest.Starts or {}, quest.Finisher or {}
    local facts = { giver = read_figure(modules, (starts.NPC or {})[1]), taker = read_figure(modules, (finisher.NPC or {})[1]), before = read_links(modules, quest.preQuestSingle) or read_links(modules, quest.preQuestGroup), after = read_link(modules, quest.nextQuestInChain), drops = read_drops(modules, quest), places = read_places(modules, quest) }
    read_reward(modules, id, facts)
    return facts
end

local function read_entry(modules, id)
    local name = modules.db.QueryQuestSingle(id, "name")
    if not name then return nil end
    local area = modules.db.QueryQuestSingle(id, "zoneOrSort")
    local zone = area and area > 0 and C_Map.GetAreaInfo and C_Map.GetAreaInfo(area) or nil
    return { title = name, level = modules.db.QueryQuestSingle(id, "questLevel"), zone = zone, held = false, state = "never", objectives = {}, events = {} }
end

function addon.read_questie_entry(id)
    local modules = id and read_modules()
    if not modules then return nil end
    local done, entry = pcall(read_entry, modules, id)
    return done and entry or nil
end

function addon.read_questie_quest(id)
    local modules = id and read_modules()
    if not modules then return nil end
    local done, facts = pcall(read_facts, modules, id)
    return done and facts or nil
end

local function read_item_quests(modules, item)
    return modules.db.QueryItemSingle(item, "relatedQuests")
end

function addon.read_questie_item_quests(item)
    local modules = item and read_modules()
    if not modules then return nil end
    local done, quests = pcall(read_item_quests, modules, item)
    return done and quests or nil
end
