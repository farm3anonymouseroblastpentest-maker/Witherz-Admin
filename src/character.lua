-- Witherz Admin | Camera-directed flight (Infinite Yield-style controls)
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

        -- Camera pitch controls altitude: aim up and move forward to climb;
        -- aim down and move forward to descend. No jump/ascend button is used.
        local look = camera.CFrame.LookVector
        local right = camera.CFrame.RightVector
        local flatForward = Vector3.new(look.X, 0, look.Z)
        local flatRight = Vector3.new(right.X, 0, right.Z)
        if flatForward.Magnitude > 0.001 then flatForward = flatForward.Unit end
        if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit end

        local inputX, inputZ = 0, 0
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then inputX = inputX - 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then inputX = inputX + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then inputZ = inputZ + 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then inputZ = inputZ - 1 end

        -- If keyboard movement is not being used, read the mobile movement joystick.
        if inputX == 0 and inputZ == 0 then
            local move = humanoid.MoveDirection
            if move.Magnitude > 0.01 then
                inputX = move:Dot(flatRight)
                inputZ = move:Dot(flatForward)
            end
        end

        local direction = (flatRight * inputX) + (look * inputZ)
        if direction.Magnitude > 1 then direction = direction.Unit end
        velocity.Velocity = direction * SPEED

        -- Tilt the character with the camera so the avatar follows the aim direction.
        gyro.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + look)
    end)
    return true, "Fly enabled. Move forward and aim up to climb; aim down to descend. No jump button needed."
end

-- Timed self-only dash toward a selected character; the target is never modified.
local activeLaunch
local launchToken = 0

function Character.StopLaunch()
    launchToken = launchToken + 1
    if activeLaunch then
        activeLaunch:Destroy()
        activeLaunch = nil
    end
end

function Character.LaunchToward(targetRoot, speed)
    if not targetRoot or not targetRoot.Parent then
        return false, "Target character is unavailable."
    end
    local character = player.Character
    local ownRoot = character and character:FindFirstChild("HumanoidRootPart")
    local ownHumanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not ownRoot or not ownHumanoid or ownHumanoid.Health <= 0 then
        return false, "Your character is not ready."
    end
    local offset = targetRoot.Position - ownRoot.Position
    if offset.Magnitude < 1 then
        return false, "You are already close to that player."
    end
    Character.StopLaunch()
    launchToken = launchToken + 1
    local thisToken = launchToken
    local dash = Instance.new("BodyVelocity")
    dash.Name = "WitherzSelfLaunch"
    dash.MaxForce = Vector3.new(10000000, 10000000, 10000000)
    dash.P = 100000
    dash.Velocity = offset.Unit * math.clamp(tonumber(speed) or 250, 50, 250)
    activeLaunch = dash
    dash.Parent = ownRoot
    task.delay(0.35, function()
        if launchToken == thisToken and activeLaunch == dash then
            Character.StopLaunch()
        end
    end)
    return true, "Self-launching at up to 250 velocity. Target character is not modified."
end

player.CharacterAdded:Connect(function()
    if active then Character.StopFly() end
    Character.StopLaunch()
end)
return Character
