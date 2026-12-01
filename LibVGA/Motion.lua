-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's motion (K1121): the one curve a moving value follows - quick at first, settling at its end (cubic ease out) -, read for a share of the way from 0 to 1; the bar's filling and the counter's counting follow it.

-- {K1121}

local VGA = LibVGA
VGA.Motion = {}

function VGA.Motion.read_eased(share)
    return 1 - (1 - share) ^ 3
end
