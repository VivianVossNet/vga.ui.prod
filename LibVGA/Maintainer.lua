-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's reading of the maintainer's mode (K1182, K1184): whether this installation was unlocked with a maintainer's key. The key is entered in the Tinkerbox app and checked against our service; the app tells the game by the word TinkerboxMaintainer in the Tinkerbox addon's Changes.lua, read at every load: the hour the mode ends, a day after the service last confirmed it (K1188). The app renews it by itself; where it cannot, the mode ends on its own, without anyone's doing. With the mode the debug badge and the debug log show and the data care opens - a quest's info window -; without it none of them, though faults and messages are gathered on for Tinkerbox's reports. The word lies open on the player's disk, so this separates users from maintainers and guards nothing: the guard is the service, which takes a maintainer's notes only from an installation it unlocked. One task: tell whether the mode is on.

-- {K1188} {K1184} {K1182}

local VGA = LibVGA
VGA.Maintainer = {}

function VGA.Maintainer.check_on()
    local until_hour = _G["TinkerboxMaintainer"]
    return type(until_hour) == "number" and until_hour > time()
end
