-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: Each character's own layout and the account's named profiles: a character keeps its settings - places, sizes, grounds, every choice - for itself; a layout is saved under a name for the whole account and loaded by any character; a new character starts with the profile saved or loaded last, the first one after this change with the layout the account had before, and on a fresh installation with the delivered layout; the settings' tab »Profile« - a name and behind it »Speichern«, active only once the name holds at least three characters, each a letter of a European script, a digit, an apostrophe, a hyphen or a space inside it (K0576), then every saved profile with »Laden«, »Überschreiben« - the present layout saved over it - and »Löschen«, the last two asking once; the active profile - the one saved or loaded last - marked by an orange chevron before its name, pointing at it (K0729). The mark that a character's chat font was set to its 12 pixels stays with the character and is never saved in a profile, as the game keeps the chat's font per character, so a new character starting from a profile gets its 12 pixels too (K0730); the same holds for the mark that its chat window was given vga.ui's size once (K0731). Since K1160 this file holds the profiles alone - VGA.Profiles.write_saved(name), update_loaded(name), delete(name), read_names(), check_active(name), update_storage() -; the tab is VGA.ProfilesPage (LibVGA/Profilespage.lua).

-- {K1198} {K1195} {K1160} {K1158} {K1154} {K1140} {K1134} {K1129} {K0794} {K0778} {K0777} {K0387} {K0449} {K0576} {K0729} {K0730} {K0731}

local VGA = LibVGA
local PICTURE = "Interface\\Icons\\INV_Misc_Note_02"
VGA.Profiles = {}
local NOT_IN_PROFILE = { faults = true, measures = true, friendly = true, reach = true, quest_pins = true, history = true, bag_fresh = true, bag_held = true, key_fresh = true, chat_font_set = true, chat_sized = true, plates_simple = true }

local fresh = false

local function read_copy(source)
    if type(source) ~= "table" then return source end
    local copy = {}
    for key, value in pairs(source) do copy[key] = read_copy(value) end
    return copy
end

local function check_kept(key)
    return NOT_IN_PROFILE[key] == true or VGA.Settings.check_state(key)
end

local function read_layout(source)
    local layout = {}
    for key, value in pairs(source or {}) do
        if not check_kept(key) then layout[key] = read_copy(value) end
    end
    return layout
end

function VGA.Profiles.update_storage()
    if not VGA.Account.check_store("profiles") then VGA.Account.write("profiles", {}) end
    if not VGA.Account.read("legacy") and VGA.Settings.read_whole() then VGA.Account.write("legacy", read_layout(VGA.Settings.read_whole())) end
    if not LibVGACharacter then
        local start = VGA.Account.read_store("profiles")[VGA.Account.read("last_profile") or ""] or VGA.Account.read("legacy") or VGA.Settings.read_defaults()
        LibVGACharacter, fresh = read_layout(start), true
    end
    VGA.Settings.write_whole(LibVGACharacter)
end

function VGA.Profiles.delete_fresh_states()
    if not fresh then return end
    fresh = false
    for key in pairs(VGA.Settings.read_whole()) do
        if VGA.Settings.check_state(key) then VGA.Settings.delete_store(key) end
    end
end

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN" })
events:SetScript("OnEvent", VGA.Profiles.delete_fresh_states)

function VGA.Profiles.write_saved(name)
    VGA.Account.write_store("profiles", name, read_layout(VGA.Settings.read_whole()))
    VGA.Account.write("last_profile", name)
    VGA.SettingsWindow.render_anew()
    VGA.Toast.render({ head = VGA.TEXTS.settings, line = string.format(VGA.TEXTS.profile_saved, name), picture = PICTURE, done = true })
end

function VGA.Profiles.update_loaded(name)
    if InCombatLockdown() or not VGA.Account.read_store("profiles")[name] then return end
    local saved = VGA.Settings.read_whole()
    for key in pairs(saved) do
        if not check_kept(key) then saved[key] = nil end
    end
    for key, value in pairs(read_layout(VGA.Account.read_store("profiles")[name])) do saved[key] = value end
    VGA.Account.write("last_profile", name)
    VGA.Settings.update_defaults()
    VGA.Place.update_all()
    VGA.Module.update_all()
    VGA.SettingsWindow.render_anew()
    VGA.Toast.render({ head = VGA.TEXTS.settings, line = string.format(VGA.TEXTS.profile_loaded, name), picture = PICTURE, done = true })
end

function VGA.Profiles.delete(name)
    VGA.Account.write_store("profiles", name, nil)
    if VGA.Account.read("last_profile") == name then VGA.Account.write("last_profile", nil) end
    VGA.SettingsWindow.render_anew()
end

function VGA.Profiles.read_names()
    local names = {}
    for name in pairs(VGA.Account.read_store("profiles")) do names[#names + 1] = name end
    table.sort(names)
    return names
end

function VGA.Profiles.check_active(name)
    return VGA.Account.read("last_profile") == name
end
