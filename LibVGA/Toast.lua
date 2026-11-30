-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's toast, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Toast«, K0772, K0775) after vga-auctions.html's toast with the tooltip's gold corner: a small notice of what must be reported - a picture at its left, its head word in small gold capitals, its line beneath and a second where one is given, each broken over as many lines as its words need, never cut off, the toast growing with them, only the head kept to one line (K1022) -, on the dark ground, as opaque as »Hintergrund« on the tab »Hinweise« says - 25, 50, 75 or 100 per cent, 75 by default (LibVGASettings.toast_ground, library.read_toast_grounds, K1062; a trial at half, K1061, before 0.95) -, tinted a tenth in its kind's colour above it at every step (K1065), in a fine line - its rim and the black outline round it rings with nothing inside, so a ground not wholly opaque never shows the rim's colour through it (library.create_ring with a rounding, K1064) -, its corners rounded parallel to its gold corner's arc (library.read_corner_parallel_radius, K1051), 360 wide; at the top centre of the screen, at most three, the newest on top, each going after a few seconds, fading out. A toast given a key (plan.key) that is still shown is counted on in its place, its words new and its time begun again, never a second stacked - a quest's objective, a profession's rank (K1038). A toast of a thing done, and done well, carries LibVGA's green tick at its right, kept while it shows (plan.done, library.update_tick_kept); its room is kept in every toast so nothing moves (K1039, K1042). It stays as long as the tab »Hinweise« says - two, four or six seconds, four by default (LibVGASettings.toast_stay, library.read_toast_stays, K1041). Its user names its kind (plan.kind), and the kind gives the rim, after manual/view/vga-toast-colours.html (K1034): white for a known place entered (K1044), blue for the rest area, the map's features and the mail, gold for a quest, a discovery and the character's rise, copper for PvP and a duel, wine red for damaged gear and full bags, green for trade (K1040), and for every other notice the light grey, quiet, which stands off the black outline as clearly as the colours (K1033). A place toast and its discovery stand bare and centred (plan.centred), the centring set before the words and the words held at both sides, so every place toast is centred, counted on or not (K1050, K1051): no head word, no picture, their words in the middle across and down, twice as large - LibVGA's faces »grand«, 2.33 steps of the scale above body, 21 draft pixels (K1098; three steps before), and »grand_small«, a third smaller than three steps above small (K1046, K1047). A discovery ran once the bags' shimmer round its rim (K1048); with the rim gone it runs none (K1098). A discovery and a level reached carry (plan.ornate), centred above and beneath, the book ornament of Z1 in the rim's colour, four pixels clear of the rim, the one beneath turned over, and the toasts stacked keep room for it (Media/Ornament.tga, tools/questmark/ornament.py, K1037). Each kind can be silenced on the settings' tab »Hinweise«: library.render_toast shows nothing of a kind switched off (LibVGASettings.notices, library.read_notice_on, library.write_notice, K1035); library.read_toast_rim gives the tab each kind's colour. Its user names picture, head, line, second line and kind and calls library.render_toast; nothing else (K0794). A toast may be held (plan.held) until its user lets it go (library.update_toast_released, then fading as any other), and a new toast never takes a held one's place while another is free; it may carry LibVGA's chevron of a creature's kind before its line, at the line's font size, the line moved aside so the two stand centred together, the chevron one draft pixel above the line's middle (plan.chevron, K1087), and a line broken over two measured by its widest row, so the chevron stands inside the frame before the name (K1097), and its words in its rim's colour (plan.tinted); the kind »rare« is ice blue, »sky«, #b4dcf2 (K1080, K1087). Since K1098 a centred toast - place, discovery, rare - stands on no rim at all but on a coarse brush stroke, as manual/view/vga-toast-brush.html draws it: LibVGA's brush (library.create_brush, library.update_brush), Media/ToastBrush in three pieces, its torn ends never stretched and only its dense middle growing with the name, as opaque as »Hintergrund« says; its rounded rim, ground, tint and gold corner stand in a part of their own (toast.boxed), shown only for the boxed toasts; its name in »grand«, 21 draft pixels, on one row, never broken, the toast at least 360 wide and wider as the name asks; the place and the discovery keep their ornament, set ten draft pixels into the stroke; the rare carries its crest, the horned helm above and the spears beneath (Media/RareCrest, Media/RareFoot, made by tools/questmark/toastbrush.py), 280 wide, set into the stroke; the toasts stacked keep room for what stands above and beneath (toast.above, toast.below). A toast on the brush stroke fades in over one second as it comes (toast.rise, K1100), its stay counted after; one counted on in its place shows at once, and a boxed toast as before. Its picture, words, chevron and tick lie on a frame of their own above the rim's part (toast.face), since a child frame is drawn over its parent's own pictures: laid on the toast itself, beneath toast.boxed, its ground darkened them (K1102).

