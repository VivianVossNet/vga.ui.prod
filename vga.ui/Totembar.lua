-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's own totem bar (K1233, K1252), as manual/view/vga-totembar.html A draws it (K1253), built and behaving as the stance bar: LibVGA's choice key bar (K1255) - its minibar of LibVGA's cells, thirty draft pixels, three apart, each a protected key of our own -, filled here with every part of the game's totem bar (Blizzard_ActionBar/Shared/MultiCastActionBarFrame.lua) - the summon key of the page in use, three gaps apart, casting its spell; the keys of the elements in the game's order (SHAMAN_TOTEM_PRIORITIES), each the action of its slot on that page as the game's secure button reckons it (the multi-cast bar's index, twelve keys a bar, four a page), gold while its element's totem stands, its element a foot line of its colour (K1254); the recall key, three gaps apart -, each shown as the game shows its own; while the game keeps a slot's answers secret, its key is not gold and nothing is compared (K1259) - whether its element stands asked of issecretvalue too, its last plain answer kept meanwhile (K1266) -, and while its cooldown is secret it shows no clock (K1260): an element while the game names its totems, the summon and recall keys while their spell is known. The choice key bar's choices (K1254) open upwards from a key, or to the right where the bar stands upright: at the summon key the pages, a choice turning the page, at an element's key its totems, a choice set by the game's secure multispell. Under »Totemleiste« on »Aktionsleisten« the player chooses its form (K1257): »Aufklappen«, as above, by default, or »Nebeneinander«, where no key offers choices and every summon known, then every known totem by element in the game's order, three gaps between the elements, and the recall lie side by side, a totem's key casting that one totem, gold while a totem of its picture stands, its element's foot line. The keys are bound to the game's own keys for them. Blizzard's totem bar is put away as the stance bar's is (K0518). In the fixed form it stands in the minibars' row, right of the stance bar, eight draft pixels from it, at the row's left edge without one (K1258, K1078); in the free form it is a bar of its own, moved under »Anordnen«, its first place above the stance bar's, shown or hidden by »Totemleiste« on »Aktionsleisten«. Nothing protected is set, laid or moved in a fight. Side by side a call or a totem is set as the game's own flyout sets it (K1384, manual/view/vga-totembar-side-set.html A): a Shift+click on a call makes it the call being edited, its edge gold, Ruf der Elemente at first - by a secure click type of our own that runs no protected code and is passed over in a fight -; a Shift+click on a totem lays it into that call at its element's place by the game's secure multispell, also in a fight; the totems set in the call being edited carry the fixed item's two blue corners (shows.pinned); the tooltips of calls and totems end with the bags' quiet line »Shift + Klick: diesen Ruf bearbeiten« or »Shift + Klick: in den Ruf legen«; the plain click casts as before. In the form »Aufklappen« no key keeps a Shift+click, a line or the corners.

-- {K1384} {K1266} {K1260} {K1259} {K1258} {K1257} {K1255} {K1254} {K1253} {K1252} {K1234} {K1233}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "totembar_shown", default = true, lays = "all" })
VGA.Settings.create({ key = "totembar_way", default = "up", lays = "all" })
VGA.Settings.create({ key = "totembar_form", default = "open", lays = "all" })
local ELEMENTS = 4
local PAGE_KEYS = 4
local APART = 4
local LOOSE_GAP = 32
local ABOVE = 4
local totembar
local read_draft = VGA.Scale.read_draft_size

local function read_slot(index)
    return SHAMAN_TOTEM_PRIORITIES[index]
end

local function read_action(slot, page)
    return (C_ActionBar.GetMultiCastBarIndex() - 1) * NUM_ACTIONBAR_BUTTONS + (page - 1) * PAGE_KEYS + slot
end

local function read_known(spells)
    local known = {}
    for index, spell in ipairs(spells or {}) do
        if C_SpellBook.IsSpellInSpellBook(spell, Enum.SpellBookSpellBank.Player, false) then known[index] = spell end
    end
    return known
end

local function read_element_colour(slot)
    local names = { [FIRE_TOTEM_SLOT] = "fire", [EARTH_TOTEM_SLOT] = "earth", [WATER_TOTEM_SLOT] = "water", [AIR_TOTEM_SLOT] = "air" }
    return VGA.COLOURS[names[slot]]
