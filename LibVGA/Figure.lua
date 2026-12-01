-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the figure of the game a window speaks with (K0839, K0848, K1136): VGA.Figure.read_name names it - the game's »npc«, else the target, since a merchant reached through its talk is not always given as »npc« -, VGA.Figure.read_title titles a window »word · name«, the word alone where no name is known, VGA.Figure.read_id reads the figure's number from its GUID, nil where it is no creature or kept secret.

-- {K1136} {K0848} {K0839}

local VGA = LibVGA
VGA.Figure = {}

function VGA.Figure.read_name()
    local name = UnitName and UnitName("npc")
    if not name or name == "" then name = UnitName and UnitName("target") end
    return name or ""
end

function VGA.Figure.read_id()
    local guid = UnitGUID and (UnitGUID("npc") or UnitGUID("target"))
    if type(guid) ~= "string" or (issecretvalue and issecretvalue(guid)) then return nil end
    local kind, id = guid:match("^(%a+)%-[^-]+%-[^-]+%-[^-]+%-[^-]+%-([^-]+)")
    if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
    return id
end

function VGA.Figure.read_title(word)
    local name = VGA.Figure.read_name()
    return name ~= "" and word .. " · " .. name or word
end
