-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's frame in the tooltip's look, its rim and ground down to nothing, its place kept with both its own point and the screen's it is measured from - a frame that grows, as the quest tracker, always by its upper corner on its side of the screen, so it grows down and towards the middle, a place kept otherwise moved once to that corner -, so it stands after a reload exactly where it was let go, fixed but in the edit mode - its own and Blizzard's, whose start and end it follows; while arranging, the handles stand above every element of the game's own; its own, begun by »Anordnen …«, shows a large »Fertig« in VGA's orange in the middle of the screen that ends it; a widget let go is placed freely or, as the settings say, on a grid of eight by eight pixels. A frame that grows towards the middle may keep its place by its outer corner, the upper right on the right half of the screen. Two, six and fifteen seconds after entering the world every placed frame is checked against its saved place and set back where it stands elsewhere, each drift written down for finding its cause, marked where setting it back changes nothing because the screen's edge holds the frame. A place is kept from the nearest edges: the screen is cut into nine fields - corners, edges, middle - and a frame keeps its distance to the edges of its field, the middle to the middle, the distance kept in the owner's screen units and grown or shrunk with the screen like every size, so on another screen it stands in the same relation; a place kept the old way, from the lower left corner, is turned once into the new. A frame that grows from its outer top corner - the quest tracker - is set by that corner whenever it is placed: a place saved by another point, as older layouts and profiles keep, is turned into the top corner at once (K0546), so the frame never moves as it grows or shrinks. A frame may name when its place holds (frame.place_when): while it does not, its saved place is not laid and its handle not shown under »Anordnen«, and its owner places it - the bars above the widget stand on it in a fixed form and move freely only in the free one (K1073); VGA.Place.update lays one frame's place. Made and changed by a plan since K1146 (VGA.Frame.create(plan), VGA.Frame.update(frame) and update(frame, plan)); the placing, once in this file, stands in Place.lua.

-- {K1427} {K1401} {K1400} {K1198} {K1163} {K1147} {K1146} {K1132} {K1073} {K0791} {K0258} {K0299} {K0330} {K0334} {K0383} {K0426} {K0430} {K0446} {K0448} {K0546}

local VGA = LibVGA
VGA.Frame = {}
local colours = VGA.COLOURS

local function create_frame(plan)
    local template = plan.template
    local frame = CreateFrame(template and "Button" or "Frame", plan.name, plan.parent or UIParent, template)
    frame.outline = VGA.Surface.create(frame, { layer = "BACKGROUND", level = 0 })
    frame.edge = VGA.Surface.create(frame, { layer = "BACKGROUND", level = 1 })
    frame.ground = VGA.Surface.create(frame, { layer = "BACKGROUND", level = 2 })
    frame.corner = VGA.Corner.create(frame, { large = false })
    frame.vga_frame = {}
    return frame
end

local HEAD_SIDE = 12
local HEAD_TOP = 8
local HEAD_BELOW = 6
local HEAD_MARK = 16
local HEAD_GAP = 8
local FOOT_ABOVE = 6
local FOOT_BOTTOM = 8

local function create_head(frame, plan)
    frame.vga_head, frame.head_plan = true, plan
    frame.mark = frame:CreateTexture(nil, "OVERLAY")
    frame.mark:SetTexture(VGA.MEDIA .. "Mark")
    frame.head = VGA.Text.create(frame, { kind = "bold", colour = colours.gold_text })
    frame.head:SetWordWrap(false)
    frame.head:SetJustifyH("LEFT")
    frame.note = VGA.Text.create(frame, { kind = "figures_small", colour = colours.quiet })
    frame.note:SetWordWrap(false)
    frame.note:SetJustifyH("RIGHT")
    if plan.button then frame.head_button = VGA.IconButton.create(frame, plan.button) end
end

local function update_head_button(frame, band, middle)
    if not frame.head_button then return 0 end
    local gap = VGA.Scale.read_draft_size(HEAD_GAP)
    VGA.IconButton.update(frame.head_button, { size = band, reach = { 0, VGA.Scale.read_draft_size(4) } })
    frame.head_button:ClearAllPoints()
    frame.head_button:SetPoint("RIGHT", frame, "TOPRIGHT", -VGA.Scale.read_draft_size(HEAD_SIDE), middle)
    frame.note:ClearAllPoints()
    frame.note:SetPoint("RIGHT", frame.head_button, "LEFT", -gap, 0)
    return band + gap
end

local function read_head_font(frame, kind)
    local read = frame.head_plan.read_font
    if read then return read(kind) end
    return VGA.Face.read_font(kind)
end

