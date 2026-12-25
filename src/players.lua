-- Witherz Admin player list module
local Players = game:GetService("Players")
local Panel = {}

function Panel.GetPlayers()
    local result = {}
    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(result, player)
    end
    table.sort(result, function(a, b)
        return string.lower(a.Name) < string.lower(b.Name)
    end)
    return result
end

function Panel.Watch(callback)
    local added = Players.PlayerAdded:Connect(function(player)
        if callback then callback("added", player) end
    end)
    local removing = Players.PlayerRemoving:Connect(function(player)
        if callback then callback("removing", player) end
    end)
    return function()
        added:Disconnect()
        removing:Disconnect()
    end
end

return Panel