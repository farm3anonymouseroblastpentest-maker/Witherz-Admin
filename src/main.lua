-- Witherz Admin | Main entry point
-- Authorized client-side interface only. No server permission bypass.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
if not player then
    warn("[Witherz Admin] LocalPlayer unavailable.")
    return
end

local root = "https://raw.githubusercontent.com/farm3anonymouseroblastpentest-maker/Witherz-Admin/main/src/"

local function loadModule(name)
    local ok, source = pcall(function()
        return game:HttpGet(root .. name .. ".lua")
    end)
    if not ok or type(source) ~= "string" then
        error("Could not download module: " .. name)
    end
    local fn = loadstring(source)
    if type(fn) ~= "function" then
        error("Could not compile module: " .. name)
    end
    return fn()
end

local ok, err = pcall(function()
    local Settings = loadModule("settings")
    local GUI = loadModule("gui")
    local Commands = loadModule("commands")
    local PlayersPanel = loadModule("players")
    local Character = loadModule("character")
    GUI.Start({
        player = player,
        settings = Settings,
        commands = Commands,
        playersPanel = PlayersPanel,
        character = Character
    })
end)

if not ok then
    warn("[Witherz Admin] " .. tostring(err))
end