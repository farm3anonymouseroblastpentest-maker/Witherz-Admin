-- Witherz Admin command registry
-- Commands here are interface utilities; they do not grant game admin powers.
local Commands = {}

function Commands.GetList()
    return {
        {Name = "help", Description = "Show available Witherz commands"},
        {Name = "clear", Description = "Clear the console"},
        {Name = "hide", Description = "Minimize the Witherz panel"},
        {Name = "show", Description = "Restore the Witherz panel"}
    }
end

function Commands.Run(input, context)
    local words = string.split(string.lower(input or ""), " ")
    local command = words[1]
    if command == "help" then
        return "Available: help, clear, hide, show"
    elseif command == "clear" then
        if context and context.clear then context.clear() end
        return nil
    elseif command == "hide" then
        if context and context.setVisible then context.setVisible(false) end
        return "Panel minimized."
    elseif command == "show" then
        if context and context.setVisible then context.setVisible(true) end
        return "Panel restored."
    elseif command == "" then
        return nil
    end
    return "Unknown command. Type help."
end

return Commands