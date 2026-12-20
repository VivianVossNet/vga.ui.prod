-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's map area (K1431), the quest's area on a map as the Questlog's map excerpt first drew it (K1416, K1420, K1425, K1428) and now our world map too: over a map canvas, for each area given, the tiles of sixteen draft pixels on the canvas's view holding a point given - a point spreading to its neighbours where asked -, filled at 0.22 in the area's colour, LibVGA's sky blue unless another is given, every open side dashed in it at 0.6, a dash of a quarter tile centred on every tile's corner and middle, an inner corner two half dashes meeting, the outer corners rounded by four draft pixels in the thin ring's line; areas may overlap, each drawn whole. Laid anew whenever its owner lays the canvas's view. Fed by a plan - the areas, each { points, spread, colour } -; its pieces textures on the canvas's marks frame, made on need and kept. One task: draw areas on a map. Since K1541 an area may carry its id: VGA.MapArea.read_at gives the ids of the areas holding a plane point, and the plan's breathing names areas that breathe - fill from 0.22 to 0.5, edge from 0.6 to full and back, one breath in 1.6 seconds - by LibVGA's breath (K1545), running only while one is named.

-- {K1545} {K1541} {K1436} {K1431} {K1428} {K1425} {K1420} {K1416}

local VGA = LibVGA
VGA.MapArea = {}
local colours = VGA.COLOURS
local CELL, FILL, LINE, ROUND = 16, 0.22, 0.6, 4
local PEAK = 0.5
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

local function read_piece(layer, kind)
    layer.used = layer.used + 1
    local piece = layer.pieces[layer.used] or layer.canvas.marks:CreateTexture(nil, "ARTWORK")
    layer.pieces[layer.used] = piece
    piece.vga_kind = kind
    piece:ClearAllPoints()
    piece:Show()
    return piece
end

local function update_piece(layer, kind, place, look)
    local piece = read_piece(layer, kind)
    if look.file then piece:SetTexture(VGA.MEDIA .. look.file) else piece:SetColorTexture(1, 1, 1, 1) end
    piece:SetTexCoord(look.coords[1], look.coords[2], look.coords[3], look.coords[4])
    piece:SetVertexColor(layer.colour[1], layer.colour[2], layer.colour[3], look.alpha)
    piece.vga_area, piece.vga_alpha, piece.vga_colour = layer.area, look.alpha, layer.colour
    piece:SetPoint("TOPLEFT", layer.canvas, "TOPLEFT", place[1], -place[2])
    piece:SetSize(place[3], place[4])
end

local function write_cell(cells, column, row, step)
    local across, down = math.floor(column / step), math.floor(row / step)
    cells[across .. ":" .. down] = { across, down }
end

local function write_point_cells(cells, centre, spread, step)
    for column = centre[1] - spread, centre[1] + spread do
        for row = centre[2] - spread, centre[2] + spread do write_cell(cells, column, row, step) end
    end
end

local function read_cells(area, grid, step)
    local cells = {}
    for _, point in ipairs(area.points or {}) do
        local centre = { math.floor((point[1] - grid[1]) / grid[3]), math.floor((point[2] - grid[2]) / grid[4]) }
        write_point_cells(cells, centre, area.spread or 0, step)
    end
    return cells
end

local function read_step(canvas, grid, size)
    local left = VGA.MapCanvas.read_mark_point(canvas, grid[1], grid[2])
    local right = VGA.MapCanvas.read_mark_point(canvas, grid[1] + grid[3], grid[2])
    local chunk, step = math.abs(right - left), 1
    if chunk <= 0 then return nil end
    while chunk * step < size - 0.5 do step = step * 2 end
    return step, chunk * step
end

local function read_open(cells, column, row)
    local open = {}
    for side, step in pairs(SIDES) do open[side] = cells[(column + step[1]) .. ":" .. (row + step[2])] == nil end
    return open
end

local function read_outer(quarter, open)
    return open[quarter.sides[1]] and open[quarter.sides[2]]
end

local function update_quarter(layer, quarter, origin, open)
    local half = origin[3] / 2
    local x, y = origin[1] + quarter.across * half, origin[2] + quarter.down * half
    if not read_outer(quarter, open) then return update_piece(layer, "fill", { x, y, half, half }, { coords = WHOLE, alpha = FILL }) end
    local round = VGA.Scale.read_draft_size(ROUND)
    local corner = { x + quarter.across * (half - round), y + quarter.down * (half - round), round, round }
    update_piece(layer, "round", corner, { file = "Disc", coords = quarter.disc, alpha = FILL })
    update_piece(layer, "arc", corner, { file = "CornerRing", coords = quarter.arc, alpha = LINE })
    update_piece(layer, "fill", { x + (1 - quarter.across) * round, y, half - round, half }, { coords = WHOLE, alpha = FILL })
    update_piece(layer, "fill", { corner[1], y + (1 - quarter.down) * round, round, half - round }, { coords = WHOLE, alpha = FILL })
