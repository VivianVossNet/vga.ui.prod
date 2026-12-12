-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the emote bar (K1067): between the stance bar on the left and the work bar on the right, above the bars' widget, four pixels above it - in the forms of one and two rows the minibars stand above the bars' widget in three groups - stance, totems and pet build rightwards from its left edge, eight draft pixels apart, the work bar leftwards from its right edge, and the emote bar stands always centred between them, moved by neither; where the middle has no room for it the emote bar is hidden (addon.check_emote_room, K1355), and where left and right would meet the pet bar stands centred one row above (addon.read_minibar_place, K1078) -, in the same keys - LibVGA's cells, thirty draft pixels, three apart, at the bars' scale - five emotes: Hallo, Jubeln, Danke, Lachen, Tschüss (HELLO, CHEER, THANK, LAUGH, BYE) - Jubeln in Bitte's place, on the owner's word (K1069) -, a click performing it by the game's own C_ChatInfo.PerformEmote as the game's chat command does, with an empty rest, so it goes to the target where there is one and stands free where there is none - without it the game wrote the target's placeholder, %t (K1071); its word in the tooltip, in the player's language. The game restricts the call; where it refuses, nothing happens. A switch »Emote-Leiste« on the tab »Aktionsleisten« shows or hides it, on by default (the setting emote_bar, K1071). The pictures are the owner's own figures (spec/icons/emoticon-*.jpg), cut free, one gold with a touch of colour each, on a flat plate lighter towards its top edge, made by tools/questmark/emotes.py into Media/Emote (manual/view/vga-emotes.html, K1070). In the free form of the bars it is a bar of its own, moved under »Anordnen« and kept at its place; in a fixed form it stands on the widget (K1073). Its first free place is above bar three, in the middle (K1075).

-- {K1355} {K1198} {K1175} {K1166} {K1159} {K1146} {K1142} {K1078} {K1075} {K1073} {K1071} {K1070} {K1069} {K1067}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "emote_bar", default = true })
VGA.Settings.create({ key = "emotebar_way", default = "right", lays = "all" })
local KEY = 30
local GAP = 3
local LOOSE_GAP = 8
local EMOTES = { { "HELLO", "emote_hello", "Hello" }, { "CHEER", "emote_cheer", "Cheer" }, { "THANK", "emote_thanks", "Thanks" }, { "LAUGH", "emote_laugh", "Laugh" }, { "BYE", "emote_bye", "Bye" } }
local bar

local function render_emote(key)
    if C_ChatInfo and C_ChatInfo.PerformEmote then return C_ChatInfo.PerformEmote(key.emote, "") end
    if DoEmote then DoEmote(key.emote, "") end
end

local function render_key_tip(key)
    VGA.PointerTip.update(GameTooltip, key)
    GameTooltip:AddLine(VGA.TEXTS[key.word], 1, 1, 1)
    GameTooltip:Show()
end

local function render_key_tip_hidden(key)
    if GameTooltip:GetOwner() == key then GameTooltip:Hide() end
end

local function create_key(emote)
    local key = VGA.Cell.create(bar, { kind = "slot" })
    key.emote, key.word, key.picture_file = emote[1], emote[2], VGA.MEDIA .. "Emote\\" .. emote[3]
    key:SetScript("OnClick", function(self) VGA.Safely.update("emote", render_emote, self) end)
    key:SetScript("OnEnter", render_key_tip)
    key:SetScript("OnLeave", render_key_tip_hidden)
    return key
end

local function update_loose_place()
    bar.place_default = { "BOTTOM", addon.read_loose_area("bar3"), "TOP", 0, LOOSE_GAP }
    VGA.Place.update(bar)
end

local function update_bar()
    if not bar then return end
    local shown = VGA.Settings.read("emote_bar")
    bar:SetShown(shown)
    local size, gap = VGA.Scale.read_draft_size(KEY), VGA.Scale.read_draft_size(GAP)
    for _, key in ipairs(bar.keys) do VGA.Cell.update(key, { size = size, shows = { picture = key.picture_file } }) end
    VGA.Minibar.update(bar, { keys = bar.keys, size = size, gap = gap, direction = addon.bars.read_loose() and VGA.Settings.read("emotebar_way") or "right" })
    local widget = addon.read_bars_anchor and addon.read_bars_anchor()
    if not (widget and widget:GetLeft()) then return end
    local scale = VGAActionBar and VGAActionBar:GetScale() or 1
    bar:SetScale(scale)
    if addon.bars.read_loose() then return update_loose_place() end
    bar:ClearAllPoints()
    bar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", addon.read_minibar_place("VGAEmotebar"))
    bar:SetShown(shown and addon.check_emote_room())
end

function addon.update_emote_bar()
    update_bar()
end

local function create_bar()
    bar = VGA.Minibar.create({ name = "VGAEmotebar", key = "emotebar", point = "BOTTOM" })
    bar.place_when = addon.bars.read_loose
    for index, emote in ipairs(EMOTES) do bar.keys[index] = create_key(emote) end
    VGA.Module.create({ key = "emotebar", update = update_bar })
    update_bar()
end

local HEARD = { PLAYER_LOGIN = create_bar, PLAYER_REGEN_ENABLED = update_bar }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("emote bar " .. event, HEARD[event]) end)
