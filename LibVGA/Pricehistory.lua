-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's price history, a meta-object (K1522, K0860) as the accepted draft draws Verkaufen's chart (manual/view/vga-auctions.html svg.graph) and Kaufen's folded history (manual/view/vga-auction-curve.html A, K1521): in LibVGA's group, the legend - median, seven-day mean, lowest to median, on offer - at the top left, the choice of 7, 30 or 90 days at the top right, LibVGA's graph beneath. Its days are given by the plan's reading function read(days), answering lowest, median and quantity by day, so LibVGA knows nothing of whose history it is; the look - colours, the mean over seven days, the note while fewer than two days are known - is its own, and VGA.PriceHistory.read_data gives that look's data to a graph standing alone (the fixed tooltip window). Verkaufen, Kaufen's open row and Beobachtet use it alike.

-- {K1522} {K1521} {K1146} {K0860}

local VGA = LibVGA
VGA.PriceHistory = {}
local colours = VGA.COLOURS
local RANGES = { 7, 30, 90 }
local BAND = { 0.894, 0.718, 0.314, 0.16 }
local BARS = { 0.227, 0.243, 0.275, 1 }
local MEAN = { 0.604, 0.588, 0.549, 1 }
local PAD = 12
local TOP = 8
local BELOW = 6
local ABOVE_GRAPH = 16

VGA.PriceHistory.PLAN = {
    { "read", "function" },
    { "range", "number" },
    { "on_range", "function" },
    { "width", "number" },
    { "height", "number" },
}

local function read_known_days(values)
    local count = 0
    for _ in pairs(values) do count = count + 1 end
    return count
end

local function read_mean(values, count)
    local means = {}
    for index = 1, count do
        local sum, seen = 0, 0
        for back = math.max(1, index - 6), index do
            if values[back] then sum, seen = sum + values[back], seen + 1 end
        end
        if seen > 0 then means[index] = sum / seen end
    end
    return means
end

function VGA.PriceHistory.read_data(days, least, median, quantity)
    return {
        count = days,
        bars = { values = quantity, colour = BARS },
        band = { low = least, high = median, colour = BAND },
        series = { { values = median, colour = colours.gold, thickness = 2 }, { values = read_mean(median, days), colour = MEAN, dashed = true } },
        note = read_known_days(median) < 2 and VGA.TEXTS.graph_from_two_days or nil,
    }
end

function VGA.PriceHistory.read_days(history)
    return RANGES[history.plan.range or 2]
end

local function update_graph(history)
    local days = VGA.PriceHistory.read_days(history)
    VGA.Graph.update(history.graph, { data = VGA.PriceHistory.read_data(days, history.plan.read(days)), width = history.graph_width, height = history.graph_height })
end

local function create_legend(history)
    local texts = VGA.TEXTS
    history.legend = {}
    for index, entry in ipairs({ { "median", colours.gold }, { "mean_7", MEAN }, { "low_to_median", BAND }, { "offered", BARS } }) do
        local item = { mark = history.frame:CreateTexture(nil, "ARTWORK"), word = VGA.Text.create(history.frame, { kind = "small", colour = colours.quiet }) }
        item.mark:SetColorTexture(entry[2][1], entry[2][2], entry[2][3], index == 3 and 0.5 or 1)
        item.word:SetText(texts[entry[1]])
        history.legend[index] = item
    end
end

function VGA.PriceHistory.create(parent, plan)
    local history = { plan = plan }
    history.frame = VGA.Group.create(parent)
    create_legend(history)
    local labels = {}
    for index, days in ipairs(RANGES) do labels[index] = string.format(VGA.TEXTS.days_short, days) end
    local function render_range(_, index)
        history.plan.range = index
        if history.plan.on_range then history.plan.on_range(index) end
        update_graph(history)
    end
    history.ranges = VGA.Choice.create(history.frame, { labels = labels, chosen = plan.range or 2, on_choose = render_range })
    history.graph = VGA.Graph.create(history.frame)
    return history
end

local function update_top(history, pad, width)
    local row, columns, gaps, xs = {}, {}, {}, {}
    for index, item in ipairs(history.legend) do
        item.mark:SetSize(VGA.Scale.read_draft_size(14), index <= 2 and 2 or VGA.Scale.read_draft_size(7))
        item.word:SetFontObject(VGA.Face.read_font("small"))
        row[#row + 1], row[#row + 2] = item.mark, item.word
        columns[#columns + 1], columns[#columns + 2] = 14, "auto"
        gaps[#gaps + 1], gaps[#gaps + 2] = 5, 14
        xs[#xs + 1], xs[#xs + 2] = "left", "left"
    end
    row[#row + 1], columns[#columns + 1], xs[#xs + 1] = history.ranges, "rest", "right"
    history.top_grid = history.top_grid or VGA.Grid.create(history.frame, {})
    VGA.Grid.update(history.top_grid, { columns = columns, gaps = gaps, x = xs, padding = { TOP, { pixels = pad }, 0, { pixels = pad } }, row = { pixels = history.ranges:GetHeight() }, rows = { row }, width = width, start = 0 })
end

local function update_graph_place(history, pad, width, top)
    history.graph_grid = history.graph_grid or VGA.Grid.create(history.frame, {})
    VGA.Grid.update(history.graph_grid, { columns = { "rest" }, padding = { 0, { pixels = pad }, 0, { pixels = pad } }, row = 0, y = "top", rows = { { history.graph } }, width = width, start = top })
end

function VGA.PriceHistory.update(history, plan)
    VGA.Plan.update_kept(history, plan, VGA.PriceHistory.PLAN)
    local width, height = history.plan.width or 0, history.plan.height or 0
    local pad = VGA.Scale.read_draft_size(PAD)
    history.frame:SetSize(width, height)
    VGA.Group.update(history.frame)
    VGA.Choice.update(history.ranges, { chosen = history.plan.range or 2 })
    update_top(history, pad, width)
    local graph_top = VGA.Scale.read_draft_size(ABOVE_GRAPH) + history.ranges:GetHeight()
    history.graph_width, history.graph_height = width - 2 * pad, height - graph_top - VGA.Scale.read_draft_size(BELOW)
    update_graph(history)
    update_graph_place(history, pad, width, graph_top)
end
