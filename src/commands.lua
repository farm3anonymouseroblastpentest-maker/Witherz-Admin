-- Witherz Admin command registry
-- Client-side movement utilities for experiences where their use is permitted.
local Commands = {}

function Commands.GetList()
    return {
        {Name = ";fly", Description = "Enable flight"},
        {Name = ";unfly", Description = "Disable flight"},
        {Name = ";help", Description = "Show available Witherz commands"},
        {Name = ";clear", Description = "Clear the console"},
        {Name = ";hide", Description = "Minimize the Witherz panel"},
        {Name = ";show", Description = "Restore the Witherz panel"}
    }
end

function Commands.Run(input, context)
    local words = string.split(string.lower(input or ""), " ")
    local command = words[1] or ""
    command = string.gsub(command, "^;", "")

    if command == "fly" then
        if context and context.fly then
            local ok, message = context.fly()
            return message or (ok and "Flight enabled." or "Could not enable flight.")
        end
        return "Flight module unavailable."
    elseif command == "unfly" then
        if context and context.unfly then
            context.unfly()
            return "Flight disabled."
        end
        return "Flight module unavailable."
    elseif command == "help" then
        return "Commands: ;fly, ;unfly, ;help, ;clear, ;hide, ;show"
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
    return "Unknown command. Type ;help."
end

return Commands