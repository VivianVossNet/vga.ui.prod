-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's plain fill: the game's status bar with nothing round it - white or a picture of its owner's, as an arc's segment -, coloured flat or shaded from its lower colour to its upper, with an alpha; where asked, a slanted shine clipped to what is filled, swept by its owner. It is what LibVGA's rounded bar (VGA.Bar.create) and its two shadows are made of, and what a fill of its own needs - an arc's segment, the rested share of the experience bar, the friend plate's health and cast, a threat pill (K0782).

-- {K1121} {K0782} {K0765}

local VGA = LibVGA
VGA.Fill = {}
local WHITE = "Interface\\Buttons\\WHITE8X8"

local function create_shine(fill)
    fill.clip = CreateFrame("Frame", nil, fill)
    fill.clip:SetPoint("TOPLEFT")
    fill.clip:SetPoint("BOTTOMRIGHT", fill:GetStatusBarTexture(), "BOTTOMRIGHT")
    fill.clip:SetClipsChildren(true)
    fill.shine = fill.clip:CreateTexture(nil, "OVERLAY")
    fill.shine:SetTexture(VGA.MEDIA .. "Shine")
    fill.shine:SetBlendMode("ADD")
    fill.shine:Hide()
end

VGA.Fill.PLAN = {
    { "picture", "string" },
    { "shine", "boolean" },
    { "top", "colour" },
    { "bottom", "colour|false" },
    { "alpha", "number" },
}

function VGA.Fill.create(parent, plan)
    plan = plan or {}
    local fill = CreateFrame("StatusBar", nil, parent)
    fill:SetStatusBarTexture(plan.picture or WHITE)
    if plan.shine then create_shine(fill) end
    VGA.Plan.update_kept(fill, plan, VGA.Fill.PLAN)
    return fill
end

local function update_flat(fill, colour, alpha)
    fill:SetStatusBarColor(colour[1], colour[2], colour[3], alpha)
end

local function update_shaded(fill, top, bottom, alpha)
    fill:GetStatusBarTexture():SetGradient("VERTICAL", VGA.Surface.read_game_colour(bottom, alpha), VGA.Surface.read_game_colour(top, alpha))
end

function VGA.Fill.update(fill, plan)
    VGA.Plan.update_kept(fill, plan, VGA.Fill.PLAN)
    local kept = fill.plan
    if not kept.top then return end
    if kept.bottom then update_shaded(fill, kept.top, kept.bottom, kept.alpha or 1) else update_flat(fill, kept.top, kept.alpha or 1) end
end
