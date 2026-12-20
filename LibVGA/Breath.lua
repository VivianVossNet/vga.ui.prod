-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's breath (K1545), made once on the owner's word for every part that breathes: a slow swell and ebb, one breath in 1.6 seconds, told to its owner as a swing from 0 at rest to 1 at the full and back (half a cosine), on a frame of its own whose tick runs only while the breath is on; turned off, it tells 0 once, so its owner stands at rest. The owner makes of the swing what breathes - the map area its fill and edge, the map marks their strength. One task: give a breath's swing in time.

-- {K1545}

local VGA = LibVGA
VGA.Breath = {}
local PERIOD = 1.6

local function update_tick(breath, elapsed)
    breath.time = (breath.time + elapsed) % PERIOD
    breath.on_swing(breath, (1 - math.cos(breath.time / PERIOD * 2 * math.pi)) / 2)
end

local function update_on(breath, on)
    if breath.on == on then return end
    breath.on = on
    breath:SetScript("OnUpdate", on and update_tick or nil)
    if not on then breath.on_swing(breath, 0) end
end

VGA.Breath.PLAN = {
    { "on_swing", "function" },
    { "on", "boolean", update_on },
}

function VGA.Breath.create(parent, plan)
    local breath = CreateFrame("Frame", nil, parent)
    breath:SetPoint("TOPLEFT", parent, "TOPLEFT")
    breath:SetSize(1, 1)
    breath.time, breath.on_swing = 0, plan.on_swing
    return breath
end

function VGA.Breath.update(breath, plan)
    VGA.Plan.update(breath, plan, VGA.Breath.PLAN)
end