-- {K1102} {K1100} {K1098} {K1097} {K1087} {K1080} {K1065} {K1064} {K1062} {K1061} {K1051} {K1050} {K1048} {K1047} {K1046} {K1044} {K1042} {K1041} {K1040} {K1039} {K1038} {K1037} {K1035} {K1034} {K1033} {K1032} {K1022} {K0794} {K0772} {K0775}

local library = LibVGA
local colours = library.colours
local MOST = 3
local WIDTH = 360
local PICTURE = 26
local PAD = 12
local GAP = 6
local FROM_TOP = 96
local STAY = 4
local STAYS = { 2, 4, 6 }
local FADE = 0.6
local RISE = 1
local GROUND = { 0.039, 0.043, 0.051 }
local GROUNDS = { 0.25, 0.5, 0.75, 1 }
local GROUND_DEFAULT = 0.75
local TINT = 0.1
local BLACK = { 0, 0, 0 }
local KINDS = { rare = "sky", quest = "gold", place = "ink", discovery = "gold", rise = "gold", rest = "blue", map = "blue", mail = "blue", pvp = "copper", duel = "copper", gear = "wine", bags = "wine", trade = "green", other = "quiet" }
local ORNAMENT = { 144, 18 }
local CLEAR = 4
local CHEVRON_GAP = 0.3
local CHEVRON_RAISE = 1
local BRUSH = { wide = 1024, high = 160, picture = 256, ends = 300, across = 8, down = 14 }
local CRESTS = { rare = { above = { "RareCrest", 182, 256, 16 }, below = { "RareFoot", 57, 64, 6 } } }
local CREST_WIDTH = 280
local ORNAMENT_INTO = 10
local toasts = {}

function library.read_toast_grounds()
    return GROUNDS
end

function library.read_toast_ground()
    return LibVGASettings and LibVGASettings.toast_ground or GROUND_DEFAULT
end

function library.read_toast_stays()
    return STAYS
end

function library.read_toast_stay()
    return LibVGASettings and LibVGASettings.toast_stay or STAY
end

local function update_faded(toast, elapsed)
    toast.time = toast.time + elapsed
    local risen = toast.rise > 0 and math.min(1, toast.time / toast.rise) or 1
    if toast.held then
        toast:SetAlpha(risen)
        return
    end
    local left = toast.rise + library.read_toast_stay() + FADE - toast.time
    toast:SetAlpha(math.max(0, math.min(risen, left / FADE)))
    if left <= 0 then toast:Hide() end
end

function library.create_brush(frame)
    local brush = {}
    for index, part in ipairs({ { 0, BRUSH.ends }, { BRUSH.ends, BRUSH.wide - BRUSH.ends }, { BRUSH.wide - BRUSH.ends, BRUSH.wide } }) do
        brush[index] = frame:CreateTexture(nil, "BACKGROUND")
        brush[index]:SetTexture(library.media .. "ToastBrush")
        brush[index]:SetTexCoord(part[1] / BRUSH.wide, part[2] / BRUSH.wide, 0, BRUSH.high / BRUSH.picture)
    end
    return brush
end

function library.update_brush(brush, frame, height, alpha)
    local ends = height * BRUSH.ends / BRUSH.high
    for index, part in ipairs(brush) do
        part:ClearAllPoints()
        part:SetAlpha(alpha)
        part:SetHeight(height)
        part:Show()
        if index ~= 2 then part:SetWidth(ends) end
    end
    brush[1]:SetPoint("TOPLEFT", frame, "TOPLEFT")
    brush[3]:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    brush[2]:SetPoint("TOPLEFT", brush[1], "TOPRIGHT")
    brush[2]:SetPoint("BOTTOMRIGHT", brush[3], "BOTTOMLEFT")
    return ends
