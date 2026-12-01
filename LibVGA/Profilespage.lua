-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the settings' tab »Profile« (K0387, K0576, K0729, K1160): a name and behind it »Speichern«, active only once the name holds at least three characters, each a letter of a European script, a digit, an apostrophe, a hyphen or a space inside it (K0576), then every saved profile with »Laden«, »Überschreiben« - the present layout saved over it - and »Löschen«, the last two asking once; the active profile - the one saved or loaded last - marked by the row's active mark (K0729). The profiles themselves are VGA.Profiles' (LibVGA/Profiles.lua), which this page only calls. One task: fill the tab.

-- {K1163} {K1160} {K1134} {K0729} {K0576} {K0387}

local VGA = LibVGA
VGA.ProfilesPage = {}
local NAME_LEAST = 3
local NAME_MARKS = { [32] = true, [39] = true, [45] = true, [0x2019] = true }
local NAME_SCRIPTS = { { 0x30, 0x39 }, { 0x41, 0x5A }, { 0x61, 0x7A }, { 0xC0, 0xD6 }, { 0xD8, 0xF6 }, { 0xF8, 0x24F }, { 0x370, 0x3FF }, { 0x400, 0x4FF }, { 0x1E00, 0x1EFF } }

local function create_profile_row(page, name)
    local texts = VGA.TEXTS
    local row = VGA.Row.create(page, { label = name, active = VGA.Profiles.check_active(name) })
    VGA.Row.update(row, { part = CreateFrame("Frame", nil, row) })
    local function render_loaded() VGA.Profiles.update_loaded(name) end
    local load = VGA.Button.create(row.control, { words = texts.load, kind = "plain", on_click = render_loaded })
    local function render_overwritten() VGA.Profiles.write_saved(name) end
    local overwrite = VGA.Button.create(row.control, { ask = texts.overwrite_sure, words = texts.overwrite, kind = "plain", on_click = render_overwritten })
    local function render_deleted() VGA.Profiles.delete(name) end
    local remove = VGA.Button.create(row.control, { ask = texts.delete_sure, words = texts.delete, kind = "alarm", on_click = render_deleted })
    local gap = VGA.Scale.read_size(-2)
    for _, button in ipairs({ load, overwrite, remove }) do VGA.Button.update(button) end
    remove:SetPoint("RIGHT", row.control, "RIGHT")
    overwrite:SetPoint("RIGHT", remove, "LEFT", -gap, 0)
    load:SetPoint("RIGHT", overwrite, "LEFT", -gap, 0)
    row.control:SetSize(load:GetWidth() + overwrite:GetWidth() + remove:GetWidth() + 2 * gap, load:GetHeight())
    return row
end

local function read_code_point(character)
    local first = character:byte(1)
    if first < 0x80 then return first end
    local code = first % (first >= 0xF0 and 0x08 or first >= 0xE0 and 0x10 or 0x20)
    for index = 2, #character do code = code * 0x40 + character:byte(index) % 0x40 end
    return code
end

local function check_name_character(code)
    if NAME_MARKS[code] then return true end
    for _, range in ipairs(NAME_SCRIPTS) do
        if code >= range[1] and code <= range[2] then return true end
    end
    return false
end

local function read_name(input)
    return (input:GetText() or ""):match("^%s*(.-)%s*$")
end

local function check_name(name)
    local count = 0
    for character in name:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        if not check_name_character(read_code_point(character)) then return false end
        count = count + 1
    end
    return count >= NAME_LEAST
end

local function update_save_enabled(input)
    VGA.Button.update(input.save, { enabled = check_name(read_name(input)) })
end

local function write_input(input)
    local name = read_name(input)
    if check_name(name) then VGA.Profiles.write_saved(name) end
end

local function create_name_control(row)
    local control = CreateFrame("Frame", nil, row)
    local input = VGA.Input.create(control, { most = 32, on_enter = write_input, on_change = update_save_enabled })
    VGA.Input.update(input, { width = VGA.Slider.read_width() })
    local function render_saved() write_input(input) end
    input.save = VGA.Button.create(control, { words = VGA.TEXTS.save, kind = "gold", on_click = render_saved })
    VGA.Button.update(input.save)
    update_save_enabled(input)
    local gap = VGA.Scale.read_size(-2)
    input:SetPoint("LEFT", control, "LEFT")
    input.save:SetPoint("LEFT", input, "RIGHT", gap, 0)
    control:SetSize(input:GetWidth() + gap + input.save:GetWidth(), math.max(input:GetHeight(), input.save:GetHeight()))
    update_save_enabled(input)
    control.input = input
    return control
end

function VGA.ProfilesPage.create(page)
    local texts = VGA.TEXTS
    local named = VGA.Row.create(page, { label = texts.profile_name })
    VGA.Row.update(named, { part = create_name_control(named) })
    local heading = VGA.Row.create(page, { label = texts.saved_profiles, kind = "heading" })
    page.rows = { named, heading }
    local members = {}
    for _, name in ipairs(VGA.Profiles.read_names()) do
        local row = create_profile_row(page, name)
        page.rows[#page.rows + 1] = row
        members[#members + 1] = row
    end
    if #members == 0 then
        local none = VGA.Row.create(page, { label = texts.no_profiles, quiet = true })
        page.rows[#page.rows + 1] = none
        members[1] = none
    end
    VGA.Row.update(heading, { members = members })
end