end

local function update_dash(layer, edge, origin, span)
    local cell, line = origin[3], 1
    local x, y = origin[1] + (edge.across and span[1] or edge.at * (cell - line)), origin[2] + (edge.across and edge.at * (cell - line) or span[1])
    update_piece(layer, "dash", { x, y, edge.across and span[2] or line, edge.across and line or span[2] }, { coords = WHOLE, alpha = LINE })
end

local function update_dashes(layer, edge, origin, open)
    local cell = origin[3]
    local dash = cell / 4
    update_dash(layer, edge, origin, { (cell - dash) / 2, dash })
    for index, corner in ipairs(edge.corners) do
        if not read_outer(QUARTERS[corner], open) then update_dash(layer, edge, origin, { (index - 1) * (cell - dash / 2), dash / 2 }) end
    end
end

local function read_origin(layer, cell, grid)
    local step, size = layer.step, layer.size
    local x, y = VGA.MapCanvas.read_mark_point(layer.canvas, grid[1] + cell[1] * step * grid[3], grid[2] + cell[2] * step * grid[4])
    local canvas = layer.canvas
    if x + size < 0 or y + size < 0 or x > canvas:GetWidth() or y > canvas:GetHeight() then return nil end
    return { x, y, size }
end

local function update_cell(layer, cells, cell, grid)
    local origin = read_origin(layer, cell, grid)
    if not origin then return end
    local open = read_open(cells, cell[1], cell[2])
    for _, quarter in pairs(QUARTERS) do update_quarter(layer, quarter, origin, open) end
    for side, edge in pairs(EDGES) do
        if open[side] then update_dashes(layer, edge, origin, open) end
    end
end


VGA.MapArea.PLAN = {
    { "areas", "table" },
    { "grid", "table|false" },
    { "breathing", "table|false" },
}

local function read_breath_alpha(piece, swing)
    local peak = piece.vga_alpha < LINE and PEAK or 1
    return piece.vga_alpha + (peak - piece.vga_alpha) * swing
end

local function update_breathing_pieces(layer, swing)
    local breathing = layer.plan.breathing
    for index = 1, layer.used do
        local piece = layer.pieces[index]
        local alpha = breathing and piece.vga_area and breathing[piece.vga_area] and read_breath_alpha(piece, swing) or piece.vga_alpha
        piece:SetVertexColor(piece.vga_colour[1], piece.vga_colour[2], piece.vga_colour[3], alpha)
    end
end

local function update_breath(breath, swing)
    update_breathing_pieces(breath.layer, swing)
end

local function update_breathing(layer)
    local breathing = layer.plan.breathing
    update_breathing_pieces(layer, 0)
    VGA.Breath.update(layer.breath, { on = breathing and next(breathing) ~= nil or false })
end

function VGA.MapArea.create(canvas)
    local layer = { canvas = canvas, pieces = {}, used = 0, colour = colours.sky, cells = {}, held = {} }
    layer.breath = VGA.Breath.create(canvas, { on_swing = update_breath })
    layer.breath.layer = layer
    return layer
end

function VGA.MapArea.read_at(layer, across, down)
    local found, grid, step = {}, layer.plan and layer.plan.grid, layer.step
    if not (grid and step) then return found end
    local key = math.floor(math.floor((across - grid[1]) / grid[3]) / step) .. ":" .. math.floor(math.floor((down - grid[2]) / grid[4]) / step)
    for _, held in ipairs(layer.held) do
        if held.cells[key] then found[#found + 1] = held.id end
    end
    return found
end

local function update_area(layer, area, grid)
    layer.colour, layer.area = area.colour or colours.sky, area.id
    local cells = read_cells(area, grid, layer.step)
    if area.id then layer.held[#layer.held + 1] = { id = area.id, cells = cells } end
    for key, cell in pairs(cells) do
        layer.cells[key] = true
        update_cell(layer, cells, cell, grid)
    end
end

function VGA.MapArea.update(layer, plan)
    VGA.Plan.update_kept(layer, plan, VGA.MapArea.PLAN)
    local grid = layer.plan.grid
    layer.used, layer.cells, layer.held = 0, {}, {}
    layer.step, layer.size = nil, nil
    if grid then layer.step, layer.size = read_step(layer.canvas, grid, VGA.Scale.read_draft_size(CELL)) end
    for _, area in ipairs(layer.step and layer.plan.areas or {}) do update_area(layer, area, grid) end
    for index = layer.used + 1, #layer.pieces do layer.pieces[index]:Hide() end
    update_breathing(layer)
end
