-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: thanks for a buff (K1362): when another player lays a helpful aura on the player - a buff, or a heal that leaves one, Renew or Rejuvenation -, the game's UNIT_AURA names its caster (AuraData.sourceUnit), and a second later the player thanks that caster by the emote THANK (C_ChatInfo.PerformEmote, as the emote bar does, K1067). At most one thanks in fifteen seconds, however many buffs come between, so the wild gets every thanks and a city or a raid one in fifteen seconds (the owner's choice). Only out of a fight, where the game keeps an aura's caster secret (manual/16 R3.4); never for the player's own auras, a lasting aura without a duration such as a paladin's, a harmful one, or a caster who is no friendly player. A direct heal leaves no aura and no addon may read the combat log (R3.5), so it is not seen. The switch »Für Buffs bedanken« on Komfort, on by default (VGA.Settings auto_thank), turns it off. The game marks the emote call restricted; where it refuses, nothing happens.

-- {K1362}

local VGA = LibVGA
local THANK_GAP = 15
local THANK_DELAY = 1
local last_thanks = -THANK_GAP

local function check_secret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function check_thanked(aura)
    if check_secret(aura) or check_secret(aura.isHelpful) or check_secret(aura.duration) or check_secret(aura.sourceUnit) then return false end
    local source = aura.sourceUnit
    if not aura.isHelpful or type(aura.duration) ~= "number" or aura.duration <= 0 or type(source) ~= "string" then return false end
    return not UnitIsUnit(source, "player") and UnitIsPlayer(source) and UnitIsFriend("player", source)
end

local function read_caster(added)
    for _, aura in ipairs(added) do
        if check_thanked(aura) then
            local name = GetUnitName(aura.sourceUnit, true)
            if type(name) == "string" and not check_secret(name) then return name end
        end
    end
end

local function write_thanks(name)
    if InCombatLockdown() then return end
    C_ChatInfo.PerformEmote("THANK", name)
end

local function update_aura(_, _, _, update)
    if not VGA.Settings.read("auto_thank") or InCombatLockdown() or check_secret(update) or type(update) ~= "table" then return end
    if check_secret(update.addedAuras) or type(update.addedAuras) ~= "table" or GetTime() - last_thanks < THANK_GAP then return end
    local name = read_caster(update.addedAuras)
    if not name then return end
    last_thanks = GetTime()
    C_Timer.After(THANK_DELAY, function() write_thanks(name) end)
end

local listener = CreateFrame("Frame")
listener:RegisterUnitEvent("UNIT_AURA", "player")
listener:SetScript("OnEvent", update_aura)
