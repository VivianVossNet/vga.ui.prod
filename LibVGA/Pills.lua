-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's pill meter, as the accepted catalogue names it (manual/view/vga-catalogue.html, K0775) after the combo points and the threat pills under the unit frames (manual/view/vga-hud.html, vga-arcs-band.html; K0751): a row of rounded pills, each three times as wide as high, a black line round it and a ground, centred under a bar of its owner's - the frame's power bar - and dropped to the middle of the room left beneath it; each pill may carry a fill of its own (VGA.Fill.create) in a colour shaded darker below. Its owner shades a pill's ground by its state or sets the fills' values (K0795).

-- {K1198} {K1128} {K1125} {K0795} {K0751} {K0775}

local VGA = LibVGA
local colours = VGA.COLOURS
VGA.Pills = {}
local OPEN = { 0.2, 0.21, 0.24 }
local SHADE = 0.62

local function read_sizes()
    local height = VGA.Scale.read_size(-5)
    return 3 * height, height, VGA.Scale.read_size(-6)
end

function VGA.Pills.read_room()
    local _, height, between = read_sizes()
    return height + between
end

local function create_pill(frame, colour)
    local pill = CreateFrame("Frame", nil, frame)
    pill.vga_pill = true
    pill.edge = VGA.Surface.create(pill, { layer = "ARTWORK", level = 0 })
    pill.back = VGA.Surface.create(pill, { layer = "ARTWORK", level = 1, top = OPEN, bottom = OPEN, alpha = 1 })
    if colour then
        pill.fill = VGA.Fill.create(pill)
        VGA.Fill.update(pill.fill, { top = colour, bottom = { colour[1] * SHADE, colour[2] * SHADE, colour[3] * SHADE }, alpha = 1 })
        pill.fill:SetAllPoints()
    end
    return pill
end

function VGA.Pills.create(frame, plan)
    local pills = { frame = frame }
    for index = 1, plan.count do pills[index] = create_pill(frame, plan.fill) end
    return pills
end

local function read_drop(frame, bar, height, between)
    local bar_foot, frame_foot = bar:GetBottom(), frame:GetBottom()
    if not (bar_foot and frame_foot) or (issecretvalue and (issecretvalue(bar_foot) or issecretvalue(frame_foot))) then return between end
    if bar_foot - frame_foot <= height then return between end
    return math.floor((bar_foot - frame_foot - height) / 2 + 0.5)
end

function VGA.Pills.update_pill(pills, index, top, bottom)
    VGA.Surface.update_colours(pills[index].back, top, bottom or top)
end

local function update_bar(pills, bar)
    local width, height, between = read_sizes()
    local gap = VGA.Scale.read_size(-6)
    local span = #pills * width + (#pills - 1) * gap
    local drop = read_drop(pills.frame, bar, height, between)
    for index, pill in ipairs(pills) do
        pill:SetSize(width, height)
        pill:ClearAllPoints()
        pill:SetPoint("TOPLEFT", bar, "BOTTOM", -span / 2 + (index - 1) * (width + gap), -drop)
        VGA.Surface.update(pill.edge, { inset = -1, radius = height / 2 + 1, top = colours.black, bottom = colours.black, alpha = 1 })
        VGA.Surface.update(pill.back, { inset = 0, radius = height / 2 })
    end
end

VGA.Pills.PLAN = {
    { "count", "number" },
    { "fill", "colour" },
    { "bar", "frame", update_bar },
}

function VGA.Pills.update(pills, plan)
    VGA.Plan.update(pills, plan, VGA.Pills.PLAN)
end
