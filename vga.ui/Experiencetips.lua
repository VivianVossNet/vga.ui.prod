-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: The experience line's tooltips: every text on it explains itself when the mouse has rested on it for a second - the level with the time to the next level beside it, the rested bonus, the system values, the money and the bag slots -; the system values' tooltip carries beneath its words three fine graphs of the last sixty minutes, frame rate, latency and memory, measured every thirty seconds and kept across a reload, each stretch coloured as the line colours its value, so a recent trouble shows at a glance. The money's tooltip tells, beneath its sentence, this session's gain - green with a plus, red with a minus -, its time and the gold per hour, and beneath them a fine graph of the money since the login, green where it rose and red where it fell, as the system values' graphs are drawn; the session starts at a fresh login (PLAYER_ENTERING_WORLD's isInitialLogin), runs on across a reload, and is kept per character in the store »gold«, measured with the system values every thirty seconds (K1537, manual/view/vga-gold-session.html B). The bars explain themselves too, after the same second: the experience bar its standing in points, »1.234 / 5.600 Punkte«, the reputation bar - the one bar while a faction is watched, or the lower of both - the faction's name and its standing with the share, »Wohlwollend · 25 %« (K0552).

-- {K1537} {K1159} {K0799} {K0388} {K0404} {K0428} {K0455} {K0552}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local DWELL = 1
local waiting, pending
local EVERY = 30
local SPAN = 3600
local BROKEN = 90
local GRAPH_WIDTH = 220
local GRAPH_HEIGHT = 26
local GRAPH_GAP = 6
local GOLD_KEEP = 720
local LEAST_HOUR = 60
local read_system_stretches, read_gold_stretches
local GRAPHS = {
    { label = "fps", place = 2, yellow = 30, red = 24, rising = false, floor = 60 },
    { label = "ms", place = 3, yellow = 150, red = 300, rising = true, floor = 360 },
    { label = "MB", place = 4, yellow = 150, red = 300, rising = true, floor = 360 },
}
local GOLD_GRAPH = { { label = "money" } }
local graphs

local read_draft = VGA.Scale.read_draft_size

