-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's one input, as the accepted catalogue draws it (manual/view/vga-catalogue.html, K0775) after the auctions' search bar and field (manual/view/vga-auctions.html .sbar, .input; K0740): a dark ground rounded 7 draft pixels inside a fine line of the same width at rest and while typed into, gold then (rule 29), 22 draft pixels high like every box of a row (K0774); its text in the body face, set in from the edges; the game's own cursor and no caret drawn by LibVGA - the gold one of K0739 is gone on the owner's word, since the game's cannot be hidden and two stood side by side (K1126); a quiet hint while empty, a picture at its left where one is named, a clear button at its right where one is asked for, once there is text; at most so many letters, digits only where asked, centred where asked; Escape ends the typing, Enter hands the text to its owner and ends it, and the owner hears when the typing ends. The owner is told of a change only when the player typed or cleared the field, once; words set by a plan change the field silently (K1128). The owner fills it - hint, picture, what a change or Enter does - and lays it by VGA.Input.update with its width; a field of so many letters takes, where its owner asks, the width its widest entry needs - as many eights as it holds letters, in the body face, its insets and the cursor's room beside them - from VGA.Input.read_width, never a constant (K0911). An input stands three levels above its parent, so its skin, one level beneath the input, lies above a group or ground its parent carries as a child - in the auction house the search area's group had covered the skin's corners and edge, leaving its fill as a cross (K1027). An input the game makes itself, the chat's, wears the same skin (VGA.InputSkin.create). It is a stop in LibVGA's tab order, named when it is made (K1382).

-- {K1382} {K1128} {K1125} {K1126} {K1027} {K0911} {K0777} {K0740} {K0739} {K0774} {K0775}

local VGA = LibVGA
VGA.Input = {}
local colours = VGA.COLOURS
local HEIGHT = 22
local PAD = 10
local PICTURE = 14
local GAP = 6
local CURSOR_ROOM = 2
local ABOVE = 3

local function update_shown(input)
    local empty = (input:GetText() or "") == ""
    input.hint:SetShown(empty)
    input.clear:SetShown(input.plan.clear and not empty or false)
end

local function render_changed(input, by_user)
    update_shown(input)
    if by_user and input.plan.on_change then input.plan.on_change(input) end
end

local function render_leave(input)
    if input.plan.on_leave then input.plan.on_leave(input) end
end

local function render_enter(input)
    if input.plan.on_enter then input.plan.on_enter(input) end
    input:ClearFocus()
end

local function render_clear(button)
    local input = button:GetParent()
    input:SetText("")
    render_changed(input, true)
    input:ClearFocus()
end

local function create_clear(input)
    local clear = CreateFrame("Button", nil, input)
    clear.picture = clear:CreateTexture(nil, "ARTWORK")
    clear.picture:SetAllPoints()
    clear.picture:SetTexture(VGA.MEDIA .. "Clear")
    clear.picture:SetVertexColor(colours.quiet[1], colours.quiet[2], colours.quiet[3], 1)
    clear:SetScript("OnClick", render_clear)
    return clear
end

local function create_box(parent, plan)
    local input = CreateFrame("EditBox", nil, parent)
    input:SetFrameLevel(parent:GetFrameLevel() + ABOVE)
    input:SetAutoFocus(false)
    input:SetMaxLetters(plan.most or 0)
    input:SetNumeric(plan.numeric or false)
    input:SetJustifyH(plan.centred and "CENTER" or "LEFT")
    return input
end

local function update_words(input, words)
    input:SetText(words)
end

VGA.Input.PLAN = {
    { "words", "string", update_words },
    { "hint", "string" },
    { "picture", "string" },
    { "clear", "boolean" },
    { "most", "number" },
    { "numeric", "boolean" },
    { "centred", "boolean" },
    { "on_change", "function" },
    { "on_enter", "function" },
    { "on_leave", "function" },
    { "room", "number" },
    { "width", "number" },
}

function VGA.Input.create(parent, plan)
    local input = create_box(parent, plan)
    VGA.Plan.update_kept(input, plan, VGA.Input.PLAN)
    VGA.InputSkin.create(input)
    input.picture = input:CreateTexture(nil, "ARTWORK")
    input.picture:SetVertexColor(colours.quiet[1], colours.quiet[2], colours.quiet[3], 1)
    input.hint = VGA.Text.create(input, { kind = "small", colour = colours.quiet })
    input.hint:SetWordWrap(false)
    input.hint:SetJustifyH("LEFT")
    input.clear = create_clear(input)
    input:SetScript("OnEscapePressed", input.ClearFocus)
    input:SetScript("OnEnterPressed", render_enter)
    input:HookScript("OnEditFocusLost", render_leave)
    input:SetScript("OnTextChanged", function(self, by_user) VGA.Safely.update("input changed", render_changed, self, by_user) end)
    VGA.TabOrder.update(input, { stops = { input } })
    return input
end

local function read_insets(input, pad, picture, gap)
    local plan = input.plan
    local left = pad + (plan.picture and picture + gap or 0)
    local right = pad + (plan.clear and picture + gap or 0) + (plan.room or 0)
    return left, right
end

local function update_parts(input, pad, picture, left, right)
    local plan = input.plan
    input.picture:SetShown(plan.picture ~= nil)
    input.picture:SetTexture(plan.picture and VGA.MEDIA .. plan.picture or nil)
    input.picture:SetSize(picture, picture)
    input.picture:ClearAllPoints()
    input.picture:SetPoint("LEFT", input, "LEFT", pad, 0)
    input.clear:SetSize(picture, picture)
    input.clear:ClearAllPoints()
    input.clear:SetPoint("RIGHT", input, "RIGHT", -(pad + (plan.room or 0)), 0)
    input.hint:SetFontObject(VGA.Face.read_font("small"))
    input.hint:SetText(plan.hint or "")
    input.hint:SetWidth(math.max(0, input:GetWidth() - left - right))
    input.hint:ClearAllPoints()
    input.hint:SetPoint("LEFT", input, "LEFT", left, 0)
end

local function update_laid(input)
    local draft = VGA.Scale.read_draft_size
    local pad, picture = draft(PAD), draft(PICTURE)
    input:SetFontObject(VGA.Face.read_font("body"))
    input:SetSize(input.plan.width, draft(HEIGHT))
    local left, right = read_insets(input, pad, picture, draft(GAP))
    input:SetTextInsets(left, right, 0, 0)
    update_parts(input, pad, picture, left, right)
    VGA.InputSkin.update(input.skin)
    update_shown(input)
end

function VGA.Input.update(input, plan)
    VGA.Plan.update_kept(input, plan, VGA.Input.PLAN)
    VGA.Plan.update(input, plan, VGA.Input.PLAN)
    if input.plan.width then update_laid(input) end
end

function VGA.Input.read_width(input)
    local draft = VGA.Scale.read_draft_size
    local left, right = read_insets(input, draft(PAD), draft(PICTURE), draft(GAP))
    local sample = string.rep("8", input.plan.most or 1)
    return math.ceil(VGA.Text.read_sample_width(VGA.Face.read_font("body"), sample)) + left + right + draft(CURSOR_ROOM)
end
