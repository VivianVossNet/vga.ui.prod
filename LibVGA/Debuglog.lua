-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's debug log, what the debug console shows (K0919): it gathers, always, the Lua errors of every addon and of the game - by an error handler of its own laid before the one it found, which is still called, so Tinkerbox's and the game's own go on -, the actions the game blocked or forbade - each with the path of calls that led to it, so a blocked action the game names only UNKNOWN() can be traced (T0064) -, the faults LibVGA catches itself (VGA.Safely.update) and the messages of tests (VGA.Debug.render); entries alike in kind, source and text - memory addresses reckoned out - are one entry with a counter, its first and last time and its detail; each knows its source - the first addon in its path or its stack that is neither the game's own nor this log's handler, so an error the game raises for an addon's code names that addon; the game where there is none; LibVGA; a test (K0970). It tells its listeners whenever an entry is written, and counts the errors and blocked actions not yet seen - messages never - until the console is opened, and keeps every entry new until it is closed again. One task: gather what the console shows. Errors and blocked actions are kept across sessions for the account (VGA.Account, debug_log): written at logout, the newest two hundred of the last seven days, each with its count and its first and last time as dates, and read back at login with what was still unseen, so the badge counts it again; a time of an earlier day reads its date; tests stay with their session; »Leeren« clears the kept ones too (K0988). The session's test messages are written at logout too, for reading from the disk alone (VGA.Account, debug_tests): each reload or logout replaces them with the session just ended, and none is ever read back into the log, so a measurement is run, the interface reloaded, and its output read from the saved variables without anything copied by hand (K1344). A value that comes secret - a message, a source, a detail, an error's text, a blocked action's name - is never read: asked issecretvalue first, it is written as »geheimer Wert« in the player's language (K1169); on 28 November 2026 a probe's secret text had made the log itself fault 84 times.

-- {K1344} {K1195} {K1169} {K1160} {K1154} {K1125} {K0988} {K0970} {K0919}

local VGA = LibVGA
VGA.Debug = {}
local entries, keyed = {}, {}
local unseen, order = 0, 0
local KEPT_DAYS = 7
local KEPT_MOST = 200
local DAY = 86400
local KEPT_KINDS = { error = true, blocked = true }
local GAME = "Blizzard_"
local OWN_ADDON, OWN_FILE = "LibVGA", "Debuglog.lua"

local function read_plain(value)
    if issecretvalue and issecretvalue(value) then return VGA.TEXTS.debug_secret end
    return value
end

