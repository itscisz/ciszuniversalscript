--// Cisz's Universal Script with Pepsi UI and fixed ESP size + Nametags scaling (No Unload) + Aimbot + TeamCheck & Tracers //--

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local Character, Humanoid, HRP

local function updateCharacterReferences(char)
    Character = char
    if not Character then return end
    Humanoid = Character:FindFirstChildOfClass("Humanoid")
    HRP = Character:FindFirstChild("HumanoidRootPart")
end

updateCharacterReferences(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait())
LocalPlayer.CharacterAdded:Connect(updateCharacterReferences)

-- Infinite Jump
local infiniteJumpEnabled = false
UIS.JumpRequest:Connect(function()
    if infiniteJumpEnabled and Humanoid then
        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Fly
local flying = false
local flyBV

local function setFly(enabled)
    if enabled then
        if HRP and not flyBV then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBV.Velocity = Vector3.new(0, 0, 0)
            flyBV.Parent = HRP
        end
        flying = true
    else
        if flyBV then
            flyBV:Destroy()
            flyBV = nil
        end
        flying = false
    end
end

RunService.RenderStepped:Connect(function()
    if flying and flyBV and HRP then
        local moveVec = Vector3.new(0, 0, 0)
        local cam = workspace.CurrentCamera
        if cam then
            if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec += cam.CFrame.RightVector end
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec -= Vector3.new(0, 1, 0) end

        if moveVec.Magnitude > 0 then
            flyBV.Velocity = moveVec.Unit * 50
        else
            flyBV.Velocity = Vector3.new(0, 0, 0)
        end
    end
end)

-- Load Pepsi UI
local pepsiSource = game:GetObjects("rbxassetid://7657867786")[1].Source
local pepsi = loadstring(pepsiSource)()
pepsi.configuration.hideKeybind = Enum.KeyCode.LeftAlt
pepsi.flags["__Designer.Background.UseBackgroundImage"] = false

local window = pepsi:CreateWindow({ Name = "Cisz's Universal Script" })

-- Tabs
local mainTab = window:CreateTab({ Name = "Main" })
local visualsTab = window:CreateTab({ Name = "Visuals" })
local miscTab = window:CreateTab({ Name = "Misc" })

-- Main > Movement
local movementSection = mainTab:CreateSection({ Name = "Movement" })
movementSection:AddToggle({
    Name = "Infinite Jump",
    Value = false,
    Callback = function(val) infiniteJumpEnabled = val end
})
movementSection:AddToggle({
    Name = "Fly",
    Value = false,
    Callback = function(val) setFly(val) end
})

-- Main > Aimbot (NEW)
local aimbotSection = mainTab:CreateSection({ Name = "Aimbot" })

local aimbotEnabled = false
local selectedPartName = "Head"
local activationKey = Enum.UserInputType.MouseButton2 -- Right click by default
local aimbotTeamCheck = false
local smoothness = 50 -- Default smoothness (midpoint)

local partOptions = {"Head", "Torso", "HumanoidRootPart"}
local activationKeyOptions = {
    {Name = "Right Click", Value = Enum.UserInputType.MouseButton2},
    {Name = "Left Click", Value = Enum.UserInputType.MouseButton1},
    {Name = "E Key", Value = Enum.KeyCode.E},
    {Name = "Q Key", Value = Enum.KeyCode.Q},
}

aimbotSection:AddToggle({
    Name = "Enable Aimbot",
    Value = false,
    Callback = function(val)
        aimbotEnabled = val
    end
})

aimbotSection:AddDropdown({
    Name = "Target Part",
    List = partOptions,
    Value = selectedPartName,
    Callback = function(val)
        selectedPartName = val
    end
})

aimbotSection:AddDropdown({
    Name = "Activation Key",
    List = {"Right Click", "Left Click", "E Key", "Q Key"},
    Value = "Right Click",
    Callback = function(val)
        if val == "Right Click" then
            activationKey = Enum.UserInputType.MouseButton2
        elseif val == "Left Click" then
            activationKey = Enum.UserInputType.MouseButton1
        elseif val == "E Key" then
            activationKey = Enum.KeyCode.E
        elseif val == "Q Key" then
            activationKey = Enum.KeyCode.Q
        end
    end
})

aimbotSection:AddToggle({
    Name = "Team Check",
    Value = false,
    Callback = function(val)
        aimbotTeamCheck = val
    end
})

aimbotSection:AddSlider({
    Name = "Smoothness",
    Min = 0,
    Max = 100,
    Value = smoothness,
    Callback = function(val)
        smoothness = val
    end
})

local aiming = false

-- Track if activation key is held
UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if aimbotEnabled then
        if input.UserInputType == activationKey then
            aiming = true
        elseif input.KeyCode == activationKey then
            aiming = true
        end
    end
end)
UIS.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if aimbotEnabled then
        if input.UserInputType == activationKey then
            aiming = false
        elseif input.KeyCode == activationKey then
            aiming = false
        end
    end
