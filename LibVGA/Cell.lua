-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's cell, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Zelle«, K0775) after the main bar's keys and the bags' slots (manual/view/vga-probe.html .slot, .key; K0726) - its parts made here once for every cell that shows them: the quest's question mark and the fixed item's two blue rounded corners, at the upper right and the lower left, a third of the cell long (VGA.CellDress.update, K0899, K0901) -: a square of the draft's size, a black rounded line round it, the picture cropped and filling it up to its edge's inner side, the edge three draft pixels wide with gently rounded corners in the slot's grey - gold while the cell is active -, the game's cooldown veil over the picture (VGA.Cooldown.create), its key small at its upper right, a light under the mouse, and, where its owner names a colour, a foot line of two draft pixels in that colour inside its edge, three in from the sides and one up - a totem key's element (manual/view/vga-totembar.html A, K1254). A key is a protected button of the game's made with the template and name its owner gives, so it may act in a fight; its owner fills it - picture, whether it is active or cannot be used, its cooldown and its key - and places it (K0781). The same parts dress a button or frame the game or its user owns - a ground, a black line, the bold edge, each where asked, the edge on another frame where it must lie above the button - in the user's own colours (VGA.CellDress.create): the action keys, the bags' slots, the loot's and the split dialog's slots, the game menu's holders. A round cell is the rounded picture in a fine ring, gold while the mouse rests on it, on a dark ground - the quest items beside the tracker and the minimap's collected buttons -, the game's own masks on a foreign picture replaced by LibVGA's rounded one (VGA.RoundCell.update, K0793). A cell given an item's quality rims itself in that quality's colour from uncommon up, as the bank's draft draws it (K0836). A round cell may be a portrait (plan.portrait): the picture a circle, ringed two draft pixels wide in gold while lit, else in silver, a black line of one draft pixel round it, all of LibVGA's disc, as the talk's draft draws .face (VGA.RoundCell.update, K0858). A cell may carry a quest item's mark, a small gold question mark at its lower left, as far in from the edge as its count stands at the right (VGA.CellDress.update, K0874). A cell made for an item (plan.item) shows its count at its lower right and, under the mouse, the game's tooltip of its link, as the bank kept from the last visit shows its items (state.count, state.link, K1017). Since K1142 the cell is the square cell and the key alone: its dress stands in Celldress.lua, the round cell and the portrait in Roundcell.lua; VGA.Cell.update(cell, plan) takes size, which lays the cell, and shows, what it shows as a whole - picture, count, hotkey, quality, active, unusable, start, duration, link, pinned. A key may carry the fixed item's two blue corners (shows.pinned): a totem set in the call being edited (K1384).

-- {K1384} {K1254} {K1198} {K1165} {K1164} {K1142} {K1017} {K0901} {K0874} {K0858} {K0836} {K0801} {K0793} {K0781} {K0726} {K0775}

local VGA = LibVGA
VGA.Cell = {}
local colours = VGA.COLOURS
local EDGE_WIDTH = 3
local SLOT_EDGE = { 0.18, 0.192, 0.22 }
local UNCOMMON = 2
local FOOT_IN, FOOT_UP, FOOT_HIGH = 3, 1, 2

local function render_cell_tip(cell)
    if not cell.link then return end
    GameTooltip:SetOwner(cell, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(cell.link)
    GameTooltip:Show()
end

local function render_cell_tip_hidden(cell)
    if GameTooltip:GetOwner() == cell then GameTooltip:Hide() end
end

local function create_cell_item(cell)
    cell.count = VGA.Text.create(cell, { kind = "figures_small", colour = colours.ink })
    cell.count:SetPoint("BOTTOMRIGHT", cell, "BOTTOMRIGHT", -VGA.Scale.read_draft_size(3), VGA.Scale.read_draft_size(2))
    cell:SetScript("OnEnter", render_cell_tip)
    cell:SetScript("OnLeave", render_cell_tip_hidden)
end

function VGA.Cell.create(parent, plan)
    local cell = CreateFrame(plan.kind == "key" and "CheckButton" or "Button", plan.name, parent, plan.template)
    cell.vga_cell = true
    cell.icon = cell:CreateTexture(nil, "ARTWORK")
    cell.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    cell.cooldown = VGA.Cooldown.create(cell, { kind = "veil" })
    VGA.CellDress.create(cell, { line = 0, edge = 6 })
    VGA.CellDress.update(cell, { picture = cell.icon, inset = EDGE_WIDTH })
    VGA.CellDress.update(cell, { picture = cell.cooldown, inset = EDGE_WIDTH })
    cell.foot = cell:CreateTexture(nil, "OVERLAY")
    cell.foot:SetColorTexture(1, 1, 1, 1)
    cell.foot:Hide()
    cell.hotkey = VGA.Text.create(cell, { kind = "caption" })
    cell:SetHighlightTexture("Interface\\Buttons\\WHITE8X8")
    cell:GetHighlightTexture():SetVertexColor(1, 1, 1, 0.15)
    if plan.item then create_cell_item(cell) end
    return cell
end

local function update_size(cell, size)
    cell:SetSize(size, size)
    VGA.CellDress.update(cell, { radius = 2 * EDGE_WIDTH })
    cell.hotkey:SetFontObject(VGA.Face.read_font("caption"))
    cell.hotkey:ClearAllPoints()
    cell.hotkey:SetPoint("TOPRIGHT", cell, "TOPRIGHT", -VGA.Scale.read_draft_size(3), -VGA.Scale.read_draft_size(2))
    local side, foot = VGA.Scale.read_draft_size(EDGE_WIDTH + FOOT_IN), VGA.Scale.read_draft_size(EDGE_WIDTH + FOOT_UP)
    cell.foot:ClearAllPoints()
    cell.foot:SetPoint("BOTTOMLEFT", cell, "BOTTOMLEFT", side, foot)
    cell.foot:SetPoint("BOTTOMRIGHT", cell, "BOTTOMRIGHT", -side, foot)
    cell.foot:SetHeight(VGA.Scale.read_draft_size(FOOT_HIGH))
end

local function read_edge_colour(state)
    if state.active then return colours.gold end
    if (state.quality or 1) >= UNCOMMON then return VGA.Item.read_quality_colour(state.quality) end
    return SLOT_EDGE
end

local function update_shown(cell, state)
    cell.icon:SetTexture(state.picture)
    cell.icon:SetShown(state.picture ~= nil)
    cell.icon:SetDesaturated(state.unusable or false)
    VGA.CellDress.update(cell, { thickness = EDGE_WIDTH, colour = read_edge_colour(state) })
    if state.start then VGA.Cooldown.update(cell.cooldown, { start = state.start, duration = state.duration or false }) end
    local foot = state.foot
    cell.foot:SetShown(foot and true or false)
    if foot then cell.foot:SetVertexColor(foot[1], foot[2], foot[3], 1) end
    cell.hotkey:SetText(state.hotkey or "")
    VGA.CellDress.update(cell, { pinned = state.pinned or false })
    cell.link = state.link
    if cell.count then cell.count:SetText(state.count and state.count > 1 and state.count or "") end
end

VGA.Cell.PLAN = {
    { "kind", "string" },
    { "name", "string" },
    { "template", "string" },
    { "item", "boolean" },
    { "size", "number", update_size },
    { "shows", "table", update_shown },
}

function VGA.Cell.update(cell, plan)
    VGA.Plan.update(cell, plan, VGA.Cell.PLAN)
end
