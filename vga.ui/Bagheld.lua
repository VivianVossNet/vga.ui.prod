-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: since when each item has been carried in the bags (K0943): at login and after every change of the bags, every item link held is given the time it was first seen, kept in the store bag_held, and a link no longer held is let go; what the bags held when this began counts as the oldest, its time 0. addon.read_held_since(link) gives it - the merchant's sell page lists the newest first by it.

-- {K1159} {K0943}

local _, addon = ...
local VGA = LibVGA

local function write_held()
    local fresh, now, present = not VGA.Settings.check_store("bag_held"), time(), {}
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local found = C_Container.GetContainerItemInfo(bag, slot)
            local link = found and found.hyperlink
            if link then
                present[link] = true
                if not VGA.Settings.read_store("bag_held")[link] then VGA.Settings.write_store("bag_held", link, fresh and 0 or now) end
            end
        end
    end
    for link in pairs(VGA.Settings.read_store("bag_held")) do
        if not present[link] then VGA.Settings.write_store("bag_held", link, nil) end
    end
end

function addon.read_held_since(link)
    return link and VGA.Settings.read_store("bag_held")[link] or 0
end

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN", "BAG_UPDATE_DELAYED" })
events:SetScript("OnEvent", function() VGA.Safely.update("bag held", write_held) end)
