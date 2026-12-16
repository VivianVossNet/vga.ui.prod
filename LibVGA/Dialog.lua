-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's dialog as the accepted drafts draw it (manual/view/vga-scale.html .dlg, vga-template.css .vt): the metal frame, the head with the mark, the gold title - on one line, left, ending before the leftmost of the head's buttons, a title too long for it cut with »…« (K0907) - and the close button, further buttons of the same make with an icon to its left where a dialog asks for them; always free to move, its ground down to a floor. The dialog opened or clicked last stands in front of every other, whole, so no two dialogs interleave (K0737). A dialog may own a foot, named when it is made: a quiet note at its left, its buttons at its right - plain ones first, the gold one last -, ten draft pixels above a row of 22 and fourteen below, fourteen from the sides, eight between the buttons; its user names their words, kinds and actions and never lays them, and the dialog's frame height with or without it is read by VGA.Window.read_frame_height (K0783). A foot with buttons may carry a status line of its own beneath them - its note at the left, money at the right, under a hairline (plan.status, filled by status_note and status_money, K0836), as the merchant's gold stands under its repair row. A foot without buttons is a status line thirty draft pixels high - the bags' and the loot window's -, its note at the left and, where asked, the money at the right, where asked on a darker band under a hairline; its user fills it by note and money (K0784). A dialog shown before it was ever placed stands in the middle of the screen (placed, K0816); one that belongs beside a window of the game stands at its right (beside and gap, K0835), since the game draws no frame without a place. Every dialog carries LibVGA's pin in its head as its own part, beside the close, made by the dialog's maker (K0767): grey while free, when the dialog can be dragged, gold while pinned, when its place is fixed and it cannot; its meaning in a tooltip, with a note of the owner's where it means more; its state kept on the dialog unless its user hands another keeper (pin), so the bags remember theirs and a fixed tooltip starts free (K0764). A foot without buttons is its status line alone (K0836). A window that ends a visit of the game when it closes hears its closing only after its first hiding (on_close, K0838): a new frame stands shown, so hiding it once at its making would end the very visit that made it, the merchant's, the talk, the quest, the trainer's, the flight master's, the bank's, as the auction house's did (K0681). The figure a window speaks with stands in Figure.lua (K1136). A foot's button its user hides is passed over, the shown ones closing up at the right, so one dialog may change its pair of buttons with its moment - the talk's »Auf Wiedersehen« alone, the quest's two (K0840). The foot may carry a badge at its left, LibVGA's chip of a kind and a word, framed where asked, the note after it - a positive hint as the trainer's own skill rank (badge, K0938), the source of a page's facts as the Questlog's »DATEN: QUESTIE« (framed, K1426). Its note may take a colour of its own for a moment that warns, and back its quiet one with false - the trade's »… hat das Angebot geändert« in red (note_colour, K1389). A status line may carry LibVGA's slider at its right, a quiet word before it, its plan given at the making (slider: stops, value, on_change) and its word and value changed by slider_word and slider_value - the world map's strength while moving (K1448). Made and changed by one plan since K1136: VGA.Window.create(plan), VGA.Window.update(window, plan) - without a plan it lays the window, with one it changes what the plan names; the narrow verbs for foot, status, pin, place and closing are plan fields. The settings row, once part of this file, stands in Row.lua, the rows of a page in Rowlist.lua (K1129). A window given fade (a number, or false for none) slides to that strength while the player moves and back to whole at rest or while the mouse is over it, as the game's own world map does (PlayerMovementFrameFader): one fader of LibVGA's sets every faded window's alpha, a tenth of the way per frame at sixty frames, so no window's own OnUpdate is taken (K1405).

-- {K1452} {K1448} {K1426} {K1405} {K1389} {K1242} {K1163} {K1146} {K1138} {K1137} {K1136} {K1129} {K0938} {K0907} {K0840} {K0838} {K0681} {K0792} {K0784} {K0783} {K0767} {K0764} {K0256} {K0296} {K0299} {K0324} {K0330} {K0337} {K0415} {K0737}

local VGA = LibVGA
VGA.Window = {}
local FOOT_TOP = 10
local FOOT_ROW = 22
local FOOT_BOTTOM = 14
local FOOT_SIDE = 14
local FOOT_GAP = 8
local FOOT_STATUS = 30
local FOOT_INK = { 0.467, 0.451, 0.42 }
local FOOT_GROUND = { 0.039, 0.043, 0.051 }
local colours = VGA.COLOURS
local BLACK = { 0, 0, 0 }

