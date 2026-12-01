-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's switch (K0565, K0790, K1125): on or off - a rounded track, gold while on, a light knob at its right, at its left while off -, as every settings row with »An« and »Aus« shows it. Its plan: on, on_change. A click turns it and tells its owner; update sets it silently and lays it at the current size.

-- {K1142} {K1128} {K1125} {K0794} {K0790} {K0565}

local VGA = LibVGA
VGA.Switch = {}
local colours = VGA.COLOURS
local RATIO = 1.65

local function update_laid(switch)
    local height = VGA.Scale.read_size(1)
    local width, knob = math.floor(height * RATIO + 0.5), height - 4
    switch:SetSize(width, height)
    local track = switch.on and colours.gold or colours.edge
    VGA.Surface.update(switch.track, { inset = 0, radius = height / 2, top = track, bottom = track, alpha = 1 })
    switch.knob:SetSize(knob, knob)
    switch.knob:ClearAllPoints()
    switch.knob:SetPoint(switch.on and "RIGHT" or "LEFT", switch, switch.on and "RIGHT" or "LEFT", switch.on and -2 or 2, 0)
    VGA.Surface.update(switch.knob.face, { inset = 0, radius = knob / 2, top = colours.ink, bottom = colours.ink, alpha = 1 })
end

local function render_switched(switch)
    switch.on = not switch.on
    update_laid(switch)
    if switch.on_change then switch.on_change(switch, switch.on) end
    VGA.Tick.render({ control = switch })
end

local function update_on(switch, on)
    switch.on = on
end

VGA.Switch.PLAN = {
    { "on_change", "function" },
    { "on", "boolean", update_on },
}

function VGA.Switch.create(parent, plan)
    local switch = CreateFrame("Button", nil, parent)
    switch.switch, switch.on, switch.on_change = true, plan.on and true or false, plan.on_change
    switch.track = VGA.Surface.create(switch, { layer = "BACKGROUND", level = 0 })
    switch.knob = CreateFrame("Frame", nil, switch)
    switch.knob.face = VGA.Surface.create(switch.knob, { layer = "ARTWORK", level = 0 })
    switch:SetScript("OnClick", render_switched)
    update_laid(switch)
    return switch
end

function VGA.Switch.update(switch, plan)
    VGA.Plan.update(switch, plan, VGA.Switch.PLAN)
    update_laid(switch)
end
