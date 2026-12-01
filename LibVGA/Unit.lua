-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: what LibVGA reads of a unit of the game (K1154; before in LibVGA.lua and Unitframe.lua): its name, its class's colour, the colour of its level by its difficulty for the player - a skull's red where the level is hidden -, and the kind of its power.

-- {K1154}

local VGA = LibVGA
VGA.Unit = {}
local SKULL = { 1, 0.1, 0.1 }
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

function VGA.Unit.read_level_colour(unit, own)
    if not UnitCanAttack("player", unit) then return own end
    local level = UnitLevel(unit)
    if not level or level <= 0 then return SKULL end
    local colour = GetCreatureDifficultyColor and GetCreatureDifficultyColor(level)
    return colour and { colour.r, colour.g, colour.b } or own
end

function VGA.Unit.read_power_kind(kind)
    return POWERS[kind] or "power"
end
