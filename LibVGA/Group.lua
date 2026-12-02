-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's group as the accepted draft draws .grp (manual/view/vga-auctions.html, K0632): a rounded box of ten draft pixels, its ground a faint white over the window's, inside a fine line; whatever belongs together - a list, the figures, a graph, a row of controls - stands in one, the group at its parent's own frame level, so the parent's other children lie above it and are never covered (K0634); its hairlines between rows in the darker line - LibVGA's one hairline, on a dialog's or widget's ground, or light, a faint white, where it lies over the world without a ground, as between the party's members (K0783). A strip of figures on a group is LibVGA's figure strip, an object of its own (VGA.FigureStrip.create in Figurestrip.lua, K0869). A group may stand bare, its edge and ground hidden, where its content alone is to show - the talk's experience after a quest handed in without items (VGA.Group.update_bare, K0843).

-- {K1198} {K1121} {K0869} {K0843} {K0798} {K0783} {K0632} {K0634}

local VGA = LibVGA
VGA.Group = {}
VGA.Group.PLAN = {
    { "bare", "boolean" },
}
local RADIUS = 10
local GROUND = { 0.091, 0.095, 0.106 }
local LINE = { 0.137, 0.149, 0.173 }

function VGA.Group.create(parent)
    local group = CreateFrame("Frame", nil, parent)
    group:SetFrameLevel(parent:GetFrameLevel())
    group.vga_group = {}
    group.edge = VGA.Surface.create(group, { layer = "BACKGROUND", level = 0 })
    group.ground = VGA.Surface.create(group, { layer = "BACKGROUND", level = 1 })
    return group
end

function VGA.Group.update(group, plan)
    VGA.Plan.update_kept(group.vga_group, plan, VGA.Group.PLAN)
    local radius, shown = VGA.Scale.read_draft_size(RADIUS), not group.vga_group.plan.bare
    VGA.Surface.update(group.edge, { inset = 0, radius = radius, top = LINE, bottom = LINE, alpha = 1, shown = shown })
    VGA.Surface.update(group.ground, { inset = 1, radius = radius - 1, top = GROUND, bottom = GROUND, alpha = 1, shown = shown })
end
