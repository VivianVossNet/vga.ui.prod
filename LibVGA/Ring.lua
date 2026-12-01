-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's ring (K0413, K1064, K1121): a line with rounded corners and nothing inside, drawn of four corner pieces and four edges around a frame or another (plan: layer, level, around, bold). Thin, its corners round by four times its width; bold, by twice (K0413); given a rounding, by that radius, each corner the ring picture nearest the radius over the line's width - CornerRing6, 8, 10 and 12 besides the thin and the bold, made by tools/questmark/cornerring.py (K1064). Laid by its plan - thickness, colour, alpha, rounding (false for none, which gives the ring its own picture again, K1123), shown -, its thickness and radius on whole screen pixels (K0562). update keeps what a plan names and lays the ring by all it was told. Its edges are laid against its own corner pieces, never against the frame, so pieces rounded to whole pixels each for itself still meet (K1148).

-- {K1148} {K1123} {K1121} {K1064} {K0562} {K0413}

local VGA = LibVGA
VGA.Ring = {}
VGA.Ring.PLAN = {
    { "layer", "string" },
    { "level", "number" },
    { "around", "frame" },
    { "bold", "boolean" },
    { "thickness", "number" },
    { "colour", "colour" },
    { "alpha", "number" },
    { "rounding", "number|false" },
    { "shown", "boolean" },
}
local PICTURES = { { 2, "CornerRingBold" }, { 4, "CornerRing" }, { 6, "CornerRing6" }, { 8, "CornerRing8" }, { 10, "CornerRing10" }, { 12, "CornerRing12" } }
local EDGES = {
    { "EDGETOP", "TOPLEFT", "TOPRIGHT", "TOPLEFT", "TOPRIGHT", false },
    { "EDGEBOTTOM", "BOTTOMLEFT", "BOTTOMRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT", false },
    { "EDGELEFT", "TOPLEFT", "BOTTOMLEFT", "TOPLEFT", "BOTTOMLEFT", true },
    { "EDGERIGHT", "TOPRIGHT", "BOTTOMRIGHT", "TOPRIGHT", "BOTTOMRIGHT", true },
}
local OPPOSITE = { EDGETOP = { "TOPRIGHT", "TOPLEFT" }, EDGEBOTTOM = { "BOTTOMRIGHT", "BOTTOMLEFT" }, EDGELEFT = { "BOTTOMLEFT", "TOPLEFT" }, EDGERIGHT = { "BOTTOMRIGHT", "TOPRIGHT" } }

function VGA.Ring.create(frame, plan)
    local own = VGA.MEDIA .. (plan.bold and "CornerRingBold" or "CornerRing")
    local ring = { frame = plan.around or frame, pieces = {}, ratio = plan.bold and 2 or 4, own = own, picture = own }
    for _, corner in ipairs(VGA.Surface.CORNERS) do
        local piece = frame:CreateTexture(nil, plan.layer, nil, plan.level)
        VGA.Scale.update_pixel_round(piece)
        piece:SetTexture(own)
        piece:SetTexCoord(corner[2], corner[3], corner[4], corner[5])
        ring.pieces[corner[1]] = piece
    end
    for _, edge in ipairs(EDGES) do
        local piece = frame:CreateTexture(nil, plan.layer, nil, plan.level)
        VGA.Scale.update_pixel_round(piece)
        piece:SetColorTexture(1, 1, 1, 1)
        ring.pieces[edge[1]] = piece
    end
    VGA.Plan.update_kept(ring, plan, VGA.Ring.PLAN)
    return ring
end

local function read_picture(ratio)
    local best = PICTURES[1]
    for _, each in ipairs(PICTURES) do
        if math.abs(each[1] - ratio) < math.abs(best[1] - ratio) then best = each end
    end
    return VGA.MEDIA .. best[2]
end

local function update_corners(ring, thickness, radius)
    local picture = ring.plan.rounding and read_picture(radius / math.max(thickness, 1)) or ring.own
    for _, corner in ipairs(VGA.Surface.CORNERS) do
        local piece = ring.pieces[corner[1]]
        piece:ClearAllPoints()
        piece:SetSize(radius, radius)
        piece:SetPoint(corner[1], ring.frame, corner[1])
        if ring.picture ~= picture then piece:SetTexture(picture) end
    end
    ring.picture = picture
end

local function update_edges(ring, thickness)
    for _, edge in ipairs(EDGES) do
        local piece, far = ring.pieces[edge[1]], OPPOSITE[edge[1]]
        piece:ClearAllPoints()
        piece:SetPoint(edge[2], ring.pieces[edge[4]], far[1])
        piece:SetPoint(edge[3], ring.pieces[edge[5]], far[2])
        if edge[6] then piece:SetWidth(thickness) else piece:SetHeight(thickness) end
    end
end

local function update_colour(ring)
    local plan = ring.plan
    for _, piece in pairs(ring.pieces) do piece:SetVertexColor(plan.colour[1], plan.colour[2], plan.colour[3], plan.alpha or 1) end
end

local function update_shown(ring)
    if ring.plan.shown == nil then return end
    for _, piece in pairs(ring.pieces) do piece:SetShown(ring.plan.shown) end
end

function VGA.Ring.update(ring, plan)
    VGA.Plan.update_kept(ring, plan, VGA.Ring.PLAN)
    local kept = ring.plan
    update_shown(ring)
    if not (kept.thickness and kept.colour) then return end
    local thickness = VGA.Scale.read_whole_pixels(kept.thickness, ring.frame)
    local radius = kept.rounding and VGA.Scale.read_whole_pixels(kept.rounding, ring.frame) or ring.ratio * thickness
    update_corners(ring, thickness, radius)
    update_edges(ring, thickness)
    update_colour(ring)
end
