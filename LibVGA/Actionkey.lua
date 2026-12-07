-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's action key, the meta-object of every action bar (K0883, K0860): the owner on 24 November 2026 judged the key, which vga.ui/Actionbars.lua had put together by hand from the cell dress, the shimmer and the swing run, »Metaobjekt« in the register of K0863. VGA.ActionKey.create makes one protected key on the game's ActionBarButtonTemplate, on its bar's page, and owns all of it: the template's frame, slot art, slot ground and mask laid away, the icon cropped and set in by the rim, the cooldown likewise, the cell dress - a black line and the bags' bold edge -, the shimmer of a newly learned spell (K0482), the hover, press and checked fills in white at 0.15 over the icon, the hotkey in the caption face or, for the game's range dot, in Arial Narrow, since our faces lack the glyph (K0419); VGA.ActionKey.update lays it at its size and place, the line, the three-pixel edge in the slot's grey and the hotkey in its corner, as manual/view/vga-mainbar.html draws the key. The key holding the auto attack - melee's attack or a repeating shot, known by the game's IsAttackAction and IsAutoRepeatAction for its action - shows its picture as every key does (K0881): the template's red Flash is laid at alpha 0, so its blinking shows nothing, and the checked fill, which the template's additive blend lit the whole time the attack ran, is laid clear on such a key each time the template lays its flash; every other key keeps its checked look. While the attack runs, the key's swing run lays a white frame round its rim at the weapon's speed. Melee's swings cannot be heard - Forever gives addons no combat log, and registering for it blocks the addon (K0119) -, so, the owner on 24 November 2026: »er läuft einfch bis zum ende des kampfes immer gleich schnell herum. das blinken der original ui ist auch nicht tiefgründiger« (read: einfach) (K0883): from PLAYER_ENTER_COMBAT the frame runs round again and again, each round as long as the main hand's UnitAttackSpeed, read anew at each round, until PLAYER_LEAVE_COMBAT. A repeating shot's frame begins with START_AUTOREPEAT_SPELL at UnitRangedDamage's speed, begins anew at each shot the player's UNIT_SPELLCAST_SUCCEEDED names for the key's spell, and goes with STOP_AUTOREPEAT_SPELL. Nothing protected is touched in a fight. The game may keep the weapon's speed secret in a fight; the key then runs on the speed it read last while it was plain - at entering the world, a change of equipment or target -, two seconds before any, and each swing event leaves a measure of what it met in the store measures, entry swing (K0886). VGA.ActionKey.update_flare lays the key's rim in gold for 0.6 seconds and back in the slot's grey - the flare of a key that has just been given a spell's newest rank, as manual/view/vga-mainbar.html's section D draws it, A (K1268).

-- {K1268} {K1198} {K1166} {K1164} {K1163} {K1158} {K1154} {K1142} {K0886} {K0883} {K0881} {K0860} {K0482} {K0419}

local VGA = LibVGA
VGA.ActionKey = {}
local EDGE_WIDTH = 3
local SLOT_EDGE = { 0.18, 0.192, 0.22 }
local STATE_ALPHA = 0.15
local FLARE_SECONDS = 0.6
local DOT_FONT = "Fonts\\ARIALN.TTF"
local keys = {}

local function update_hotkey_face(hotkey, text)
    if text == RANGE_INDICATOR then
        local _, size = VGA.Face.read_font("caption"):GetFont()
        hotkey:SetFont(DOT_FONT, size or 10, "OUTLINE")
    else
        hotkey:SetFontObject(VGA.Face.read_font("caption"))
    end
end

local function check_action(name, slot)
    local check = C_ActionBar and C_ActionBar[name] or _G[name]
    return slot ~= nil and check ~= nil and check(slot) and true or false
end

local function check_melee_key(key)
    return check_action("IsAttackAction", key.action)
end

local function check_ranged_key(key)
    return check_action("IsAutoRepeatAction", key.action)
end

local function check_not_ranged(key)
    return not check_ranged_key(key)
end

local function check_not_meleeing(key)
    return not (check_melee_key(key) and check_action("IsCurrentAction", key.action))
end

local function check_shot_key(key, spell)
    if not check_ranged_key(key) or (issecretvalue and issecretvalue(spell)) then return false end
    local kind, id = GetActionInfo(key.action)
    return kind == "spell" and id == spell
end

local function update_checked_look(key)
    local hidden = check_melee_key(key) or check_ranged_key(key)
    key:GetCheckedTexture():SetVertexColor(1, 1, 1, hidden and 0 or STATE_ALPHA)
end

local kept_seconds = { melee = 2, ranged = 2 }

local function read_kept(kind, seconds)
    if type(seconds) == "number" and not (issecretvalue and issecretvalue(seconds)) and seconds > 0 then kept_seconds[kind] = seconds end
    return kept_seconds[kind]
end

local function read_melee_seconds()
    return read_kept("melee", UnitAttackSpeed and (UnitAttackSpeed("player")))
end

local function read_ranged_seconds()
    return read_kept("ranged", UnitRangedDamage and (UnitRangedDamage("player")))
end

local function update_template_parts(key)
    for _, part in ipairs({ key.NormalTexture, key.SlotArt, key.SlotBackground, key.IconMask, key.Flash }) do
        if part then part:SetAlpha(0) end
    end
    if key.icon and key.IconMask then key.icon:RemoveMaskTexture(key.IconMask) end
    if key.icon then
        key.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        VGA.CellDress.update(key, { picture = key.icon, inset = EDGE_WIDTH })
    end
    if key.cooldown then VGA.CellDress.update(key, { picture = key.cooldown, inset = EDGE_WIDTH }) end
