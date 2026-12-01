-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's tooltip at the pointer (K0650, K0787, K0842, K1166; before in Itemrow.lua): the game's tooltip standing 16 px right of the pointer and 32 px above it and following it, so it never lies under the pointer or over what it tells of - one placing for every place that shows it. Two ways in: VGA.PointerTip.update(tip, owner) sets the owner so, for a tooltip its user fills itself (the item rows of the lists, the small bars' own keys); VGA.PointerTip.create(owner) enters a frame whose tooltip the game fills by its own code - an action key, a bag's slot, a button of the game's menu -, and the tooltip is moved to the pointer by SetAnchorType, its lines untouched, after the game has filled it: when it is shown, and after each call of the frame's own SetTooltip or UpdateTooltip, by which the game sets it anew every fifth of a second (an action key, a bag's slot). Seen in the game on 1 December 2026: hearing the showing alone, the tooltip stood at the pointer for a moment and went back (K1167); moved at the setting of its owner, before the game had filled it, no tooltip showed at all (K1168) - so it is touched only once it is filled. The comparison tooltips beside such a tooltip end with it, above the pointer (K0842). One task: place a tooltip at the pointer.

-- {K1168} {K1167} {K1166} {K0842} {K0787} {K0650}

local VGA = LibVGA
VGA.PointerTip = {}
local ASIDE = 16
local ABOVE = 32
local owners = {}
local REFRESHED = { "SetTooltip", "UpdateTooltip" }
local COMPARES = { "ShoppingTooltip1", "ShoppingTooltip2" }
local compare_heard = {}

local function update_compare_above()
    local tip = GameTooltip
    if not (tip.vga_above and tip:IsShown()) then return end
    local first = _G[COMPARES[1]]
    if not (first and first:IsShown()) then return end
    local _, _, toward = first:GetPoint(1)
    local left = type(toward) ~= "string" or toward:find("LEFT") ~= nil
    local beside = tip
    for _, name in ipairs(COMPARES) do
        local compare = _G[name]
        if compare and compare:IsShown() then
            compare:ClearAllPoints()
            if left then compare:SetPoint("BOTTOMRIGHT", beside, "BOTTOMLEFT") else compare:SetPoint("BOTTOMLEFT", beside, "BOTTOMRIGHT") end
            beside = compare
        end
    end
end

local function update_compare_soon()
    update_compare_above()
    C_Timer.After(0, update_compare_above)
end

local function update_above_ended(tip)
    tip.vga_above = nil
end

local function update_shown(tip)
    local owner = tip:GetOwner()
    if not (owner and owners[owner] and tip.SetAnchorType) then return end
    tip:SetAnchorType("ANCHOR_CURSOR_RIGHT", ASIDE, ABOVE)
    tip.vga_above = true
end

local function update_shown_safely(tip)
    VGA.Safely.update("pointer tip", update_shown, tip)
end

local function update_refreshed(owner)
    if GameTooltip:GetOwner() == owner then update_shown_safely(GameTooltip) end
end

local function update_compare_heard()
    for _, name in ipairs(COMPARES) do
        if _G[name] and not compare_heard[name] then
            compare_heard[name] = true
            _G[name]:HookScript("OnShow", update_compare_soon)
        end
    end
    if compare_heard.game then return end
    compare_heard.game = true
    if TooltipComparisonManager and TooltipComparisonManager.AnchorShoppingTooltips then hooksecurefunc(TooltipComparisonManager, "AnchorShoppingTooltips", update_compare_above) end
    if GameTooltip_AnchorComparisonTooltips then hooksecurefunc("GameTooltip_AnchorComparisonTooltips", update_compare_above) end
    GameTooltip:HookScript("OnHide", update_above_ended)
    GameTooltip:HookScript("OnShow", update_shown_safely)
end

function VGA.PointerTip.create(owner)
    update_compare_heard()
    if owners[owner] then return owner end
    owners[owner] = true
    for _, name in ipairs(REFRESHED) do
        if type(owner[name]) == "function" then hooksecurefunc(owner, name, update_refreshed) end
    end
    return owner
end

function VGA.PointerTip.update(tip, owner)
    update_compare_heard()
    tip:SetOwner(owner, "ANCHOR_CURSOR_RIGHT", ASIDE, ABOVE)
    tip.vga_above = true
end
