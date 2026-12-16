-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: what LibVGA reads of a unit of the game (K1154; before in LibVGA.lua and Unitframe.lua): its name, its class's colour, the colour of its level by its distance from the player's own - any unit's, the player's own, a pet's, a friend's, an enemy's alike (K1218) -, in the system the nameplates' page chose (K1217): »vga«, the owner's own and the default (K1215) - grey where a kill gives no more experience, by Blizzard's formula: from the player's level less a tenth of it less five, from 40 less a fifth less one, from 60 less nine, nothing grey up to five (K1216); green from four beneath down to it, light blue three beneath (K1359), blue one and two beneath, white at the player's level, yellow one above, orange two above, red from three, purple where the level is hidden -, or »original«, the game's own difficulty colour (GetCreatureDifficultyColor), red where the level is hidden, and the kind of its power. A bare level is coloured the same way (VGA.Unit.read_level_colour_of), its user naming the game's own reckoning for »original« - a quest's level in the quest log by GetQuestDifficultyColor (K1407).

-- {K1421} {K1407} {K1359} {K1218} {K1217} {K1216} {K1215} {K1214} {K1205} {K1154}

local VGA = LibVGA
VGA.Unit = {}
local colours = VGA.COLOURS
local STEPS = { { -4, "level_green" }, { -3, "level_light_blue" }, { -1, "level_blue" }, { 0, "level_white" }, { 1, "level_yellow" }, { 2, "level_orange" } }
local POWERS = { [0] = "power", [1] = "rage", [2] = "focus", [3] = "energy", [6] = "runic" }

function VGA.Unit.read_name(unit)
    if GetUnitName then return GetUnitName(unit, false) or "" end
    return UnitName(unit) or ""
end

function VGA.Unit.read_class_colour(unit)
    local _, class = UnitClass(unit)
    local colour = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if colour then return { colour.r, colour.g, colour.b } end
    return VGA.COLOURS.quiet
end

local function read_grey_level(player)
    if player <= 5 then return 0 end
    if player < 40 then return player - math.floor(player / 10) - 5 end
    if player < 60 then return player - math.floor(player / 5) - 1 end
    return player - 9
end

function VGA.Unit.read_level_colour_of(level, game)
    if VGA.Settings.read("plate_colours") == "original" then return VGA.Unit.read_game_level_colour(level, game) end
    return VGA.Unit.read_house_level_colour(level)
end

function VGA.Unit.read_game_level_colour(level, game)
    local colour = (game or GetCreatureDifficultyColor)(level)
    return { colour.r, colour.g, colour.b }
end

function VGA.Unit.read_house_level_colour(level)
    local player = UnitLevel("player") or level
    if level <= read_grey_level(player) then return colours.level_grey end
    for _, step in ipairs(STEPS) do
        if level - player <= step[1] then return colours[step[2]] end
    end
    return colours.level_red
end

function VGA.Unit.read_level_colour(unit)
    local level = UnitLevel(unit)
    if not level or level <= 0 then return VGA.Settings.read("plate_colours") == "original" and colours.level_red or colours.level_purple end
    return VGA.Unit.read_level_colour_of(level)
end

function VGA.Unit.read_power_kind(kind)
    return POWERS[kind] or "power"
end