end

local function update_state_fills(key)
    for _, state in ipairs({ key:GetHighlightTexture(), key:GetPushedTexture(), key:GetCheckedTexture() }) do
        state:SetTexture("Interface\\Buttons\\WHITE8X8")
        state:SetVertexColor(1, 1, 1, STATE_ALPHA)
        state:SetAllPoints(key.icon)
    end
end

VGA.ActionKey.PLAN = {
    { "name", "string" },
    { "index", "number" },
    { "command", "string" },
    { "size", "number" },
    { "across", "number" },
    { "down", "number" },
}

function VGA.ActionKey.create(bar, plan)
    local name, index, command = plan.name, plan.index, plan.command
    local key = CreateFrame("CheckButton", name .. index, bar, "ActionBarButtonTemplate")
    key:SetID(index)
    key.buttonType = command
    key:SetAttribute("actionpage", bar.page)
    key:RegisterForClicks("AnyUp")
    key.command = command .. index
    if key.HotKey then hooksecurefunc(key.HotKey, "SetText", update_hotkey_face) end
    if key.UpdateHotkeys then key:UpdateHotkeys(command) end
    update_template_parts(key)
    VGA.CellDress.create(key, { line = -8, edge = 6 })
    VGA.PointerTip.create(key)
    VGA.Shimmer.create(key)
    VGA.Shimmer.delete(key)
    update_state_fills(key)
    if key.UpdateFlash then hooksecurefunc(key, "UpdateFlash", update_checked_look) end
    key.vga_swing_run = VGA.SwingRun.create(key, { thickness = EDGE_WIDTH })
    key.vga_actionkey = {}
    keys[#keys + 1] = key
    return key
end

function VGA.ActionKey.update(key, plan)
    VGA.Plan.update_kept(key.vga_actionkey, plan, VGA.ActionKey.PLAN)
    local size, across, down = key.vga_actionkey.plan.size, key.vga_actionkey.plan.across, key.vga_actionkey.plan.down
    if not size then return end
    local radius = 2 * EDGE_WIDTH
    key:SetSize(size, size)
    key:ClearAllPoints()
    key:SetPoint("TOPLEFT", key:GetParent(), "TOPLEFT", across, -down)
    VGA.CellDress.update(key, { radius = radius, thickness = EDGE_WIDTH, colour = SLOT_EDGE })
    if key.HotKey then
        update_hotkey_face(key.HotKey, key.HotKey:GetText())
        key.HotKey:ClearAllPoints()
        key.HotKey:SetPoint("TOPRIGHT", key, "TOPRIGHT", -VGA.Scale.read_draft_size(4), -VGA.Scale.read_draft_size(2))
    end
end

local function update_rim(key, colour)
    VGA.CellDress.update(key, { thickness = EDGE_WIDTH, colour = colour })
end

function VGA.ActionKey.update_flare(key)
    update_rim(key, VGA.COLOURS.gold)
    C_Timer.After(FLARE_SECONDS, function() update_rim(key, SLOT_EDGE) end)
end

local function render_swing(run, seconds, read_next)
    VGA.SwingRun.update(run, { seconds = seconds, read_next = read_next or false })
end

local function update_swing_stopped(run)
    VGA.SwingRun.update(run, { stopped = true })
end

local SWING_EVENTS = {
    PLAYER_ENTER_COMBAT = { check_melee_key, render_swing, read_melee_seconds, read_melee_seconds },
    PLAYER_LEAVE_COMBAT = { check_not_ranged, update_swing_stopped },
    START_AUTOREPEAT_SPELL = { check_ranged_key, render_swing, read_ranged_seconds },
    STOP_AUTOREPEAT_SPELL = { check_not_meleeing, update_swing_stopped },
    UNIT_SPELLCAST_SUCCEEDED = { check_shot_key, render_swing, read_ranged_seconds },
}

local function write_swing_measure(event, matched, seconds)
    VGA.Settings.write_store("measures", "swing", event .. " · " .. matched .. " keys · " .. tostring(seconds) .. " s")
end

local function update_swing_runs(event, spell)
    local plan = SWING_EVENTS[event]
    local layer, seconds, matched = plan[2], plan[3] and plan[3](), 0
    for _, key in ipairs(keys) do
        if plan[1](key, spell) then
            matched = matched + 1
            layer(key.vga_swing_run, seconds, plan[4])
        end
    end
    write_swing_measure(event, matched, seconds)
end

local function update_seconds_kept()
    read_melee_seconds()
    read_ranged_seconds()
end

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_ENTER_COMBAT", "PLAYER_LEAVE_COMBAT", "START_AUTOREPEAT_SPELL", "STOP_AUTOREPEAT_SPELL", "PLAYER_ENTERING_WORLD", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_TARGET_CHANGED" })
pcall(events.RegisterUnitEvent, events, "UNIT_SPELLCAST_SUCCEEDED", "player")
events:SetScript("OnEvent", function(_, event, _, _, third)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then return VGA.Safely.update("swing runs", update_swing_runs, event, third) end
    if not SWING_EVENTS[event] then return VGA.Safely.update("swing seconds", update_seconds_kept) end
    VGA.Safely.update("swing runs", update_swing_runs, event)
end)