end

local function create_one()
    local toast = CreateFrame("Frame", nil, UIParent)
    toast:SetFrameStrata("HIGH")
    toast:EnableMouse(false)
    toast.boxed = CreateFrame("Frame", nil, toast)
    toast.boxed:SetAllPoints()
    toast.boxed:SetFrameLevel(toast:GetFrameLevel() + 1)
    toast.face = CreateFrame("Frame", nil, toast)
    toast.face:SetAllPoints()
    toast.face:SetFrameLevel(toast:GetFrameLevel() + 2)
    toast.outline_place = CreateFrame("Frame", nil, toast.boxed)
    toast.edge_place = CreateFrame("Frame", nil, toast.boxed)
    toast.outline = library.create_ring(toast.boxed, "BACKGROUND", 0, toast.outline_place)
    toast.edge = library.create_ring(toast.boxed, "BACKGROUND", 1, toast.edge_place)
    toast.ground = library.create_surface(toast.boxed, "BACKGROUND", 2)
    toast.tint = library.create_surface(toast.boxed, "BACKGROUND", 3)
    toast.brush = library.create_brush(toast)
    toast.crest = { above = toast:CreateTexture(nil, "ARTWORK"), below = toast:CreateTexture(nil, "ARTWORK") }
    toast.picture = toast.face:CreateTexture(nil, "ARTWORK")
    toast.head = library.create_text(toast.face, "caption", colours.gold)
    toast.line = library.create_text(toast.face, "body", colours.ink)
    toast.second = library.create_text(toast.face, "small", colours.quiet)
    for _, text in ipairs({ toast.head, toast.line, toast.second }) do text:SetJustifyH("LEFT") end
    toast.head:SetWordWrap(false)
    toast.line:SetWordWrap(true)
    toast.second:SetWordWrap(true)
    toast.ornaments = { toast:CreateTexture(nil, "ARTWORK"), toast:CreateTexture(nil, "ARTWORK") }
    for index, ornament in ipairs(toast.ornaments) do
        ornament:SetTexture(library.media .. "Ornament")
        ornament:SetTexCoord(0, 1, index == 1 and 0 or 1, index == 1 and 1 or 0)
    end
    toast.tick = library.create_tick(toast.face)
    toast.chevron = library.create_chevron(toast.face)
    toast.corner = library.create_corner(toast.boxed)
    toast.corner:EnableMouse(false)
    toast.rise = 0
    toast:SetScript("OnUpdate", update_faded)
    toast:Hide()
    return toast
end

function library.create_toast()
    for index = #toasts + 1, MOST do toasts[index] = create_one() end
    return toasts
end

function library.read_toasts()
    return toasts
end

function library.read_toast_rim(kind)
    return library.colours[KINDS[kind] or KINDS.other]
end

function library.read_notice_on(kind)
    return not (LibVGASettings and LibVGASettings.notices and LibVGASettings.notices[kind] == false)
end

function library.write_notice(kind, on)
    LibVGASettings.notices = LibVGASettings.notices or {}
    if on then LibVGASettings.notices[kind] = nil else LibVGASettings.notices[kind] = false end
end

local function update_ornaments(toast, ornate, rim)
    local width, height = library.read_draft_size(ORNAMENT[1]), library.read_draft_size(ORNAMENT[2])
    local away = toast.centred and -library.read_draft_size(ORNAMENT_INTO) or CLEAR
    for index, ornament in ipairs(toast.ornaments) do
        ornament:SetShown(ornate)
        ornament:SetSize(width, height)
        ornament:SetVertexColor(rim[1], rim[2], rim[3], 1)
        ornament:ClearAllPoints()
        if index == 1 then ornament:SetPoint("BOTTOM", toast, "TOP", 0, away) else ornament:SetPoint("TOP", toast, "BOTTOM", 0, -away) end
    end
end

local function update_text(text, kind, words, across)
    text:SetFontObject(library.read_font(kind))
    text:SetJustifyH(across or "LEFT")
    text:SetWidth(0)
    text:SetText(words or "")
    text:SetShown(words ~= nil)
