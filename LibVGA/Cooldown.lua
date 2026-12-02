-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's cooldown, as the accepted catalogue names it (manual/view/vga-catalogue.html, K0775): the game's own cooldown frame in one of two kinds - »veil«, the game's dark sweep over a key's picture, laid up to the inner side of the cell's edge (VGA.Cell.update_picture), and »ring«, an aura's drain, the ring picture swept backwards round the aura without edge, flash or figures, above the aura's own parts (K0781). Its owner tells it when a cooldown started and how long it lasts, or hands it to the game's own aura button, which drives it. A progress ring (VGA.ProgressRing.create, VGA.ProgressRing.update) is the aura's ring standing still: the ring darkened beneath, the full colour swept clockwise from the top as far as a share reaches, by a cooldown of a hundred seconds set to that share and paused - a pet's experience round its portrait (K0999); a cooldown of ten million seconds, held still by its length, overran the game's milliseconds and showed a wrong share (K1085). Made and changed by a plan since K1142 (kind; start, duration); the progress ring, once in this file, stands in Progressring.lua.

-- {K1198} {K1142} {K1085} {K0999} {K0781} {K0775}

local VGA = LibVGA
VGA.Cooldown = {}

local function create_ring(parent)
    local cooldown = CreateFrame("Cooldown", nil, parent)
    cooldown:SetFrameLevel(parent:GetFrameLevel() + 2)
    cooldown:SetSwipeTexture(VGA.MEDIA .. "AuraRing")
    cooldown:SetDrawEdge(false)
    cooldown:SetDrawBling(false)
    cooldown:SetHideCountdownNumbers(true)
    cooldown:SetReverse(true)
    cooldown.vga_cooldown = {}
    return cooldown
end

local function update_start(cooldown, start)
    local duration = cooldown.vga_cooldown.plan.duration
    if duration then cooldown:SetCooldown(start, duration) end
end

VGA.Cooldown.PLAN = {
    { "kind", "string" },
    { "start", "number", update_start },
    { "duration", "number|false" },
}

function VGA.Cooldown.create(parent, plan)
    if plan.kind == "ring" then return create_ring(parent) end
    local cooldown = CreateFrame("Cooldown", nil, parent, "CooldownFrameTemplate")
    cooldown.vga_cooldown = {}
    return cooldown
end

function VGA.Cooldown.update(cooldown, plan)
    VGA.Plan.update_kept(cooldown.vga_cooldown, plan, VGA.Cooldown.PLAN)
    VGA.Plan.update(cooldown, plan, VGA.Cooldown.PLAN)
end
