-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's shimmer for something new: the button brightened, every three seconds a light running once round its rim that ends in a star flashing at its corner - the bags' new items' (K0403, K0477) and the action keys' newly learned spells' (K0482) -, laid by its owner each frame with the cycle's phase and the button's side, taken away whole by delete_shimmer; or, by create_running_shimmer, laid once as an animation that runs by itself, for frames the addon may not touch each frame - the game's aura buttons while auras are secret (K0615). Its light runs round the rim in four straight legs of Translation animations, one after another - right, down, left, up -, not along a Path: Forever's Path has no SetCurve, whose call broke every own debuff's button on foes since K0615 (K0719), and without it the light ran the top edge alone and stood at the right (K0720). And a timed run for a key whose work repeats at a known pace - the auto attack's swings (K0881): VGA.Shimmer.create_swing_run makes, on a frame of its own above the key, the bags' bold ring in white at the key's rim width, so it lies exactly on the key's rim; VGA.Shimmer.render_swing_run starts it anew for a given number of seconds - and, given a reader of the next round's seconds, starts it again at once at each round's end, for as long as it runs (K0883) -, the white frame growing from the top's left end clockwise round the rim, from nothing to whole, as manual/view/vga-mainbar.html's section C draws it, and standing whole once the time is over; VGA.Shimmer.update_swing_run_stopped takes it away. A duration the game keeps secret, or none, starts nothing. It touches no attribute of the key, which may be protected. And the same run once round any rectangle, for a notice that earns it - the gold place toast of a discovery (K1048): VGA.Shimmer.create_rim_run makes it on a frame, VGA.Shimmer.render_rim_run lays its legs to the frame's width and height, each leg as long in time as in length, and plays it once, the light starting at the top left, running clockwise all round and ending in the star flashing at that corner, as the bags' does. Since K1154: VGA.Shimmer.create(button, plan) makes the shimmer, or, named running with its side, the light that runs round an aura without end; VGA.Shimmer.update_phase(button, phase, side) is its narrow verb, called every frame for every shimmering button, so it takes no plan; the light run once round a rim, which nobody called since the toast's banner lost its rim (K1098), is struck (K1156); the swing's light stands in Swingrun.lua. Since K1164 the light that runs by itself is an object of its own, VGA.RunningShimmer (LibVGA/Runningshimmer.lua), which takes its times from VGA.Shimmer.TIMES; this file makes the laid shimmer alone.

-- {K1164} {K1156} {K1154} {K1048} {K0719} {K0720} {K0403} {K0482} {K0615} {K0881} {K0883}

local VGA = LibVGA
VGA.Shimmer = {}
local colours = VGA.COLOURS
local CYCLE = 3
local RUN_END = 0.26
local STAR_FROM, STAR_PEAK, STAR_END = 0.24, 0.27, 0.34
local TRAIL = { { 0, 1 }, { 0.025, 0.6 }, { 0.05, 0.3 } }
VGA.Shimmer.TIMES = { cycle = CYCLE, run_end = RUN_END, star_from = STAR_FROM, star_peak = STAR_PEAK, star_end = STAR_END, trail = TRAIL }

local function read_draft(pixels)
    return VGA.Scale.read_draft_size(pixels)
end

local function create_shimmer(button)
    button.vga_bright = button:CreateTexture(nil, "OVERLAY", nil, 1)
    button.vga_bright:SetAllPoints()
    button.vga_bright:SetColorTexture(1, 1, 1, 0.18)
    button.vga_bright:SetBlendMode("ADD")
    button.vga_trail = {}
    for index in ipairs(TRAIL) do
        local dot = button:CreateTexture(nil, "OVERLAY", nil, 7)
        dot:SetTexture(VGA.MEDIA .. "Disc")
        dot:SetBlendMode("ADD")
        button.vga_trail[index] = dot
    end
    button.vga_star = button:CreateTexture(nil, "OVERLAY", nil, 7)
    button.vga_star:SetTexture(VGA.MEDIA .. "Star")
    button.vga_star:SetBlendMode("ADD")
end

local function read_point(share, side)
    local walked = (share % 1) * 4
    local edge, along = math.floor(walked), walked % 1
    if edge == 0 then return along * side, 0 end
    if edge == 1 then return side, -along * side end
    if edge == 2 then return side - along * side, -side end
    return 0, -side + along * side
end

local function update_trail(button, phase, side)
    local dot = read_draft(4)
    for index, step in ipairs(TRAIL) do
        local piece = button.vga_trail[index]
        local share = phase / RUN_END - step[1]
        piece:SetShown(phase < RUN_END and share >= 0)
        if piece:IsShown() then
            local across, down = read_point(share, side)
            local colour = index == 1 and { 1, 1, 1 } or colours.gold_high
            piece:SetSize(dot, dot)
            piece:ClearAllPoints()
            piece:SetPoint("CENTER", button, "TOPLEFT", across, down)
            piece:SetVertexColor(colour[1], colour[2], colour[3], step[2])
        end
    end
end

local function update_star(button, phase)
    local star = button.vga_star
    star:SetShown(phase >= STAR_FROM and phase <= STAR_END)
    if not star:IsShown() then return end
    local rising = phase <= STAR_PEAK
    local share = rising and (phase - STAR_FROM) / (STAR_PEAK - STAR_FROM) or (phase - STAR_PEAK) / (STAR_END - STAR_PEAK)
    local scale = rising and 0.3 + 0.9 * share or 1.2 - 0.8 * share
    local size = read_draft(14) * scale
    star:SetSize(size, size)
    star:ClearAllPoints()
    star:SetPoint("CENTER", button, "TOPLEFT", read_draft(1), -read_draft(1))
    star:SetRotation(math.rad(rising and 45 * share or 45 + 45 * share))
    star:SetAlpha(rising and share or 1 - share)
end

function VGA.Shimmer.read_phase()
    return (GetTime() % CYCLE) / CYCLE
end

function VGA.Shimmer.update_phase(button, phase, side)
    button.vga_bright:Show()
    update_trail(button, phase, side)
    update_star(button, phase)
end

function VGA.Shimmer.delete(button)
    button.vga_bright:Hide()
    for _, dot in ipairs(button.vga_trail) do dot:Hide() end
    button.vga_star:Hide()
end

function VGA.Shimmer.create(button)
    return create_shimmer(button)
end
