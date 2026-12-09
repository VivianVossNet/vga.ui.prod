-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the work bar, as manual/view/vga-bank-view.html draws it (K1019, K1020): a row of keys in the stance keys' look - LibVGA's cells, thirty draft pixels, three apart - standing four pixels above the bars' widget, its right edge sixteen draft pixels in from the widget's, the stance bar's place mirrored, at the bars' scale: at the right the key of the bank as last seen (addon.create_bank_key), then, four gaps away (K1024), a key for every learnt profession - every one of the five places GetProfessions answers, a place left empty, first aid say, never ending the reading, gathering professions too (K1024) -, a protected key of our own for each profession, its first active ability in the spell book from the profession's offset - mining's smelting, never a second ability such as Find Minerals or disenchanting - save the fishing's »Köder und Angelzubehör« (spell 1278067), which needs no key of its own (K1030), each with the profession's Classic picture by skill line, smelting its flame blades (spell_fire_flameblades), the book's picture only for a profession not in the list (K1315); the own professions stand next to the bank key, then, four gaps away as the bank key is, those everyone has, fishing, cooking, first aid, so the row reads [fishing] [cooking] [first aid] - [profession 1] [profession 2] - [bank] (K1315) (GetProfessionInfo, C_SpellBook.GetSpellBookItemInfo), casting it, as the game's professions book does through C_SpellBook.CastSpellBookItem (read in Forever's Blizzard_ProfessionsBook), - the key of a search, Find Minerals say, switches it off while it runs: it then casts nothing and, on the click's release, switches the search off by the map filters' verb (addon.write_search_off, C_Minimap.SetTracking), its type set back to the spell when the game tells the tracking changed (MINIMAP_UPDATE_TRACKING), out of a fight (K1246) - the game's tooltip of the spell and the profession's rank under the mouse; a key casting a wilderness camp spell - skinning's »Sonnen« (Tanning, 1278068), which opens skinning's view as the owner saw, or its sibling for herbalism, Gardening (1278062) - names the profession and its rank instead of the spell, the cast kept (K1320). The protected keys hang from the bar itself, never from the bank's plain key, as the game allows (manual/16 R2.3). Keys are set and the bar placed only out of a fight; a change in a fight waits for its end. In the free form of the bars it is a bar of its own: moved under »Anordnen« and kept at its place, shown or hidden by »Arbeitsleiste« on »Aktionsleisten«, on by default (the setting workbar_shown); in a fixed form it stands on the widget (K1073). Its first free place is thirty-two pixels right of bar one, at its foot, reckoned from bar one's place at each layout, since a protected bar may hang from no other frame (manual/16 R2.3, K1075). A change of its keys lays the minibars' row anew (K1078).

-- {K1320} {K1315} {K1314} {K1274} {K1246} {K1198} {K1175} {K1166} {K1159} {K1146} {K1142} {K1078} {K1075} {K1073} {K1030} {K1026} {K1024} {K1020} {K1019}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "workbar_shown", default = true, lays = "all" })
VGA.Settings.create({ key = "workbar_way", default = "up", lays = "all" })
local KEY = 30
local GAP = 3
local ABOVE = 4
local LOOSE_GAP = 32
local INWARD = 16
local MOST = 12
local PROFESSION_PLACES = 5
local APART = 4
local SKIPPED = { [1278067] = true }
local CAMP = { [1278062] = true, [1278068] = true }
local BOOK = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
local bar

local function check_passive(slot)
    return C_SpellBook and C_SpellBook.IsSpellBookItemPassive and C_SpellBook.IsSpellBookItemPassive(slot, BOOK) or false
end

local PICTURES = { [129] = 135966, [164] = 136241, [165] = 136247, [171] = 136240, [182] = 136246, [185] = 133971, [186] = 135811, [197] = 136249, [202] = 136243, [333] = 136244, [356] = 136245, [393] = 134366 }
local EVERYONE = { [356] = 1, [185] = 2, [129] = 3 }

local function read_first_spell(offset, count)
    for number = 1, math.max(count or 1, 1) do
        local slot = (offset or 0) + number
        local entry = C_SpellBook and C_SpellBook.GetSpellBookItemInfo and C_SpellBook.GetSpellBookItemInfo(slot, BOOK)
        local spell = entry and entry.spellID
        if spell and not SKIPPED[spell] and not check_passive(slot) then return spell, entry.iconID end
    end
end