end)

RunService.RenderStepped:Connect(function(dt)
    if aimbotEnabled and aiming and Character and workspace.CurrentCamera then
        local targetPlayer = nil
        local shortestDistance = math.huge
        local cam = workspace.CurrentCamera

        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(selectedPartName) then
                if aimbotTeamCheck and LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then
                    -- skip same team if team check enabled
                else
                    local part = player.Character[selectedPartName]
                    local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local mousePos = UIS:GetMouseLocation()
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
                        if dist < shortestDistance then
                            shortestDistance = dist
                            targetPlayer = player
                        end
                    end
                end
            end
        end

        if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild(selectedPartName) then
            local targetPart = targetPlayer.Character[selectedPartName]
            local cam = workspace.CurrentCamera
            local camCFrame = cam.CFrame
            local direction = (targetPart.Position - camCFrame.Position).Unit
            local desiredCFrame = CFrame.new(camCFrame.Position, camCFrame.Position + direction)

            local lerpFactor
            if smoothness == 0 then
                lerpFactor = 1 -- instant snap
            else
                lerpFactor = math.clamp(dt * (1 / (smoothness / 10)), 0, 1) -- inverse relation
            end

            cam.CFrame = camCFrame:Lerp(desiredCFrame, lerpFactor)
        end
    end
end)

-- Visuals > ESP
local espSection = visualsTab:CreateSection({ Name = "ESP" })
local espEnabled = false
local espBoxes = {}

-- Nametags toggle and storage
local nametagsEnabled = false
local nameTags = {}

-- Team check and tracers toggles
local teamCheckEnabled = false
local tracersEnabled = false

local tracerLines = {}

local function createBox(player)
    if espBoxes[player] then return end
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.fromRGB(170, 0, 0)
    box.Thickness = 2
    box.Transparency = 1
    box.Filled = false
    espBoxes[player] = box

    -- Create nametag Drawing.Text for the player
    if not nameTags[player] then
        local nametag = Drawing.new("Text")
        nametag.Visible = false
        nametag.Center = true
        nametag.Color = Color3.fromRGB(255, 255, 255)
        nametag.Outline = true
        nametag.OutlineColor = Color3.fromRGB(0, 0, 0)
        nametag.Text = player.Name
        nameTags[player] = nametag
    end

    -- Create tracer line for player if tracers enabled
    if not tracerLines[player] then
        local line = Drawing.new("Line")
        line.Visible = false
        line.Color = Color3.fromRGB(255, 0, 0)
        line.Thickness = 1
        line.Transparency = 1
        tracerLines[player] = line
    end
end

local function removeBox(player)
    if espBoxes[player] then
        espBoxes[player]:Remove()
        espBoxes[player] = nil
    end
    if nameTags[player] then
        nameTags[player]:Remove()
        nameTags[player] = nil
    end
    if tracerLines[player] then
        tracerLines[player]:Remove()
        tracerLines[player] = nil
    end
end