end

local function read_hotkey(binding)
    local key = GetBindingKey(binding)
    return key and GetBindingText(key, 1) or ""
end

local function read_side()
    return VGA.Settings.read("totembar_form") == "side"
end

local function read_standing(slot)
    local _, name, _, _, picture = GetTotemInfo(slot)
    if issecretvalue and (issecretvalue(name) or issecretvalue(picture)) then return nil end
    return name, picture
end

local function read_clock(start, duration)
    if issecretvalue and (issecretvalue(start) or issecretvalue(duration)) then return 0, 0 end
    return start, duration
end

local function check_standing(spell, slot)
    if not slot then return false end
    local _, picture = read_standing(slot)
    return picture ~= nil and picture == C_Spell.GetSpellTexture(spell)
end

local function update_spell_key(key, spell, binding, slot, marks)
    local start, duration = 0, 0
    local cooldown = spell and C_Spell.GetSpellCooldown(spell)
    if cooldown then start, duration = read_clock(cooldown.startTime, cooldown.duration) end
    marks = marks or {}
    VGA.Cell.update(key, { shows = { picture = spell and C_Spell.GetSpellTexture(spell), active = marks.active or (spell ~= nil and check_standing(spell, slot)), start = start, duration = duration, foot = slot and read_element_colour(slot) or false, hotkey = binding and read_hotkey(binding) or "", pinned = marks.pinned or false } })
    key.tip_method, key.tip_value, key.tip_hint = "SetSpellByID", spell, marks.hint
    if not InCombatLockdown() then
        key:SetAttribute("type", "spell")
        key:SetAttribute("spell", spell)
    end
end

local function update_element_key(key, index)
    local slot = read_slot(index)
    local action = read_action(slot, totembar.page)
    local start, duration = read_clock(GetActionCooldown(action))
    local name = read_standing(slot)
    VGA.Cell.update(key, { shows = { picture = GetActionTexture(action), active = name ~= nil and name ~= "", start = start, duration = duration, foot = read_element_colour(slot), hotkey = read_hotkey("MULTICASTACTIONBUTTON" .. ((totembar.page - 1) * PAGE_KEYS + index)) } })
    key.tip_method, key.tip_value, key.tip_hint, key.vga_slot = "SetAction", action, nil, slot
    if not InCombatLockdown() then
        key:SetAttribute("type", "action")
        key:SetAttribute("action", action)
    end
end

local function check_element(index)
    local slot = read_slot(index)
    local standing = GetTotemInfo(slot)
    if issecretvalue and issecretvalue(standing) then return totembar.elements[index] == true end
    totembar.elements[index] = standing and GetMultiCastTotemSpells(slot) ~= nil
    return totembar.elements[index]
end

