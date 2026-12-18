-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the world map's harbours and zeppelin towers (K1488, K1489), per continent as the owner marked them, and Zephras Isle's two at Valanaar Skydocks (K1497, K1504): kind - Boat or Zeppelin -, side - H, A or N -, north and west in world yards, and where the owner named it the area it sails to (K1508). Written by vga.cartographer learn/transports.py from tables/transports.csv, never edited by hand.

-- {K1508} {K1504} {K1497} {K1489} {K1488}

local _, addon = ...
addon.map_transports = {
    [0] = {
        { "Zeppelin", "H", 2074.0, 311.5, 1637 },
        { "Zeppelin", "H", 2060.4, 229.2, 117 },
        { "Zeppelin", "A", 531.2, 431.1, 16628 },
        { "Boat", "A", -1100.0, -551.0, 442 },
        { "Boat", "A", -3702.4, -580.9, 442 },
        { "Boat", "A", -3934.4, -578.1, 513 },
        { "Boat", "N", -8227.1, -5799.0, 977 },
        { "Boat", "A", -8664.6, 1371.9, 442 },
        { "Zeppelin", "H", -12453.1, 229.2, 1497 },
        { "Zeppelin", "H", -12400.0, 207.3, 1637 },
        { "Boat", "N", -14274.0, 576.0, 392 },
    },
    [1] = {
        { "Boat", "A", 8536.5, 1026.0, 442 },
        { "Boat", "A", 6593.7, 765.6, 702 },
        { "Boat", "A", 6411.5, 821.9, 1519 },
        { "Boat", "A", 6547.9, 939.1, 271 },
        { "Zeppelin", "H", 1311.5, -4650.5, 1497 },
        { "Zeppelin", "H", 1364.6, -4628.1, 117 },
        { "Zeppelin", "H", -796.9, 358.3, 16628 },
        { "Boat", "N", -990.6, -3843.8, 35 },
        { "Boat", "A", -4009.4, -4731.3, 150 },
        { "Boat", "A", -4176.0, 3286.2 },
        { "Boat", "A", -4363.0, 2469.1 },
        { "Boat", "N", -6933.3, -4946.9, 16727 },
    },
    [2991] = {
        { "Zeppelin", "H", 1941.7, 1019.8, 17223 },
        { "Zeppelin", "A", 1850.0, 563.6, 17707 },
    },
}
