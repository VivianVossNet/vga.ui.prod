-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the quest book's drop tally, heard (K1396, K1398; manual/view/vga-questlog.html, K1397): for every drop objective still open - an objective of the kind item of a quest the log holds - how many creatures of which kind were killed and how many of them dropped its item, handed to the quest book (addon.write_quest_tally in Questbook.lua), which keeps it with the time. A kill counts once per creature, seen dead on the target or a nameplate (Forever gives no combat log, K0117), where the player may loot it (UnitIsTapDenied false) and the game says the creature belongs to an active quest (C_QuestLog.UnitIsRelatedToActiveQuest, K0321); it counts for every open drop objective, since the game does not say which quest a creature belongs to. A drop is a loot slot the game marks as a quest's item whose name stands in the objective's text, counted for the creature the slot names as its source (GetLootSourceInfo), whose kill is counted with it where it was not seen dying. One task: hear kills and quest drops and hand them on.

-- {K1398} {K1396}

local _, addon = ...
local VGA = LibVGA
local counted, looted = {}, {}

local function read_plain(value)
    if value == nil or (issecretvalue and issecretvalue(value)) then return nil end
    return value
end

local function read_creature(guid)
    guid = read_plain(guid)
    local id = guid and guid:match("^Creature%-[^-]*%-[^-]*%-[^-]*%-[^-]*%-(%d+)")
    return id and tonumber(id), guid
end

local function read_open_drops()
    local open = {}
    for id, entry in pairs(addon.read_quest_book()) do
        for index, objective in ipairs(entry.held and entry.objectives or {}) do
            if objective.kind == "item" and not objective.done then open[#open + 1] = { id = id, index = index, text = objective.text or "" } end
        end
    end
    return open
end

local function write_kill(guid, creature)
    if counted[guid] then return end
    counted[guid] = true
    for _, drop in ipairs(read_open_drops()) do addon.write_quest_tally(drop.id, drop.index, creature, 1, 0) end
end

local function update_death(unit)
    if not UnitExists(unit) or UnitIsPlayer(unit) or not UnitIsDead(unit) or UnitIsTapDenied(unit) then return end
    local id, guid = read_creature(UnitGUID(unit))
    if not id or not C_QuestLog.UnitIsRelatedToActiveQuest(unit) then return end
    write_kill(guid, { id = id, name = read_plain(UnitName(unit)) })
end

local function write_drop(name, guid, amount)
    local id = read_creature(guid)
    if not id or looted[guid .. name] then return end
    looted[guid .. name] = true
    for _, drop in ipairs(read_open_drops()) do
        if drop.text:find(name, 1, true) then
            write_kill(guid, { id = id })
            addon.write_quest_tally(drop.id, drop.index, { id = id }, 0, amount)
        end
    end
end

local function update_slot(slot)
    local _, name, count, _, _, _, quest = GetLootSlotInfo(slot)
    name = read_plain(name)
    if not quest or not name or name == "" then return end
    local sources = { GetLootSourceInfo(slot) }
    for position = 1, #sources, 2 do
        local amount = read_plain(sources[position + 1]) or 0
        write_drop(name, sources[position], amount > 0 and amount or count or 1)
    end
end

local function update_loot()
    if not GetLootSourceInfo then return end
    for slot = 1, GetNumLootItems() do update_slot(slot) end
end

local function update_heard(event, unit)
    if event == "LOOT_READY" then return update_loot() end
    if unit == "target" or (type(unit) == "string" and unit:match("^nameplate")) then update_death(unit) end
end

local events = CreateFrame("Frame")
VGA.Events.update(events, { "UNIT_HEALTH", "LOOT_READY" })
events:SetScript("OnEvent", function(_, event, unit) VGA.Safely.update("quest tally " .. event, update_heard, event, unit) end)
