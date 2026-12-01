-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's round cell (K0793, K1142): a cell with a rounded ground and a fine ring, gold while lit - the minimap's buttons, the quest items' box -, where asked with a picture of its own under a rounded mask; and the portrait, a disc with a black rim and a band, gold while lit, silver else, as the talk shows who speaks. Its plan when made: frame, name, template, picture, portrait; update takes lit, alpha - named, the whole cell is laid, its ground at that alpha - and masked, a picture to round under the cell's mask.

-- {K1163} {K1143} {K1142} {K0793}

local VGA = LibVGA
VGA.RoundCell = {}
local colours = VGA.COLOURS
local BLACK = { 0, 0, 0 }
local ROUND_TOP = VGA.COLOURS.frame_top
local ROUND_BOTTOM = VGA.COLOURS.frame_bottom
local ROUND_RADIUS = 4
local ROUND_INSET = 3
local PORTRAIT_LINE = 1
local PORTRAIT_BAND = 2

local function update_mask(cell, picture)
    if not (picture and picture.AddMaskTexture) then return end
    if picture.GetNumMaskTextures and picture.GetMaskTexture then
        for index = picture:GetNumMaskTextures(), 1, -1 do picture:RemoveMaskTexture(picture:GetMaskTexture(index)) end
    end
    cell.rounded = cell.rounded or cell:CreateMaskTexture()
    cell.rounded:SetTexture(VGA.MEDIA .. "MaskRounded", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    cell.rounded:SetAllPoints(picture)
    picture:AddMaskTexture(cell.rounded)
end

local function read_disc(cell, level)
    local disc = cell:CreateTexture(nil, "BACKGROUND", nil, level)
    disc:SetTexture(VGA.MEDIA .. "Disc")
    return disc
end

local function create_portrait(cell)
    cell.rim, cell.band = read_disc(cell, 0), read_disc(cell, 1)
    cell.rim:SetVertexColor(BLACK[1], BLACK[2], BLACK[3], 1)
    cell.icon = cell:CreateTexture(nil, "ARTWORK")
    cell.disc = cell:CreateMaskTexture()
    cell.disc:SetTexture(VGA.MEDIA .. "Disc", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    cell.disc:SetAllPoints(cell.icon)
    if cell.icon.AddMaskTexture then cell.icon:AddMaskTexture(cell.disc) end
    return cell
end

local function update_portrait(cell, lit)
    local line, band = VGA.Scale.read_draft_size(PORTRAIT_LINE), VGA.Scale.read_draft_size(PORTRAIT_BAND)
    local colour = lit and colours.gold or colours.silver
    cell.rim:ClearAllPoints()
    cell.rim:SetPoint("TOPLEFT", -line, line)
    cell.rim:SetPoint("BOTTOMRIGHT", line, -line)
    cell.band:SetAllPoints()
    cell.band:SetVertexColor(colour[1], colour[2], colour[3], 1)
    cell.icon:ClearAllPoints()
    cell.icon:SetPoint("TOPLEFT", band, -band)
    cell.icon:SetPoint("BOTTOMRIGHT", -band, band)
end

local function create_round(cell, plan)
    if plan.portrait then return create_portrait(cell) end
    cell.ground = VGA.Surface.create(cell, { layer = "BACKGROUND", level = 0 })
    if plan.picture then
        cell.icon = cell:CreateTexture(nil, "ARTWORK")
        cell.own_picture = true
        update_mask(cell, cell.icon)
    end
    cell.over = CreateFrame("Frame", nil, cell)
    cell.over:SetAllPoints()
    cell.over:SetFrameLevel(cell:GetFrameLevel() + 3)
    cell.ring = VGA.Ring.create(cell.over, { layer = "OVERLAY", level = 0 })
    return cell
end

local function update_round(cell, lit, alpha)
    VGA.Surface.update(cell.ground, { inset = 0, radius = ROUND_RADIUS, top = ROUND_TOP, bottom = ROUND_BOTTOM, alpha = alpha or 1 })
    VGA.Ring.update(cell.ring, { thickness = 1, colour = lit and colours.gold or colours.metal_top, alpha = 1, rounding = false })
    if not cell.own_picture then return end
    local inset = VGA.Scale.read_draft_size(ROUND_INSET) * (cell.share or 1)
    cell.icon:ClearAllPoints()
    cell.icon:SetPoint("TOPLEFT", inset, -inset)
    cell.icon:SetPoint("BOTTOMRIGHT", -inset, inset)
end

local function update_ring(cell, lit)
    VGA.Ring.update(cell.ring, { thickness = 1, colour = lit and colours.gold or colours.metal_top, alpha = 1, rounding = false })
end

VGA.RoundCell.PLAN = {
    { "frame", "string" },
    { "name", "string" },
    { "template", "string" },
    { "picture", "boolean" },
    { "portrait", "boolean" },
    { "lit", "boolean" },
    { "alpha", "number" },
    { "masked", "frame" },
}

function VGA.RoundCell.create(parent, plan)
    return create_round(CreateFrame(plan.frame or "Button", plan.name, parent, plan.template), plan)
end

function VGA.RoundCell.update(cell, plan)
    if plan.masked then update_mask(cell, plan.masked) end
    if plan.lit ~= nil then cell.lit = plan.lit end
    if plan.lit == nil and not plan.alpha then return end
    if cell.band then return update_portrait(cell, cell.lit) end
    if plan.alpha then return update_round(cell, cell.lit, plan.alpha) end
    update_ring(cell, cell.lit)
end