local function read_side_entries()
    local entries = {}
    for page, spell in pairs(totembar.summons) do entries[#entries + 1] = { spell = spell, binding = "MULTICASTSUMMONBUTTON" .. page, page = page } end
    table.sort(entries, function(one, other) return one.page < other.page end)
    for index = 1, ELEMENTS do
        local slot = read_slot(index)
        for place, spell in ipairs(check_element(index) and { GetMultiCastTotemSpells(slot) } or {}) do entries[#entries + 1] = { spell = spell, slot = slot, group = place == 1 } end
    end
    if totembar.recall then entries[#entries + 1] = { spell = totembar.recall, binding = "MULTICASTRECALLBUTTON1", group = true } end
    return entries
end

local function read_side_marks(entry)
    local texts = VGA.TEXTS
    if entry.page then return { active = entry.page == totembar.editing, hint = texts.totem_call_hint } end
    if not entry.slot then return {} end
    local _, chosen = GetActionInfo(read_action(entry.slot, totembar.editing))
    return { pinned = chosen == entry.spell, hint = texts.totem_set_hint }
end

local function render_call_edited(key)
    if InCombatLockdown() then return end
    totembar.editing = key.vga_page
    VGA.Module.update("totembar")
end

local function update_shift(key, entry)
    if InCombatLockdown() then return end
    local kind = entry and (entry.slot and "multispell" or entry.page and "vga_edit_call") or nil
    key:SetAttribute("shift-type1", kind)
    key:SetAttribute("shift-action1", kind == "multispell" and read_action(entry.slot, totembar.editing) or nil)
    key:SetAttribute("shift-spell1", kind == "multispell" and entry.spell or nil)
    key.vga_page, key.vga_edit_call = entry and entry.page, kind == "vga_edit_call" and render_call_edited or nil
end

local function update_side_keys()
    totembar.entries = read_side_entries()
    for index, entry in ipairs(totembar.entries) do
        local key = VGA.ChoiceKeyBar.read_key(totembar, index)
        if key and not key.tip_method then addon.create_key_tip(key, "SetSpellByID", nil) end
        if key then
            update_spell_key(key, entry.spell, entry.binding, entry.slot, read_side_marks(entry))
            update_shift(key, entry)
        end
    end
end

local function update_keys()
    local summons = read_known(TOTEM_MULTI_CAST_SUMMON_SPELLS)
    totembar.summons, totembar.recall = summons, read_known(TOTEM_MULTI_CAST_RECALL_SPELLS)[1]
    if read_side() then return update_side_keys() end
    for _, key in ipairs(totembar.keys) do update_shift(key, nil) end
    update_spell_key(totembar.keys[1], summons[totembar.page], "MULTICASTSUMMONBUTTON" .. totembar.page)
    for index = 1, ELEMENTS do VGA.Safely.update("totem key", update_element_key, totembar.keys[index + 1], index) end
    update_spell_key(totembar.keys[ELEMENTS + 2], totembar.recall, "MULTICASTRECALLBUTTON1")
end

local function read_side_shown()
    local shown, apart_at, elements = {}, {}, 0
    for index, entry in ipairs(totembar.entries) do
        shown[index] = totembar.keys[index]
        if entry.group and index > 1 then apart_at[index] = APART end
        if entry.slot then elements = elements + 1 end
    end
    if elements == 0 then return {}, {} end
    return shown, apart_at
end

local function read_shown()
    if read_side() then return read_side_shown() end
    local shown, elements = {}, 0
    if totembar.summons[totembar.page] then shown[#shown + 1] = totembar.keys[1] end
    for index = 1, ELEMENTS do
        if check_element(index) then
            elements = elements + 1
            shown[#shown + 1] = totembar.keys[index + 1]
        end
    end
    if totembar.recall then shown[#shown + 1] = totembar.keys[ELEMENTS + 2] end
    if elements == 0 then return {} end
    return shown
end

local function update_layout()
    local shown, apart_at = read_shown()
    local way = addon.bars.read_loose() and VGA.Settings.read("totembar_way") or "right"
    local side = read_side()
    local first = not side and shown[1] == totembar.keys[1]
    local last = not side and shown[#shown] == totembar.keys[ELEMENTS + 2]
    local offering = {}
    for index = 1, side and 0 or ELEMENTS + 2 do offering[index] = totembar.keys[index] end
    VGA.ChoiceKeyBar.update(totembar, { shown = shown, size = read_draft(30), gap = read_draft(3), direction = way, apart = first and APART or 1, apart_last = last and APART or 1, apart_at = apart_at or {}, offering = offering })
    local hidden = #shown == 0 or not VGA.Settings.read("totembar_shown")
    RegisterStateDriver(totembar, "visibility", hidden and "hide" or "[nopossessbar,novehicleui] show; hide")
end

local function update_loose_place(scale)
    local first = addon.read_loose_area("bar1")
    if not (first and first:GetLeft() and VGAStancebar) then return end
    local above = VGAStancebar:IsShown() and VGAStancebar:GetHeight() + read_draft(ABOVE) or 0
    totembar.place_default = { "BOTTOMRIGHT", UIParent, "BOTTOMLEFT", (first:GetLeft() - LOOSE_GAP) / scale, first:GetBottom() / scale + above }
    VGA.Place.update(totembar)
end

local function update_place()
    local widget = addon.read_bars_anchor and addon.read_bars_anchor()
    if not widget or not widget:GetLeft() then return end
    local scale = VGAActionBar and VGAActionBar:GetScale() or 1
    totembar:SetScale(scale)
    if addon.bars.read_loose() then return update_loose_place(scale) end
    totembar:ClearAllPoints()
    totembar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", addon.read_minibar_place("VGATotembar"))
end

local function read_choices(key)
    if key == totembar.keys[1] then
        local pages = {}
        for page = 1, #TOTEM_MULTI_CAST_SUMMON_SPELLS do
            local spell = totembar.summons[page]
            if spell then pages[#pages + 1] = { picture = C_Spell.GetSpellTexture(spell), chosen = page == totembar.page, page = page } end
        end
        return pages
    end
    local slot = key.vga_slot
    if not slot then return {} end
    local action = read_action(slot, totembar.page)
    local chosen = select(2, GetActionInfo(action))
    local totems = {}
    for _, spell in ipairs({ GetMultiCastTotemSpells(slot) }) do totems[#totems + 1] = { picture = C_Spell.GetSpellTexture(spell), chosen = spell == chosen, action = action, spell = spell } end
    return totems
end

local function render_chosen(_, choice)
    if choice and choice.page then totembar.page = choice.page end
    VGA.Module.update("totembar")
end

local function update_binding(binding, key)
    for _, pressed in ipairs({ GetBindingKey(binding) }) do SetOverrideBindingClick(totembar, false, pressed, key:GetName(), "LeftButton") end
end

local function update_side_bindings()
    for index, entry in ipairs(totembar.entries) do
        if entry.binding and totembar.keys[index] then update_binding(entry.binding, totembar.keys[index]) end
    end
end

local function update_bindings()
    ClearOverrideBindings(totembar)
    if read_side() then return update_side_bindings() end
    update_binding("MULTICASTSUMMONBUTTON" .. totembar.page, totembar.keys[1])
    for index = 1, ELEMENTS do update_binding("MULTICASTACTIONBUTTON" .. ((totembar.page - 1) * PAGE_KEYS + index), totembar.keys[index + 1]) end
    update_binding("MULTICASTRECALLBUTTON1", totembar.keys[ELEMENTS + 2])
end

local function update_kept_away()
    if MultiCastActionBarFrame:GetParent() ~= totembar.hider and not InCombatLockdown() then MultiCastActionBarFrame:SetParent(totembar.hider) end
end

local function update_put_away()
    if not MultiCastActionBarFrame then return end
    if not totembar.kept then
        totembar.kept = true
        hooksecurefunc(MultiCastActionBarFrame, "SetParent", function() VGA.Safely.update("totembar kept", update_kept_away) end)
    end
    update_kept_away()
end

local function update_totembar()
    if not totembar then return end
    update_keys()
    if InCombatLockdown() then return end
    update_put_away()
    update_layout()
    update_place()
    update_bindings()
end

local function create_totembar()
    if not (SHAMAN_TOTEM_PRIORITIES and GetMultiCastTotemSpells) then return end
    totembar = VGA.ChoiceKeyBar.create({ name = "VGATotembar", template = "SecureHandlerStateTemplate", key = "totembar", count = ELEMENTS + 2, read_choices = read_choices, on_choose = render_chosen })
    totembar.hider = CreateFrame("Frame")
    totembar.hider:Hide()
    totembar.page, totembar.editing, totembar.summons, totembar.entries, totembar.elements = 1, 1, {}, {}, {}
    for _, key in ipairs(totembar.keys) do addon.create_key_tip(key, "SetSpellByID", nil) end
    totembar.place_when = addon.bars.read_loose
    VGA.Module.create({ key = "totembar", update = update_totembar })
end

local LOOKS = { PLAYER_TOTEM_UPDATE = true, ACTIONBAR_SLOT_CHANGED = true, ACTIONBAR_UPDATE_COOLDOWN = true, SPELL_UPDATE_COOLDOWN = true }
local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "UPDATE_MULTI_CAST_ACTIONBAR", "PLAYER_TOTEM_UPDATE", "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_UPDATE_COOLDOWN", "SPELL_UPDATE_COOLDOWN", "SPELLS_CHANGED", "UPDATE_BINDINGS" }) do
    pcall(events.RegisterEvent, events, name)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then VGA.Safely.update("totembar login", create_totembar) end
    if not totembar then return end
    if LOOKS[event] then return VGA.Safely.update("totem keys", update_keys) end
    VGA.Safely.update("totembar", update_totembar)
    if addon.update_minibar_middle then addon.update_minibar_middle() end
end)
