-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: What concerns one widget, in its tab of the one settings dialog, as the accepted draft draws it (manual/view/vga-settings-one.html): a group »Widgets« at the tab's foot, its title naming what its columns set - Deckkraft des Hintergrunds, and Größe where a widget has sizes -, a row a widget - its name, its background reading »wie Allgemein« until moved, following the general background, a double click setting it back (K0734), room kept at the right for the widest of its words so they never run past the row (K0733) -, and beneath it, where a widget has sizes, a row of its own »Größe« choosing Klein, Mittel or Groß, written out, »Mittel« as everywhere (K1272), named after its widget where a page has several (K0727); a widget's gold corner opens the dialog on that tab, and its row shines gold a moment and fades. A widget's background row is LibVGA's row with a slider (VGA.Row.create, K1129; before a maker of its own, K0872), its slider LibVGA's widget slider (Widgetslider.lua, K1134). The group is made from a plan - the tab's key, the widgets, and further corners that lead to the tab with the row that shines for them (places, before VGA.WidgetRows.create_place); a corner opens it by VGA.WidgetRows.render with the widget's key (K1130).

-- {K1272} {K1163} {K1154} {K1134} {K1132} {K1130} {K1129} {K0872} {K0267} {K0319} {K0382} {K0383} {K0384} {K0727} {K0733} {K0734}

local VGA = LibVGA
VGA.WidgetRows = {}
local colours = VGA.COLOURS
local SIZES = { "small", "normal", "large" }
local SHINE = 1.5
local places = {}

local function update_like(row, key)
    VGA.Slider.update(row.control, { like = not VGA.Settings.check_ground_own(key) and VGA.TEXTS.like_all or false, value = VGA.Settings.read_ground(key) })
end

local function create_widget_row(page, entry)
    local row
    local function write_ground(_, value)
        VGA.Settings.write_ground(entry.key, value)
        VGA.Slider.update(row.control, { like = false })
    end
    local function write_reset()
        VGA.Settings.write_ground(entry.key, nil)
        update_like(row, entry.key)
        VGA.Module.update_all()
    end
    row = VGA.Row.create(page, { label = entry.title, control = VGA.WidgetSlider, plan = { stops = VGA.Settings.KEYS.ground.stops, value = VGA.Settings.read_ground(entry.key), on_change = write_ground, on_settle = VGA.Module.update_all, on_reset = write_reset }, when = entry.when })
    update_like(row, entry.key)
    return row
end

local function create_size_row(page, entry, named)
    local texts = VGA.TEXTS
    local _, chosen = VGA.Scale.read_size_step(entry.key)
    local index = ({ small = 1, normal = 2, large = 3 })[chosen]
    local word = named and (texts.size .. " · " .. entry.title) or texts.size
    local function write_size(_, place)
        VGA.Scale.write_size_step(entry.key, SIZES[place])
    end
    return VGA.Row.create(page, { label = word, control = VGA.Choice, plan = { labels = { texts.small, texts.medium, texts.large }, chosen = index, on_choose = write_size }, when = entry.when })
end

local function read_sized(entries)
    local sized = 0
    for _, entry in ipairs(entries) do sized = sized + (entry.sized and 1 or 0) end
    return sized
end

local function create_places(page_key, listed)
    for _, place in ipairs(listed or {}) do
        places[place.key] = { page = page_key, row = place.row, open = place.on_open }
    end
end

VGA.WidgetRows.PLAN = {
    { "page_key", "string" },
    { "entries", "table" },
    { "places", "table" },
    { "key", "string" },
}

function VGA.WidgetRows.create(page, plan)
    local sized = read_sized(plan.entries)
    local heading = VGA.Row.create(page, { label = VGA.TEXTS.widgets .. " · " .. VGA.TEXTS.ground_opacity, kind = "heading" })
    local rows = { heading }
    local function check_shown()
        for index = 2, #rows do
            if not rows[index].when or rows[index].when(rows[index]) then return true end
        end
        return false
    end
    for _, entry in ipairs(plan.entries) do
        local row = create_widget_row(page, entry)
        rows[#rows + 1] = row
        places[entry.key] = { page = plan.page_key, row = row }
        if entry.sized then rows[#rows + 1] = create_size_row(page, entry, sized > 1) end
    end
    VGA.Row.update(heading, { when = check_shown, members = { unpack(rows, 2) } })
    create_places(plan.page_key, plan.places)
    return rows
end

local function create_shine(row)
    row.shine = row:CreateTexture(nil, "BACKGROUND", nil, 1)
    row.shine:SetAllPoints()
    row.shine:SetColorTexture(1, 1, 1, 1)
    row.shine:SetGradient("HORIZONTAL", CreateColor(colours.gold[1], colours.gold[2], colours.gold[3], 0.2), CreateColor(colours.gold[1], colours.gold[2], colours.gold[3], 0))
end

local function update_shine(row)
    if not row.shine then create_shine(row) end
    local started = GetTime()
    row.shine:SetAlpha(1)
    row.shine:Show()
    row:SetScript("OnUpdate", function(self)
        local left = 1 - (GetTime() - started) / SHINE
        if left <= 0 then
            self.shine:Hide()
            self:SetScript("OnUpdate", nil)
            return
        end
        self.shine:SetAlpha(left)
    end)
end

function VGA.WidgetRows.render(plan)
    local key = plan.key
    if not places[key] then VGA.SettingsWindow.render() end
    local place = places[key]
    VGA.SettingsWindow.render({ key = place and place.page or "general" })
    if place and place.open then place.open(key) end
    if place then update_shine(place.row) end
end