local function create_close(dialog)
    local function render_closed() dialog:Hide() end
    local close = VGA.IconButton.create(dialog, { on_click = render_closed, kind = "head" })
    close.strokes = {}
    for index, angle in ipairs({ 45, -45 }) do
        local stroke = close:CreateTexture(nil, "ARTWORK")
        stroke:SetColorTexture(colours.gold[1], colours.gold[2], colours.gold[3], 1)
        stroke:SetRotation(math.rad(angle))
        close.strokes[index] = stroke
    end
    return close
end

local function create_head_button(dialog, plan)
    local button = VGA.IconButton.create(dialog, { picture = plan.picture, on_click = plan.on_click, kind = "head" })
    button.key = plan.key
    dialog.head_buttons = dialog.head_buttons or {}
    dialog.head_buttons[#dialog.head_buttons + 1] = button
    return button
end

local function update_pin_look(dialog)
    local pinned = dialog.pin_state.read()
    local colour = pinned and colours.gold or colours.quiet
    dialog.pin.picture:SetVertexColor(colour[1], colour[2], colour[3], 1)
    dialog:SetMovable(not pinned)
end

local function render_pin_tip(pin)
    local dialog = pin:GetParent()
    local pinned, texts = dialog.pin_state.read(), VGA.TEXTS
    GameTooltip:SetOwner(pin, "ANCHOR_TOP")
    GameTooltip:AddLine(pinned and texts.unpin_place or texts.pin_place, colours.ink[1], colours.ink[2], colours.ink[3])
    local note = dialog.pin_state.read_note and dialog.pin_state.read_note(pinned)
    if note then GameTooltip:AddLine(note, colours.quiet[1], colours.quiet[2], colours.quiet[3], true) end
    GameTooltip:Show()
end

local function update_pin_left()
    GameTooltip:Hide()
end

local function write_pin(pin)
    local dialog = pin:GetParent()
    dialog.pin_state.write(not dialog.pin_state.read())
    update_pin_look(dialog)
    render_pin_tip(pin)
end

local function update_dragged(dialog)
    if dialog.pin_state.read() then return end
    dialog:StartMoving()
end

local function update_dropped(dialog)
    dialog:StopMovingOrSizing()
    if dialog.pin_state.dropped then dialog.pin_state.dropped(dialog) end
end

local function read_own_pinned(dialog)
    return function() return dialog.pinned == true end
end

local function write_own_pinned(dialog)
    return function(pinned) dialog.pinned = pinned or nil end
end

local function update_pin(dialog, state)
    dialog.pin_state = {
        read = state.read or read_own_pinned(dialog),
        write = state.write or write_own_pinned(dialog),
        read_note = state.read_note,
        dropped = state.dropped,
    }
    update_pin_look(dialog)
end

local function create_pin(dialog)
    dialog.pin = create_head_button(dialog, { picture = "Pin", on_click = write_pin })
    dialog.pin:SetScript("OnEnter", render_pin_tip)
    dialog.pin:SetScript("OnLeave", update_pin_left)
    dialog:SetScript("OnDragStart", update_dragged)
    dialog:SetScript("OnDragStop", update_dropped)
    update_pin(dialog, {})
end

local function update_close(close, size)
    VGA.IconButton.update(close, { size = size })
    local arm = math.floor(size * 0.42 + 0.5)
    for _, stroke in ipairs(close.strokes) do
        stroke:ClearAllPoints()
        stroke:SetSize(arm, 1.5)
        stroke:SetPoint("CENTER")
    end
end

local function update_raised(dialog)
    dialog:Raise()
end

local function create_band(foot)
    foot.band = foot:CreateTexture(nil, "BACKGROUND")
    foot.band:SetAllPoints()
    foot.line = VGA.Hairline.create(foot)
    foot.line:SetPoint("TOPLEFT")
    foot.line:SetPoint("TOPRIGHT")
end

local function create_foot(dialog, plan)
    local foot = CreateFrame("Frame", nil, dialog)
    if plan.band then create_band(foot) end
    if plan.money then
        foot.money = VGA.Money.create(foot, { colour = FOOT_INK, kind = "small" })
    end
    foot.note = VGA.Text.create(foot, { kind = "small", colour = FOOT_INK })
    foot.note:SetWordWrap(false)
    foot.note:SetJustifyH("LEFT")
    foot.note:SetText(plan.note or "")
    if plan.status then
        foot.status_line = VGA.Hairline.create(foot)
        foot.status_note = VGA.Text.create(foot, { kind = "small", colour = FOOT_INK })
        foot.status_money = VGA.Money.create(foot, { colour = FOOT_INK, kind = "small" })
    end
    if plan.slider then
        foot.slider_word = VGA.Text.create(foot, { kind = "small", colour = FOOT_INK })
        foot.slider = VGA.Slider.create(foot, plan.slider)
    end
    foot.buttons = {}
    for index, button in ipairs(plan.buttons or {}) do
        foot.buttons[index] = VGA.Button.create(foot, { words = button.words, kind = button.kind, on_click = button.on_click })
    end
    return foot
end

function VGA.Window.read_foot_height(dialog)
    if not dialog.foot then return 0 end
    local draft = VGA.Scale.read_draft_size
    if #dialog.foot.buttons == 0 then return draft(FOOT_STATUS) end
    local status = dialog.foot.status_note and draft(FOOT_STATUS) or 0
    return draft(FOOT_TOP) + draft(FOOT_ROW) + draft(FOOT_BOTTOM) + status
end

local function update_status_note(dialog, note)
    dialog.foot.status_note:SetText(note)
end

local function update_status_money(dialog, copper)
    VGA.Money.update(dialog.foot.status_money, { copper = copper or 0 })
end

local function update_status(foot)
    local draft = VGA.Scale.read_draft_size
    local top = #foot.buttons == 0 and 0 or draft(FOOT_TOP) + draft(FOOT_ROW) + draft(FOOT_BOTTOM)
    local middle = -(top + draft(FOOT_STATUS) / 2)
    foot.status_line:ClearAllPoints()
    foot.status_line:SetPoint("TOPLEFT", foot, "TOPLEFT", 0, -top)
    foot.status_line:SetPoint("TOPRIGHT", foot, "TOPRIGHT", 0, -top)
    foot.status_note:SetFontObject(VGA.Face.read_font("small"))
    foot.status_note:ClearAllPoints()
    foot.status_note:SetPoint("LEFT", foot, "TOPLEFT", draft(FOOT_SIDE), middle)
    foot.status_money:ClearAllPoints()
    foot.status_money:SetPoint("RIGHT", foot, "TOPRIGHT", -draft(FOOT_SIDE), middle)
end

local function read_foot_middle(foot)
    local draft = VGA.Scale.read_draft_size
    if #foot.buttons == 0 then return -draft(FOOT_STATUS) / 2 end
    return -(draft(FOOT_TOP) + draft(FOOT_ROW) / 2)
end

local function update_foot_badge(foot, badge)
    if badge and not foot.badge then foot.badge = VGA.Chip.create(foot) end
    if not foot.badge then return end
    local draft, middle = VGA.Scale.read_draft_size, read_foot_middle(foot)
    foot.badge:SetShown(badge ~= nil)
    if not badge then return foot.note:SetPoint("LEFT", foot, "TOPLEFT", draft(FOOT_SIDE), middle) end
    VGA.Chip.update(foot.badge, { kind = badge.kind or "grey", arrow = false, framed = badge.framed == true, figure = badge.word or "" })
    foot.badge:ClearAllPoints()
    foot.badge:SetPoint("LEFT", foot, "TOPLEFT", draft(FOOT_SIDE), middle)
    foot.note:SetPoint("LEFT", foot.badge, "RIGHT", draft(FOOT_GAP), 0)
end

local function update_title(dialog, title)
    dialog.title:SetText(title)
end

local function update_note(dialog, note)
    dialog.foot.note:SetText(note)
end

local function update_note_colour(dialog, colour)
    local ink = colour or FOOT_INK
    dialog.foot.note:SetTextColor(ink[1], ink[2], ink[3])
end

local function update_money(dialog, copper)
    if type(copper) == "number" and dialog.foot.money then VGA.Money.update(dialog.foot.money, { copper = copper or 0 }) end
end

local function update_slider_word(dialog, word)
    dialog.foot.slider_word:SetText(word)
end

local function update_slider_value(dialog, value)
    VGA.Slider.update(dialog.foot.slider, { value = value })
end

local function update_badge(dialog, badge)
    update_foot_badge(dialog.foot, badge or nil)
end

local function update_foot_slider(foot, middle)
    local draft, slider = VGA.Scale.read_draft_size, foot.slider
    VGA.Slider.update(slider, {})
    slider:ClearAllPoints()
    slider:SetPoint("RIGHT", foot, "TOPRIGHT", -(draft(FOOT_SIDE) + VGA.Slider.read_tail(slider)), middle)
    foot.slider_word:SetFontObject(VGA.Face.read_font("small"))
    foot.slider_word:ClearAllPoints()
    foot.slider_word:SetPoint("RIGHT", slider, "LEFT", -(VGA.Slider.read_reach(slider) + draft(FOOT_GAP)), 0)
    return foot.slider_word
end

local function update_foot(dialog, inner)
    local foot, draft = dialog.foot, VGA.Scale.read_draft_size
    foot:ClearAllPoints()
    foot:SetPoint("BOTTOMLEFT", inner, inner)
    foot:SetPoint("BOTTOMRIGHT", -inner, inner)
    foot:SetHeight(VGA.Window.read_foot_height(dialog))
    local beside, middle = foot.money, read_foot_middle(foot)
    if foot.slider then beside = update_foot_slider(foot, middle) end
    if foot.band then foot.band:SetColorTexture(FOOT_GROUND[1], FOOT_GROUND[2], FOOT_GROUND[3], VGA.Settings.read_dialog_ground()) end
    if foot.money then
        foot.money:ClearAllPoints()
        foot.money:SetPoint("RIGHT", foot, "TOPRIGHT", -draft(FOOT_SIDE), middle)
    end
    for index = #foot.buttons, 1, -1 do
        local button = foot.buttons[index]
        VGA.Button.update(button)
        button:ClearAllPoints()
        if button:IsShown() then
            if beside then button:SetPoint("RIGHT", beside, "LEFT", -draft(FOOT_GAP), 0) else button:SetPoint("RIGHT", foot, "TOPRIGHT", -draft(FOOT_SIDE), middle) end
            beside = button
        end
    end
    if foot.status_note then update_status(foot) end
    foot.note:SetFontObject(VGA.Face.read_font("figures_small"))
    foot.note:ClearAllPoints()
    foot.note:SetPoint("LEFT", foot, "TOPLEFT", draft(FOOT_SIDE), middle)
    if beside then foot.note:SetPoint("RIGHT", beside, "LEFT", -draft(FOOT_GAP), 0) end
end

local function update_placed(dialog, placed)
    if not placed or dialog:GetNumPoints() > 0 then return end
    dialog:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
end

local function update_on_close(dialog, render)
    dialog:Hide()
    dialog:SetScript("OnHide", render)
end

local function update_gap(dialog, gap)
    dialog.beside_gap = gap
end

local function update_beside(dialog, frame)
    dialog:ClearAllPoints()
    dialog:SetPoint("TOPLEFT", frame, "TOPRIGHT", dialog.beside_gap or 0, 0)
end

function VGA.Window.read_head_button(dialog, key)
    for _, button in ipairs(dialog.head_buttons) do
        if button.key == key then return button end
    end
end

function VGA.Window.read_side_width(dialog)
    local side = dialog.side
    return side and side.out and VGA.Scale.read_draft_size(side.width) or 0
end

local function update_left_held(dialog)
    local left, top = dialog:GetLeft(), dialog:GetTop()
    if not (left and top) then return end
    dialog:ClearAllPoints()
    dialog:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
end

local function render_side_turned(grip)
    local dialog = grip:GetParent()
    local side = dialog.side
    side.out = not side.out
    update_left_held(dialog)
    VGA.Grip.update(side.grip, { out = side.out })
    if side.on_turn then side.on_turn(dialog, side.out) end
end

local function create_side(dialog, plan)
    local side = CreateFrame("Frame", nil, dialog)
    side.width, side.on_turn, side.out = plan.width, plan.on_turn, plan.out == true
    side.line = VGA.Hairline.create(dialog, { upright = true })
    side.grip = VGA.Grip.create(dialog, { out = side.out, on_click = render_side_turned })
    return side
end

local function update_side(dialog, inner, foot)
    local side, width = dialog.side, VGA.Window.read_side_width(dialog)
    side:SetShown(width > 0)
    side.line:SetShown(width > 0)
    VGA.Grip.update(side.grip)
    side:ClearAllPoints()
    side:SetPoint("TOPLEFT", dialog.body, "TOPRIGHT", 1, 0)
    side:SetPoint("BOTTOMRIGHT", -inner, inner + foot)
    side.line:ClearAllPoints()
    side.line:SetPoint("TOPLEFT", dialog.body, "TOPRIGHT")
    side.line:SetPoint("BOTTOMLEFT", dialog.body, "BOTTOMRIGHT")
end

function VGA.Window.read_body_width(width)
    return width - 2 * VGA.Scale.read_size(-4)
end

function VGA.Window.read_frame_height(dialog)
    return VGA.Scale.read_size(4) + 1 + 2 * VGA.Scale.read_size(-4) + VGA.Window.read_foot_height(dialog)
end

local fading = {}
local fader
local FADE_STEP = 0.1
local FADE_NEAR = 0.005

local function update_alpha(dialog, strength, moving, step)
    local wanted = (moving and not dialog:IsMouseOver()) and strength or 1
    local alpha = dialog:GetAlpha()
    dialog:SetAlpha(math.abs(wanted - alpha) < FADE_NEAR and wanted or alpha + (wanted - alpha) * step)
end

local function update_faded(elapsed)
    local moving = IsPlayerMoving and IsPlayerMoving() == true
    local step = math.min(1, FADE_STEP * elapsed * 60)
    for dialog, strength in pairs(fading) do
        if dialog:IsShown() then update_alpha(dialog, strength, moving, step) end
    end
end

local function render_faded(_, elapsed)
    VGA.Safely.update("window fade", update_faded, elapsed)
end

local function update_fade(dialog, strength)
    fading[dialog] = strength or nil
    if not strength then dialog:SetAlpha(1) end
    if fader then return end
    fader = CreateFrame("Frame")
    fader:SetScript("OnUpdate", render_faded)
end

function VGA.Window.read_fader()
    return fader
end

VGA.Window.PLAN = {
    { "name", "string" },
    { "foot", "boolean" },
    { "buttons", "table" },
    { "head_buttons", "table" },
    { "band", "boolean" },
    { "status", "boolean" },
    { "slider", "table" },
    { "side", "table" },
    { "slider_word", "string", update_slider_word },
    { "slider_value", "number", update_slider_value },
    { "title", "string", update_title },
    { "note", "string", update_note },
    { "note_colour", "table|false", update_note_colour },
    { "money", "number|boolean", update_money },
    { "badge", "table|false", update_badge },
    { "status_note", "string", update_status_note },
    { "status_money", "number", update_status_money },
    { "pin", "table", update_pin },
    { "on_close", "function", update_on_close },
    { "placed", "boolean", update_placed },
    { "gap", "number", update_gap },
    { "beside", "frame", update_beside },
    { "fade", "number|false", update_fade },
}

local function check_foot(plan)
    return plan.foot or plan.buttons or plan.band or plan.status or plan.money or plan.note or plan.slider
end

function VGA.Window.create(plan)
    local name = plan.name
    local dialog = CreateFrame("Frame", name, UIParent)
    dialog:SetFrameStrata("DIALOG")
    dialog:SetToplevel(true)
    dialog:HookScript("OnShow", update_raised)
    dialog:SetClampedToScreen(true)
    dialog:SetMovable(true)
    dialog:EnableMouse(true)
    dialog:RegisterForDrag("LeftButton")

    dialog.outline = VGA.Surface.create(dialog, { layer = "BACKGROUND", level = 0 })
    dialog.metal = VGA.Surface.create(dialog, { layer = "BACKGROUND", level = 1 })
    dialog.ground = VGA.Surface.create(dialog, { layer = "BORDER", level = 0 })
    dialog.head = dialog:CreateTexture(nil, "BORDER", nil, 1)
    dialog.head:SetColorTexture(1, 1, 1, 1)
    dialog.head_light = dialog:CreateTexture(nil, "BORDER", nil, 2)
    dialog.head_light:SetColorTexture(1, 1, 1, 0.08)
    dialog.head_line = dialog:CreateTexture(nil, "BORDER", nil, 2)
    dialog.head_line:SetColorTexture(0, 0, 0, 1)
    dialog.mark = dialog:CreateTexture(nil, "ARTWORK")
    dialog.mark:SetTexture(VGA.MEDIA .. "Mark")
    dialog.title = VGA.Text.create(dialog, { kind = "title", colour = colours.gold })
    dialog.close = create_close(dialog)
    create_pin(dialog)
    dialog.body = CreateFrame("Frame", nil, dialog)
    for _, button in ipairs(plan.head_buttons or {}) do create_head_button(dialog, button) end
    if check_foot(plan) then dialog.foot = create_foot(dialog, plan) end
    if plan.side then dialog.side = create_side(dialog, plan.side) end
    tinsert(UISpecialFrames, name)
    VGA.Plan.update(dialog, plan, VGA.Window.PLAN)
    return dialog
end

local function update_laid(dialog)
    local inner, head, pad = VGA.Scale.read_size(-4), VGA.Scale.read_size(4), VGA.Scale.read_size(-2)
    local alpha = VGA.Settings.read_dialog_ground()
    VGA.Surface.update(dialog.outline, { inset = -1, radius = pad + 1, top = BLACK, bottom = BLACK, alpha = alpha or 1 })
    VGA.Surface.update(dialog.metal, { inset = 0, radius = pad, top = colours.metal_top, bottom = colours.metal_bottom, alpha = alpha or 1 })
    VGA.Surface.update(dialog.ground, { inset = inner, radius = inner, top = colours.ground, bottom = colours.ground, alpha = alpha or 1 })
    dialog.head:SetAlpha(alpha)
    dialog.head:ClearAllPoints()
    dialog.head:SetPoint("TOPLEFT", inner, -inner)
    dialog.head:SetPoint("TOPRIGHT", -inner, -inner)
    dialog.head:SetHeight(head)
    dialog.head:SetGradient("VERTICAL", VGA.Surface.read_game_colour(colours.head_bottom), VGA.Surface.read_game_colour(colours.head_top))
    dialog.head_light:ClearAllPoints()
    dialog.head_light:SetPoint("TOPLEFT", dialog.head, "TOPLEFT")
    dialog.head_light:SetPoint("TOPRIGHT", dialog.head, "TOPRIGHT")
    dialog.head_light:SetHeight(1)
    dialog.head_line:ClearAllPoints()
    dialog.head_line:SetPoint("TOPLEFT", dialog.head, "BOTTOMLEFT")
    dialog.head_line:SetPoint("TOPRIGHT", dialog.head, "BOTTOMRIGHT")
    dialog.head_line:SetHeight(1)
    local mark = VGA.Scale.read_size(2)
    dialog.mark:SetSize(mark, mark)
    dialog.mark:ClearAllPoints()
    dialog.mark:SetPoint("LEFT", dialog.head, "LEFT", pad, 0)
    dialog.title:SetFontObject(VGA.Face.read_font("title"))
    dialog.title:ClearAllPoints()
    dialog.title:SetPoint("LEFT", dialog.mark, "RIGHT", pad, 0)
    update_close(dialog.close, mark)
    dialog.close:ClearAllPoints()
    dialog.close:SetPoint("RIGHT", dialog.head, "RIGHT", -pad, 0)
    local beside = dialog.close
    for _, button in ipairs(dialog.head_buttons or {}) do
        VGA.IconButton.update(button, { size = mark })
        button:ClearAllPoints()
        button:SetPoint("RIGHT", beside, "LEFT", -VGA.Scale.read_size(-4), 0)
        beside = button
    end
    dialog.title:SetWordWrap(false)
    dialog.title:SetJustifyH("LEFT")
    dialog.title:SetPoint("RIGHT", beside, "LEFT", -VGA.Scale.read_size(-4), 0)
    if dialog.foot then update_foot(dialog, inner) end
    dialog.body:ClearAllPoints()
    dialog.body:SetPoint("TOPLEFT", dialog.head, "BOTTOMLEFT", 0, -1)
    local foot = VGA.Window.read_foot_height(dialog)
    dialog.body:SetPoint("BOTTOMRIGHT", -inner - VGA.Window.read_side_width(dialog), inner + foot)
    if dialog.side then update_side(dialog, inner, foot) end
    update_pin_look(dialog)
end

function VGA.Window.update(dialog, plan)
    if plan then return VGA.Plan.update(dialog, plan, VGA.Window.PLAN) end
    update_laid(dialog)
end
