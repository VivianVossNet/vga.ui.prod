-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's debug console, a meta-object (K0860) as the accepted draft draws it (manual/view/vga-debug.html B, K0919), grown from the debug dialog (K0917): LibVGA's dialog the size of the talk, 460 by 600 draft pixels, headed »Debug-Protokoll«, in the middle of the screen in front of everything; opened only by the red counter on the VGA badge or by a test writing into it (VGA.Debug.render), never on its own. Its areas are objects of their own: a segmented choice Alle, Fehler, Blockiert, Tests with their counts and, at the right, how many are new; beneath, scrolling, LibVGA's debug rows (VGA.Debug.create_row) for what the debug log gathered (LibVGA/Debuglog.lua), the last seen first, each opening on a click to its copyable field; its room reckoned from the dialog's own size, never asked of a frame not yet laid (K0918). The foot notes the entries and messages and carries »Leeren« and the gold »Alles markieren«, which shows every entry of the filter in one field, marked for Ctrl+C, until a filter is chosen or the field left by Escape. Opening it ends the badge's counter; closing it ends the gold strokes of the new. Test output goes here, never into the chat (K0917). One task: show the debug log.

-- {K1184} {K1169} {K1163} {K1154} {K1136} {K0919} {K0918} {K0917} {K0860}

local VGA = LibVGA
VGA.DebugWindow = {}
VGA.DebugWindow.PLAN = {
    { "message", "any" },
}
local colours = VGA.COLOURS
local WIDTH, HEIGHT = 460, 600
local SIDE, TOOLS = 12, 42
local FILTERS = { false, "error", "blocked", "test" }
local dialog, render_toggled

local function read_room()
    return VGA.Scale.read_draft_size(HEIGHT) - VGA.Window.read_frame_height(dialog) - VGA.Scale.read_draft_size(TOOLS)
end

local function read_labels()
    local texts = VGA.TEXTS
    local labels = { texts.debug_all }
    for index, name in ipairs({ texts.debug_errors, texts.debug_blocked, texts.debug_tests }) do
        labels[index + 1] = name .. " " .. #VGA.Debug.read_entries(FILTERS[index + 1])
    end
    return labels
end

