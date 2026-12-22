-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's container slot, a meta-object (K0860) made once for every place that shows the slots of a bag or a bank tab (K0893): the game's own item button of a container (ContainerFrameItemButtonTemplate) in a holder carrying the bag's number, so using, dragging, dropping, splitting, selling and the tooltip stay the game's own; dressed as the bags' accepted drafts draw it (manual/view/vga-reference.html §3, vga-windows.html A) - the template's inset metal, our edge laid over the game's slot, three pixels wide with gently rounded corners, an item's quality from uncommon up in its colour, a quest item in gold, an empty slot in the metal's grey; a quest item with a small gold question mark in its lower left corner - where its owner tells it the item's quests are all handed in (plan.spent), struck through with a short red stroke, the rim staying gold (K1591; a red »X« before, K1590) -, the mark and the count one step larger with a thick outline, five draft pixels from the side and four from the bottom, clear of the rim (K1591) -, the count LibVGA's own text (vga_count), built as the question mark is - the same size, in the game's narrow Arial (face kind count, K1596), one draft pixel from the side and four from the top, as measured in the game the right-aligned figures stand some four draft pixels further in than their anchor, so the gap on the right is the one on top (K1597), the same insets, mirrored to the upper right corner (K1594; the lower right before) and drawn above the pinned corners -, right-aligned and growing to the left, the game's count put away, as it stood twice as far from the rim on the right as beneath (K1593; a box of fixed width before, K1592, cut 196 to a 1 and dots), an item that starts a quest not yet taken instead with LibVGA's orange sign »offer« in the middle, two thirds as high (K0761, K0857); an upgrade a small green arrow in its upper right corner (K0762); its count in the figures' face at its upper right; a locked item greyed; an item the character cannot use veiled (create_unusable). Its owner fills it per slot with a plan: new - the shimmer's rim kept -, dim - darkened whole through the frame's own alpha, since the game's item button narrows SetAlpha to its icon and border -, upgrade, and pinned - two small rounded corners in blue on its edge, at its upper right and its lower left, LibVGA's cell's pinned corners (VGA.Cell.create_pinned), so the upgrade arrow and the quest's question mark keep their places (K0899, before a gold pin, K0898). The bags and the bank use it (K0784, K0893). An empty slot may show a picture of our media folder faint in its middle, 18 of 34 parts of its size, white at 0.35, where its plan names one (plan.empty, false for none), as draft A of the bank's bag place draws it (manual/view/vga-bank-bagplace.html, K1379). Forever's template is hidden at first: the slot's owner shows and sizes it (K1379).

-- {K1597} {K1596} {K1594} {K1593} {K1592} {K1591} {K1590} {K1379} {K1198} {K1166} {K1164} {K1144} {K1142} {K0899} {K0898} {K0893} {K0860} {K0857} {K0784} {K0762} {K0761}

local VGA = LibVGA
VGA.ContainerSlot = {}
local colours = VGA.COLOURS
local EDGE_WIDTH = 3
local COUNT_SIDE, COUNT_TOP, COUNT_WHITE = 1, 4, { 1, 1, 1 }
local SLOT_GROUND = { 0.031, 0.035, 0.043 }
local SLOT_EDGE = { 0.18, 0.192, 0.22 }
local UPGRADE_ARROW, UPGRADE_INSET = 14, 2
local UNCOMMON = 2
local QUEST_CLASS = 12
local DIM = 0.25
local EMPTY_SHARE = 18 / 34
local EMPTY_ALPHA = 0.35
local PARTS = { "IconBorder", "IconOverlay", "IconOverlay2", "NewItemTexture", "BattlepayItemTexture", "IconQuestTexture", "flash", "searchOverlay", "ItemContextOverlay", "ExtendedSlot", "UpgradeIcon", "JunkIcon" }
local WHOLE_ALPHA = CreateFrame("Frame").SetAlpha
local read_draft = VGA.Scale.read_draft_size

VGA.ContainerSlot.PLAN = {
    { "bag", "number" },
    { "slot", "number" },
    { "new", "boolean" },
    { "dim", "boolean" },
    { "upgrade", "boolean" },
    { "pinned", "boolean" },
    { "spent", "boolean" },
    { "empty", "string|false" },
}

function VGA.ContainerSlot.create_holder(parent, plan)
    local bag = plan.bag
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetID(bag)
    holder:SetAllPoints()
    holder.slots = {}
    return holder
end

local function update_button_parts(button)
    for _, name in ipairs(PARTS) do
        if button[name] then button[name]:SetAlpha(0) end
    end
    if button.GetNormalTexture and button:GetNormalTexture() then button:GetNormalTexture():SetAlpha(0) end
    for _, state in ipairs({ button:GetHighlightTexture(), button:GetPushedTexture() }) do
        state:SetTexture("Interface\\Buttons\\WHITE8X8")
        state:SetVertexColor(1, 1, 1, 0.15)
        state:SetAllPoints(button)
    end
    if button.icon then
        button.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        VGA.CellDress.update(button, { picture = button.icon, inset = EDGE_WIDTH })
    end
    if button.Cooldown then VGA.CellDress.update(button, { picture = button.Cooldown, inset = EDGE_WIDTH }) end
end

