-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's surface (K0256, K0267, K1121): a rounded ground drawn of four corner pieces and three bands, a colour at its top running to another at its foot. Made on a frame in a draw layer and level, around that frame or another (plan: layer, level, around); laid by its plan - inset from the frame's edges, radius of its corners, top and bottom colour, alpha, shown, and flat for a foot left square, as a nameplate's tab stands on its bar, false to round it again (K1123). A fade, LEFT or RIGHT, runs its top colour across instead of down, at its alpha on the other side and fading to nothing on the side named, the corners there clear (K1363). Every inset and radius lies on whole screen pixels in the frame's own scale and every piece keeps its layout on whole pixels, so the pieces meet without a seam (K0562); the frame it is made on is left as its owner made it (K1123). update keeps what a plan names and lays the surface by all it was told; until it knows a radius and its colours it lays nothing. Its four corners with their texture coordinates are LibVGA's one list of corners (CORNERS), which the ring and the notches draw by too. A colour of LibVGA's is handed to the game's gradient as the game's own colour, made once for each colour and alpha and kept (read_game_colour). Where only the colours change and often - a pill at every combat event -, update_colours sets them alone, without a plan's table and without laying a piece (K1128). Its bands are laid against its own corner pieces, never against the frame, so that pieces rounded to whole pixels each for itself still meet: laid against the frame, a middle band and a corner could part by a pixel and show what lay beneath - gold dots at the level badge's sides (K1148).

-- {K1363} {K1148} {K1128} {K1123} {K1121} {K0562} {K0349} {K0346} {K0334} {K0267} {K0256}

local VGA = LibVGA
VGA.Surface = {}
VGA.Surface.CORNERS = {
    { "TOPLEFT", 0, 1, 0, 1 },
    { "TOPRIGHT", 1, 0, 0, 1 },
    { "BOTTOMLEFT", 0, 1, 1, 0 },
    { "BOTTOMRIGHT", 1, 0, 1, 0 },
}
VGA.Surface.PLAN = {
    { "layer", "string" },
    { "level", "number" },
    { "around", "frame" },
    { "inset", "number" },
    { "radius", "number" },
    { "top", "colour" },
    { "bottom", "colour" },
    { "alpha", "number" },
    { "shown", "boolean" },
    { "flat", "boolean" },
    { "fade", "string" },
}
local BANDS = { "TOP", "BOTTOM", "MIDDLE" }
local FOOT = { "BOTTOMLEFT", "BOTTOMRIGHT", "BOTTOM" }
local UPPER = { "TOPLEFT", "TOPRIGHT", "TOP" }
local LOWER = FOOT

local made = setmetatable({}, { __mode = "k" })

function VGA.Surface.read_game_colour(colour, alpha)
    alpha = alpha or 1
    made[colour] = made[colour] or {}
    made[colour][alpha] = made[colour][alpha] or CreateColor(colour[1], colour[2], colour[3], alpha)
    return made[colour][alpha]
end

function VGA.Surface.create(frame, plan)
    local surface = { frame = plan.around or frame, pieces = {} }
    for _, corner in ipairs(VGA.Surface.CORNERS) do
        local piece = frame:CreateTexture(nil, plan.layer, nil, plan.level)
        VGA.Scale.update_pixel_round(piece)
        piece:SetTexture(VGA.MEDIA .. "Corner")
        piece:SetTexCoord(corner[2], corner[3], corner[4], corner[5])
        surface.pieces[corner[1]] = piece
    end
    for _, band in ipairs(BANDS) do
        local piece = frame:CreateTexture(nil, plan.layer, nil, plan.level)
        VGA.Scale.update_pixel_round(piece)
        piece:SetColorTexture(1, 1, 1, 1)
        surface.pieces[band] = piece
    end
    VGA.Plan.update_kept(surface, plan, VGA.Surface.PLAN)
    return surface
end

local function update_flat_foot(surface, inset)
    local frame, pieces = surface.frame, surface.pieces
    pieces.BOTTOMLEFT:Hide()
    pieces.BOTTOMRIGHT:Hide()
    pieces.BOTTOM:Hide()
    pieces.MIDDLE:ClearAllPoints()
    pieces.MIDDLE:SetPoint("TOPLEFT", pieces.TOPLEFT, "BOTTOMLEFT")
    pieces.MIDDLE:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
