-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's map excerpt (K1415), a meta-object as manual/view/vga-questlog-map.html A draws it (K1414): a short, still excerpt of a map plane - LibVGA's map canvas, its pictures given by its owner as the world map lays them, neither the wheel nor a drag moving it, so a page scrolls over it -, framed as the minimap: corners of eight draft pixels, three of metal and one of black about the map, the corners notched in the ground around it; on it, where given, an area as tiles of sixteen draft pixels on its own view (K1416) - every tile holding a point given, a point spreading to its neighbours where asked, filled in gold, the outer corners rounded by half a tile, every open side dashed in the gold a little stronger: the area of a quest under way, never a sign in its middle (K0967, K0968) -, LibVGA's map marks given as items at 20 draft pixels, and the zone's name in gold at its lower left. Fed by a plan - the map's width and height, the ground around, the plane's aspect, the view's centre and zoom, the pictures' reader, the area, the marks, the words -; its owner places it; the width and height it is given are its whole, the rim of four draft pixels included (K1417). One task: show one place on a map, small.

-- {K1417} {K1416} {K1415} {K1414}

local VGA = LibVGA
VGA.MapExcerpt = {}
local colours = VGA.COLOURS
local RIM, METAL, RADIUS = 4, 3, 8
local CELL, FILL, LINE = 16, 0.22, 0.6
local WHOLE = { 0, 1, 0, 1 }
local SIDES = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local QUARTERS = {
    TOPLEFT = { across = 0, down = 0, sides = { "up", "left" }, disc = { 0, 0.5, 0, 0.5 }, arc = { 0, 1, 0, 1 } },
    TOPRIGHT = { across = 1, down = 0, sides = { "up", "right" }, disc = { 0.5, 1, 0, 0.5 }, arc = { 1, 0, 0, 1 } },
    BOTTOMLEFT = { across = 0, down = 1, sides = { "down", "left" }, disc = { 0, 0.5, 0.5, 1 }, arc = { 0, 1, 1, 0 } },
    BOTTOMRIGHT = { across = 1, down = 1, sides = { "down", "right" }, disc = { 0.5, 1, 0.5, 1 }, arc = { 1, 0, 1, 0 } },
}
local EDGES = {
    up = { across = true, at = 0, corners = { "TOPLEFT", "TOPRIGHT" } },
    down = { across = true, at = 1, corners = { "BOTTOMLEFT", "BOTTOMRIGHT" } },
    left = { across = false, at = 0, corners = { "TOPLEFT", "BOTTOMLEFT" } },
    right = { across = false, at = 1, corners = { "TOPRIGHT", "BOTTOMRIGHT" } },
}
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
    { "marks", "table" },
    { "words", "string|false" },
}

local function read_piece(excerpt, kind)
    excerpt.used = excerpt.used + 1
    local piece = excerpt.pieces[excerpt.used] or excerpt.canvas.marks:CreateTexture(nil, "ARTWORK")
    excerpt.pieces[excerpt.used] = piece
    piece.vga_kind = kind
    piece:ClearAllPoints()
    piece:Show()
    return piece
end

local function update_piece(excerpt, kind, place, look)
    local piece = read_piece(excerpt, kind)
    if look.file then piece:SetTexture(VGA.MEDIA .. look.file) else piece:SetColorTexture(1, 1, 1, 1) end
    piece:SetTexCoord(look.coords[1], look.coords[2], look.coords[3], look.coords[4])
    piece:SetVertexColor(colours.gold[1], colours.gold[2], colours.gold[3], look.alpha)
    piece:SetPoint("TOPLEFT", excerpt.canvas, "TOPLEFT", place[1], -place[2])
    piece:SetSize(place[3], place[4])
end

local function write_cell(cells, column, row, room)
    if column >= 0 and row >= 0 and column < room[1] and row < room[2] then cells[column .. ":" .. row] = { column, row } end
end

