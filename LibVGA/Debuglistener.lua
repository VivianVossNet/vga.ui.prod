-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the debug log's listeners (K0919, K1160): a function entered by VGA.DebugListener.create(listener) is called whenever the log (LibVGA/Debuglog.lua) changes - the console to draw itself anew, the minimap's counter to count -; the log tells them by VGA.DebugListener.update_all, once at a time, so a fault inside a listener is written and does not make the log tell them again without end (K1125). One task: keep and call the log's listeners.

-- {K1160} {K1125} {K0919}

local VGA = LibVGA
VGA.DebugListener = {}
local listeners = {}
local telling = false

function VGA.DebugListener.create(listener)
    listeners[#listeners + 1] = listener
end

function VGA.DebugListener.update_all()
    if telling then return end
    telling = true
    for _, listener in ipairs(listeners) do VGA.Safely.update("debug listener", listener) end
    telling = false
end
