--[[
    Witherz Admin | GitHub Loader
    Version: 0.1.0
    For authorized development and testing in experiences you own or manage.
    This loader does not grant server permissions or bypass game security.
]]

local MAIN_URL = "https://raw.githubusercontent.com/farm3anonymouseroblastpentest-maker/Witherz-Admin/main/src/main.lua"

local function notify(message)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Witherz Admin",
            Text = message,
            Duration = 5
        })
    end)
    print("[Witherz Admin] " .. message)
end

if type(loadstring) ~= "function" then
    notify("This environment does not support loadstring.")
    return
end

local ok, source = pcall(function()
    return game:HttpGet(MAIN_URL)
end)

if not ok or type(source) ~= "string" or source == "" then
    notify("Unable to download the main module.")
    warn(source)
    return
end

local compileOk, runMain = pcall(loadstring, source)
if not compileOk or type(runMain) ~= "function" then
    notify("The main module could not be compiled.")
    warn(runMain)
    return
end

local runOk, runError = pcall(runMain)
if not runOk then
    notify("Startup failed. Check the console.")
    warn(runError)
end