end

local function update_ring_place(place, toast, out)
    local away = library.read_whole_pixels(out, toast)
    place:ClearAllPoints()
    place:SetPoint("TOPLEFT", toast, "TOPLEFT", -away, away)
    place:SetPoint("BOTTOMRIGHT", toast, "BOTTOMRIGHT", away, -away)
end

local function update_rings(toast, radius)
    update_ring_place(toast.outline_place, toast, 2)
    update_ring_place(toast.edge_place, toast, 1)
    library.update_ring(toast.outline, 1, BLACK, 1, radius + 2)
end

local function update_toast_tick(toast, plan, pad)
    library.update_tick(toast.tick)
    toast.tick:ClearAllPoints()
    toast.tick:SetPoint("RIGHT", toast, "RIGHT", -pad, 0)
    if plan.done then library.update_tick_kept(toast.tick) else toast.tick.picture:SetAlpha(0) end
end

local function update_toast_chevron(toast, plan)
    local _, size = toast.line:GetFont()
    library.update_chevron(toast.chevron, plan.chevron, size or 0)
    if not toast.chevron:IsShown() then return 0 end
    toast.chevron.gap = math.floor(size * CHEVRON_GAP + 0.5)
    return toast.chevron:GetWidth() + toast.chevron.gap
end

local function read_line_width(line)
    if line.GetWrappedWidth then return line:GetWrappedWidth() end
    return math.min(line:GetStringWidth(), line:GetWidth())
end

local function update_chevron_beside(toast)
    if not toast.chevron:IsShown() then return end
    local gap = toast.chevron.gap or 0
    toast.chevron:ClearAllPoints()
    toast.chevron:SetPoint("RIGHT", toast.line, "CENTER", -(read_line_width(toast.line) / 2 + gap), library.read_draft_size(CHEVRON_RAISE))
end

local function update_words(toast, plan, rim)
    local centred = plan.centred == true
    update_text(toast.head, "caption", not centred and plan.head and library.read_capitals(plan.head) or nil)
    toast.line:SetFontObject(library.read_font(centred and "grand" or "body"))
    local shift = update_toast_chevron(toast, plan)
    update_text(toast.line, centred and "grand" or "body", plan.line, centred and "CENTER" or "LEFT")
    toast.line:SetTextColor(unpack(plan.tinted and rim or colours.ink))
    update_text(toast.second, centred and "grand_small" or "small", plan.second, centred and "CENTER" or "LEFT")
    for _, text in ipairs({ toast.line, toast.second }) do text:SetWordWrap(not centred) end
    return shift
end

local function update_boxed(toast, plan, rim, shift)
    local draft = library.read_draft_size
    local width, pad, picture, radius = draft(WIDTH), draft(PAD), draft(PICTURE), library.read_corner_parallel_radius()
    update_rings(toast, radius)
    library.update_ring(toast.edge, 1, rim, 1, radius + 1)
    library.update_surface(toast.ground, 0, radius, GROUND, GROUND, library.read_toast_ground())
    library.update_surface(toast.tint, 0, radius, rim, rim, TINT)
    toast.picture:SetTexture(plan.picture or library.media .. "Mark")
    toast.picture:SetSize(picture, picture)
    toast.picture:ClearAllPoints()
    toast.picture:SetPoint("LEFT", toast, "LEFT", pad, 0)
    local left, room = pad + picture + draft(10), width - 2 * pad - picture - 2 * draft(10) - library.read_tick_room()
    update_toast_tick(toast, plan, pad)
    local top, step = pad, 2
    for _, text in ipairs({ toast.head, toast.line, toast.second }) do
        if text:IsShown() then
            text:SetWidth(room - (text == toast.line and shift or 0))
            text:ClearAllPoints()
            text:SetPoint("TOPLEFT", toast, "TOPLEFT", left + (text == toast.line and shift or 0), -top)
            top = top + library.read_string_height(text) + step
        end
    end
    toast:SetSize(width, math.max(picture + 2 * pad, top - step + pad))
    library.update_corner(toast.corner)
end

