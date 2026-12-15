-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's group as the accepted draft draws .grp (manual/view/vga-auctions.html, K0632): a rounded box of ten draft pixels, its ground a faint white over the window's, inside a fine line; whatever belongs together - a list, the figures, a graph, a row of controls - stands in one, the group at its parent's own frame level, so the parent's other children lie above it and are never covered (K0634); its hairlines between rows in the darker line - LibVGA's one hairline, on a dialog's or widget's ground, or light, a faint white, where it lies over the world without a ground, as between the party's members (K0783). A strip of figures on a group is LibVGA's figure strip, an object of its own (VGA.FigureStrip.create in Figurestrip.lua, K0869). A group may stand bare, its edge and ground hidden, where its content alone is to show - the talk's experience after a quest handed in without items (VGA.Group.update_bare, K0843). A group may take an accent colour for a state it marks (plan.accent; false back to none): its line mixed half way to it, its ground faintly so from the top - the trade's side that accepted, in green (K1391); that line is then LibVGA's ring on a frame above the group's content, so no hairline and no lit row inside crosses it (K1392).

-- {K1392} {K1391} {K1198} {K1121} {K0869} {K0843} {K0798} {K0783} {K0632} {K0634}

local VGA = LibVGA
VGA.Group = {}
VGA.Group.PLAN = {
    { "bare", "boolean" },
    { "accent", "colour|false" },
}
local RADIUS = 10
local GROUND = VGA.COLOURS.group_ground
local LINE = { 0.137, 0.149, 0.173 }
local ACCENT_LINE, ACCENT_GROUND = 0.55, 0.08
local ABOVE = 20

local function read_mixed(colour, accent, share)
    if not accent then return colour end
    return { colour[1] + (accent[1] - colour[1]) * share, colour[2] + (accent[2] - colour[2]) * share, colour[3] + (accent[3] - colour[3]) * share }
end

function VGA.Group.create(parent)
    local group = CreateFrame("Frame", nil, parent)
    group:SetFrameLevel(parent:GetFrameLevel())
    group.vga_group = {}
    group.edge = VGA.Surface.create(group, { layer = "BACKGROUND", level = 0 })
    group.ground = VGA.Surface.create(group, { layer = "BACKGROUND", level = 1 })
    group.above = CreateFrame("Frame", nil, group)
    group.above:SetAllPoints(group)
    group.above:SetFrameLevel(group:GetFrameLevel() + ABOVE)
    group.accent_ring = VGA.Ring.create(group.above, { layer = "OVERLAY", level = 0, around = group })
    return group
end

function VGA.Group.update(group, plan)
    VGA.Plan.update_kept(group.vga_group, plan, VGA.Group.PLAN)
    local radius, shown, accent = VGA.Scale.read_draft_size(RADIUS), not group.vga_group.plan.bare, group.vga_group.plan.accent
    local line = read_mixed(LINE, accent, ACCENT_LINE)
    VGA.Surface.update(group.edge, { inset = 0, radius = radius, top = line, bottom = line, alpha = 1, shown = shown })
    VGA.Ring.update(group.accent_ring, { thickness = 1, colour = line, alpha = 1, rounding = radius, shown = shown and accent and true or false })
    VGA.Surface.update(group.ground, { inset = 1, radius = radius - 1, top = read_mixed(GROUND, accent, ACCENT_GROUND), bottom = GROUND, alpha = 1, shown = shown })
end