function VGA.ContainerSlot.create(holder, plan)
    local slot = plan.slot
    local button = CreateFrame("ItemButton", nil, holder, "ContainerFrameItemButtonTemplate")
    button:SetID(slot)
    VGA.CellDress.create(button, { ground = -6, edge = 5, pinned = false, quest = false })
    VGA.PointerTip.create(button)
    button.vga_count = VGA.Text.create(button, { kind = "count", colour = COUNT_WHITE, across = "RIGHT" })
    button.vga_count:SetDrawLayer("OVERLAY", 7)
    button.vga_gem = button:CreateTexture(nil, "OVERLAY", nil, 6)
    button.vga_gem:Hide()
    button.vga_start = button:CreateTexture(nil, "OVERLAY", nil, 7)
    button.vga_start:SetTexture(VGA.MEDIA .. VGA.Sign.read_picture("offer", "orange"))
    button.vga_start:Hide()
    button.vga_unusable = VGA.Unusable.create(button, { picture = button.icon })
    button.vga_empty = button:CreateTexture(nil, "ARTWORK", nil, 1)
    button.vga_empty:SetPoint("CENTER")
    button.vga_empty:SetVertexColor(1, 1, 1, EMPTY_ALPHA)
    button.vga_empty:Hide()
    button.vga_upgrade = CreateFrame("Frame", nil, button)
    button.vga_upgrade.arrow = button.vga_upgrade:CreateTexture(nil, "OVERLAY")
    button.vga_upgrade.arrow:SetTexture(VGA.MEDIA .. "UpgradeArrow")
    button.vga_upgrade.arrow:SetAllPoints()
    update_button_parts(button)
    VGA.Shimmer.create(button)
    button.vga_containerslot = {}
    return button
end

function VGA.ContainerSlot.check_quest(bag, slot, item)
    local _, _, _, _, _, class = C_Item.GetItemInfoInstant(item.itemID)
    local quest = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
    return class == QUEST_CLASS or (quest and (quest.isQuestItem or quest.questID)) and true or false
end

local function check_starter(bag, slot)
    local quest = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
    return quest ~= nil and quest.questID ~= nil and not quest.isActive
end

local function update_start_mark(button, mark, shown)
    mark:SetShown(shown)
    if not shown then return end
    local size = math.floor(button:GetWidth() * 2 / 3 + 0.5)
    mark:SetSize(size, size)
    mark:ClearAllPoints()
    mark:SetPoint("CENTER", button, "CENTER", 0, 0)
end

local function update_upgrade_mark(button, shown)
    local arrow = button.vga_upgrade
    arrow:SetShown(shown)
    if not shown then return end
    local size = read_draft(UPGRADE_ARROW)
    arrow:SetSize(size, size)
    arrow:ClearAllPoints()
    arrow:SetPoint("TOPRIGHT", button, "TOPRIGHT", -read_draft(UPGRADE_INSET), -read_draft(UPGRADE_INSET))
end

function VGA.ContainerSlot.read_edge(item, quest)
    if quest then return colours.gold end
    if item and (item.quality or 0) >= UNCOMMON then return { C_Item.GetItemQualityColor(item.quality) } end
    return SLOT_EDGE
end

local function update_look(button, item, new, quest)
    VGA.CellDress.update(button, { radius = 2 * EDGE_WIDTH, ground_colour = SLOT_GROUND, thickness = EDGE_WIDTH, colour = VGA.ContainerSlot.read_edge(item, quest) })
    if not new then VGA.Shimmer.delete(button) end
end

local function update_count(button, item)
    local stack, side = item and item.stackCount or 0, read_draft(COUNT_SIDE)
    SetItemButtonCount(button, stack)
    if button.Count then button.Count:SetAlpha(0) end
    VGA.Text.update(button.vga_count, { kind = "count", words = stack > 1 and tostring(stack) or "", shown = stack > 1 })
    button.vga_count:ClearAllPoints()
    button.vga_count:SetPoint("TOPRIGHT", button, "TOPRIGHT", -side, -read_draft(COUNT_TOP))
end

local function update_empty_picture(button, picture)
    button.vga_empty:SetShown(picture and true or false)
    if not picture then return end
    local size = button:GetWidth() * EMPTY_SHARE
    button.vga_empty:SetTexture(VGA.MEDIA .. picture)
    button.vga_empty:SetSize(size, size)
end

function VGA.ContainerSlot.update(button, plan)
    VGA.Plan.update_kept(button.vga_containerslot, plan, VGA.ContainerSlot.PLAN)
    local kept = button.vga_containerslot.plan
    local bag, slot = kept.bag, kept.slot
    if not bag then return end
    local item = C_Container.GetContainerItemInfo(bag, slot)
    SetItemButtonTexture(button, item and item.iconFileID)
    VGA.Unusable.update(button.vga_unusable, { item = item and item.itemID or false })
    update_count(button, item)
    SetItemButtonDesaturated(button, item and item.isLocked)
    if button.UpdateCooldown then button:UpdateCooldown(item ~= nil) end
    local quest = item ~= nil and VGA.ContainerSlot.check_quest(bag, slot, item)
    update_look(button, item, kept.new, quest)
    local starter = item ~= nil and check_starter(bag, slot)
    local spent = kept.spent == true
    VGA.CellDress.update(button, { quest_large = true, quest_struck = spent, quest = quest and not starter and colours.gold or false })
    update_start_mark(button, button.vga_start, starter)
    update_upgrade_mark(button, item ~= nil and kept.upgrade == true)
    VGA.CellDress.update(button, { pinned = item ~= nil and kept.pinned == true })
    update_empty_picture(button, item == nil and kept.empty)
    WHOLE_ALPHA(button, kept.dim and DIM or 1)
end
