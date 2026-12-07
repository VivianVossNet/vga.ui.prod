-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: a learnt spell's newest rank put on the bars by itself (K1268, K1123): when the game says a spell was learnt, LEARNED_SPELL_IN_SKILL_LINE, and the spell book does not mark it a lower rank, every action slot holding a lower rank of a spell of the same name - by the spell book's own mark, IsSpellBookItemLowRank, hidden ranks included - is given the new one: picked up with C_Spell.PickupSpell, laid with PlaceAction, the cursor cleared, and the slot read back. Only out of a fight, so a rank learnt in one waits for PLAYER_REGEN_ENABLED; never while the cursor holds something, which waits a second and tries again; macros and other spells are left alone. Each slot given a rank is marked by the bars (addon.update_new_rank: the key's rim flares gold, then it shimmers until cast), and one toast names the spell with its rank and shows its own picture: »Neuer Rang in der Leiste«, kind other. The switch »Neuen Rang einsetzen«, on by default, turns it off; it stands on the Leisten page and on Komfort, one setting in LibVGA's defaults, the two switches kept alike (VGA.SettingsWindow.write_shared_switch, K1269).

-- {K1269} {K1268}

local _, addon = ...
local VGA = LibVGA
local ACTION_SLOTS = 180
local CURSOR_WAIT = 1
local waiting = {}
local retrying = false

local function check_low_rank(spell)
    local slot, bank = C_SpellBook.FindSpellBookSlotForSpell(spell, true)
    return slot ~= nil and C_SpellBook.IsSpellBookItemLowRank(slot, bank)
end

local function check_older(action, spell, name)
    local kind, held = GetActionInfo(action)
    return kind == "spell" and held ~= spell and C_Spell.GetSpellName(held) == name and check_low_rank(held)
end

local function write_rank(action, spell)
    C_Spell.PickupSpell(spell)
    if GetCursorInfo() then PlaceAction(action) end
    ClearCursor()
    local _, held = GetActionInfo(action)
    return held == spell
end

local function render_toast(spell, name)
    local rank = C_Spell.GetSpellSubtext(spell)
    local line = rank and rank ~= "" and string.format("%s (%s)", name, rank) or name
    VGA.Toast.render({ head = VGA.TEXTS.new_rank_head, line = line, picture = C_Spell.GetSpellTexture(spell), kind = "other" })
end

local function update_spell(spell)
    if check_low_rank(spell) then return end
    local name, placed = C_Spell.GetSpellName(spell), false
    for action = 1, ACTION_SLOTS do
        if check_older(action, spell, name) and write_rank(action, spell) then
            addon.update_new_rank(action, spell)
            placed = true
        end
    end
    if placed then render_toast(spell, name) end
end

local function update_waiting()
    retrying = false
    if InCombatLockdown() then return end
    if GetCursorInfo() then
        retrying = true
        C_Timer.After(CURSOR_WAIT, update_waiting)
        return
    end
    for spell in pairs(waiting) do
        waiting[spell] = nil
        update_spell(spell)
    end
end

local function update_learnt(spell)
    if not VGA.Settings.read("new_rank") or (issecretvalue and issecretvalue(spell)) then return end
    waiting[spell] = true
    if not retrying then update_waiting() end
end

local HEARD = { LEARNED_SPELL_IN_SKILL_LINE = update_learnt, PLAYER_REGEN_ENABLED = update_waiting }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "LEARNED_SPELL_IN_SKILL_LINE", "PLAYER_REGEN_ENABLED" })
events:SetScript("OnEvent", function(_, event, first) VGA.Safely.update("new rank " .. event, HEARD[event], first) end)