local function update_crest(toast, kind)
    local crests, width = CRESTS[kind] or {}, library.read_draft_size(CREST_WIDTH)
    toast.above, toast.below = 0, 0
    for side, texture in pairs(toast.crest) do
        local crest = crests[side]
        texture:SetShown(crest ~= nil)
        texture:ClearAllPoints()
        if crest then
            local height = width * crest[2] / BRUSH.wide
            texture:SetTexture(library.media .. crest[1])
            texture:SetTexCoord(0, 1, 0, crest[2] / crest[3])
            texture:SetSize(width, height)
            local into = library.read_draft_size(crest[4])
            if side == "above" then texture:SetPoint("BOTTOM", toast, "TOP", 0, -into) else texture:SetPoint("TOP", toast, "BOTTOM", 0, into) end
            toast[side] = height - into
        end
    end
end

local function update_brushed(toast, plan, shift)
    local draft = library.read_draft_size
    local down, step = draft(BRUSH.down), 2
    local wide = math.max(library.read_string_width(toast.line) + shift, toast.second:IsShown() and library.read_string_width(toast.second) or 0)
    local top = down
    for _, text in ipairs({ toast.line, toast.second }) do
        if text:IsShown() then
            local own = library.read_string_width(text) + 1
            text:SetWidth(own)
            text:ClearAllPoints()
            text:SetPoint("TOP", toast, "TOP", text == toast.line and shift / 2 or 0, -top)
            top = top + library.read_string_height(text) + step
        end
    end
    local height = top - step + down
    local ends = library.update_brush(toast.brush, toast, height, library.read_toast_ground())
    toast:SetSize(math.max(draft(WIDTH), wide + 2 * (ends + draft(BRUSH.across))), height)
    update_crest(toast, plan.kind)
    if toast.ornate then
        local around = draft(ORNAMENT[2]) - draft(ORNAMENT_INTO)
        toast.above, toast.below = math.max(toast.above, around), math.max(toast.below, around)
    end
end

local function update_look(toast, plan)
    local rim = library.read_toast_rim(plan.kind)
    toast.rim, toast.ornate = rim, plan.ornate == true
    toast.boxed:SetShown(not toast.centred)
    toast.picture:SetShown(not toast.centred)
    for _, part in ipairs(toast.brush) do part:SetShown(toast.centred) end
    update_ornaments(toast, toast.ornate, rim)
    local shift = update_words(toast, plan, rim)
    toast.above, toast.below = 0, 0
    if toast.centred then update_brushed(toast, plan, shift) else update_boxed(toast, plan, rim, shift) end
    if not toast.centred then
        update_crest(toast, nil)
        local around = toast.ornate and library.read_draft_size(ORNAMENT[2]) + CLEAR or 0
        toast.above, toast.below = around, around
    end
    update_chevron_beside(toast)
end

local function update_stack()
    local top = FROM_TOP
    for _, toast in ipairs(toasts) do
        if toast:IsShown() then
            toast:ClearAllPoints()
            toast:SetPoint("TOP", UIParent, "TOP", 0, -(top + toast.above))
            top = top + toast:GetHeight() + toast.above + toast.below + library.read_draft_size(GAP)
        end
    end
end

local function read_toast_kept(key)
    if not key then return nil end
    for index, toast in ipairs(toasts) do
        if toast.key == key and toast:IsShown() then return table.remove(toasts, index) end
    end
end

local function read_toast_free()
    for index = #toasts, 1, -1 do
        if not (toasts[index].held and toasts[index]:IsShown()) then return table.remove(toasts, index) end
    end
    return table.remove(toasts)
end

function library.update_toast_released(key)
    for _, toast in ipairs(toasts) do
        if toast.key == key and toast.held then toast.held, toast.time = false, toast.rise + library.read_toast_stay() end
    end
end

function library.render_toast(plan)
    if not library.read_notice_on(plan.kind or "other") then return end
    library.create_toast()
    local kept = read_toast_kept(plan.key)
    local toast = kept or read_toast_free()
    toast.key, toast.kind, toast.held, toast.centred = plan.key, plan.kind, plan.held == true, plan.centred == true
    table.insert(toasts, 1, toast)
    update_look(toast, plan)
    toast.time, toast.rise = 0, (toast.centred and not kept) and RISE or 0
    toast:SetAlpha(toast.rise > 0 and 0 or 1)
    toast:Show()
    update_stack()
end