local function update_head(frame, title)
    local note, width = frame.vga_frame.plan.note, frame.vga_frame.plan.width
    local draft = VGA.Scale.read_draft_size
    local side, mark, gap = draft(HEAD_SIDE), draft(HEAD_MARK), draft(HEAD_GAP)
    local top = draft(frame.head_plan.top or 0) + draft(HEAD_TOP)
    frame.head:SetFontObject(read_head_font(frame, "bold"))
    frame.head:SetText(title)
    frame.note:SetFontObject(read_head_font(frame, "figures_small"))
    frame.note:SetText(note or "")
    local band = math.max(mark, math.ceil(VGA.Text.read_height(frame.head)))
    local middle = -(top + band / 2)
    frame.mark:SetSize(mark, mark)
    frame.mark:ClearAllPoints()
    frame.mark:SetPoint("LEFT", frame, "TOPLEFT", side, middle)
    frame.note:ClearAllPoints()
    frame.note:SetPoint("RIGHT", frame, "TOPRIGHT", -side, middle)
    local taken = update_head_button(frame, band, middle)
    frame.head:ClearAllPoints()
    frame.head:SetPoint("LEFT", frame.mark, "RIGHT", gap, 0)
    frame.head:SetWidth(math.max(1, width - 2 * side - mark - 2 * gap - taken - math.ceil(VGA.Text.read_width(frame.note))))
    frame.head_height = top + band + draft(HEAD_BELOW)
end

local function create_foot(frame)
    frame.vga_foot = true
    frame.foot = VGA.Text.create(frame, { kind = "small", colour = colours.quiet })
    frame.foot_figure = VGA.Text.create(frame, { kind = "figures_small", colour = colours.quiet })
end

local function update_foot(frame, note)
    local shown, figure = note ~= false, frame.vga_frame.plan.figure
    frame.foot_height = 0
    frame.foot:SetShown(shown)
    frame.foot_figure:SetShown(shown)
    if not shown then return end
    local draft = VGA.Scale.read_draft_size
    frame.foot:SetFontObject(VGA.Face.read_font("small"))
    frame.foot_figure:SetFontObject(VGA.Face.read_font("figures_small"))
    frame.foot:SetText(note)
    frame.foot_figure:SetText(figure or "")
    frame.foot:ClearAllPoints()
    frame.foot:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", draft(HEAD_SIDE), draft(FOOT_BOTTOM))
    frame.foot_figure:ClearAllPoints()
    frame.foot_figure:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -draft(HEAD_SIDE), draft(FOOT_BOTTOM))
    frame.foot_height = draft(FOOT_ABOVE) + math.ceil(VGA.Text.read_height(frame.foot))
end

local grounded = setmetatable({}, { __mode = "k" })

local function update_ground(frame, fixed)
    grounded[frame] = fixed or false
    local radius = VGA.Scale.read_size(-2)
    local ground = fixed or VGA.Settings.read_ground(frame.ground_key or frame.place_key)
    VGA.Surface.update(frame.outline, { inset = -2, radius = radius + 2, top = colours.edge, bottom = colours.edge, alpha = ground or 1 })
    VGA.Surface.update(frame.edge, { inset = -1, radius = radius + 1, top = { 0, 0, 0 }, bottom = { 0, 0, 0 }, alpha = ground or 1 })
    VGA.Surface.update(frame.ground, { inset = 0, radius = radius, top = colours.frame_top, bottom = colours.frame_bottom, alpha = ground or 1 })
    VGA.Corner.update(frame.corner)
end

function VGA.Frame.update_grounds()
    for frame, fixed in pairs(grounded) do
        if not fixed then update_ground(frame) end
    end
end

VGA.Frame.PLAN = {
    { "name", "string" },
    { "parent", "frame" },
    { "template", "string" },
    { "head", "table" },
    { "foot", "boolean" },
    { "fixed", "number", update_ground },
    { "title", "string", update_head },
    { "note", "string" },
    { "width", "number" },
    { "foot_note", "string|false", update_foot },
    { "figure", "string" },
}

function VGA.Frame.create(plan)
    local frame = create_frame(plan)
    if plan.head then create_head(frame, plan.head) end
    if plan.foot then create_foot(frame) end
    return frame
end

function VGA.Frame.read_head_height(frame)
    return frame.head_height or 0
end

function VGA.Frame.read_foot_height(frame)
    return frame.foot_height or 0
end

function VGA.Frame.update(frame, plan)
    if not plan then return update_ground(frame) end
    VGA.Plan.update_kept(frame.vga_frame, plan, VGA.Frame.PLAN)
    VGA.Plan.update(frame, plan, VGA.Frame.PLAN)
end
