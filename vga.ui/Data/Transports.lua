-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the world map's harbours and zeppelin towers (K1488, K1489), per continent as the owner marked them, and Zephras Isle's two at Valanaar Skydocks (K1497, K1504): kind - Boat or Zeppelin -, side - H, A or N -, north and west in world yards, and where the owner named it the area it sails to (K1508). Written by vga.cartographer learn/transports.py from tables/transports.csv, never edited by hand.

-- {K1508} {K1504} {K1497} {K1489} {K1488}

local _, addon = ...
addon.map_transports = {
    [0] = {
        { "Zeppelin", "H", 2073.1, 251.8 },
        { "Zeppelin", "A", 531.2, 431.1 },
        { "Boat", "A", -1070.4, -543.6 },
        { "Boat", "A", -3702.4, -580.9 },
        { "Boat", "N", -8193.6, -5797.5 },
        { "Boat", "A", -8440.0, 1267.5 },
        { "Zeppelin", "H", -12423.5, 210.7 },
        { "Boat", "N", -14286.4, 561.7 },
    },
    [1] = {
        { "Boat", "A", 8515.3, 1021.9 },
        { "Boat", "A", 6593.7, 765.6, 702 },
        { "Boat", "A", 6411.5, 821.9, 1519 },
        { "Boat", "A", 6547.9, 939.1, 271 },
        { "Zeppelin", "H", 1352.6, -4648.9 },
        { "Zeppelin", "H", -732.8, 355.2 },
        { "Boat", "N", -990.6, -3843.8, 35 },
        { "Boat", "A", -4052.1, -4663.5, 150 },
        { "Boat", "A", -4176.0, 3286.2 },
        { "Boat", "A", -4363.0, 2469.1 },
        { "Boat", "N", -6933.3, -4946.9, 16727 },
    },
    [2991] = {
        { "Zeppelin", "H", 1941.7, 1019.8 },
        { "Zeppelin", "A", 1850.0, 563.6 },
    },
}
