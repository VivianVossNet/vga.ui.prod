-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's own stance bar, built as the pet bar (Petbar.lua): a protected key of our own for each of the player's stances, forms, auras or presences, each casting its form's spell, dressed as the main bar's keys - rounded, a black line, the icon cropped, edged as the bags' slots - three pixels with gently rounded corners over the icon, the slot's grey, gold while its form is taken -, bound to the player's own stance keys, a click taken on press and on release; shown while the player has a form; standing four pixels above the main bar's widget, its left edge sixteen draft pixels in from the widget's, in the one-row and two-row forms alike, at the bars' scale, free to be placed on its own in the edit mode. Blizzard's stance bar is put away; nothing protected is moved or changed in a fight, a form learnt in one is laid after it. Each key shows the game's tooltip of its form (K0726). In the free form of the bars it is a bar of its own: moved under »Anordnen« and kept at its place, shown or hidden by »Haltungsleiste« on »Aktionsleisten«, on by default (LibVGASettings.stancebar_shown); in a fixed form it stands on the widget, a place moved before ignored there (K1073). Its first free place is thirty-two pixels left of bar one, at its foot, reckoned from bar one's place at each layout, since a protected bar may hang from no other frame (manual/16 R2.3, K1075). A change of its keys lays the minibars' row anew (K1078).

-- {K1078} {K1075} {K1073} {K0781} {K0377} {K0518} {K0726}

local _, vga = ...
local library = LibVGA
local KEYS = 10
local ABOVE = 4
local LOOSE_GAP = 32
local INWARD = 16
local stancebar

local read_draft = library.read_draft_size

local function create_key(index)
    local key = library.create_cell(stancebar, { kind = "key", name = "VGAStanceKey" .. index, template = "SecureActionButtonTemplate" })
    key:SetAttribute("type", "spell")
    key:RegisterForClicks("AnyUp", "AnyDown")
    vga.create_key_tip(key, "SetShapeshift", index)
    return key
end

local function update_key(key, index)
    local texture, active, castable, spell = GetShapeshiftFormInfo(index)
    local start, duration, enabled = GetShapeshiftFormCooldown(index)
    local binding = GetBindingKey("SHAPESHIFTBUTTON" .. index)
    library.update_cell(key, { picture = texture, active = active, unusable = castable == false, start = (enabled == 1 or enabled == true) and start or nil, duration = duration, hotkey = binding and GetBindingText(binding, 1) or "" })
    if not InCombatLockdown() then key:SetAttribute("spell", spell) end
end

local function read_count()
    return math.min(GetNumShapeshiftForms and GetNumShapeshiftForms() or 0, KEYS)
end

local function update_keys()
    for index = 1, read_count() do library.update_safely("stance key", update_key, stancebar.keys[index], index) end
end

local function update_layout()
    local size, gap, count = read_draft(30), read_draft(3), read_count()
    stancebar:SetSize(math.max(count * size + (count - 1) * gap, 1), size)
    for index, key in ipairs(stancebar.keys) do
        key:SetShown(index <= count)
        library.update_cell_size(key, size)
        key:ClearAllPoints()
        key:SetPoint("LEFT", stancebar, "LEFT", (index - 1) * (size + gap), 0)
    end
end

local function check_loose()
    return vga.bars ~= nil and vga.bars.read_loose()
end

local function update_shown()
    RegisterStateDriver(stancebar, "visibility", LibVGASettings.stancebar_shown == false and "hide" or "[nopossessbar,novehicleui] show; hide")
end

local function update_loose_place(scale)
    local first = vga.read_loose_area("bar1")
    if not (first and first:GetLeft()) then return end
    stancebar.place_default = { "BOTTOMRIGHT", UIParent, "BOTTOMLEFT", (first:GetLeft() - LOOSE_GAP) / scale, first:GetBottom() / scale }
    library.update_place(stancebar)
end

local function update_place()
    local widget = vga.read_bars_anchor and vga.read_bars_anchor()
    if not widget or not widget:GetLeft() then return end
    local scale = VGAActionBar and VGAActionBar:GetScale() or 1
    stancebar:SetScale(scale)
    if check_loose() then return update_loose_place(scale) end
    stancebar:ClearAllPoints()
    stancebar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", widget:GetLeft() / scale + read_draft(INWARD), (widget:GetTop() + ABOVE) / scale)
end

local function update_bindings()
    ClearOverrideBindings(stancebar)
    for index, key in ipairs(stancebar.keys) do
        for _, binding in ipairs({ GetBindingKey("SHAPESHIFTBUTTON" .. index) }) do
            SetOverrideBindingClick(stancebar, false, binding, key:GetName(), "LeftButton")
        end
    end
end

local function update_kept_away()
    if StanceBar:GetParent() ~= stancebar.hider and not InCombatLockdown() then StanceBar:SetParent(stancebar.hider) end
end

local function update_put_away()
    if not StanceBar then return end
    if not stancebar.kept then
        stancebar.kept = true
        hooksecurefunc(StanceBar, "SetParent", function() library.update_safely("stancebar kept", update_kept_away) end)
    end
    update_kept_away()
end

local function update_stancebar()
    if not stancebar then return end
    update_keys()
    if InCombatLockdown() then return end
    update_put_away()
    update_layout()
    update_shown()
    update_place()
    if vga.update_minibar_middle then vga.update_minibar_middle() end
end

local function create_stancebar()
    stancebar = CreateFrame("Frame", "VGAStancebar", UIParent, "SecureHandlerStateTemplate")
    stancebar.hider = CreateFrame("Frame")
    stancebar.hider:Hide()
    stancebar.keys = {}
    for index = 1, KEYS do stancebar.keys[index] = create_key(index) end
    RegisterStateDriver(stancebar, "visibility", "[nopossessbar,novehicleui] show; hide")
    stancebar.place_when = check_loose
    library.create_place(stancebar, "stancebar", "BOTTOMLEFT", UIParent, 0, 0)
    library.create_element("stancebar", { update = update_stancebar })
    update_bindings()
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UPDATE_SHAPESHIFT_FORMS", "UPDATE_SHAPESHIFT_FORM", "UPDATE_SHAPESHIFT_USABLE", "UPDATE_SHAPESHIFT_COOLDOWN", "SPELLS_CHANGED", "UPDATE_BINDINGS" }) do
    pcall(events.RegisterEvent, events, name)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then library.update_safely("stancebar login", create_stancebar) end
    if not stancebar then return end
    if event == "UPDATE_BINDINGS" and not InCombatLockdown() then library.update_safely("stancebar keys", update_bindings) end
    library.update_safely("stancebar", update_stancebar)
end)
