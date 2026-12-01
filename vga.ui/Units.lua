-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's player frame, target frame and pet frames, each where Blizzard's own stands in the player's layout, and the target of target beside the target frame; each fills LibVGA's unit frame (VGA.UnitFrame.create, K0864): the player as the primary tier left-aligned, the target as the primary tier mirrored to it, the player's pet and the target's pet as the secondary tier mirrored below them, the target of target as the tertiary tier - a party member's row - mirrored, on a line with the target frame at its right, a place of its own to be moved (K0698). What is the game's and the place's stays here: which units have a frame, their places, Blizzard's own frames hidden, the events that fill them, the shine of a gain on the player's bars, the player's pulse in a fight or a resting place (K0551), and the target of target shown only while the game's own setting »Ziel des Ziels« (showTargetOfTarget) is on, which the units' settings switch too; the target's pet and the target of target read anew five times a second, since the game sends no events for those units (K0696).

-- {K1154} {K1146} {K0999} {K0865} {K0864} {K0789} {K0481} {K0551} {K0267} {K0268} {K0275} {K0276} {K0294} {K0297} {K0299} {K0300} {K0302} {K0329} {K0330} {K0334} {K0342} {K0345} {K0346} {K0360} {K0614} {K0724} {K0696} {K0698} {K0702} {K0717}

local _, addon = ...
local VGA = LibVGA
local frames = {}
local target_target
local SLIM = "targettarget"
local TICK = 0.2
local GAINS = {
    HEAL = "health", HEAL_CRIT = "health", PERIODIC_HEAL = "health", PERIODIC_HEAL_CRIT = "health",
    ENERGIZE = "power", PERIODIC_ENERGIZE = "power",
}

local function create_unit(unit, plan)
    plan.name, plan.unit, plan.widget = "VGAUnitFrame_" .. unit, unit, "units"
    local frame = VGA.UnitFrame.create(plan)
    frames[unit] = frame
    return frame
end

local update_target_target_shown
local update_watched_units
local update_target_target_layout

local function update_units()
    update_target_target_layout()
    for _, frame in pairs(frames) do
        if not InCombatLockdown() then
            VGA.UnitFrame.update_layout(frame)
        end
        VGA.UnitFrame.update(frame)
        VGA.UnitFrame.update_values(frame)
    end
end

local function delete_blizzard_frames()
    for _, blizzard in ipairs({ PlayerFrame, TargetFrame, PetFrame, ComboFrame }) do
        if blizzard then
            blizzard:UnregisterAllEvents()
            blizzard:Hide()
            blizzard:SetAlpha(0)
        end
    end
end

function update_target_target_shown()
    local frame = target_target
    if not frame or InCombatLockdown() then return end
    if GetCVarBool("showTargetOfTarget") then
        if not frame.unit_watched then RegisterUnitWatch(frame) end
        frame.unit_watched = true
    else
        if frame.unit_watched then UnregisterUnitWatch(frame) end
        frame.unit_watched = false
        frame:Hide()
    end
end

function update_watched_units()
    local pet = frames.targetpet
    if pet and pet:IsShown() then
        VGA.UnitFrame.update(pet)
        VGA.UnitFrame.update_values(pet)
    end
    if target_target and target_target:IsShown() then VGA.UnitFrame.update(target_target) end
end

function update_target_target_layout()
    if not target_target or InCombatLockdown() then return end
    VGA.UnitFrame.update_layout(target_target)
end

local function create_target_target()
    target_target = VGA.UnitFrame.create({ name = "VGAUnitFrame_" .. SLIM, unit = SLIM, tier = "tertiary", side = "right", widget = "units" })
    return target_target
end

function addon.update_target_target_shown()
    update_target_target_shown()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("CVAR_UPDATE")
local function update_event(event, unit)
    if event == "PLAYER_LOGIN" then
        local player = create_unit("player", { tier = "primary", side = "left", always = true, glow = true })
        VGA.Place.create(player, { key = "player", point = "CENTER", relative = PlayerFrame or UIParent, x = 0, y = 0 })
        local target = create_unit("target", { tier = "primary", side = "right", kind = true })
        VGA.Place.create(target, { key = "target", point = "CENTER", relative = TargetFrame or UIParent, x = 0, y = 0 })
        local pet = create_unit("pet", { tier = "secondary", side = "right", experience = true })
        VGA.Place.create(pet, { key = "pet", point = "TOPRIGHT", relative = player, x = 0, y = -(VGA.UnitFrame.read_cast_room() + 2 * VGA.Scale.read_size(-4)), relative_point = "BOTTOMRIGHT" })
        local target_pet = create_unit("targetpet", { tier = "secondary", side = "right" })
        VGA.Place.create(target_pet, { key = "targetpet", point = "TOPRIGHT", relative = target, x = 0, y = -(VGA.UnitFrame.read_cast_room() + 2 * VGA.Scale.read_size(-4)), relative_point = "BOTTOMRIGHT" })
        VGA.Place.create(create_target_target(), { key = SLIM, point = "LEFT", relative = target, x = VGA.Scale.read_size(0), y = 0, relative_point = "RIGHT" })
        update_target_target_shown()
        C_Timer.NewTicker(TICK, function() VGA.Safely.update("units watched", update_watched_units) end)
        delete_blizzard_frames()
        VGA.Module.create({ key = "units", title = UNITFRAME_LABEL or "Units", update = update_units })
        for _, name in ipairs({ "PLAYER_TARGET_CHANGED", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "UNIT_LEVEL", "UNIT_NAME_UPDATE", "UNIT_PORTRAIT_UPDATE", "UNIT_CLASSIFICATION_CHANGED", "PLAYER_ENTERING_WORLD", "UNIT_PET", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "UNIT_MODEL_CHANGED", "QUEST_LOG_UPDATE", "UNIT_QUEST_LOG_CHANGED", "COMBAT_TEXT_UPDATE", "PLAYER_UPDATE_RESTING", "PARTY_LEADER_CHANGED", "GROUP_ROSTER_UPDATE", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "UNIT_PET_EXPERIENCE" }) do
            pcall(events.RegisterEvent, events, name)
        end
        update_units()
        C_Timer.After(1, function() VGA.Safely.update("units portrait", update_units) end)
    elseif event == "CVAR_UPDATE" then
        update_target_target_shown()
    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_UPDATE_RESTING" then
        VGA.UnitFrame.update_glow(frames.player)
    elseif event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_ENTERING_WORLD" or event == "UNIT_PET" or event == "PLAYER_REGEN_ENABLED" or event == "QUEST_LOG_UPDATE" or event == "UNIT_QUEST_LOG_CHANGED" or event == "PARTY_LEADER_CHANGED" or event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
        VGA.UnitFrame.update_glow(frames.player)
        update_units()
    elseif event == "UNIT_PET_EXPERIENCE" then
        if frames.pet then VGA.UnitFrame.update(frames.pet) end
    elseif event == "COMBAT_TEXT_UPDATE" then
        local bar = GAINS[unit] and frames.player and frames.player[GAINS[unit]]
        if bar then VGA.Bar.render_shine(bar) end
    elseif frames[unit] then
        if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" or event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" then
            VGA.UnitFrame.update_values(frames[unit])
            if (UnitIsDeadOrGhost(unit) == true) ~= frames[unit].dead then VGA.UnitFrame.update(frames[unit]) end
        else
            VGA.UnitFrame.update(frames[unit])
        end
    end
end

events:SetScript("OnEvent", function(_, event, unit)
    VGA.Safely.update("units " .. event, update_event, event, unit)
end)
