-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's gold corner (K0256, K1051, K1121): the small gold corner at an element's top right that opens its options - a button three pixels inside its frame, five levels above it, gold and brighter under the mouse (plan: large for the larger picture, on_click). Its size is a step of the scale, two for the large and minus two for the small; update lays it anew. Its arc is three eighths of its size - measured in GoldCornerSmall and GoldCornerLarge, 24 of 64 pixels -, and read_parallel_radius gives the radius a frame's own corners take to run parallel to that arc, the arc plus the three pixels (K1051).

-- {K1121} {K1051} {K0256}

local VGA = LibVGA
VGA.Corner = {}
VGA.Corner.PLAN = {
    { "large", "boolean" },
    { "on_click", "function" },
}
local INSET = 3
local ARC = 0.375

local function update_hovered(corner)
    corner.art:SetVertexColor(unpack(VGA.COLOURS.gold_high))
end

local function update_rested(corner)
    corner.art:SetVertexColor(unpack(VGA.COLOURS.gold))
end

function VGA.Corner.create(frame, plan)
    plan = plan or {}
    local corner = CreateFrame("Button", nil, frame)
    corner:SetFrameLevel(frame:GetFrameLevel() + 5)
    corner.art = corner:CreateTexture(nil, "OVERLAY")
    corner.art:SetAllPoints()
    corner.art:SetTexture(VGA.MEDIA .. (plan.large and "GoldCornerLarge" or "GoldCornerSmall"))
    corner.large = plan.large
    update_rested(corner)
    corner:SetScript("OnEnter", update_hovered)
    corner:SetScript("OnLeave", update_rested)
    corner:RegisterForClicks("LeftButtonUp")
    corner:SetHitRectInsets(-6, -6, -6, -6)
    if plan.on_click then corner:SetScript("OnClick", plan.on_click) end
    return corner
end

function VGA.Corner.update(corner)
    local size = VGA.Scale.read_size(corner.large and 2 or -2)
    corner:ClearAllPoints()
    corner:SetSize(size, size)
    corner:SetPoint("TOPRIGHT", corner:GetParent(), "TOPRIGHT", -INSET, -INSET)
end

function VGA.Corner.read_parallel_radius(large)
    return VGA.Scale.read_size(large and 2 or -2) * ARC + INSET
end
