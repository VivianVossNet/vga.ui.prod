-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's hairline (K0783, K1121): the one fine line between rows - in the darker line on a dialog's or widget's ground, or light, a faint white, where it lies over the world without a ground, as between the party's members (plan: kind "light"), or brown at a third's strength on the quest's parchment (kind "paper", K1409). It keeps eight draft pixels above and below it, so no element ever touches it (read_margin, K0772). It is one unit thick from its making - across, or upright where its plan says so -, so that its user gives it only its place and its length (K1163).

-- {K1409} {K1163} {K1121} {K0783} {K0772}

local VGA = LibVGA
VGA.Hairline = {}
VGA.Hairline.PLAN = {
    { "kind", "light|paper" },
    { "upright", "boolean" },
}
local MARGIN = 8
local DARK = { 0.122, 0.133, 0.153 }
local LIGHT = { 1, 1, 1, 0.063 }

function VGA.Hairline.create(parent, plan)
    local line = parent:CreateTexture(nil, "BORDER")
    local kind = plan and plan.kind
    local colour = kind == "light" and LIGHT or kind == "paper" and VGA.COLOURS.parchment_line or DARK
    line:SetColorTexture(colour[1], colour[2], colour[3], colour[4] or 1)
    if plan and plan.upright then line:SetWidth(1) else line:SetHeight(1) end
    return line
end

function VGA.Hairline.read_margin()
    return VGA.Scale.read_draft_size(MARGIN)
end
