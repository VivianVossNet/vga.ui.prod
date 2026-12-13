-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the tooltip of a key of our own, as the game's own action keys show it (K0726): the pet bar's keys the pet action, the stance bar's keys the form, both by the game's own tooltip lines (SetPetAction, SetShapeshift), the page switch's arrows a line of ours; placed at the pointer by VGA.PointerTip as every key's tooltip is (K1166), and gone when the pointer leaves. A key naming a hint (key.tip_hint) ends its tooltip with the bags' quiet line (addon.update_tip_hint): the totem bar's Shift+click (K1384).

-- {K1384} {K1166} {K0726}

local _, addon = ...
local VGA = LibVGA

local function render_key_tip(key)
    VGA.PointerTip.update(GameTooltip, key)
    if key.tip_method then
        GameTooltip[key.tip_method](GameTooltip, key.tip_value)
    else
        GameTooltip:SetText(key.tip_text or "", 1, 1, 1)
    end
    if key.tip_hint then addon.update_tip_hint(GameTooltip, key.tip_hint) end
    GameTooltip:Show()
end

local function update_key_tip_hidden()
    GameTooltip:Hide()
end

function addon.create_key_tip(key, method, value)
    key.tip_method, key.tip_value = method, value
    key:HookScript("OnEnter", render_key_tip)
    key:HookScript("OnLeave", update_key_tip_hidden)
end

function addon.create_text_tip(key, text)
    key.tip_text = text
    key:HookScript("OnEnter", render_key_tip)
    key:HookScript("OnLeave", update_key_tip_hidden)
end
