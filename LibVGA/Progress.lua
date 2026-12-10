-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's slim progress as the accepted draft draws .bar (manual/view/vga-auctions.html, K0632): four draft pixels high, fully rounded, a grey track and the done share in gold over it; a user may ask it thinner and in another colour - the pet's experience two draft pixels in the experience's blue (K1340).

-- {K1340} {K1198} {K1146} {K0632}

local VGA = LibVGA
VGA.Progress = {}
local colours = VGA.COLOURS
local HEIGHT = 4

function VGA.Progress.create(parent)
    local progress = CreateFrame("Frame", nil, parent)
    progress.track = VGA.Surface.create(progress, { layer = "BACKGROUND", level = 0 })
    progress.done = CreateFrame("Frame", nil, progress)
    progress.done:SetPoint("TOPLEFT")
    progress.done:SetPoint("BOTTOMLEFT")
    progress.fill = VGA.Surface.create(progress.done, { layer = "ARTWORK", level = 0 })
    return progress
end

VGA.Progress.PLAN = {
    { "share", "number" },
    { "width", "number" },
    { "height", "number" },
    { "colour", "colour" },
}

function VGA.Progress.update(progress, plan)
    VGA.Plan.update_kept(progress, plan, VGA.Progress.PLAN)
    local share, width = progress.plan.share or 0, progress.plan.width
    if not width then return end
    local height = math.max(2, VGA.Scale.read_draft_size(progress.plan.height or HEIGHT))
    local colour = progress.plan.colour or colours.gold
    progress:SetSize(width, height)
    progress.done:SetWidth(math.max(height, width * math.min(math.max(share, 0), 1)))
    VGA.Surface.update(progress.track, { inset = 0, radius = height / 2, top = colours.edge, bottom = colours.edge, alpha = 1 })
    VGA.Surface.update(progress.fill, { inset = 0, radius = height / 2, top = colour, bottom = colour, alpha = 1 })
end
