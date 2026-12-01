-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's event registration (K1154; before in LibVGA.lua): VGA.Events.update registers a list of events on a frame, each guarded, an event this game version does not know passed over.

-- {K1154}

local VGA = LibVGA
VGA.Events = {}

local function write_unknown_event(frame, event)
    frame:RegisterEvent(event)
end

local function check_event_known(event)
    local check = C_EventUtils and C_EventUtils.IsEventValid
    return check == nil or check(event)
end

function VGA.Events.update(frame, events)
    for _, event in ipairs(events) do
        if check_event_known(event) then VGA.Safely.update("unknown event " .. event, write_unknown_event, frame, event) end
    end
end
