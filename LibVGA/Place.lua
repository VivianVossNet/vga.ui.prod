-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's placing (K1146; before in Frame.lua): where a widget stands on the screen and how the player moves it - each widget entered with its key and its place by default (VGA.Place.create), kept in the settings once moved, laid again by VGA.Place.update and update_all, set back by update_all_back, or one alone by a right click on its mover while arranging, its kept place forgotten and its place by default laid, the hint »Rechtsklick: Rahmen zurücksetzen« beneath »Fertig« (K1337); the arranging, in which every widget shows a mover to drag, snapping to the grid the settings name (VGA.Place.update_edit).

-- {K1337} {K1160} {K1159} {K1158} {K1146}

local VGA = LibVGA
VGA.Place = {}
local colours = VGA.COLOURS

local movers = {}
local editing = false
local GRIDS = { grid = 8, grid16 = 16 }
local DRIFT = 2
local MIGRATE_AT = 3

local function update_snapped(frame)
    local grid = GRIDS[VGA.Settings.read("alignment")]
    if not grid then return end
    local left, top = frame:GetLeft(), frame:GetTop()
    if not (left and top) then return end
    local scale = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local snapped_left = math.floor(left * scale / grid + 0.5) * grid / scale
    local snapped_top = math.floor(top * scale / grid + 0.5) * grid / scale
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", snapped_left, snapped_top)
end

local function read_place(place)
    if #place >= 4 then return place[1], place[2], place[3], place[4] end
    local measured_from_foot = place[1]:find("^TOP") and place[3] > 0
    return place[1], measured_from_foot and "BOTTOMLEFT" or place[1], place[2], place[3]
end

local update_outer_kept

local function check_place_holds(frame)
    return not frame.place_when or frame.place_when()
end

local function update_place(frame)
    if not check_place_holds(frame) then return end
    local place = VGA.Settings.read_store("places")[frame.place_key]
    local spot = frame.place_default
    frame:ClearAllPoints()
    if place then
        local own, other, left, top = read_place(place)
        local share = own == other and VGA.Scale.read_screen_share() or 1
        frame:SetPoint(own, UIParent, other, left * share, top * share)
        if frame.place_outer and not (own:find("^TOP") and own == other) then update_outer_kept(frame) end
    else
        frame:SetPoint(spot[1], spot[2], spot[3], spot[4], spot[5])
    end
end

function VGA.Place.check_editing()
    return editing == true
end

function VGA.Place.read_kept(key)
    return VGA.Settings.read_store("places")[key]
end

function VGA.Place.write_kept(key, place)
    VGA.Settings.write_store("places", key, place)
end

function VGA.Place.read_mover(frame)
    return movers[frame.place_key]
end

local hint

function VGA.Place.read_hint()
    return hint
end

local function render_place_back(mover, button)
    if button ~= "RightButton" or InCombatLockdown() then return end
    local frame = mover:GetParent()
    VGA.Settings.write_store("places", frame.place_key, nil)
    update_place(frame)
end

function VGA.Place.update(frame)
    update_place(frame)
end

function VGA.Place.update_all()
    if InCombatLockdown() then return end
    for _, mover in pairs(movers) do update_place(mover:GetParent()) end
end

local function read_scale_share(frame)
    return frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
end

local function read_zone_point(frame)
    local share = read_scale_share(frame)
    local across, down = (frame:GetLeft() + frame:GetRight()) / 2 * share, (frame:GetTop() + frame:GetBottom()) / 2 * share
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    local side = across < width / 3 and "LEFT" or across > width * 2 / 3 and "RIGHT" or ""
    if side == "" and frame.place_outer then side = across > width / 2 and "RIGHT" or "LEFT" end
    local level = down > height * 2 / 3 and "TOP" or down < height / 3 and "BOTTOM" or ""
    if frame.place_outer then level = "TOP" end
    local point = level .. side
    return point == "" and "CENTER" or point
end

local function read_screen_spot(point)
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    local across = point:find("LEFT") and 0 or point:find("RIGHT") and width or width / 2
    local down = point:find("TOP") and height or point:find("BOTTOM") and 0 or height / 2
    return across, down
end

local function read_point_spot(frame, point)
    local across = point:find("LEFT") and frame:GetLeft() or point:find("RIGHT") and frame:GetRight() or (frame:GetLeft() + frame:GetRight()) / 2
    local down = point:find("TOP") and frame:GetTop() or point:find("BOTTOM") and frame:GetBottom() or (frame:GetTop() + frame:GetBottom()) / 2
    return across, down
end

local function read_saved_place(frame)
    local point, share = read_zone_point(frame), read_scale_share(frame)
    local across, down = read_point_spot(frame, point)
    local screen_across, screen_down = read_screen_spot(point)
    local screen = VGA.Scale.read_screen_share()
    return { point, point, math.floor((across - screen_across / share) / screen + 0.5), math.floor((down - screen_down / share) / screen + 0.5) }
end

local function update_drag_start(mover)
    local frame = mover:GetParent()
    if InCombatLockdown() then return end
    local left, top = frame:GetLeft(), frame:GetTop()
    if left and top then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
    end
    frame:StartMoving()
end

VGA.Place.PLAN = {
    { "key", "string" },
    { "point", "string" },
    { "relative", "frame" },
    { "x", "number" },
    { "y", "number" },
    { "relative_point", "string" },
    { "on", "boolean" },
    { "own", "boolean" },
}

