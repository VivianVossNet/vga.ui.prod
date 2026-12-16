-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's grip (K1452; manual/view/vga-map-questbar.html 4 A), new on the owner's word: a handle outside a window's right edge, in the middle of its height, that folds a part of the window out and in - 18 by 64 draft pixels, dark like the window's frame (frame_top to frame_bottom) in a black rim, rounded 7, its inner side tucked under the window so only the outer corners show; on it LibVGA's open-or-closed arrow (VGA.Disclosure) in gold, 11 draft pixels, pointing the way a click moves the part - right while folded, left while out; under the mouse its ground lightens (face_top to face_bottom); it hears the click 3 draft pixels beyond each side, 24 in all. Its owner keeps whether the part is out and says so. One task: fold a part of a window out and in.

-- {K1452}

local VGA = LibVGA
VGA.Grip = {}
local colours = VGA.COLOURS
local WIDTH, HEIGHT, RADIUS, ARROW, REACH = 18, 64, 7, 11, 3

local function update_look(grip)
    local radius, lit = VGA.Scale.read_draft_size(RADIUS), grip.hovered
    VGA.Surface.update(grip.ground, { inset = 0, radius = radius, top = lit and colours.face_top or colours.frame_top, bottom = lit and colours.face_bottom or colours.frame_bottom, alpha = 1 })
    VGA.Ring.update(grip.edge, { thickness = 1, colour = colours.black, alpha = 1, rounding = radius })
    VGA.Disclosure.update(grip.arrow, { way = grip.plan.out and "left" or "right", size = VGA.Scale.read_draft_size(ARROW), colour = colours.gold })
end

local function render_entered(grip)
    grip.hovered = true
    update_look(grip)
end

local function render_left(grip)
    grip.hovered = nil
    update_look(grip)
end

local function render_clicked(grip)
    if grip.plan.on_click then VGA.Safely.update("grip", grip.plan.on_click, grip) end
end

VGA.Grip.PLAN = {
    { "on_click", "function" },
    { "out", "boolean" },
}

function VGA.Grip.create(parent, plan)
    local grip = CreateFrame("Button", nil, parent)
    grip:SetFrameLevel(math.max(0, parent:GetFrameLevel() - 1))
    grip.ground = VGA.Surface.create(grip, { layer = "BACKGROUND", level = 0 })
    grip.edge = VGA.Ring.create(grip, { layer = "BORDER", level = 0 })
    grip.arrow = VGA.Disclosure.create(grip)
    grip:SetScript("OnEnter", render_entered)
    grip:SetScript("OnLeave", render_left)
    grip:SetScript("OnClick", render_clicked)
    VGA.Grip.update(grip, plan)
    return grip
end

function VGA.Grip.update(grip, plan)
    VGA.Plan.update_kept(grip, plan, VGA.Grip.PLAN)
    local radius, reach = VGA.Scale.read_draft_size(RADIUS), VGA.Scale.read_draft_size(REACH)
    grip:SetSize(VGA.Scale.read_draft_size(WIDTH) + radius, VGA.Scale.read_draft_size(HEIGHT))
    grip:ClearAllPoints()
    grip:SetPoint("LEFT", grip:GetParent(), "RIGHT", -radius, 0)
    grip:SetHitRectInsets(radius - reach, -reach, 0, 0)
    grip.arrow:ClearAllPoints()
    grip.arrow:SetPoint("CENTER", grip, "CENTER", radius / 2, 0)
    update_look(grip)
end