local function write_profession(found, index)
    local name, picture, rank, most, count, offset, line = GetProfessionInfo(index)
    if not name then return end
    local spell, own = read_first_spell(offset, count)
    if not spell then return end
    found[#found + 1] = { name = name, picture = PICTURES[line] or own or picture, spell = spell, rank = rank, most = most, everyone = EVERYONE[line] }
end

local function read_order(left, right)
    return (left.everyone or 0) < (right.everyone or 0)
end

local function read_professions()
    local found = {}
    if not (GetProfessions and GetProfessionInfo) then return found, 0 end
    local indices = { GetProfessions() }
    for place = 1, PROFESSION_PLACES do
        if indices[place] then write_profession(found, indices[place]) end
    end
    local everyone, own = {}, {}
    for _, profession in ipairs(found) do table.insert(profession.everyone and everyone or own, profession) end
    table.sort(everyone, read_order)
    local ordered = {}
    for index = #own, 1, -1 do ordered[#ordered + 1] = own[index] end
    for index = #everyone, 1, -1 do ordered[#ordered + 1] = everyone[index] end
    return ordered, #own
end

local function render_key_tip(key)
    if not key.profession then return end
    VGA.PointerTip.update(GameTooltip, key)
    if key.profession.spell and not CAMP[key.profession.spell] then GameTooltip:SetSpellByID(key.profession.spell) else GameTooltip:AddLine(key.profession.name, 1, 1, 1) end
    if key.profession.rank then GameTooltip:AddLine(string.format("%d / %d", key.profession.rank, key.profession.most or key.profession.rank), VGA.COLOURS.gold[1], VGA.COLOURS.gold[2], VGA.COLOURS.gold[3]) end
    GameTooltip:Show()
end

local function render_key_tip_hidden(key)
    if GameTooltip:GetOwner() == key then GameTooltip:Hide() end
end

local function render_search_off(key, _, down)
    if down or key:GetAttribute("type") or not key.profession then return end
    addon.write_search_off(key.profession.spell)
end

local function create_key(index)
    local key = VGA.Cell.create(bar, { kind = "key", name = "VGAProfessionKey" .. index, template = "SecureActionButtonTemplate" })
    key:RegisterForClicks("AnyUp", "AnyDown")
    key:SetAttribute("type", "spell")
    key:HookScript("OnEnter", render_key_tip)
    key:HookScript("OnLeave", render_key_tip_hidden)
    key:HookScript("OnClick", function(self, button, down) VGA.Safely.update("work key search off", render_search_off, self, button, down) end)
    return key
end

local function update_keys(size, gap)
    local professions, own = read_professions()
    local shown = { bar.bank }
    for index, key in ipairs(bar.professions) do
        local profession = professions[index]
        key:SetShown(profession ~= nil)
        if profession then
            key.profession = profession
            key:SetAttribute("spell", profession.spell)
            key:SetAttribute("type", not addon.check_search_on(profession.spell) and "spell" or nil)
            VGA.Cell.update(key, { size = size, shows = { picture = profession.picture } })
            shown[#shown + 1] = key
        end
    end
    local split = own > 0 and #professions > own and { [own + 2] = APART } or {}
    VGA.Minibar.update(bar, { keys = shown, size = size, gap = gap, apart = APART, apart_at = split, direction = addon.bars.read_loose() and VGA.Settings.read("workbar_way") or "left" })
end

function addon.read_work_width()
    return bar and VGA.Minibar.read_extent(bar) or 0
end

local function update_loose_place(scale)
    local first = addon.read_loose_area("bar1")
    if not (first and first:GetRight()) then return end
    bar.place_default = { "BOTTOMLEFT", UIParent, "BOTTOMLEFT", (first:GetRight() + LOOSE_GAP) / scale, first:GetBottom() / scale }
    VGA.Place.update(bar)
end

local function update_bar()
    if not bar or InCombatLockdown() then return end
    bar:SetShown(VGA.Settings.read("workbar_shown"))
    local size, gap = VGA.Scale.read_draft_size(KEY), VGA.Scale.read_draft_size(GAP)
    addon.update_bank_kept_button(size)
    update_keys(size, gap)
    local widget = addon.read_bars_anchor and addon.read_bars_anchor()
    if not (widget and widget:GetRight()) then return end
    local scale = VGAActionBar and VGAActionBar:GetScale() or 1
    bar:SetScale(scale)
    if addon.bars.read_loose() then return update_loose_place(scale) end
    bar:ClearAllPoints()
    bar:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", widget:GetRight() / scale - VGA.Scale.read_draft_size(INWARD), (widget:GetTop() + ABOVE) / scale)
    if addon.update_minibar_middle then addon.update_minibar_middle() end
end

local function create_bar()
    bar = VGA.Minibar.create({ name = "VGAWorkbar", key = "workbar", point = "BOTTOMRIGHT" })
    bar.place_when = addon.bars.read_loose
    bar.bank = addon.create_bank_key(bar)
    bar.professions = {}
    for index = 1, MOST do bar.professions[index] = create_key(index) end
    VGA.Module.create({ key = "workbar", update = update_bar })
    update_bar()
end

local HEARD = { PLAYER_LOGIN = create_bar, SPELLS_CHANGED = update_bar, SKILL_LINES_CHANGED = update_bar, PLAYER_REGEN_ENABLED = update_bar, MINIMAP_UPDATE_TRACKING = update_bar }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN", "SPELLS_CHANGED", "SKILL_LINES_CHANGED", "PLAYER_REGEN_ENABLED", "MINIMAP_UPDATE_TRACKING" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("work bar " .. event, HEARD[event]) end)