function VGA.Place.create(frame, plan)
    local key, point, relative, x, y, relative_point = plan.key, plan.point, plan.relative, plan.x, plan.y, plan.relative_point
    frame.place_key = key
    frame.place_default = { point, relative or UIParent, relative_point or point, x, y }
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    update_place(frame)
    local mover = CreateFrame("Frame", nil, frame)
    mover:SetAllPoints()
    mover:SetFrameStrata("FULLSCREEN")
    mover:EnableMouse(true)
    mover:RegisterForDrag("LeftButton")
    mover.tint = mover:CreateTexture(nil, "OVERLAY")
    mover.tint:SetAllPoints()
    mover.tint:SetColorTexture(colours.gold[1], colours.gold[2], colours.gold[3], 0.18)
    mover:SetScript("OnDragStart", update_drag_start)
    mover:SetScript("OnMouseUp", function(self, button) VGA.Safely.update("place back", render_place_back, self, button) end)
    mover:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        update_snapped(frame)
        VGA.Settings.write_store("places", key, read_saved_place(frame))
    end)
    mover:Hide()
    movers[key] = mover
end

function VGA.Place.update_all_back()
    if InCombatLockdown() then return end
    for _, mover in pairs(movers) do
        local frame = mover:GetParent()
        local spot = frame.place_default
        if not check_place_holds(frame) then spot = nil end
        if spot then frame:ClearAllPoints() end
        if spot then frame:SetPoint(spot[1], spot[2], spot[3], spot[4], spot[5]) end
    end
end

local done

local function update_done(shown)
    if not done and shown then
        local function render_done() VGA.Place.update_edit({ on = false }) end
        done = VGA.Button.create(UIParent, { words = VGA.TEXTS.done, kind = "orange", on_click = render_done })
        done:SetFrameStrata("FULLSCREEN_DIALOG")
        hint = VGA.Text.create(done, { kind = "small", colour = colours.ink })
    end
    if not done then return end
    VGA.Button.update(done)
    done:ClearAllPoints()
    done:SetPoint("CENTER", UIParent, "CENTER")
    hint:SetFontObject(VGA.Face.read_font("small"))
    hint:SetText(VGA.TEXTS.place_reset_hint)
    hint:ClearAllPoints()
    hint:SetPoint("TOP", done, "BOTTOM", 0, -VGA.Scale.read_size(-4))
    done:SetShown(shown)
end

local function update_unit_watch(frame, on)
    if not frame.unit_watched then return end
    if on then
        UnregisterUnitWatch(frame)
        frame:Show()
    else
        RegisterUnitWatch(frame)
    end
end

function VGA.Place.update_edit(plan)
    local on, own = plan.on, plan.own
    if InCombatLockdown() then return end
    editing = on
    for _, mover in pairs(movers) do
        mover:SetShown(on and check_place_holds(mover:GetParent()))
        update_unit_watch(mover:GetParent(), on)
    end
    update_done(on and own or false)
end

local function update_from_blizzard_start()
    VGA.Place.update_edit({ on = true })
end

local function update_from_blizzard_end()
    VGA.Place.update_edit({ on = false })
end

if EventRegistry then
    EventRegistry:RegisterCallback("EditMode.Enter", update_from_blizzard_start, VGA)
    EventRegistry:RegisterCallback("EditMode.Exit", update_from_blizzard_end, VGA)
end

local function check_place(mover, moment)
    local frame = mover:GetParent()
    local place = VGA.Settings.read_store("places")[frame.place_key]
    if not (place and #place >= 4 and frame:GetLeft()) then return end
    local across, down = read_point_spot(frame, place[1])
    local screen_across, screen_down = read_screen_spot(place[2])
    local share, screen = read_scale_share(frame), place[1] == place[2] and VGA.Scale.read_screen_share() or 1
    if math.abs(across - screen_across / share - place[3] * screen) <= DRIFT and math.abs(down - screen_down / share - place[4] * screen) <= DRIFT then return end
    update_place(frame)
    local again_across, again_down = read_point_spot(frame, place[1])
    local held = math.abs(again_across - across) <= DRIFT and math.abs(again_down - down) <= DRIFT
    local drifts = VGA.Settings.read_store("measures").place_drift or {}
    drifts[#drifts + 1] = string.format("%s at %d s: saved %s %d %d, stood %.0f %.0f%s", frame.place_key, moment, place[1], place[3], place[4], across, down, held and ", held there by the screen's edge" or "")
    VGA.Settings.write_store("measures", "place_drift", drifts)
end

local function check_places(moment)
    if InCombatLockdown() or editing then return end
    for _, mover in pairs(movers) do pcall(check_place, mover, moment) end
end

function update_outer_kept(frame)
    if not frame:GetTop() then return end
    VGA.Settings.write_store("places", frame.place_key, read_saved_place(frame))
    local own, other, left, top = read_place(VGA.Settings.read_store("places")[frame.place_key])
    local share = VGA.Scale.read_screen_share()
    frame:ClearAllPoints()
    frame:SetPoint(own, UIParent, other, left * share, top * share)
end

local function update_old_place(mover)
    local frame = mover:GetParent()
    local place = VGA.Settings.read_store("places")[frame.place_key]
    local stale = place and (place[1] ~= place[2] or (frame.place_outer and not place[1]:find("^TOP")))
    if not (stale and #place >= 4 and frame:GetLeft()) then return end
    VGA.Settings.write_store("places", frame.place_key, read_saved_place(frame))
    update_place(frame)
end

local function update_old_places()
    if InCombatLockdown() or editing then return end
    for _, mover in pairs(movers) do pcall(update_old_place, mover) end
end

local placed = CreateFrame("Frame")
placed:RegisterEvent("PLAYER_ENTERING_WORLD")
placed:SetScript("OnEvent", function()
    for _, moment in ipairs({ 2, 6, 15 }) do
        C_Timer.After(moment, function() check_places(moment) end)
    end
    C_Timer.After(MIGRATE_AT, update_old_places)
end)

