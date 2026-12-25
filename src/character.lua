-- Witherz Admin | Infinite Yield-style client flight
-- For permitted testing in experiences you own or are authorized to manage.
local Character = {}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local active = false
local connection
local velocity
local gyro
local humanoid
local rootPart
local oldAutoRotate
local SPEED = 50

function Character.StopFly()
    active = false
    if connection then connection:Disconnect(); connection = nil end
    if velocity then velocity:Destroy(); velocity = nil end
    if gyro then gyro:Destroy(); gyro = nil end
    if humanoid and humanoid.Parent then
        humanoid.AutoRotate = oldAutoRotate
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    humanoid, rootPart = nil, nil
end

function Character.StartFly(speed)
    if active then return true, "Flight is already enabled." end
    local character = player.Character
    humanoid = character and character:FindFirstChildOfClass("Humanoid")
    rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then
        return false, "Your character is not ready yet."
    end

    if tonumber(speed) then SPEED = math.clamp(tonumber(speed), 10, 200) end
    active = true
    oldAutoRotate = humanoid.AutoRotate
    humanoid.AutoRotate = false
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    velocity = Instance.new("BodyVelocity")
    velocity.Name = "WitherzFlyVelocity"
    velocity.MaxForce = Vector3.new(1000000, 1000000, 1000000)
    velocity.P = 12500
    velocity.Velocity = Vector3.zero
    velocity.Parent = rootPart

    gyro = Instance.new("BodyGyro")
    gyro.Name = "WitherzFlyGyro"
    gyro.MaxTorque = Vector3.new(1000000, 1000000, 1000000)
    gyro.P = 12000
    gyro.D = 500
    gyro.CFrame = workspace.CurrentCamera.CFrame
    gyro.Parent = rootPart

    connection = RunService.RenderStepped:Connect(function()
        if not active or not rootPart or not rootPart.Parent or not humanoid or humanoid.Health <= 0 then
            Character.StopFly()
            return
        end
        local camera = workspace.CurrentCamera
        if not camera then return end

        -- Keyboard flight follows the camera like Infinite Yield: WASD to move,
        -- E/Space to rise, and Q/LeftControl to descend.
        local x, z = 0, 0
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then x = x - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then x = x + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then z = z - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then z = z + 1 end

        local horizontal
        if x ~= 0 or z ~= 0 then
            local localMove = Vector3.new(x, 0, z).Unit
            horizontal = camera.CFrame:VectorToWorldSpace(localMove)
            horizontal = Vector3.new(horizontal.X, 0, horizontal.Z)
            if horizontal.Magnitude > 0 then horizontal = horizontal.Unit end
        else
            -- On touch devices, use the Roblox movement joystick.
            horizontal = Vector3.new(humanoid.MoveDirection.X, 0, humanoid.MoveDirection.Z)
        end

        local vertical = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.E)
            or UserInputService:IsKeyDown(Enum.KeyCode.Space)
            or humanoid.Jump then
            vertical = vertical + 1
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q)
            or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vertical = vertical - 1
        end

        local direction = horizontal + Vector3.new(0, vertical, 0)
        if direction.Magnitude > 1 then direction = direction.Unit end
        velocity.Velocity = direction * SPEED

        local look = camera.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.001 then
            gyro.CFrame = CFrame.new(rootPart.Position, rootPart.Position + flatLook.Unit)
        end
    end)
    return true, "Fly enabled (" .. tostring(SPEED) .. "). WASD/joystick move, E/Space rise, Q/LeftControl descend."
end

player.CharacterAdded:Connect(function()
    if active then Character.StopFly() end
end)
return Character
