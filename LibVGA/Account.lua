-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's account store (K1195): what is kept for the whole account, by the same verbs as the settings keep a character's - a plain value read and written by its name, a store of keys read, written key by key and deleted by its name. No other file names the account's saved table.

-- {K1198} {K1195}

local VGA = LibVGA
VGA.Account = {}

function VGA.Account.read(name)
    return LibVGAAccount and LibVGAAccount[name]
end

function VGA.Account.write(name, value)
    LibVGAAccount = LibVGAAccount or {}
    LibVGAAccount[name] = value
end

function VGA.Account.check_store(name)
    return LibVGAAccount ~= nil and LibVGAAccount[name] ~= nil
end

function VGA.Account.read_store(name)
    return LibVGAAccount and LibVGAAccount[name] or {}
end

function VGA.Account.write_store(name, key, value)
    LibVGAAccount = LibVGAAccount or {}
    LibVGAAccount[name] = LibVGAAccount[name] or {}
    LibVGAAccount[name][key] = value
end