local function write_gold_sample(now)
    VGA.Settings.write_store("gold", #VGA.Settings.read_store("gold") + 1, { now, GetMoney() })
    local samples = VGA.Settings.read_store("gold")
    while #samples > GOLD_KEEP do table.remove(samples, 2) end
end

local function write_sample()
    local frames, latency, used = addon.read_system()
    local now = time()
    VGA.Settings.write_store("history", #VGA.Settings.read_store("history") + 1, { now, frames, latency, used })
    local history = VGA.Settings.read_store("history")
    while history[1] and now - history[1][1] > SPAN do table.remove(history, 1) end
    write_gold_sample(now)
end

local function write_sample_safely()
    VGA.Safely.update("experience history", write_sample)
end

local function create_graph(parent, entry)
    local graph = CreateFrame("Frame", nil, parent)
    graph.entry = entry
    graph.ground = graph:CreateTexture(nil, "BACKGROUND")
    graph.ground:SetAllPoints()
    graph.ground:SetColorTexture(0, 0, 0, 0.35)
    graph.label = VGA.Text.create(graph, { kind = "small", colour = colours.quiet })
    graph.lines = {}
    graph:Hide()
    return graph
end

local function create_graphs()
    graphs = CreateFrame("Frame", nil, GameTooltip)
    graphs.rows = {}
    for _, set in ipairs({ GRAPHS, GOLD_GRAPH }) do
        for _, entry in ipairs(set) do entry.graph = create_graph(graphs, entry) end
    end
    graphs:Hide()
    GameTooltip:HookScript("OnHide", function() graphs:Hide() end)
end

local function read_line(graph, index)
    graph.lines[index] = graph.lines[index] or graph:CreateLine(nil, "ARTWORK")
    return graph.lines[index]
end

local function read_ceiling(entry, history)
    local highest = entry.floor
    for _, sample in ipairs(history) do highest = math.max(highest, sample[entry.place]) end
    return highest
end

function read_system_stretches(entry)
    local history, now, stretches = VGA.Settings.read_store("history"), time(), {}
    local ceiling = read_ceiling(entry, history)
    for index = 2, #history do
        local before, sample = history[index - 1], history[index]
        if sample[1] - before[1] <= BROKEN then
            local colour = addon.read_warning_colour(sample[entry.place], entry.yellow, entry.red, entry.rising)
            stretches[#stretches + 1] = { 1 - (now - before[1]) / SPAN, before[entry.place] / ceiling, 1 - (now - sample[1]) / SPAN, sample[entry.place] / ceiling, colour }
        end
    end
    return stretches
end

local function read_gold_span(samples)
    local least, most = math.huge, -math.huge
    for _, sample in ipairs(samples) do least, most = math.min(least, sample[2]), math.max(most, sample[2]) end
    return least, math.max(most - least, 1)
end

function read_gold_stretches()
    local samples, stretches = VGA.Settings.read_store("gold"), {}
    if #samples < 2 then return stretches end
    local start, now = samples[1][1], time()
    local least, span = read_gold_span(samples)
    local width = math.max(now - start, 1)
    for index = 2, #samples do
        local before, sample = samples[index - 1], samples[index]
        local colour = sample[2] < before[2] and colours.red or colours.green
        stretches[#stretches + 1] = { (before[1] - start) / width, (before[2] - least) / span, (sample[1] - start) / width, (sample[2] - least) / span, colour }
    end
    return stretches
end

local function update_graph(graph, width, height)
    local entry, drawn = graph.entry, 0
    local stretches = entry.place and read_system_stretches(entry) or read_gold_stretches()
    for _, stretch in ipairs(stretches) do
        drawn = drawn + 1
        local line, colour = read_line(graph, drawn), stretch[5]
        line:SetThickness(1)
        line:SetColorTexture(colour[1], colour[2], colour[3], 0.9)
        line:SetStartPoint("BOTTOMLEFT", graph, width * stretch[1], height * stretch[2])
        line:SetEndPoint("BOTTOMLEFT", graph, width * stretch[3], height * stretch[4])
        line:Show()
    end
    for index = drawn + 1, #graph.lines do graph.lines[index]:Hide() end
    graph.label:SetText(VGA.TEXTS[entry.label] or entry.label)
    graph.label:SetFontObject(VGA.Face.read_font("small"))
    graph.label:ClearAllPoints()
    graph.label:SetPoint("TOPLEFT", graph, "TOPLEFT", read_draft(3), -read_draft(2))
end

local function update_graphs(set)
    if not graphs then create_graphs() end
    local width, height, gap, pad = read_draft(GRAPH_WIDTH), read_draft(GRAPH_HEIGHT), read_draft(GRAPH_GAP), read_draft(10)
    local total = #set * height + (#set - 1) * gap
    local stacked = {}
    graphs.grid = graphs.grid or VGA.Grid.create(graphs, { columns = { GRAPH_WIDTH }, row = GRAPH_HEIGHT, row_gap = GRAPH_GAP, y = "top" })
    for _, other in ipairs({ GRAPHS, GOLD_GRAPH }) do
        for _, entry in ipairs(other) do entry.graph:SetShown(other == set) end
    end
    for index, entry in ipairs(set) do
        entry.graph:SetSize(width, height)
        stacked[index] = { entry.graph }
        update_graph(entry.graph, width, height)
    end
    VGA.Grid.update(graphs.grid, { rows = stacked, width = false, start = 0 })
    GameTooltip:SetWidth(math.max(GameTooltip:GetWidth(), width + 2 * pad))
    GameTooltip:SetHeight(GameTooltip:GetHeight() + total + pad)
    graphs:SetSize(width, total)
    graphs:ClearAllPoints()
    graphs:SetPoint("BOTTOMLEFT", GameTooltip, "BOTTOMLEFT", pad, pad)
    graphs:Show()
end

local function render_tip_line(line)
    local ink = colours.ink
    if type(line) ~= "table" then return GameTooltip:AddLine(line, ink[1], ink[2], ink[3], true) end
    local right = line[3] or ink
    GameTooltip:AddDoubleLine(line[1], line[2], ink[1], ink[2], ink[3], right[1], right[2], right[3])
end

local function render_tip(hover)
    if not hover.region:IsShown() then return end
    local texts = VGA.TEXTS
    local reputation = hover.reputation and hover:GetParent().mode == "reputation"
    local title, lines = hover.title, hover.lines
    if reputation then title, lines = hover.reputation[1], { hover.reputation[2] } end
    local heading, words = texts[title], {}
    for index, key in ipairs(lines or {}) do words[index] = texts[key] end
    if hover.read then heading, words = hover.read(hover:GetParent()) end
    GameTooltip:SetOwner(hover, "ANCHOR_TOP")
    GameTooltip:AddLine(heading, colours.gold[1], colours.gold[2], colours.gold[3])
    for _, line in ipairs(words) do render_tip_line(line) end
    GameTooltip:Show()
    if hover.graphs then update_graphs(hover.graphs) end
end

local function render_tip_safely(hover)
    VGA.Safely.update("experience tip", render_tip, hover)
end

local function render_pending()
    waiting = nil
    if pending then render_tip_safely(pending) end
end

local function render_tip_later(hover)
    if waiting then waiting:Cancel() end
    pending = hover
    waiting = C_Timer.NewTimer(DWELL, render_pending)
end

local function update_left()
    if waiting then waiting:Cancel() end
    waiting, pending = nil, nil
    GameTooltip:Hide()
end

local function create_hover(block, region, title, lines, with_graphs, reputation)
    local hover = CreateFrame("Frame", nil, block)
    hover:SetPoint("TOPLEFT", region, "TOPLEFT")
    hover:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT")
    hover:EnableMouse(true)
    if hover.SetMouseClickEnabled then hover:SetMouseClickEnabled(false) end
    hover.title, hover.lines, hover.graphs, hover.reputation, hover.region = title, lines, with_graphs, reputation, region
    hover:SetScript("OnEnter", render_tip_later)
    hover:SetScript("OnLeave", update_left)
    return hover
end

local function render_points(value)
    return BreakUpLargeNumbers and BreakUpLargeNumbers(value) or tostring(value)
end

local function read_reputation_tip()
    local faction = addon.read_watched_reputation()
    if not faction then return VGA.TEXTS.reputation_short, {} end
    local share = faction.most > 0 and math.min(faction.have / faction.most, 1) or 1
    local standing = _G["FACTION_STANDING_LABEL" .. tostring(faction.reaction)] or ""
    return faction.name, { string.format("%s · %d %%", standing, math.floor(share * 100)) }
end

local function read_experience_tip()
    local have, most = UnitXP("player") or 0, UnitXPMax("player") or 0
    return VGA.TEXTS.experience, { string.format("%s / %s %s", render_points(have), render_points(most), VGA.TEXTS.points) }
end

local function read_session_time(seconds)
    return string.format(VGA.TEXTS.session_duration, math.floor(seconds / 3600), math.floor(seconds % 3600 / 60))
end

local function read_money_tip()
    local texts, samples = VGA.TEXTS, VGA.Settings.read_store("gold")
    local words = { texts.tip_money }
    if not samples[1] then return texts.money, words end
    local gained, seconds = GetMoney() - samples[1][2], math.max(time() - samples[1][1], 0)
    local hourly = math.floor(gained * 3600 / math.max(seconds, LEAST_HOUR))
    local sign = gained < 0 and "-" or "+"
    words[2] = { texts.session_gain, sign .. VGA.Money.read_text(math.abs(gained)), gained < 0 and colours.red or colours.green }
    words[3] = { texts.session_time, read_session_time(seconds) }
    words[4] = { texts.session_hourly, (hourly < 0 and "-" or "") .. VGA.Money.read_text(math.abs(hourly)) }
    return texts.money, words
end

local function read_bar_tip(block)
    if block.mode == "reputation" then return read_reputation_tip() end
    return read_experience_tip()
end

local function create_hovers(block)
    create_hover(block, block.bar).read = read_bar_tip
    create_hover(block, block.second).read = read_reputation_tip
    create_hover(block, block.level, "level", { "tip_level", "tip_time" }, false, { "reputation_short", "tip_reputation" })
    create_hover(block, block.bonus, "tip_bonus_title", { "tip_bonus" }, false, { "faction", "tip_faction" })
    create_hover(block, block.system, "system_values", { "tip_fps", "tip_ms", "tip_mb", "tip_history" }, GRAPHS)
    local money = create_hover(block, block.money, "money", { "tip_money" }, GOLD_GRAPH)
    money.read = read_money_tip
    create_hover(block, block.slots, "bag_slots", { "tip_slots" })
end

local function create_history()
    write_sample()
    C_Timer.NewTicker(EVERY, write_sample_safely)
end

local function update_session(login)
    if login then VGA.Settings.delete_store("gold") end
    write_gold_sample(time())
end

local function update_heard(_, event, login)
    if event == "PLAYER_LOGIN" then return VGA.Safely.update("experience history", create_history) end
    VGA.Safely.update("gold session", update_session, login)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", update_heard)
addon.create_experience_tips = create_hovers
