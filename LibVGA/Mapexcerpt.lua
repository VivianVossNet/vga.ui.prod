-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's map excerpt (K1415), a meta-object as manual/view/vga-questlog-map.html A draws it (K1414): a short, still excerpt of a map plane - LibVGA's map canvas, its pictures given by its owner as the world map lays them, neither the wheel nor a drag moving it, so a page scrolls over it -, framed as the minimap: corners of eight draft pixels, three of metal and one of black about the map, the corners notched in the ground around it; on it, where given, the quest's area, drawn by LibVGA's map area which it owns (VGA.MapArea, K1416, K1431): the area of a quest under way, never a sign in its middle (K0967, K0968) -, LibVGA's map marks given as items at 20 draft pixels, and the zone's name in gold at its lower left. A left click on it, where its owner gives on_click, is its owner's - the Questlog opens our world map there (K1430). Fed by a plan - the map's width and height, the ground around, the plane's aspect, the view's centre and zoom, the pictures' reader, the area, the marks, the words -; its owner places it; the width and height it is given are its whole, the rim of four draft pixels included (K1417). One task: show one place on a map, small.

-- {K1439} {K1436} {K1431} {K1430} {K1428} {K1425} {K1420} {K1417} {K1416} {K1415} {K1414}

local VGA = LibVGA
VGA.MapExcerpt = {}
local colours = VGA.COLOURS
local RIM, METAL, RADIUS = 4, 3, 8
local SIGN, INSET = 20, 6
local LAYER = "excerpt"

VGA.MapExcerpt.PLAN = {
    { "width", "number" },
    { "height", "number" },
    { "ground", "colour" },
    { "aspect", "number" },
    { "across", "number" },
    { "down", "number" },
    { "zoom", "number" },
    { "read_pictures", "function" },
    { "area", "table|false" },
    { "grid", "table|false" },
    { "marks", "table" },
    { "words", "string|false" },
    { "on_click", "function|false" },
}

local function update_area(excerpt, area)
    VGA.MapArea.update(excerpt.areas, { areas = area and { area } or {}, grid = excerpt.plan.grid or false })
end

local function render_view(canvas)
    local excerpt = canvas.excerpt
    local kept = excerpt.plan
    if kept.read_pictures then VGA.MapCanvas.update_pictures(canvas, kept.read_pictures(canvas)) end
    update_area(excerpt, kept.area)
    VGA.MapMarks.update_placed(canvas)
end

local function render_clicked(excerpt, button)
    if button == "LeftButton" and excerpt.plan and excerpt.plan.on_click then excerpt.plan.on_click(excerpt) end
end

function VGA.MapExcerpt.create(parent)
    local excerpt = CreateFrame("Frame", nil, parent)
    excerpt:SetScript("OnMouseUp", render_clicked)
    excerpt.canvas = VGA.MapCanvas.create(excerpt, { still = true, on_view = render_view })
    excerpt.canvas.excerpt = excerpt
    VGA.MapCanvas.update(excerpt.canvas, { sea = colours.map_sea })
    excerpt.areas = VGA.MapArea.create(excerpt.canvas)
    excerpt.rim = CreateFrame("Frame", nil, excerpt)
    excerpt.rim:SetAllPoints()
    excerpt.rim:SetFrameLevel(excerpt.canvas:GetFrameLevel() + 6)
    excerpt.band = CreateFrame("Frame", nil, excerpt.rim)
    excerpt.inside = VGA.Notches.create(excerpt.rim, { layer = "ARTWORK", level = 0, around = excerpt.canvas })
    excerpt.corners = VGA.Notches.create(excerpt.rim, { layer = "ARTWORK", level = 1, around = excerpt })
    excerpt.metal = VGA.Ring.create(excerpt.rim, { layer = "OVERLAY", level = 0, around = excerpt.band })
    excerpt.line = VGA.Ring.create(excerpt.rim, { layer = "OVERLAY", level = 1, around = excerpt })
    excerpt.words = VGA.Text.create(excerpt.rim, { kind = "small", colour = colours.gold, across = "LEFT", lines = 1 })
    return excerpt
end

local function update_frame(excerpt, kept)
    local size = VGA.Scale.read_draft_size
    local rim, line = size(RIM), size(RIM - METAL)
    excerpt:SetSize(kept.width, kept.height)
    excerpt.canvas:ClearAllPoints()
    excerpt.canvas:SetPoint("TOPLEFT", excerpt, "TOPLEFT", rim, -rim)
    excerpt.canvas:SetSize(kept.width - 2 * rim, kept.height - 2 * rim)
    excerpt.band:ClearAllPoints()
    excerpt.band:SetPoint("TOPLEFT", excerpt, "TOPLEFT", line, -line)
    excerpt.band:SetPoint("BOTTOMRIGHT", excerpt, "BOTTOMRIGHT", -line, line)
    VGA.Notches.update(excerpt.corners, { radius = size(RADIUS), colour = kept.ground or colours.ground })
    VGA.Notches.update(excerpt.inside, { radius = size(RADIUS - RIM), colour = colours.map_rim })
    VGA.Ring.update(excerpt.metal, { thickness = size(METAL), colour = colours.map_rim, alpha = 1, rounding = size(RADIUS) - line })
    VGA.Ring.update(excerpt.line, { thickness = line, colour = { 0, 0, 0 }, alpha = 1, rounding = size(RADIUS) })
end

local function update_words(excerpt, words)
    local inset = VGA.Scale.read_draft_size(INSET)
    VGA.Text.update(excerpt.words, { words = words or "", width = excerpt.canvas:GetWidth() - 2 * inset, shown = words and true or false })
    excerpt.words:ClearAllPoints()
    excerpt.words:SetPoint("BOTTOMLEFT", excerpt.canvas, "BOTTOMLEFT", inset, inset)
end

function VGA.MapExcerpt.update(excerpt, plan)
    VGA.Plan.update_kept(excerpt, plan, VGA.MapExcerpt.PLAN)
    local kept = excerpt.plan
    if not (kept.width and kept.height) then return end
    update_frame(excerpt, kept)
    update_words(excerpt, kept.words)
    excerpt:EnableMouse(kept.on_click and true or false)
    VGA.MapMarks.update(excerpt.canvas, { layer = LAYER, items = kept.marks or {}, size = VGA.Scale.read_draft_size(SIGN) })
    VGA.MapCanvas.update(excerpt.canvas, { aspect = kept.aspect or 1 })
    VGA.MapCanvas.update(excerpt.canvas, { across = kept.across or 0.5, down = kept.down or 0.5, zoom = kept.zoom or 1 })
end
