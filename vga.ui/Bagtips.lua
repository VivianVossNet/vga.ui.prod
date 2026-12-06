-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the game's help tip that points at an item in the bags - the reagent bag's second tip, »Ihr habt eine Reagenzientasche erhalten« with its close (Blizzard_Tutorials, BagTutorialUtil.lua) - points at our slot holding that item, since vga.ui's bags keep the game's item buttons in a hidden parent (K1251). The tip stays the game's: its words, its arrow, its close and its end - the reagent bag put on, or its close clicked - are Blizzard's; only its anchor moves, to the same point of our slot, once it is shown and whenever the bags are laid. Nothing of the game's is hidden, replaced or written (manual/16 R1.1, R1.3). The first tip, »Öffnet Eure Tasche« at the backpack button, and the talent tip stay as Blizzard built them. One task: show the game's bag tip at our slot.

-- {K1251}

local _, addon = ...
local SYSTEM = "TutorialReagentBag"

local function read_bag_tip()
    for frame in HelpTip.framePool:EnumerateActive() do
        local region = frame.info and frame.info.system == SYSTEM and frame.relativeRegion
        if region and region.GetSlotAndBagID then return frame, region end
    end
    return nil
end

local function update_bag_tips()
    local frame, region = read_bag_tip()
    if not frame then return end
    local slot_id, bag = region:GetSlotAndBagID()
    local slot = addon.read_bag_slot(bag, slot_id)
    if not slot then return end
    local point, _, relative, x, y = frame:GetPoint(1)
    frame:ClearAllPoints()
    frame:SetPoint(point, slot, relative, x, y)
end

hooksecurefunc(HelpTip, "Show", update_bag_tips)
addon.update_bag_tips = update_bag_tips