local function read_source(text)
    local addon = tostring(text):match("AddOns[/\\]([^/\\]+)[/\\]")
    if not addon then return nil end
    if addon:sub(1, #GAME) == GAME then return VGA.TEXTS.debug_game end
    return addon
end

local function read_key(kind, source, text)
    local plain = tostring(text):gsub("0x%x+", ""):gsub("table: %x+", "table"):gsub("function: %x+", "function")
    return kind .. "|" .. tostring(source) .. "|" .. plain
end

local function read_clock(at)
    if date("%Y%m%d", at) == date("%Y%m%d") then return date("%H:%M:%S", at) end
    return date("%d.%m. %H:%M", at)
end

local function update_entry_clock(entry)
    entry.first, entry.last = read_clock(entry.first_at), read_clock(entry.at)
end

local function write_entry(entry)
    local key = read_key(entry.kind, entry.source, entry.text)
    if keyed[key] then return keyed[key] end
    order = order + 1
    entry.order, entry.count = order, entry.count or 0
    keyed[key] = entry
    entries[#entries + 1] = entry
    return entry
end

function VGA.Debug.write(kind, source, text, detail)
    source, text, detail = read_plain(source), read_plain(text), read_plain(detail)
    local now = time()
    local entry = write_entry({ kind = kind, source = source, text = tostring(text), detail = detail or tostring(text), first_at = now })
    order = order + 1
    entry.count, entry.at, entry.order, entry.new = entry.count + 1, now, order, true
    update_entry_clock(entry)
    if kind ~= "test" then unseen = unseen + 1 end
    VGA.DebugListener.update_all()
    return entry
end

local function check_later(one, other)
    if one.at ~= other.at then return one.at > other.at end
    return one.order > other.order
end

local function read_session_tests()
    local tests = {}
    for _, entry in ipairs(entries) do
        if entry.kind == "test" then tests[#tests + 1] = { text = entry.text, count = entry.count, at = entry.at } end
    end
    return #tests > 0 and tests or nil
end

function VGA.Debug.write_kept()
    local kept, since = {}, time() - KEPT_DAYS * DAY
    for _, entry in ipairs(entries) do
        if KEPT_KINDS[entry.kind] and entry.at >= since then kept[#kept + 1] = entry end
    end
    table.sort(kept, check_later)
    for index = #kept, KEPT_MOST + 1, -1 do kept[index] = nil end
    local saved = {}
    for index, entry in ipairs(kept) do saved[index] = { kind = entry.kind, source = entry.source, text = entry.text, detail = entry.detail, count = entry.count, first_at = entry.first_at, at = entry.at, new = entry.new } end
    VGA.Account.write("debug_log", { entries = saved, unseen = unseen })
    VGA.Account.write("debug_tests", read_session_tests())
end

function VGA.Debug.update_restored()
    local saved = VGA.Account.read("debug_log")
    if not saved then return end
    local since = time() - KEPT_DAYS * DAY
    for _, kept in ipairs(saved.entries or {}) do
        if KEPT_KINDS[kept.kind] and (kept.at or 0) >= since then
            local entry = write_entry({ kind = kept.kind, source = kept.source, text = kept.text, detail = kept.detail, first_at = kept.first_at or kept.at, at = kept.at, new = kept.new })
            if entry.order then entry.count = entry.count + (kept.count or 1) end
            entry.at = math.max(entry.at or 0, kept.at)
            update_entry_clock(entry)
        end
    end
    unseen = unseen + (saved.unseen or 0)
    VGA.DebugListener.update_all()
end

function VGA.Debug.read_entries(kind)
    local found = {}
    for _, entry in ipairs(entries) do
        if not kind or entry.kind == kind then found[#found + 1] = entry end
    end
    table.sort(found, check_later)
    return found
end

function VGA.Debug.read_unseen()
    return unseen
end

function VGA.Debug.read_new()
    local new = 0
    for _, entry in ipairs(entries) do
        if entry.new then new = new + 1 end
    end
    return new
end

function VGA.Debug.update_opened()
    unseen = 0
    VGA.DebugListener.update_all()
end

function VGA.Debug.update_seen()
    for _, entry in ipairs(entries) do entry.new = false end
    VGA.DebugListener.update_all()
end

function VGA.Debug.write_cleared()
    entries, keyed, unseen = {}, {}, 0
    VGA.Account.write("debug_log", nil)
    VGA.Account.write("debug_tests", nil)
    VGA.DebugListener.update_all()
end

local function read_stack_source(stack)
    for addon, file in tostring(stack):gmatch("AddOns[/\\]([^/\\]+)[/\\]([^%]:]+)") do
        local own = addon == OWN_ADDON and file == OWN_FILE
        if not own and addon:sub(1, #GAME) ~= GAME then return addon end
    end
    return nil
end

local function write_error(message)
    local text = tostring(read_plain(message))
    local stack = debugstack and debugstack(3) or ""
    local source = read_stack_source(text) or read_stack_source(stack) or read_source(text) or VGA.TEXTS.debug_game
    VGA.Debug.write("error", source, text, text .. "\n" .. stack)
end

local function create_handler()
    local before = geterrorhandler and geterrorhandler()
    if not (seterrorhandler and before) then return end
    seterrorhandler(function(message, ...)
        pcall(write_error, message)
        return before(message, ...)
    end)
end

local function write_blocked(addon, action)
    local text = tostring(read_plain(action)) .. " · " .. VGA.TEXTS.debug_blocked_one
    local stack = debugstack and debugstack(2) or ""
    VGA.Debug.write("blocked", addon or read_stack_source(stack) or VGA.TEXTS.debug_game, text, text .. "\n" .. stack)
end

create_handler()
local events = CreateFrame("Frame")
local HEARD = { PLAYER_LOGIN = VGA.Debug.update_restored, PLAYER_LOGOUT = VGA.Debug.write_kept }
VGA.Events.update(events, { "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "PLAYER_LOGIN", "PLAYER_LOGOUT" })
events:SetScript("OnEvent", function(_, event, addon, action)
    if HEARD[event] then return VGA.Safely.update("debug " .. event, HEARD[event]) end
    pcall(write_blocked, addon, action)
end)