local function read_all_words(entries)
    local lines = {}
    for _, entry in ipairs(entries) do lines[#lines + 1] = string.format("[%s ×%d %s] %s", entry.last, entry.count, entry.source or "", entry.detail) end
    return table.concat(lines, "\n\n")
end

local function update_all_field(width, room)
    local field = dialog.all
    field:SetShown(dialog.marking == true)
    if not dialog.marking then return end
    field.words = read_all_words(dialog.shown)
    dialog.measure:SetFontObject(VGA.Face.read_font("small"))
    dialog.measure:SetWidth(width)
    dialog.measure:SetText(field.words)
    field:SetFontObject(VGA.Face.read_font("small"))
    field:SetText(field.words)
    field:SetSize(width, math.max(room, math.ceil(VGA.Text.read_height(dialog.measure))))
    VGA.Scroll.update(dialog.scroll, { width = width, room = room, length = field:GetHeight() })
    field:SetFocus()
    field:HighlightText()
end

local function render_row_toggled(row)
    VGA.Safely.update("debug opened", render_toggled, row)
end

local function update_rows(width, room)
    local laid, length = {}, 0
    for index, entry in ipairs(dialog.marking and {} or dialog.shown) do
        local row = dialog.rows[index] or VGA.DebugRow.create(dialog.scroll.content, { on_click = render_row_toggled })
        dialog.rows[index] = row
        row.open = dialog.opened[entry] == true
        VGA.DebugRow.update(row, { entry = entry, width = width })
        local high, deep = VGA.DebugRow.read_size(row)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", dialog.scroll.content, "TOPLEFT", 0, -length)
        row.detail:ClearAllPoints()
        row.detail:SetPoint("TOPLEFT", row, "BOTTOMLEFT")
        row:Show()
        length = length + high + deep
        laid[#laid + 1] = row
    end
    for index = #laid + 1, #dialog.rows do
        dialog.rows[index]:Hide()
        dialog.rows[index].detail:Hide()
    end
    if not dialog.marking then VGA.Scroll.update(dialog.scroll, { width = width, room = room, length = length }) end
end

local function update_tools(width)
    local side = VGA.Scale.read_draft_size(SIDE)
    VGA.Choice.update(dialog.choice, { labels = read_labels(), chosen = dialog.choice.chosen or 1 })
    VGA.Choice.update(dialog.choice)
    dialog.choice:ClearAllPoints()
    dialog.choice:SetPoint("LEFT", dialog.body, "TOPLEFT", side, -VGA.Scale.read_draft_size(TOOLS) / 2)
    local new = VGA.Debug.read_new()
    dialog.new_note:SetText(string.format(VGA.TEXTS.debug_new, new))
    dialog.new_note:SetShown(new > 0)
    dialog.new_note:ClearAllPoints()
    dialog.new_note:SetPoint("RIGHT", dialog.body, "TOPRIGHT", -side, -VGA.Scale.read_draft_size(TOOLS) / 2)
    dialog.tools_line:ClearAllPoints()
    dialog.tools_line:SetPoint("TOPLEFT", dialog.body, "TOPLEFT", 0, -VGA.Scale.read_draft_size(TOOLS))
    dialog.tools_line:SetWidth(width)
end

local function update_note()
    local messages = 0
    for _, entry in ipairs(VGA.Debug.read_entries()) do messages = messages + entry.count end
    VGA.Window.update(dialog, { note = string.format(VGA.TEXTS.debug_note, #VGA.Debug.read_entries(), messages) })
end

local function update_console()
    if not (dialog and dialog:IsShown()) then return end
    local width, room = VGA.Scale.read_draft_size(WIDTH) - 2 * VGA.Scale.read_size(-4), read_room()
    dialog:SetSize(VGA.Scale.read_draft_size(WIDTH), VGA.Scale.read_draft_size(HEIGHT))
    VGA.Window.update(dialog)
    dialog.shown = VGA.Debug.read_entries(FILTERS[dialog.choice.chosen or 1] or nil)
    update_tools(width)
    dialog.scroll:ClearAllPoints()
    dialog.scroll:SetPoint("TOPLEFT", dialog.body, "TOPLEFT", 0, -VGA.Scale.read_draft_size(TOOLS) - 1)
    update_rows(width, room)
    update_all_field(width, room)
    update_note()
end

function render_toggled(row)
    dialog.opened[row.entry] = not dialog.opened[row.entry]
    update_console()
end

local function render_filtered(index)
    dialog.choice.chosen, dialog.marking = index, false
    update_console()
end

local function render_marked()
    dialog.marking = true
    update_console()
end

local function render_emptied()
    dialog.marking, dialog.opened = false, {}
    VGA.Debug.write_cleared()
end

local function update_all_left(field, by_user)
    if by_user then field:SetText(field.words or "") end
end

local function render_all_ended()
    dialog.marking = false
    update_console()
end

local function create_all_field(parent)
    local field = CreateFrame("EditBox", nil, parent)
    field:SetMultiLine(true)
    field:SetAutoFocus(false)
    field:SetTextColor(colours.ink[1], colours.ink[2], colours.ink[3], 1)
    field:SetPoint("TOPLEFT", parent, "TOPLEFT")
    field:SetScript("OnEscapePressed", function() VGA.Safely.update("debug all ended", render_all_ended) end)
    field:SetScript("OnTextChanged", function(self, by_user) VGA.Safely.update("debug all kept", update_all_left, self, by_user) end)
    field:Hide()
    return field
end

local function create_console()
    local texts = VGA.TEXTS
    dialog = VGA.Window.create({ name = "VGADebug", title = texts.debug_title, buttons = { { words = texts.debug_clear, kind = "plain", on_click = render_emptied }, { words = texts.debug_mark, kind = "gold", on_click = render_marked } } })
    dialog.rows, dialog.opened, dialog.shown = {}, {}, {}
    local function render_filter_chosen(_, index) VGA.Safely.update("debug filter", render_filtered, index) end
    dialog.choice = VGA.Choice.create(dialog.body, { labels = { texts.debug_all }, chosen = 1, on_choose = render_filter_chosen, natural = true })
    dialog.new_note = VGA.Text.create(dialog.body, { kind = "small", colour = colours.quiet })
    dialog.tools_line = VGA.Hairline.create(dialog.body)
    dialog.scroll = VGA.Scroll.create(dialog.body)
    dialog.all = create_all_field(dialog.scroll.content)
    dialog.measure = VGA.Text.create(dialog.body, { kind = "small", colour = colours.ink })
    dialog.measure:SetWordWrap(true)
    dialog.measure:Hide()
    dialog:HookScript("OnHide", function() VGA.Safely.update("debug seen", VGA.Debug.update_seen) end)
    dialog:Hide()
    VGA.DebugListener.create(update_console)
end

local function render_opened()
    if not dialog then create_console() end
    if not dialog:IsShown() then
        dialog:ClearAllPoints()
        dialog:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    dialog:Show()
    dialog:Raise()
    VGA.Debug.update_opened()
    update_console()
end

function VGA.DebugWindow.render(plan)
    local message = plan and plan.message
    if (issecretvalue and issecretvalue(message)) or message ~= nil then VGA.Debug.write("test", VGA.TEXTS.debug_test, message) end
    if VGA.Maintainer.check_on() then render_opened() end
end

function VGA.DebugWindow.read_window()
    return dialog
end
