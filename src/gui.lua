-- Witherz Admin | Neon Blue hybrid interface
local GUI = {}

function GUI.Start(config)
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local player = config.player
    local theme = config.settings.Theme
    local commands = config.commands
    local playerPanel = config.playersPanel
    local character = config.character

    local old = player:WaitForChild("PlayerGui"):FindFirstChild("WitherzAdmin")
    if old then old:Destroy() end

    local screen = Instance.new("ScreenGui")
    screen.Name = "WitherzAdmin"
    screen.ResetOnSpawn = false
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screen.Parent = player:WaitForChild("PlayerGui")

    local function corner(parent, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 10)
        c.Parent = parent
    end
    local function stroke(parent)
        local s = Instance.new("UIStroke")
        s.Color = theme.Stroke
        s.Thickness = 1
        s.Transparency = 0.15
        s.Parent = parent
    end
    local function label(parent, text, size, position, dimensions, color)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = color or theme.Text
        l.Font = Enum.Font.Gotham
        l.TextSize = size
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Position = position
        l.Size = dimensions
        l.Parent = parent
        return l
    end

    local toggle = Instance.new("TextButton")
    toggle.Name = "OpenButton"
    toggle.Text = "W"
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 18
    toggle.TextColor3 = theme.Text
    toggle.BackgroundColor3 = theme.Panel
    toggle.Size = UDim2.fromOffset(42, 42)
    toggle.Position = UDim2.new(0, 14, 0.5, -21)
    toggle.Parent = screen
    corner(toggle, 12)
    stroke(toggle)

    local main = Instance.new("Frame")
    main.Name = "Main"
    main.Size = UDim2.new(0.82, 0, 0.68, 0)
    main.Position = UDim2.new(0.09, 0, 0.16, 0)
    main.BackgroundColor3 = theme.Background
    main.Parent = screen
    corner(main, 14)
    stroke(main)

    local sizeLimit = Instance.new("UISizeConstraint")
    sizeLimit.MinSize = Vector2.new(300, 250)
    sizeLimit.MaxSize = Vector2.new(760, 520)
    sizeLimit.Parent = main

    local top = Instance.new("Frame")
    top.Size = UDim2.new(1, 0, 0, 44)
    top.BackgroundColor3 = theme.Panel
    top.BorderSizePixel = 0
    top.Parent = main
    corner(top, 14)
    label(top, "WITHERZ  /  ADMIN", 15, UDim2.fromOffset(14, 0), UDim2.new(1, -70, 1, 0), theme.AccentBright)

    local close = Instance.new("TextButton")
    close.Text = "—"
    close.Font = Enum.Font.GothamBold
    close.TextSize = 20
    close.TextColor3 = theme.Text
    close.BackgroundTransparency = 1
    close.Size = UDim2.fromOffset(42, 42)
    close.Position = UDim2.new(1, -46, 0, 0)
    close.Parent = top

    local sidebar = Instance.new("Frame")
    sidebar.Position = UDim2.fromOffset(10, 54)
    sidebar.Size = UDim2.new(0, 104, 1, -64)
    sidebar.BackgroundColor3 = theme.Panel
    sidebar.Parent = main
    corner(sidebar, 10)
    label(sidebar, "NAVIGATION", 10, UDim2.fromOffset(10, 10), UDim2.new(1, -15, 0, 18), theme.Muted)
    label(sidebar, "Console\nPlayers\nSettings", 13, UDim2.fromOffset(10, 34), UDim2.new(1, -15, 0, 100), theme.Text)

    local console = Instance.new("Frame")
    console.Position = UDim2.new(0, 122, 0, 54)
    console.Size = UDim2.new(1, -252, 1, -64)
    console.BackgroundColor3 = theme.Panel
    console.Parent = main
    corner(console, 10)
    label(console, "COMMAND CONSOLE", 11, UDim2.fromOffset(12, 8), UDim2.new(1, -20, 0, 20), theme.AccentBright)

    local output = Instance.new("ScrollingFrame")
    output.Position = UDim2.fromOffset(10, 34)
    output.Size = UDim2.new(1, -20, 1, -88)
    output.BackgroundColor3 = theme.Background
    output.BorderSizePixel = 0
    output.ScrollBarThickness = 3
    output.CanvasSize = UDim2.new()
    output.Parent = console
    corner(output, 8)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.Parent = output

    local function write(text)
        if not text then return end
        local line = Instance.new("TextLabel")
        line.BackgroundTransparency = 1
        line.Size = UDim2.new(1, -12, 0, 22)
        line.Position = UDim2.fromOffset(6, 0)
        line.Font = Enum.Font.Code
        line.TextSize = 12
        line.TextXAlignment = Enum.TextXAlignment.Left
        line.TextColor3 = theme.Text
        line.Text = "> " .. tostring(text)
        line.Parent = output
        output.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 8)
        output.CanvasPosition = Vector2.new(0, math.max(0, output.CanvasSize.Y.Offset))
    end
    local function clear()
        for _, child in ipairs(output:GetChildren()) do
            if child:IsA("TextLabel") then child:Destroy() end
        end
        output.CanvasSize = UDim2.new()
    end
    local function setVisible(value)
        main.Visible = value
        toggle.Visible = not value
    end

    local input = Instance.new("TextBox")
    input.Position = UDim2.new(0, 10, 1, -44)
    input.Size = UDim2.new(1, -20, 0, 34)
    input.BackgroundColor3 = theme.Panel2
    input.TextColor3 = theme.Text
    input.PlaceholderColor3 = theme.Muted
    input.PlaceholderText = "Enter command (e.g. ;fly)..."
    input.Text = ""
    input.ClearTextOnFocus = false
    input.Font = Enum.Font.Code
    input.TextSize = 13
    input.Parent = console
    corner(input, 8)

    local right = Instance.new("Frame")
    right.Position = UDim2.new(1, -120, 0, 54)
    right.Size = UDim2.new(0, 110, 1, -64)
    right.BackgroundColor3 = theme.Panel
    right.Parent = main
    corner(right, 10)
    label(right, "PLAYERS", 11, UDim2.fromOffset(9, 8), UDim2.new(1, -15, 0, 20), theme.AccentBright)
    local list = Instance.new("ScrollingFrame")
    list.Position = UDim2.fromOffset(5, 32)
    list.Size = UDim2.new(1, -10, 1, -38)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 2
    list.Parent = right
    local playerLayout = Instance.new("UIListLayout")
    playerLayout.Padding = UDim.new(0, 3)
    playerLayout.Parent = list

    local selectedPlayer
    local viewedPlayer
    local popup = Instance.new("Frame")
    popup.Name = "PlayerActions"
    popup.Size = UDim2.fromOffset(190, 245)
    popup.Position = UDim2.new(0.5, -95, 0.5, -122)
    popup.BackgroundColor3 = theme.Panel
    popup.Visible = false
    popup.ZIndex = 20
    popup.Parent = main
    corner(popup, 12)
    stroke(popup)
    local popupTitle = label(popup, "PLAYER ACTIONS", 12, UDim2.fromOffset(12, 8), UDim2.new(1, -44, 0, 24), theme.AccentBright)
    popupTitle.ZIndex = 21
    local popupClose = Instance.new("TextButton")
    popupClose.Text = "X"
    popupClose.Font = Enum.Font.GothamBold
    popupClose.TextSize = 12
    popupClose.TextColor3 = theme.Text
    popupClose.BackgroundTransparency = 1
    popupClose.Size = UDim2.fromOffset(30, 28)
    popupClose.Position = UDim2.new(1, -34, 0, 2)
    popupClose.ZIndex = 21
    popupClose.Parent = popup
    local actionStatus = label(popup, "", 10, UDim2.fromOffset(10, 211), UDim2.new(1, -20, 0, 28), theme.Muted)
    actionStatus.TextWrapped = true
    actionStatus.ZIndex = 21

    local function actionButton(text, y, callback)
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, -20, 0, 30)
        button.Position = UDim2.fromOffset(10, y)
        button.BackgroundColor3 = theme.Panel2
        button.TextColor3 = theme.Text
        button.Font = Enum.Font.GothamSemibold
        button.TextSize = 11
        button.Text = text
        button.ZIndex = 21
        button.Parent = popup
        corner(button, 7)
        button.MouseButton1Click:Connect(callback)
        return button
    end

    local function getTargetParts(target)
        local model = target and target.Character
        local rootPart = model and model:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = model and model:FindFirstChildOfClass("Humanoid")
        return rootPart, targetHumanoid
    end

    actionButton("Teleport to player", 38, function()
        local targetRoot = getTargetParts(selectedPlayer)
        local ownCharacter = player.Character
        local ownRoot = ownCharacter and ownCharacter:FindFirstChild("HumanoidRootPart")
        if targetRoot and ownRoot then
            ownRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
            actionStatus.Text = "Teleported beside " .. selectedPlayer.Name
        else
            actionStatus.Text = "A character is not available."
        end
    end)
    actionButton("View player", 73, function()
        local _, targetHumanoid = getTargetParts(selectedPlayer)
        if targetHumanoid then
            local camera = workspace.CurrentCamera
            if camera then
                camera.CameraSubject = targetHumanoid
                viewedPlayer = selectedPlayer
                actionStatus.Text = "Viewing " .. selectedPlayer.Name
            end
        else
            actionStatus.Text = "Player character is unavailable."
        end
    end)
    actionButton("Unview (return camera)", 108, function()
        local camera = workspace.CurrentCamera
        local ownHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if camera and ownHumanoid then
            camera.CameraSubject = ownHumanoid
            viewedPlayer = nil
            actionStatus.Text = "Camera returned to you."
        else
            actionStatus.Text = "Your character is not available."
        end
    end)
    actionButton("Self launch (max velocity)", 143, function()
        local targetRoot = getTargetParts(selectedPlayer)
        if not targetRoot then
            actionStatus.Text = "Selected player character is unavailable."
            return
        end
        local ok, message = character.LaunchToward(targetRoot, 250)
        actionStatus.Text = message or (ok and "Self launch started." or "Launch unavailable.")
    end)
    actionButton("Stop launch", 178, function()
        character.StopLaunch()
        actionStatus.Text = "Your launch stopped."
    end)
    popupClose.MouseButton1Click:Connect(function() popup.Visible = false end)

    local function refreshPlayers()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        for _, target in ipairs(playerPanel.GetPlayers()) do
            local item = Instance.new("TextButton")
            item.Size = UDim2.new(1, -4, 0, 25)
            item.BackgroundColor3 = theme.Panel2
            item.TextColor3 = theme.Text
            item.Font = Enum.Font.Gotham
            item.TextSize = 10
            item.TextTruncate = Enum.TextTruncate.AtEnd
            item.Text = target.Name
            item.Parent = list
            corner(item, 6)
            item.MouseButton1Click:Connect(function()
                selectedPlayer = target
                popupTitle.Text = "ACTIONS: " .. target.Name
                actionStatus.Text = "Choose an action."
                popup.Visible = true
            end)
        end
        list.CanvasSize = UDim2.fromOffset(0, playerLayout.AbsoluteContentSize.Y + 5)
    end
    refreshPlayers()
    playerPanel.Watch(function() refreshPlayers() end)
    Players.PlayerRemoving:Connect(function(leaving)
        if viewedPlayer == leaving then
            local camera = workspace.CurrentCamera
            local ownHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if camera and ownHumanoid then camera.CameraSubject = ownHumanoid end
            viewedPlayer = nil
        end
        if selectedPlayer == leaving then
            selectedPlayer = nil
            popup.Visible = false
        end
    end)

    input.FocusLost:Connect(function(enterPressed)
        if not enterPressed then return end
        local result = commands.Run(input.Text, {
            clear = clear,
            setVisible = setVisible,
            fly = function() return character.StartFly() end,
            unfly = function() character.StopFly() end
        })
        write(result)
        input.Text = ""
    end)
    close.MouseButton1Click:Connect(function() setVisible(false) end)
    local draggedLauncher = false
    toggle.MouseButton1Click:Connect(function()
        if draggedLauncher then
            draggedLauncher = false
            return
        end
        setVisible(true)
    end)

    -- Drag the floating W launcher with either mouse or touch.
    -- A short tap still opens the panel; moving it does not trigger a tap.
    local buttonDragging = false
    local buttonMoved = false
    local buttonStartInput
    local buttonStartPosition
    local activePointer
    toggle.InputBegan:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1
            or inputObject.UserInputType == Enum.UserInputType.Touch then
            buttonDragging = true
            buttonMoved = false
            buttonStartInput = inputObject.Position
            buttonStartPosition = toggle.Position
            activePointer = inputObject
        end
    end)
    UserInputService.InputChanged:Connect(function(inputObject)
        if not buttonDragging then return end
        local isMouseMove = inputObject.UserInputType == Enum.UserInputType.MouseMovement
        local isTouchMove = inputObject.UserInputType == Enum.UserInputType.Touch
            and activePointer == inputObject
        if isMouseMove or isTouchMove then
            local delta = inputObject.Position - buttonStartInput
            if delta.Magnitude > 6 then buttonMoved = true end
            toggle.Position = UDim2.new(
                buttonStartPosition.X.Scale, buttonStartPosition.X.Offset + delta.X,
                buttonStartPosition.Y.Scale, buttonStartPosition.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(inputObject)
        if buttonDragging and (inputObject.UserInputType == Enum.UserInputType.MouseButton1
            or inputObject.UserInputType == Enum.UserInputType.Touch) then
            buttonDragging = false
            activePointer = nil
            if buttonMoved then
                -- Suppress the click generated at the end of a drag.
                draggedLauncher = true
                task.delay(0.15, function()
                    draggedLauncher = false
                end)
            end
        end
    end)

    -- Drag by the title bar; touch and mouse are both supported.
    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 or inputObject.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inputObject.Position
            startPos = main.Position
        end
    end)
    top.InputEnded:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 or inputObject.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(inputObject)
        if dragging and (inputObject.UserInputType == Enum.UserInputType.MouseMovement or inputObject.UserInputType == Enum.UserInputType.Touch) then
            local delta = inputObject.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    write("Welcome. Type ;help to view commands.")
end

return GUI