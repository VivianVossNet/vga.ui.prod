-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's own pet bar: ten protected keys of our own on the pet's actions, dressed as the main bar's keys - rounded, a black line, the icon cropped, edged as the bags' slots - three pixels with gently rounded corners over the icon, the slot's grey, gold while an action is on or casts by itself -, bound to the player's own pet keys, a click taken on press and on release, as the game's setting to act on key down asks; shown while there is a pet with a bar; standing four pixels above the main bar's widget - in the forms of one and two rows the four minibars stand side by side above the bars' widget, stance, pet, emotes, work, the outer two at its edges and the pet and emote bars between them, the pet bar at the left edge where the stance bar starts when there is no stance or totem bar (K1335) so that every gap is the same at every scale, at least eight draft pixels, else the pet bar stands centred one row above the other three (addon.read_minibar_place, K1078); in the free form first left of the first bar, eight draft pixels above the stance bar, its right edge 32 from the first bar as the stance bar's (update_loose_place, K1079); its own place reckoned as if a pet were there, so a pet called in combat finds its place, the emote bar making room even in combat - , at the bars' scale, free to be placed in the edit mode. Blizzard's pet bar is put away; nothing protected is moved in a fight. Each key shows the game's tooltip of its action (K0726).

-- {K1335} {K1198} {K1175} {K1159} {K1146} {K1142} {K1079} {K1078} {K0781} {K0377} {K0726}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "petbar_way", default = "up", lays = "all" })
local KEYS = 10
local LOOSE_GAP = 32
local LOOSE_BESIDE = 8
local petbar

local read_draft = VGA.Scale.read_draft_size

local function create_key(index)
    local key = VGA.Cell.create(petbar, { kind = "key", name = "VGAPetKey" .. index, template = "SecureActionButtonTemplate" })
    key:SetAttribute("type", "pet")
    key:SetAttribute("action", index)
    key:RegisterForClicks("AnyUp", "AnyDown")
    key:RegisterForDrag("LeftButton")
    key:SetScript("OnDragStart", function() if not InCombatLockdown() then PickupPetAction(index) end end)
    key:SetScript("OnReceiveDrag", function() if not InCombatLockdown() then PickupPetAction(index) end end)
    addon.create_key_tip(key, "SetPetAction", index)
    return key
end

local function update_key(key, index)
    local name, texture, token, active, _, automatic = GetPetActionInfo(index)
    local start, duration, enabled = GetPetActionCooldown(index)
    local binding = GetBindingKey("BONUSACTIONBUTTON" .. index)
    VGA.Cell.update(key, { shows = { picture = name and (token and _G[texture] or texture) or nil, active = active or automatic, start = enabled and start or nil, duration = duration, hotkey = binding and GetBindingText(binding, 1) or "" } })
end

local function update_keys()
    for index, key in ipairs(petbar.keys) do VGA.Safely.update("pet key", update_key, key, index) end
end

local function update_layout()
    local size, gap = read_draft(30), read_draft(3)
    for _, key in ipairs(petbar.keys) do VGA.Cell.update(key, { size = size }) end
    VGA.Minibar.update(petbar, { keys = petbar.keys, size = size, gap = gap, direction = addon.bars.read_loose() and VGA.Settings.read("petbar_way") or "right" })
end

local function update_loose_place(scale)
    local first = addon.read_loose_area("bar1")
    if not (first and first:GetLeft() and VGAStancebar) then return end
    petbar.place_default = { "BOTTOMRIGHT", UIParent, "BOTTOMLEFT", (first:GetLeft() - LOOSE_GAP) / scale - VGAStancebar:GetWidth() - read_draft(LOOSE_BESIDE), first:GetBottom() / scale }
    VGA.Place.update(petbar)
end

local function update_place()
    local widget = addon.read_bars_anchor and addon.read_bars_anchor()
    if not widget or not widget:GetLeft() then return end
    local scale = VGAActionBar and VGAActionBar:GetScale() or 1
    petbar:SetScale(scale)
    if addon.bars.read_loose() then return update_loose_place(scale) end
    if VGA.Place.read_kept("petbar") then return end
    petbar:ClearAllPoints()
    petbar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", addon.read_minibar_place("VGAPetbar"))
end

local function update_bindings()
    ClearOverrideBindings(petbar)
    for index, key in ipairs(petbar.keys) do
        for _, binding in ipairs({ GetBindingKey("BONUSACTIONBUTTON" .. index) }) do
            SetOverrideBindingClick(petbar, false, binding, key:GetName(), "LeftButton")
        end
    end
end

local function update_kept_away()
    if PetActionBar:GetParent() ~= petbar.hider and not InCombatLockdown() then PetActionBar:SetParent(petbar.hider) end
end

local function update_put_away()
    if not PetActionBar then return end
    if not petbar.kept then
        petbar.kept = true
        hooksecurefunc(PetActionBar, "SetParent", function() VGA.Safely.update("petbar kept", update_kept_away) end)
    end
    update_kept_away()
end

local function update_petbar()
    if not petbar then return end
    update_keys()
    if addon.update_emote_bar then addon.update_emote_bar() end
    if InCombatLockdown() then return end
    update_put_away()
    update_layout()
    update_place()
end

local function create_petbar()
    petbar = VGA.Minibar.create({ name = "VGAPetbar", template = "SecureHandlerStateTemplate", key = "petbar" })
    petbar.hider = CreateFrame("Frame")
    petbar.hider:Hide()
    for index = 1, KEYS do petbar.keys[index] = create_key(index) end
    RegisterStateDriver(petbar, "visibility", "[@pet,exists,nopossessbar,novehicleui] show; hide")
    VGA.Module.create({ key = "petbar", update = update_petbar })
    update_bindings()
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UNIT_PET", "PET_BAR_UPDATE", "PET_BAR_UPDATE_COOLDOWN", "PET_UI_UPDATE", "UPDATE_BINDINGS", "PLAYER_CONTROL_GAINED", "PLAYER_CONTROL_LOST" }) do
    pcall(events.RegisterEvent, events, name)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then VGA.Safely.update("petbar login", create_petbar) end
    if not petbar then return end
    if event == "UPDATE_BINDINGS" and not InCombatLockdown() then VGA.Safely.update("petbar keys", update_bindings) end
    VGA.Safely.update("petbar", update_petbar)
end)
