-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's copy field (K1244), made once from the debug console's tried field (manual/view/vga-debug.html B .d .field, K0919, K0920): words that can be read and marked but not changed - whatever is typed sets them back -, for Ctrl+C, since the game lets no addon write to the clipboard (K1185). Its face is set before its words, so the game draws them (R5.3). Where its owner asks, it wears LibVGA's input skin (VGA.InputSkin) and its words stand in from its edges by a padding of draft pixels; where asked, a click marks the whole text; Escape ends the marking, or hands it to its owner. It stands two levels above its parent, so its skin lies above the parent's ground (K0920). Its height is its words' at its width with the padding, at least the least its owner names. The debug row's detail, the debug console's »Alles markieren« and the tester's guide's steps use it (K1244). One task: show words to copy.

-- {K1244} {K1185} {K0920} {K0919}

local VGA = LibVGA
VGA.CopyField = {}
local colours = VGA.COLOURS
local KIND = "small"
local ABOVE = 2

VGA.CopyField.PLAN = {
    { "kind", "string" },
    { "skin", "boolean" },
    { "pad", "table" },
    { "whole", "boolean" },
    { "on_escape", "function" },
    { "words", "string" },
    { "width", "number" },
    { "least", "number" },
}

local function render_kept(field, by_user)
    if not by_user then return end
    field:SetText(field.plan.words or "")
    if field.plan.whole then field:HighlightText() end
end

local function render_escape(field)
    if field.plan.on_escape then return field.plan.on_escape(field) end
    field:ClearFocus()
end

local function render_whole(field)
    if field.plan.whole then field:HighlightText() end
end

function VGA.CopyField.create(parent, plan)
    local field = CreateFrame("EditBox", nil, parent)
    VGA.Plan.update_kept(field, plan, VGA.CopyField.PLAN)
    local kind = field.plan.kind or KIND
    field:SetMultiLine(true)
    field:SetAutoFocus(false)
    field:SetFrameLevel(parent:GetFrameLevel() + ABOVE)
    field:SetFontObject(VGA.Face.read_font(kind))
    field:SetTextColor(colours.ink[1], colours.ink[2], colours.ink[3], 1)
    field.measure = VGA.Text.create(field, { kind = kind, colour = colours.ink })
    field.measure:SetWordWrap(true)
    field.measure:Hide()
    if field.plan.skin then VGA.InputSkin.create(field) end
    field:SetScript("OnEscapePressed", function(self) VGA.Safely.update("copy field ended", render_escape, self) end)
    field:SetScript("OnTextChanged", function(self, by_user) VGA.Safely.update("copy field kept", render_kept, self, by_user) end)
    field:HookScript("OnEditFocusGained", function(self) VGA.Safely.update("copy field marked", render_whole, self) end)
    return field
end

local function update_laid(field)
    local kept, draft = field.plan, VGA.Scale.read_draft_size
    local pad = kept.pad or { 0, 0 }
    local down, across = draft(pad[1]), draft(pad[2])
    local font = VGA.Face.read_font(kept.kind or KIND)
    field.measure:SetFontObject(font)
    field.measure:SetWidth(math.max(kept.width - 2 * across, 1))
    field.measure:SetText(kept.words or "")
    local height = math.ceil(VGA.Text.read_height(field.measure)) + 2 * down
    field:SetFontObject(font)
    field:SetTextInsets(across, across, down, down)
    field:SetText(kept.words or "")
    field:SetSize(kept.width, math.max(height, kept.least or 0))
    if field.skin then VGA.InputSkin.update(field.skin) end
end

function VGA.CopyField.update(field, plan)
    VGA.Plan.update_kept(field, plan, VGA.CopyField.PLAN)
    if field.plan.width then update_laid(field) end
end

function VGA.CopyField.render_marked(field)
    field:SetFocus()
    field:HighlightText()
end

function VGA.CopyField.read_height(field)
    return field:GetHeight()
end
