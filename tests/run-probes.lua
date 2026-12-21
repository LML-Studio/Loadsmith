-- Run from the repository root with Lua 5.1: lua5.1 tests/run-probes.lua
-- Optional arguments: addon folder, probe folder, inventory fixture, UI fixture.
local addonDir, probeDir, inventoryPath, uiPath = ...
addonDir = addonDir or "LoadSmith"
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
local engine, forge = read(addonDir .. "/LoadSmith.lua"), read(addonDir .. "/Forge.lua")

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
    f.modules = {["LoadSmith.lua"] = engine, ["Forge.lua"] = forge}
    f.locale, f.width, f.height = "enUS", 1920, 1080
    -- No geometry or typography assertions rely on this width estimate.
    f.measure = function(_, size, text) return #text * size * .55 end
    env.loadstring(ui, "@ui.lua")()
    f.load()
    return f, env.loadstring(source, "@probes.lua")()
end
local definitions = assert(loadstring(source, "@probes.lua"))()
local names, errors = {}, 0
for key in pairs(definitions) do names[#names + 1] = key end
table.sort(names)
assert(#names > 0, "No regression tests loaded")
for _, key in ipairs(names) do
    local f, tests = fresh()
    local ok, err = pcall(function()
        tests[key]()
        f.check()
    end)
    if ok then
        print("PASS", key)
    else
        errors = errors + 1
        print("FAIL", key, tostring(err))
    end
end
print(("LoadSmith regression tests: %d/%d passed"):format(#names-errors, #names))
assert(errors == 0, "Regression detected. Inspect the failed cases above.")
