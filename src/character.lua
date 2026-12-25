-- Witherz Admin | Client-side flight controller
-- Intended for permitted use in experiences you own or are authorized to test.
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
local SPEED = 55

function Character.StopFly()
    active = false
    if connection then
        connection:Disconnect()
        connection = nil
    end
    if velocity then velocity:Destroy(); velocity = nil end
    if gyro then gyro:Destroy(); gyro = nil end
    if humanoid and humanoid.Parent then
        humanoid.AutoRotate = oldAutoRotate
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    humanoid = nil
    rootPart = nil
end

function Character.StartFly()
    if active then
        return true, "Flight is already enabled."
    end

    local character = player.Character
    humanoid = character and character:FindFirstChildOfClass("Humanoid")
    rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then
        return false, "Your character is not ready yet."
    end

    active = true
    oldAutoRotate = humanoid.AutoRotate
    humanoid.AutoRotate = false
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    velocity = Instance.new("BodyVelocity")
    velocity.Name = "WitherzFlightVelocity"
    velocity.MaxForce = Vector3.new(1000000, 1000000, 1000000)
    velocity.P = 12500
    velocity.Velocity = Vector3.zero
    velocity.Parent = rootPart

    gyro = Instance.new("BodyGyro")
    gyro.Name = "WitherzFlightGyro"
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

        local move = humanoid.MoveDirection
        local vertical = 0
        if humanoid.Jump or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vertical = 1
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vertical = -1
        end

        velocity.Velocity = (move * SPEED) + Vector3.new(0, vertical * SPEED, 0)
        local look = camera.CFrame.LookVector
        gyro.CFrame = CFrame.new(rootPart.Position, rootPart.Position + Vector3.new(look.X, 0, look.Z))
    end)

    return true, "Flight enabled. Use joystick/WASD to move and jump to rise."
end

player.CharacterAdded:Connect(function()
    if active then
        Character.StopFly()
    end
end)

return Character