local function write_point_cells(cells, centre, spread, room)
    for column = centre[1] - spread, centre[1] + spread do
        for row = centre[2] - spread, centre[2] + spread do write_cell(cells, column, row, room) end
    end
end

local function read_cells(canvas, area, cell)
    local cells, room = {}, { math.ceil(canvas:GetWidth() / cell), math.ceil(canvas:GetHeight() / cell) }
    for _, point in ipairs(area.points or {}) do
        local x, y = VGA.MapCanvas.read_mark_point(canvas, point[1], point[2])
        write_point_cells(cells, { math.floor(x / cell), math.floor(y / cell) }, area.spread or 0, room)
    end
    return cells
end

local function read_open(cells, column, row)
    local open = {}
    for side, step in pairs(SIDES) do open[side] = cells[(column + step[1]) .. ":" .. (row + step[2])] == nil end
    return open
end

local function update_quarter(excerpt, quarter, origin, open)
    local half = origin[3] / 2
    local place = { origin[1] + quarter.across * half, origin[2] + quarter.down * half, half, half }
    if not (open[quarter.sides[1]] and open[quarter.sides[2]]) then return update_piece(excerpt, "fill", place, { coords = WHOLE, alpha = FILL }) end
    update_piece(excerpt, "round", place, { file = "Disc", coords = quarter.disc, alpha = FILL })
    update_piece(excerpt, "arc", place, { file = "CornerRing8", coords = quarter.arc, alpha = LINE })
end

local function update_dashes(excerpt, edge, origin, open)
    local cell, line = origin[3], 1
    local half = cell / 2
    for index, corner in ipairs(edge.corners) do
        local quarter = QUARTERS[corner]
        if not (open[quarter.sides[1]] and open[quarter.sides[2]]) then
            local start = (index - 1) * half + half / 4
            local x, y = origin[1] + (edge.across and start or edge.at * (cell - line)), origin[2] + (edge.across and edge.at * (cell - line) or start)
            update_piece(excerpt, "dash", { x, y, edge.across and half / 2 or line, edge.across and line or half / 2 }, { coords = WHOLE, alpha = LINE })
        end
    end
end

local function update_cell(excerpt, cells, cell, size)
    local origin, open = { cell[1] * size, cell[2] * size, size }, read_open(cells, cell[1], cell[2])
    for _, quarter in pairs(QUARTERS) do update_quarter(excerpt, quarter, origin, open) end
    for side, edge in pairs(EDGES) do
        if open[side] then update_dashes(excerpt, edge, origin, open) end
    end
end

local function update_area(excerpt, area)
    excerpt.used = 0
    if area then
        local size = VGA.Scale.read_draft_size(CELL)
        local cells = read_cells(excerpt.canvas, area, size)
        for _, cell in pairs(cells) do update_cell(excerpt, cells, cell, size) end
    end
    for index = excerpt.used + 1, #excerpt.pieces do excerpt.pieces[index]:Hide() end
end

local function render_view(canvas)
    local excerpt = canvas.excerpt
    local kept = excerpt.plan
    if kept.read_pictures then VGA.MapCanvas.update_pictures(canvas, kept.read_pictures(canvas)) end
    update_area(excerpt, kept.area)
    VGA.MapMarks.update_placed(canvas)
end

function VGA.MapExcerpt.create(parent)
    local excerpt = CreateFrame("Frame", nil, parent)
    excerpt.canvas = VGA.MapCanvas.create(excerpt, { still = true, on_view = render_view })
    excerpt.canvas.excerpt = excerpt
    excerpt.pieces, excerpt.used = {}, 0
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
    VGA.MapMarks.update(excerpt.canvas, { layer = LAYER, items = kept.marks or {}, size = VGA.Scale.read_draft_size(SIGN) })
    VGA.MapCanvas.update(excerpt.canvas, { aspect = kept.aspect or 1 })
    VGA.MapCanvas.update(excerpt.canvas, { across = kept.across or 0.5, down = kept.down or 0.5, zoom = kept.zoom or 1 })
end
