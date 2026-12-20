-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: where a quest is to be done - a quest hidden in the map's quest bar left out (K1452) -, read once for every map that shows it (K1431): its centre - for a quest under way the game's point of it on the player's map, its next waypoint's or a map the book met it on (C_QuestLog.GetQuestsOnMap), else the middle of Questie's places of its sources; done, Questie's hand-in (K1414, K1416) - and its area on a continent's plane - Questie's places, else the game's point spreading to its neighbours, in one of four colours fixed by its number, light blue, bright green, light pink or bright yellow (K1432); none for a quest done. The Questlog's map excerpt reads one quest; our world map reads every quest the log holds on the continent in view, kept for two seconds (addon.read_quest_areas). One task: read where quests are to be done.

-- {K1452} {K1432} {K1431} {K1416} {K1414}

local _, addon = ...
local KEEP = 2
local colours = LibVGA.COLOURS
local HUES = { colours.sky, colours.area_green, colours.area_pink, colours.area_yellow }
local kept = { at = -KEEP }

local function read_area(id, entry)
    local maps = { C_Map.GetBestMapForUnit("player") }
    if C_QuestLog.GetNextWaypoint then maps[#maps + 1] = C_QuestLog.GetNextWaypoint(id) end
    for _, event in ipairs(entry.events or {}) do maps[#maps + 1] = event.map end
    for _, map in ipairs(maps) do
        for _, found in ipairs(C_QuestLog.GetQuestsOnMap(map) or {}) do
            if found.questID == id then return map, found.x, found.y end
        end
    end
    return nil
end

local function read_places_middle(places)
    local map, across, down, count = places[1].map, 0, 0, 0
    for _, place in ipairs(places) do
        if place.map == map then across, down, count = across + place.x, down + place.y, count + 1 end
    end
    return map, across / count, down / count
end

function addon.read_quest_centre(id, entry, facts, complete)
    local places, taker = facts and facts.places or {}, facts and facts.taker
    if not complete then
        local map, x, y = read_area(id, entry)
        if map then return map, x, y, true end
        if #places > 0 then return read_places_middle(places) end
    end
    if taker and taker.map then return taker.map, taker.x, taker.y, false end
    return nil
end

local function read_area_points(places, continent)
    local points = {}
    for _, place in ipairs(places) do
        local across, down = addon.read_map_world_point(place.map, place.x, place.y, continent)
        if across then points[#points + 1] = { across, down } end
    end
    return points
end

local function read_area_colour(id)
    return HUES[id % #HUES + 1]
end

function addon.read_quest_area(id, facts, continent, centre, complete)
    if complete then return false end
    local points = read_area_points(facts and facts.places or {}, continent)
    if #points > 0 then return { points = points, spread = 0, colour = read_area_colour(id) } end
    return centre[3] and { points = { centre }, spread = 1, colour = read_area_colour(id) } or false
end

local function write_quest_area(areas, id, entry, continent)
    local facts = addon.read_questie_quest(id)
    local complete = C_QuestLog.IsComplete and C_QuestLog.IsComplete(id) == true
    local map, x, y, game = addon.read_quest_centre(id, entry, facts, complete)
    local across, down = nil, nil
    if map then across, down = addon.read_map_world_point(map, x, y, continent) end
    local area = across and addon.read_quest_area(id, facts, continent, { across, down, game }, complete)
    if area then
        area.id = id
        areas[#areas + 1] = area
    end
end

local function read_areas(continent)
    local areas = {}
    for id, entry in pairs(addon.read_quest_book()) do
        if entry.held and addon.check_map_quest_shown(id) then write_quest_area(areas, id, entry, continent) end
    end
    return areas
end

function addon.update_quest_areas_dropped()
    kept.continent = nil
end

function addon.read_quest_areas(continent)
    if kept.continent == continent and GetTime() - kept.at < KEEP then return kept.areas end
    local done, areas = pcall(read_areas, continent)
    kept.continent, kept.at, kept.areas = continent, GetTime(), done and areas or {}
    return kept.areas
end
