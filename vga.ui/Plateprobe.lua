-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: a probe, to come down once it is read (K1357): the owner saw players of the other side without a nameplate. Whenever the mouse comes over a player of another faction than the player's own, it keeps in the store »measures« (plate_other_side, the last eight readings) what the game tells of that unit - its reaction, whether it is a friend, attackable, flagged for PvP, its selection colour -, whether the game hands out a nameplate for it, whether that plate carries ours and which of its two forms shows with which name, and the game's setting for enemy plates. Further (K1357's second reading): every setting of the game whose name holds »nameplate«, with its value, at each entry into the world (plate_settings, by ConsoleGetAllCommands), and how often the game hands out a forbidden plate - one no addon may touch - for a player of the other side (plate_forbidden). Third (K1371): with each reading every plate on the screen is gone through for his, beside the game's answer for the mouse, and whether he stands within 28 yards, the game showing players' plates to 40 only; and every plate the game hands out for a player of the other side is counted (plate_handed). Nothing is drawn or changed; the readings are read from the PC's saved variables after a reload.

-- {K1371} {K1357}

local VGA = LibVGA
local KEPT = 8
local lines = {}
local forbidden = 0
local handed = 0

local function read_word(value)
    if issecretvalue and issecretvalue(value) then return "secret" end
    return tostring(value)
end

local function read_plate_words(unit)
    local owner = C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateForUnit(unit)
    if not owner then return "plate none" end
    local ours = owner.vga
    if not ours then return "plate handed, ours none" end
    local friend = ours.friend
    return "plate handed, ours shown " .. read_word(ours:IsShown()) .. ", friend form " .. read_word(friend and friend:IsShown()) .. ", name set " .. read_word(friend and friend.name:GetText() ~= nil) .. ", alpha " .. read_word(owner:GetAlpha())
end

local function read_on_screen(unit)
    local plates, his = C_NamePlate and C_NamePlate.GetNamePlates and C_NamePlate.GetNamePlates() or {}, false
    for _, plate in ipairs(plates) do
        local token = plate.unitToken or plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
        local same = token and UnitIsUnit(token, unit)
        if not (issecretvalue and issecretvalue(same)) and same then his = true end
    end
    return "plates on screen " .. #plates .. ", his among them " .. read_word(his) .. ", within 28 yd " .. read_word(CheckInteractDistance(unit, 1))
end

local function read_unit_words(unit)
    local red, green, blue = UnitSelectionColor(unit, true)
    return "reaction " .. read_word(UnitReaction(unit, "player")) .. ", friend " .. read_word(UnitIsFriend("player", unit)) .. ", attackable " .. read_word(UnitCanAttack("player", unit))
        .. ", pvp " .. read_word(UnitIsPVP(unit)) .. ", colour " .. read_word(red) .. " " .. read_word(green) .. " " .. read_word(blue)
end

local function check_other_side(unit)
    if not (UnitExists(unit) and UnitIsPlayer(unit)) then return false end
    local theirs, ours = UnitFactionGroup(unit), UnitFactionGroup("player")
    if issecretvalue and (issecretvalue(theirs) or issecretvalue(ours)) then return false end
    return theirs ~= ours
end

local function write_reading()
    if not check_other_side("mouseover") then return end
    table.insert(lines, 1, date("%H:%M:%S") .. " " .. read_unit_words("mouseover") .. "; " .. read_plate_words("mouseover") .. "; " .. read_on_screen("mouseover") .. "; nameplateShowEnemies " .. read_word(GetCVar("nameplateShowEnemies")))
    lines[KEPT + 1] = nil
    VGA.Settings.write_store("measures", "plate_other_side", table.concat(lines, " | "))
end

local function write_settings()
    local list, found = _G["ConsoleGetAllCommands"], {}
    if not list then return VGA.Settings.write_store("measures", "plate_settings", "ConsoleGetAllCommands is missing") end
    for _, entry in ipairs(list()) do
        local name = entry.command or ""
        if name:lower():find("nameplate", 1, true) then found[#found + 1] = name .. "=" .. read_word(GetCVar(name)) end
    end
    table.sort(found)
    VGA.Settings.write_store("measures", "plate_settings", table.concat(found, " "))
end

local function write_forbidden(unit)
    if not check_other_side(unit) then return end
    forbidden = forbidden + 1
    VGA.Settings.write_store("measures", "plate_forbidden", "other side's players handed a forbidden plate: " .. forbidden)
end

local function write_handed(unit)
    if not check_other_side(unit) then return end
    handed = handed + 1
    VGA.Settings.write_store("measures", "plate_handed", date("%H:%M:%S") .. " other side's players handed a plate: " .. handed .. ", the last " .. read_unit_words(unit))
end

local HEARD = {
    UPDATE_MOUSEOVER_UNIT = write_reading, PLAYER_ENTERING_WORLD = write_settings, FORBIDDEN_NAME_PLATE_UNIT_ADDED = write_forbidden, NAME_PLATE_UNIT_ADDED = write_handed,
}

local events = CreateFrame("Frame")
for name in pairs(HEARD) do pcall(events.RegisterEvent, events, name) end
events:SetScript("OnEvent", function(_, event, unit)
    VGA.Safely.update("plate probe", HEARD[event], unit)
end)