end

local function update_foot(surface, inset)
    local pieces, plan = surface.pieces, surface.plan
    if plan.flat then return update_flat_foot(surface, inset) end
    if plan.flat == false and plan.shown ~= false then
        for _, name in ipairs(FOOT) do pieces[name]:Show() end
    end
end

local function update_corners(surface, inset, radius)
    for _, corner in ipairs(VGA.Surface.CORNERS) do
        local point = corner[1]
        local piece = surface.pieces[point]
        piece:ClearAllPoints()
        piece:SetSize(radius, radius)
        piece:SetPoint(point, surface.frame, point, point:find("LEFT") and inset or -inset, point:find("TOP") and -inset or inset)
    end
end

local function update_bands(surface)
    local pieces = surface.pieces
    pieces.TOP:ClearAllPoints()
    pieces.TOP:SetPoint("TOPLEFT", pieces.TOPLEFT, "TOPRIGHT")
    pieces.TOP:SetPoint("BOTTOMRIGHT", pieces.TOPRIGHT, "BOTTOMLEFT")
    pieces.BOTTOM:ClearAllPoints()
    pieces.BOTTOM:SetPoint("TOPLEFT", pieces.BOTTOMLEFT, "TOPRIGHT")
    pieces.BOTTOM:SetPoint("BOTTOMRIGHT", pieces.BOTTOMRIGHT, "BOTTOMLEFT")
    pieces.MIDDLE:ClearAllPoints()
    pieces.MIDDLE:SetPoint("TOPLEFT", pieces.TOPLEFT, "BOTTOMLEFT")
    pieces.MIDDLE:SetPoint("BOTTOMRIGHT", pieces.BOTTOMRIGHT, "TOPRIGHT")
end

local function update_faded(surface, colour, alpha)
    local pieces, fade = surface.pieces, surface.plan.fade
    local left = fade == "LEFT" and 0 or alpha
    local right = fade == "LEFT" and alpha or 0
    for _, corner in ipairs(VGA.Surface.CORNERS) do
        pieces[corner[1]]:SetVertexColor(colour[1], colour[2], colour[3], corner[1]:find(fade) and 0 or alpha)
    end
    for _, band in ipairs(BANDS) do
        pieces[band]:SetGradient("HORIZONTAL", VGA.Surface.read_game_colour(colour, left), VGA.Surface.read_game_colour(colour, right))
    end
end

local function update_coloured(surface)
    local pieces, plan = surface.pieces, surface.plan
    local top, bottom, alpha = plan.top, plan.bottom, plan.alpha or 1
    if plan.fade then return update_faded(surface, top, alpha) end
    for _, name in ipairs(UPPER) do pieces[name]:SetVertexColor(top[1], top[2], top[3], alpha) end
    for _, name in ipairs(LOWER) do pieces[name]:SetVertexColor(bottom[1], bottom[2], bottom[3], alpha) end
    pieces.MIDDLE:SetGradient("VERTICAL", VGA.Surface.read_game_colour(bottom, alpha), VGA.Surface.read_game_colour(top, alpha))
end

local function update_shown(surface)
    if surface.plan.shown == nil then return end
    for _, piece in pairs(surface.pieces) do piece:SetShown(surface.plan.shown) end
end

local function update_laid(surface)
    local plan = surface.plan
    if not (plan.radius and plan.top and plan.bottom) then return end
    local inset = VGA.Scale.read_whole_pixels(plan.inset or 0, surface.frame)
    local radius = VGA.Scale.read_whole_pixels(math.max(plan.radius, 1), surface.frame)
    update_corners(surface, inset, radius)
    update_bands(surface)
    update_coloured(surface)
    update_foot(surface, inset)
end

function VGA.Surface.update(surface, plan)
    VGA.Plan.update_kept(surface, plan, VGA.Surface.PLAN)
    update_shown(surface)
    update_laid(surface)
end

function VGA.Surface.update_colours(surface, top, bottom)
    surface.plan.top, surface.plan.bottom = top, bottom
    update_coloured(surface)
end

