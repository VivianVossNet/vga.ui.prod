-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's swing light (K0881, K1154; before in Shimmer.lua): a white line that walks once round an action key's rim in the time until the next auto attack or shot, and begins anew where its owner hands it the next time. VGA.SwingRun.create(frame, { thickness }) makes it, VGA.SwingRun.update(run, { seconds, read_next }) starts it - seconds that come secret or are no number are passed over -, VGA.SwingRun.update(run, { stopped = true }) ends it.

-- {K1198} {K1163} {K1154} {K0881}

local VGA = LibVGA
VGA.SwingRun = {}
local render_run
local WHITE = { 1, 1, 1 }
local RUN_PATH = {
    { "EDGETOP", "TOPLEFT", 1, 0, true }, { "TOPRIGHT" }, { "EDGERIGHT", "TOPRIGHT", 0, -1, false }, { "BOTTOMRIGHT" },
    { "EDGEBOTTOM", "BOTTOMRIGHT", -1, 0, true }, { "BOTTOMLEFT" }, { "EDGELEFT", "BOTTOMLEFT", 0, 1, false }, { "TOPLEFT" },
}

local function check_plain_seconds(seconds)
    if issecretvalue and issecretvalue(seconds) then return false end
    return type(seconds) == "number" and seconds > 0
end

local function update_run_edge(run, piece, step, length)
    local thickness, radius = run.thickness_whole, run.radius
    piece:SetShown(length > 0)
    if length <= 0 then return end
    piece:ClearAllPoints()
    piece:SetPoint(step[2], run, step[2], step[3] * radius, step[4] * radius)
    if step[5] then piece:SetSize(length, thickness) else piece:SetSize(thickness, length) end
end

local function update_run_path(run)
    local straight = math.max(0, run:GetWidth() - 2 * run.radius)
    local bend = run.radius * math.pi / 2
    local walked, start = run.share * 4 * (straight + bend), 0
    for _, step in ipairs(RUN_PATH) do
        local piece, length = run.ring.pieces[step[1]], step[2] and straight or bend
        local reached = math.min(math.max(walked - start, 0), length)
        if step[2] then update_run_edge(run, piece, step, reached) else piece:SetShown(length > 0 and reached >= length / 2) end
        start = start + length
    end
end

local function update_swing_run_share(run)
    run.share = math.min((GetTime() - run.start) / run.seconds, 1)
    update_run_path(run)
    if run.share < 1 then return end
    run:SetScript("OnUpdate", nil)
    if run.read_next then render_run(run, run.read_next(), run.read_next) end
end

local function update_swing_run_safely(run)
    VGA.Safely.update("swing run", update_swing_run_share, run)
end

function VGA.SwingRun.create(frame, plan)
    local thickness = plan.thickness
    local run = CreateFrame("Frame", nil, frame)
    run:SetAllPoints(frame)
    run:SetFrameLevel(frame:GetFrameLevel() + 2)
    run.thickness = thickness
    run.ring = VGA.Ring.create(run, { layer = "OVERLAY", level = 7, bold = true })
    run:Hide()
    return run
end

function render_run(run, seconds, read_next)
    if not check_plain_seconds(seconds) then return end
    run.read_next = read_next
    VGA.Ring.update(run.ring, { thickness = run.thickness, colour = WHITE, alpha = 1, rounding = false })
    run.thickness_whole = VGA.Scale.read_whole_pixels(run.thickness, run)
    run.radius = run.ring.ratio * run.thickness_whole
    run.start, run.seconds = GetTime(), seconds
    run:Show()
    run:SetScript("OnUpdate", update_swing_run_safely)
    update_swing_run_share(run)
end

local function update_started(run, seconds)
    render_run(run, seconds, run.plan.read_next)
end

local function update_stopped(run, stopped)
    if not stopped then return end
    run:SetScript("OnUpdate", nil)
    run:Hide()
end

VGA.SwingRun.PLAN = {
    { "thickness", "number" },
    { "read_next", "function|false" },
    { "seconds", "any", update_started },
    { "stopped", "boolean", update_stopped },
}

function VGA.SwingRun.update(run, plan)
    VGA.Plan.update_kept(run, plan, VGA.SwingRun.PLAN)
    VGA.Plan.update(run, plan, VGA.SwingRun.PLAN)
end
