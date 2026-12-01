-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's guard (K1154; before in LibVGA.lua): VGA.Safely.update runs a piece of work under a name and, where it faults, keeps the fault with its place in the settings' fault record and tells the debug log, so one module's fault never stops another's work.

-- {K1158} {K1154}

local VGA = LibVGA
VGA.Safely = {}

function VGA.Safely.update(name, work, ...)
    local ok, message = xpcall(work, function(fault) return tostring(fault) .. " | " .. (debugstack(2, 4, 0) or "") end, ...)
    if not ok and VGA.Settings.read_whole() then
        local held = VGA.Settings.read_store("faults")[name] or { count = 0 }
        held.count = held.count + 1
        held.message = message:sub(1, 600)
        if VGA.Debug.write then VGA.Debug.write("error", message:match("AddOns[/\\]([^/\\]+)") or "LibVGA", name .. ": " .. message:match("^[^|]*"), message) end
        held.last = time()
        VGA.Settings.write_store("faults", name, held)
    end
    return ok
end
