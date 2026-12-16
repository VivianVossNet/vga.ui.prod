-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's tick box (K1452; manual/view/vga-map-questbar.html 3), new on the owner's word: a small square a player ticks to turn one thing on or off - 16 draft pixels, rounded 4; empty the field's dark ground in the field's edge, lighter under the mouse; ticked gold from gold_high to gold_low in a black rim, a dark check on it (Media/Tick in dark_ink, 11 draft pixels). A click turns it and tells its owner. One task: turn one thing on or off.

-- {K1452}

local VGA = LibVGA
VGA.CheckBox = {}
local colours = VGA.COLOURS
local SIZE, RADIUS, CHECK = 16, 4, 11

local function update_look(box)
    local on, radius = box.on, VGA.Scale.read_draft_size(RADIUS)
    local edge = on and colours.black or (box.hovered and colours.quiet or colours.field_edge)
    VGA.Surface.update(box.ground, { inset = 0, radius = radius, top = on and colours.gold_high or colours.field, bottom = on and colours.gold_low or colours.field, alpha = 1 })
    VGA.Ring.update(box.edge, { thickness = 1, colour = edge, alpha = 1, rounding = radius })
    box.check:SetShown(on)
end

local function render_entered(box)
    box.hovered = true
    update_look(box)
end

local function render_left(box)
    box.hovered = nil
    update_look(box)
end

local function render_turned(box)
    box.on = not box.on
    update_look(box)
    if box.on_change then VGA.Safely.update("tick box", box.on_change, box, box.on) end
end

local function update_on(box, on)
    box.on = on
end

VGA.CheckBox.PLAN = {
    { "on_change", "function" },
    { "on", "boolean", update_on },
}

function VGA.CheckBox.create(parent, plan)
    local box = CreateFrame("Button", nil, parent)
    box.on, box.on_change = plan.on or false, plan.on_change
    box.ground = VGA.Surface.create(box, { layer = "BACKGROUND", level = 0 })
    box.edge = VGA.Ring.create(box, { layer = "BORDER", level = 0 })
    box.check = box:CreateTexture(nil, "ARTWORK")
    box.check:SetTexture(VGA.MEDIA .. "Tick")
    box.check:SetVertexColor(colours.dark_ink[1], colours.dark_ink[2], colours.dark_ink[3], 1)
    box.check:SetPoint("CENTER")
    box:SetScript("OnEnter", render_entered)
    box:SetScript("OnLeave", render_left)
    box:SetScript("OnClick", render_turned)
    VGA.CheckBox.update(box, plan)
    return box
end

function VGA.CheckBox.update(box, plan)
    VGA.Plan.update(box, plan, VGA.CheckBox.PLAN)
    local size, check = VGA.Scale.read_draft_size(SIZE), VGA.Scale.read_draft_size(CHECK)
    box:SetSize(size, size)
    box.check:SetSize(check, check)
    update_look(box)
end

function VGA.CheckBox.read_size()
    return VGA.Scale.read_draft_size(SIZE)
end
