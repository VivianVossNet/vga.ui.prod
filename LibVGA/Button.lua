-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's buttons as the accepted draft draws them (manual/view/vga-settings.html, .button): gold for the one action a page offers - »Anordnen …« -, large and in VGA's orange, the mark's, for »Fertig«, which ends arranging, plain metal for the way elsewhere - »Alle Einstellungen …« -, and a quiet red word for what cannot be taken back - »Alles zurücksetzen …«, which asks once before it acts -, and a bare word in the label's ink for a small way at a list's foot - »Zeigen« under the sell list's hidden items (kind »word«, K1221); the same bare word in the parchment's dark ink where it lies on the quest's parchment - »Ganzen Text lesen« (kind »ink«, K1409), as wide as its word and flush left, so it stands where the parchment's lines begin (K1410); the same bare word in gold, flush left, for a name to click on a dark card - the Questlog's quests before and after (kind »link«, K1429). Every button answers a press: while held its face turns darker, its light at the bottom, and its word sinks a pixel (K0638). A button whose action cannot be done now is shown off - the metal face at half strength, its word in the quiet ink, taking no click (VGA.Button.update with enabled, K0683). A button whose word changes in place keeps the width of its wider word (plan.room), so it never moves or grows - Kaufen turning into Bestätigen (manual/view/vga-auction-open-buy.html E, K1225).

-- {K1429} {K1410} {K1409} {K1225} {K1197} {K1128} {K1125} {K0383} {K0638} {K0683}

local VGA = LibVGA
VGA.Button = {}
local colours = VGA.COLOURS
local ALARM = { 0.898, 0.545, 0.471 }
local ASK_SECONDS = 4
local ORANGE_TOP = { 0.969, 0.518, 0.373 }
local ORANGE_BOTTOM = { 0.851, 0.314, 0.184 }
local ORANGE_INK = { 0.102, 0.039, 0.024 }
local BARE = { alarm = true, word = true, ink = true, link = true }
local FLUSH = { ink = true, link = true }

local function read_look(button, pressed)
    if button.off then return colours.face_top, colours.face_bottom, 0.5, colours.quiet end
    if button.kind == "orange" then return pressed and ORANGE_BOTTOM or ORANGE_TOP, pressed and ORANGE_TOP or ORANGE_BOTTOM, 1, ORANGE_INK end
    if button.kind == "gold" then return pressed and colours.gold or colours.gold_high, pressed and colours.gold_low or colours.gold, 1, colours.dark_ink end
    local bare = BARE[button.kind] == true
    local ink = button.kind == "alarm" and ALARM or button.kind == "word" and colours.label or button.kind == "ink" and colours.parchment_ink or button.kind == "link" and colours.gold or colours.ink
    return pressed and colours.face_bottom or colours.face_top, pressed and colours.face_top or colours.face_bottom, bare and 0 or 1, ink
end

local function update_sized(button, pressed)
    local pad, large = VGA.Scale.read_size(-2), button.kind == "orange"
    local font = VGA.Face.read_font(large and "title" or (button.kind == "gold" and "caption" or "small"))
    button.text:SetFontObject(font)
    local words = math.max(button.text:GetStringWidth(), button.room and VGA.Text.read_sample_width(font, button.room) or 0)
    local flush = FLUSH[button.kind] == true
    button:SetSize(math.ceil(words) + (flush and 0 or (large and 4 or 2) * pad + (BARE[button.kind] and 0 or pad)), VGA.Scale.read_size(large and 4 or 2))
    button.text:ClearAllPoints()
    button.text:SetPoint(flush and "LEFT" or "CENTER", button, flush and "LEFT" or "CENTER", 0, pressed and -1 or 0)
end

local function update_faced(button, pressed)
    local radius = VGA.Scale.read_size(-6)
    local top, bottom, alpha, ink = read_look(button, pressed)
    VGA.Surface.update(button.edge, { inset = -1, radius = radius + 1, top = colours.black, bottom = colours.black, alpha = BARE[button.kind] and 0 or 1 })
    VGA.Surface.update(button.face, { inset = 0, radius = radius, top = top, bottom = bottom, alpha = alpha })
    button.text:SetTextColor(unpack(ink))
end

local function update_laid(button)
    local pressed = button.pressed and not button.off
    update_sized(button, pressed)
    update_faced(button, pressed)
end

local function update_pressed(button)
    button.pressed = true
    update_laid(button)
end

local function update_released(button)
    button.pressed = nil
    update_laid(button)
end

local function update_words(button, words)
    button.words = words
    if not button.asking then button.text:SetText(words) end
end

local function update_ask(button, ask)
    button.ask = ask or nil
end

local function update_room(button, room)
    button.room = room or nil
end

local function update_enabled(button, on)
    button.off = not on
    button:SetEnabled(on)
end

VGA.Button.PLAN = {
    { "kind", "string" },
    { "template", "string" },
    { "on_click", "function" },
    { "words", "string", update_words },
    { "ask", "string|false", update_ask },
    { "enabled", "boolean", update_enabled },
    { "room", "string|false", update_room },
}

local function update_asked(button, asked)
    if button.asked ~= asked then return end
    button.asking = false
    button.text:SetText(button.words)
    update_laid(button)
end

local function render_asking(button)
    local asked = (button.asked or 0) + 1
    button.asking, button.asked = true, asked
    button.text:SetText(button.ask)
    update_laid(button)
    C_Timer.After(ASK_SECONDS, function() update_asked(button, asked) end)
end

local function render_clicked(button)
    if button.ask and not button.asking then return render_asking(button) end
    button.asking, button.asked = false, (button.asked or 0) + 1
    button.text:SetText(button.words)
    if button.on_click then button.on_click(button) end
end

function VGA.Button.create(parent, plan)
    local button = CreateFrame("Button", nil, parent, plan.template)
    button.kind, button.on_click = plan.kind, plan.on_click
    button.edge = VGA.Surface.create(button, { layer = "BACKGROUND", level = 0 })
    button.face = VGA.Surface.create(button, { layer = "BACKGROUND", level = 1 })
    button.text = VGA.Text.create(button, { kind = "caption" })
    button.text:SetPoint("CENTER")
    button:SetScript("OnMouseDown", update_pressed)
    button:SetScript("OnMouseUp", update_released)
    button:SetScript("OnHide", update_released)
    if not plan.template then button:SetScript("OnClick", render_clicked) end
    VGA.Plan.update(button, plan, VGA.Button.PLAN)
    return button
end

function VGA.Button.update(button, plan)
    VGA.Plan.update(button, plan, VGA.Button.PLAN)
    update_laid(button)
end
