-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's notches (K0334, K1121): the inverse corners that round whatever lies beneath them - four pieces in the colour of the ground around, laid on the corners of a frame (plan: layer, level, art for another picture than CornerInverse; around, radius, colour). A radius of none hides them. update keeps what a plan names and lays the notches by all it was told.

-- {K1121} {K0334}

local VGA = LibVGA
VGA.Notches = {}
VGA.Notches.PLAN = {
    { "layer", "string" },
    { "level", "number" },
    { "art", "string" },
    { "around", "frame" },
    { "radius", "number" },
    { "colour", "colour" },
}

function VGA.Notches.create(frame, plan)
    local notches = { pieces = {} }
    for _, corner in ipairs(VGA.Surface.CORNERS) do
        local piece = frame:CreateTexture(nil, plan.layer, nil, plan.level)
        VGA.Scale.update_pixel_round(piece)
        piece:SetTexture(VGA.MEDIA .. (plan.art or "CornerInverse"))
        piece:SetTexCoord(corner[2], corner[3], corner[4], corner[5])
        notches.pieces[corner[1]] = piece
    end
    VGA.Plan.update_kept(notches, plan, VGA.Notches.PLAN)
    return notches
end

function VGA.Notches.update(notches, plan)
    VGA.Plan.update_kept(notches, plan, VGA.Notches.PLAN)
    local kept = notches.plan
    if not (kept.around and kept.radius and kept.colour) then return end
    for point, piece in pairs(notches.pieces) do
        piece:ClearAllPoints()
        piece:SetSize(math.max(kept.radius, 0.01), math.max(kept.radius, 0.01))
        piece:SetPoint(point, kept.around, point)
        piece:SetVertexColor(kept.colour[1], kept.colour[2], kept.colour[3], 1)
        piece:SetShown(kept.radius > 0)
    end
end
