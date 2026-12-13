-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's tab order, a ground property of every field the player types into (K1381, K1382): LibVGA's input, money field and stepper each name their stops when made - the input itself, the money field its gold, silver and copper, the stepper its number - and Tab moves the focus to the next open stop of the same window, Shift+Tab to the one before, from the last back to the first, as Forever's own forms do (EditBox_HandleTabbing). The order is the order on screen, read at the moment Tab is pressed: from top to bottom, within a row from left to right, so it follows the window as it is laid; a stop hidden, within a hidden frame, or off is passed over. No window names its fields. Made by VGA.TabOrder.update(field, { stops = { ... } }), called by the field's own maker. One task: move the focus between the fields of a window.

-- {K1382} {K1381}

local VGA = LibVGA
VGA.TabOrder = {}
local ROW_SLACK = 4
local STOPS = setmetatable({}, { __mode = "k" })

VGA.TabOrder.PLAN = {
    { "stops", "table" },
}

local function read_window(frame)
    local parent = frame:GetParent()
    while parent and parent ~= UIParent do
        frame, parent = parent, parent:GetParent()
    end
    return frame
end

local function check_open(stop)
    return stop:IsVisible() and (stop.IsEnabled == nil or stop:IsEnabled())
end

local function read_height_on_screen(stop)
    local _, middle = stop:GetCenter()
    return middle or 0
end

local function check_before(one, other)
    local one_height, other_height = read_height_on_screen(one), read_height_on_screen(other)
    if math.abs(one_height - other_height) > ROW_SLACK then return one_height > other_height end
    return (one:GetLeft() or 0) < (other:GetLeft() or 0)
end

local function read_ring(stop)
    local window, ring = read_window(stop), {}
    for other in pairs(STOPS) do
        if other == stop or (check_open(other) and read_window(other) == window) then ring[#ring + 1] = other end
    end
    table.sort(ring, check_before)
    return ring
end

local function read_place(ring, stop)
    for index, other in ipairs(ring) do
        if other == stop then return index end
    end
    return 1
end

local function render_tab(stop)
    local ring = read_ring(stop)
    if #ring < 2 then return end
    local step = IsShiftKeyDown() and -1 or 1
    ring[(read_place(ring, stop) - 1 + step) % #ring + 1]:SetFocus()
end

function VGA.TabOrder.update(field, plan)
    field.vga_taborder = field.vga_taborder or {}
    VGA.Plan.update_kept(field.vga_taborder, plan, VGA.TabOrder.PLAN)
    for _, stop in ipairs(field.vga_taborder.plan.stops or {}) do
        STOPS[stop] = true
        stop:SetScript("OnTabPressed", render_tab)
    end
end
