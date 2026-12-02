-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's progress ring (K1085, K1142): a ring round a frame showing a share of something - a pet's experience round its portrait -, the spent part dark, the reached part in its colour, drawn by the game's cooldown frame held still (VGA.Cooldown, kind ring). Its plan when made: around, the frame it runs round; update takes share, from nothing to one, false for none, and colour.

-- {K1198} {K1143} {K1142} {K1085}

local VGA = LibVGA
VGA.ProgressRing = {}
local SPAN = 100
local SPENT = 0.32

VGA.ProgressRing.PLAN = {
    { "around", "frame" },
    { "share", "number|false" },
    { "colour", "colour" },
}

function VGA.ProgressRing.create(parent, plan)
    local around = plan.around
    local base = parent:CreateTexture(nil, "OVERLAY", nil, 4)
    base:SetTexture(VGA.MEDIA .. "AuraRing")
    base:SetAllPoints(around)
    local drawn = VGA.Cooldown.create(parent, { kind = "ring" })
    drawn:SetFrameLevel(parent:GetFrameLevel() + 1)
    drawn:SetAllPoints(around)
    return { base = base, drawn = drawn }
end

function VGA.ProgressRing.update(ring, plan)
    VGA.Plan.update_kept(ring, plan, VGA.ProgressRing.PLAN)
    local share, colour = ring.plan.share, ring.plan.colour
    local shown = share ~= nil and share ~= false
    ring.base:SetShown(shown)
    ring.drawn:SetShown(shown)
    if not shown then return end
    ring.base:SetVertexColor(colour[1] * SPENT, colour[2] * SPENT, colour[3] * SPENT, 1)
    ring.drawn:SetSwipeColor(colour[1], colour[2], colour[3], 1)
    ring.drawn:Resume()
    ring.drawn:SetCooldown(GetTime() - share * SPAN, SPAN)
    ring.drawn:Pause()
end
