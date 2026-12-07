-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's current tester's guide (K1240, K1242): what a tester holding a key is asked to measure in the game, written into LibVGA's guide, which the settings open under »Allgemein«. One guide at a time, changed with each open question. Now: the minimap blank in a starting area (K1263) - the five things the minimap's signs need of the game: the player's map, the continent above it, the position, the map's rectangle on the continent and the continent's world size.

-- {K1263} {K1242} {K1240}

local VGA = LibVGA
local MAP = '/dump C_Map.GetBestMapForUnit("player"), IsInInstance()'
local CHAIN = '/dump (function() local t,m={},C_Map.GetBestMapForUnit("player") while m and m>0 do local i=C_Map.GetMapInfo(m) t[#t+1]=i m=i and i.parentMapID end return t end)()'
local POSITION = '/dump C_Map.GetPlayerMapPosition(C_Map.GetBestMapForUnit("player"),"player")'
local PLANE = '/dump (function() local g,m=C_Map,C_Map.GetBestMapForUnit("player") local c=m while c and c>0 and g.GetMapInfo(c).mapType~=2 do c=g.GetMapInfo(c).parentMapID end if c and c>0 then return c,{g.GetMapRectOnMap(m,c)},{g.GetMapWorldSize(c)} end end)()'

local function write_guide()
    local texts = VGA.TEXTS
    VGA.Guide.write({ section = texts.guide_map, intro = texts.guide_map_intro, steps = {
        { words = texts.guide_map_where, command = MAP },
        { words = texts.guide_map_chain, command = CHAIN },
        { words = texts.guide_map_position, command = POSITION },
        { words = texts.guide_map_plane, command = PLANE },
    } })
end

write_guide()
