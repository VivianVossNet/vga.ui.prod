-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's running shimmer (K0615, K1164; before in Shimmer.lua): the shimmer of something new laid once as an animation that runs by itself, for frames the addon may not touch each frame - the game's aura buttons while auras are secret (K0615) -: the frame brightened, every three seconds a light running once round its rim that ends in a star flashing at its corner, the times VGA.Shimmer's own (VGA.Shimmer.TIMES). Its light runs round the rim in four straight legs of Translation animations, one after another - right, down, left, up -, not along a Path: Forever's Path has no SetCurve, whose call broke every own debuff's button on foes since K0615 (K0719), and without it the light ran the top edge alone and stood at the right (K0720). VGA.RunningShimmer.create(frame, { side }) makes and starts it and gives its animation group back; nothing lays it afterwards. One task: the shimmer that runs without its owner.

-- {K1164} {K0720} {K0719} {K0615}

local VGA = LibVGA
VGA.RunningShimmer = {}
local colours = VGA.COLOURS
local TIMES = VGA.Shimmer.TIMES

local function create_alpha(group, target, from, to, delay, duration)
    local fade = group:CreateAnimation("Alpha")
    fade:SetTarget(target)
    fade:SetFromAlpha(from)
    fade:SetToAlpha(to)
    fade:SetStartDelay(delay)
    fade:SetDuration(duration)
    return fade
end

local RIM_LEGS = { { 1, 0 }, { 0, -1 }, { -1, 0 }, { 0, 1 } }

local function update_running_legs(slides, width, height, delay)
    local run, round = TIMES.run_end * TIMES.cycle, 2 * (width + height)
    local start = delay
    for leg, move in ipairs(RIM_LEGS) do
        local length = move[1] ~= 0 and width or height
        local slide = slides[leg]
        slide:SetOffset(move[1] * width, move[2] * height)
        slide:SetStartDelay(start)
        slide:SetDuration(run * length / round)
        start = start + run * length / round
    end
end

local function create_running_dot(frame, group, width, height, index, step)
    local dot, size = frame:CreateTexture(nil, "OVERLAY", nil, 7), VGA.Scale.read_draft_size(4)
    local colour = index == 1 and { 1, 1, 1 } or colours.gold_high
    dot:SetTexture(VGA.MEDIA .. "Disc")
    dot:SetBlendMode("ADD")
    dot:SetSize(size, size)
    dot:SetPoint("CENTER", frame, "TOPLEFT", 0, 0)
    dot:SetVertexColor(colour[1], colour[2], colour[3], 1)
    dot:SetAlpha(0)
    local delay, run, slides = step[1] * TIMES.run_end * TIMES.cycle, TIMES.run_end * TIMES.cycle, {}
    for leg in ipairs(RIM_LEGS) do
        slides[leg] = group:CreateAnimation("Translation")
        slides[leg]:SetTarget(dot)
    end
    update_running_legs(slides, width, height, delay)
    create_alpha(group, dot, step[2], step[2], delay, run)
    return slides
end

local function create_scale(group, target, from, to, delay, duration)
    local grow = group:CreateAnimation("Scale")
    grow:SetTarget(target)
    if grow.SetScaleFrom then
        grow:SetScaleFrom(from, from)
        grow:SetScaleTo(to, to)
    else
        grow:SetFromScale(from, from)
        grow:SetToScale(to, to)
    end
    grow:SetStartDelay(delay)
    grow:SetDuration(duration)
end

local function create_running_star(frame, group)
    local star, size = frame:CreateTexture(nil, "OVERLAY", nil, 7), VGA.Scale.read_draft_size(14)
    star:SetTexture(VGA.MEDIA .. "Star")
    star:SetBlendMode("ADD")
    star:SetSize(size, size)
    star:SetPoint("CENTER", frame, "TOPLEFT", VGA.Scale.read_draft_size(1), -VGA.Scale.read_draft_size(1))
    star:SetAlpha(0)
    local rise, fall = (TIMES.star_peak - TIMES.star_from) * TIMES.cycle, (TIMES.star_end - TIMES.star_peak) * TIMES.cycle
    create_alpha(group, star, 0, 1, TIMES.star_from * TIMES.cycle, rise)
    create_alpha(group, star, 1, 0, TIMES.star_peak * TIMES.cycle, fall)
    create_scale(group, star, 0.3, 1.2, TIMES.star_from * TIMES.cycle, rise)
    create_scale(group, star, 1.2, 0.4, TIMES.star_peak * TIMES.cycle, fall)
    local turn = group:CreateAnimation("Rotation")
    turn:SetTarget(star)
    turn:SetDegrees(-90)
    turn:SetStartDelay(TIMES.star_from * TIMES.cycle)
    turn:SetDuration(rise + fall)
end

VGA.RunningShimmer.PLAN = {
    { "side", "number" },
}

function VGA.RunningShimmer.create(frame, plan)
    local side = plan.side
    local bright = frame:CreateTexture(nil, "OVERLAY", nil, 1)
    bright:SetAllPoints()
    bright:SetColorTexture(1, 1, 1, 0.12)
    bright:SetBlendMode("ADD")
    local group = frame:CreateAnimationGroup()
    group:SetLooping("REPEAT")
    for index, step in ipairs(TIMES.trail) do create_running_dot(frame, group, side, side, index, step) end
    create_running_star(frame, group)
    create_alpha(group, bright, 1, 1, 0, TIMES.cycle)
    group:Play()
    return group
end
