-- Run from the repository root with Lua 5.1: lua5.1 tests/run-probes.lua
-- Optional arguments: addon folder, probe folder, inventory fixture, UI fixture.
local addonDir, probeDir, inventoryPath, uiPath = ...
addonDir = addonDir or "FullBags"
probeDir = probeDir or "tests"
inventoryPath = inventoryPath or (probeDir .. "/fixture.lua")
uiPath = uiPath or (probeDir .. "/ui.lua")

local function read(path)
    local file = assert(io.open(path, "rb"))
    local body = assert(file:read("*a"))
    file:close()
    return (body:gsub("^\239\187\191", ""))
end
local source = read(probeDir .. "/probes.lua")
local inventory, ui = read(inventoryPath), read(uiPath)
local engine, forge = read(addonDir .. "/FullBags.lua"), read(addonDir .. "/Forge.lua")

-- Isolate mutable game globals for each scenario. This is a test fixture,
-- not a security sandbox. Use only a reviewed checkout.
local function fresh()
    local env = setmetatable({}, {__index = _G})
    env._G = env
    function env.loadstring(body, name)
        return setfenv(assert(loadstring(body, name)), env)
    end
    env.loadstring(inventory, "@fixture.lua")()
    local f = env.F
    f.modules = {["FullBags.lua"] = engine, ["Forge.lua"] = forge}
    f.locale, f.width, f.height = "enUS", 1920, 1080
    -- No geometry or typography assertions rely on this width estimate.
    f.measure = function(_, size, text) return #text * size * .55 end
    env.loadstring(ui, "@ui.lua")()
    f.load()
    return f, env.loadstring(source, "@probes.lua")()
end
local definitions = assert(loadstring(source, "@probes.lua"))()
local errors = 0
for _, group in ipairs({"controls", "findings"}) do
    local names = {}
    for key in pairs(definitions[group]) do names[#names + 1] = key end
    table.sort(names)
    for _, key in ipairs(names) do
        local f, tests = fresh()
        local ok, evidence = pcall(function()
            local result = tests[group][key]()
            f.check()
            return result
        end)
        if not ok then
            errors = errors + 1
            print("UNEXPECTED", key, tostring(evidence))
        elseif group == "findings" then
            print("REPRODUCED", key, evidence)
        else
            print("PASS", key)
        end
    end
end
assert(errors == 0, "Unexpected results. Review changed behavior and update the affected probes.")
