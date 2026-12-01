-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's applied tick, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Übernommen«, K0772, K0775): a small green check, a picture never a glyph (K0763), in a room of fourteen draft pixels at the right of a row's control, shown at once when a change made in that control was applied, kept a second and a half, then fading; at rest its room stays, transparent, so nothing in the row moves (rule 29). Every row of LibVGA's dialogs keeps one; a control in such a row reports its change by VGA.Tick.render, so every setting shows it without its user doing anything (K0794). A tick may also be kept shown, never fading, where it marks a done thing in a line of its own - the conversation's »Quest angenommen« (VGA.Tick.update, K0840), there in the dark green its green bubble asks for (K0859). Since K1142: VGA.Tick.update(tick, plan) with colour and kept, VGA.Tick.render(plan) with a control, whose row's tick is meant.

-- {K1143} {K1142} {K0859} {K0840} {K0794} {K0772} {K0775}

local VGA = LibVGA
VGA.Tick = {}
local GREEN = VGA.COLOURS.green
local ROOM = 14
local PICTURE = 12
local STAY = 1.5
local FADE = 0.5

local function update_faded(tick, elapsed)
    tick.time = tick.time + elapsed
    local left = STAY + FADE - tick.time
    tick.picture:SetAlpha(math.max(0, math.min(1, left / FADE)))
    if left <= 0 then tick:SetScript("OnUpdate", nil) end
end

function VGA.Tick.create(row)
    local tick = CreateFrame("Frame", nil, row)
    tick.picture = tick:CreateTexture(nil, "OVERLAY")
    tick.picture:SetTexture(VGA.MEDIA .. "Tick")
    tick.picture:SetVertexColor(GREEN[1], GREEN[2], GREEN[3], 1)
    tick.picture:SetPoint("CENTER")
    tick.picture:SetAlpha(0)
    return tick
end

function VGA.Tick.read_room()
    return VGA.Scale.read_draft_size(ROOM)
end

local function update_colour(tick, colour)
    tick.picture:SetVertexColor(colour[1], colour[2], colour[3], 1)
end

local function update_kept(tick, kept)
    tick:SetScript("OnUpdate", nil)
    tick.picture:SetAlpha(kept and 1 or 0)
end

VGA.Tick.PLAN = {
    { "colour", "colour", update_colour },
    { "kept", "boolean", update_kept },
    { "control", "frame" },
}

function VGA.Tick.update(tick, plan)
    local room, picture = VGA.Tick.read_room(), VGA.Scale.read_draft_size(PICTURE)
    tick:SetSize(room, room)
    tick.picture:SetSize(picture, picture)
    VGA.Plan.update(tick, plan, VGA.Tick.PLAN)
end

function VGA.Tick.render(plan)
    local row = plan.control:GetParent()
    local tick = row and row.tick
    if not tick then return end
    tick.time = 0
    tick.picture:SetAlpha(1)
    tick:SetScript("OnUpdate", update_faded)
end