local function updateESP()
    local cam = workspace.CurrentCamera
    if not cam then return end

    local screenCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

    for player, box in pairs(espBoxes) do
        local char = player.Character
        local isSameTeam = false
        if teamCheckEnabled and LocalPlayer.Team and player.Team then
            isSameTeam = LocalPlayer.Team == player.Team
        end

        if char and char:FindFirstChild("HumanoidRootPart") and player ~= LocalPlayer and (not teamCheckEnabled or not isSameTeam) then
            local hrp = char.HumanoidRootPart

            local top = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
            local bottom = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

            if top.Z > 0 and bottom.Z > 0 then
                local height = math.abs(top.Y - bottom.Y)
                local width = height / 2

                box.Size = Vector2.new(width, height)
                box.Position = Vector2.new(top.X - width / 2, top.Y)
                box.Visible = true

                -- Update nametag
                if nametagsEnabled and nameTags[player] then
                    local nametag = nameTags[player]
                    nametag.Text = player.Name
                    nametag.Size = math.clamp(height / 10, 10, 30) -- Scale font size with height
                    -- Position above the box, centered horizontally
                    nametag.Position = Vector2.new(box.Position.X + box.Size.X / 2, box.Position.Y - (nametag.Size + 2))
                    nametag.Visible = true
                elseif nameTags[player] then
                    nameTags[player].Visible = false
                end

                -- Tracers
                if tracersEnabled and tracerLines[player] then
                    local line = tracerLines[player]
                    line.From = screenCenter
                    local screenPos = cam:WorldToViewportPoint(hrp.Position)
                    if screenPos.Z > 0 then
                        line.To = Vector2.new(screenPos.X, screenPos.Y)
                        line.Visible = true
                    else
                        line.Visible = false
                    end
                elseif tracerLines[player] then
                    tracerLines[player].Visible = false
                end
            else
                box.Visible = false
                if nameTags[player] then
                    nameTags[player].Visible = false
                end
                if tracerLines[player] then
                    tracerLines[player].Visible = false
                end
            end
        else
            box.Visible = false
            if nameTags[player] then
                nameTags[player].Visible = false
            end
            if tracerLines[player] then
                tracerLines[player].Visible = false
            end
        end
    end
end

espSection:AddToggle({
    Name = "Enable ESP",
    Value = false,
    Callback = function(val)
        espEnabled = val
        if espEnabled then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer then
                    createBox(player)
                end
            end
        else
            for player, box in pairs(espBoxes) do
                box:Remove()
            end
            espBoxes = {}

            for _, nametag in pairs(nameTags) do
                nametag:Remove()
            end
            nameTags = {}

            for _, line in pairs(tracerLines) do
                line:Remove()
            end
            tracerLines = {}
        end
    end
})

espSection:AddToggle({
    Name = "Nametags",
    Value = false,
    Callback = function(val)
        nametagsEnabled = val
        if not nametagsEnabled then
            for _, nametag in pairs(nameTags) do
                nametag.Visible = false
            end
        end
    end
})

espSection:AddToggle({
    Name = "Team Check",
    Value = false,
    Callback = function(val)
        teamCheckEnabled = val
    end
})

espSection:AddToggle({
    Name = "Tracers",
    Value = false,
    Callback = function(val)
        tracersEnabled = val
    end
})

Players.PlayerAdded:Connect(function(player)
    if espEnabled and player ~= LocalPlayer then
        createBox(player)
    end
end)
Players.PlayerRemoving:Connect(removeBox)

RunService.RenderStepped:Connect(function()
    if espEnabled then
        updateESP()
    end
end)

-- Misc > Settings
local miscSection = miscTab:CreateSection({ Name = "Settings" })

local currentShowHideKey = Enum.KeyCode.LeftAlt
local keyOptions = {
    { Name = "Left Alt", Value = Enum.KeyCode.LeftAlt },
    { Name = "Right Shift", Value = Enum.KeyCode.RightShift },
    { Name = "Left Shift", Value = Enum.KeyCode.LeftShift },
    { Name = "Right Control", Value = Enum.KeyCode.RightControl },
    { Name = "Left Control", Value = Enum.KeyCode.LeftControl },
    { Name = "Right Alt", Value = Enum.KeyCode.RightAlt },
}

local keyNameToEnum = {}
for _, option in ipairs(keyOptions) do
    keyNameToEnum[option.Name] = option.Value
end

miscSection:AddDropdown({
    Name = "Show/Hide Hotkey",
    List = (function()
        local names = {}
        for _, option in ipairs(keyOptions) do
            table.insert(names, option.Name)
        end
        return names
    end)(),
    Value = "Left Alt",
    Callback = function(selectedName)
        local newKey = keyNameToEnum[selectedName]
        if newKey then
            currentShowHideKey = newKey
            pepsi.configuration.hideKeybind = newKey
        end
    end
})

-- Manual keybind toggle
UIS.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == currentShowHideKey then
            window:Toggle()
        end
    end
end)
