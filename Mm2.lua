```lua
-- MM2 AutoFarm Pro - Delta Executor
-- Консоль: rconsoleprint / rconsolewarn (если поддержано)

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

-- Player / Character
local LP = Players.LocalPlayer
local Char = LP.Character or LP.CharacterAdded:Wait()
local HRP = Char:WaitForChild("HumanoidRootPart")
local Hum = Char:WaitForChild("Humanoid")

-- Drawing Library (Native Delta)
local Drawing = Drawing or getrenv().Drawing
if not Drawing then
    rconsolewarn("[!] Drawing library not found. This executor may not support it.")
    return
end

-- =================== GUI CREATION ===================
local GUI = {}
local function CreateGUI()
    -- Main Window
    GUI.Window = Drawing.new("Square")
    GUI.Window.Size = Vector2.new(220, 160)
    GUI.Window.Position = Vector2.new(100, 100)
    GUI.Window.Color = Color3.fromRGB(25, 25, 25)
    GUI.Window.Filled = true
    GUI.Window.Visible = true
    GUI.Window.ZIndex = 10

    GUI.Border = Drawing.new("Square")
    GUI.Border.Size = Vector2.new(222, 162)
    GUI.Border.Position = Vector2.new(99, 99)
    GUI.Border.Color = Color3.fromRGB(0, 170, 255)
    GUI.Border.Filled = false
    GUI.Border.Thickness = 2
    GUI.Border.Visible = true
    GUI.Border.ZIndex = 9

    -- Title
    GUI.Title = Drawing.new("Text")
    GUI.Title.Text = "MM2 AutoFarm Pro"
    GUI.Title.Size = 18
    GUI.Title.Color = Color3.fromRGB(255, 255, 255)
    GUI.Title.Position = Vector2.new(100, 105)
    GUI.Title.Center = false
    GUI.Title.Visible = true
    GUI.Title.ZIndex = 11

    -- Checkbox: Auto Farm
    GUI.AutoFarmCB = Drawing.new("Square")
    GUI.AutoFarmCB.Size = Vector2.new(16, 16)
    GUI.AutoFarmCB.Position = Vector2.new(110, 130)
    GUI.AutoFarmCB.Color = Color3.fromRGB(60, 60, 60)
    GUI.AutoFarmCB.Filled = true
    GUI.AutoFarmCB.Visible = true
    GUI.AutoFarmCB.ZIndex = 11

    GUI.AutoFarmLabel = Drawing.new("Text")
    GUI.AutoFarmLabel.Text = "Авто-сбор монет"
    GUI.AutoFarmLabel.Size = 14
    GUI.AutoFarmLabel.Color = Color3.fromRGB(200, 200, 200)
    GUI.AutoFarmLabel.Position = Vector2.new(132, 131)
    GUI.AutoFarmLabel.Visible = true
    GUI.AutoFarmLabel.ZIndex = 11

    -- Checkbox: God Mode
    GUI.GodModeCB = Drawing.new("Square")
    GUI.GodModeCB.Size = Vector2.new(16, 16)
    GUI.GodModeCB.Position = Vector2.new(110, 155)
    GUI.GodModeCB.Color = Color3.fromRGB(60, 60, 60)
    GUI.GodModeCB.Filled = true
    GUI.GodModeCB.Visible = true
    GUI.GodModeCB.ZIndex = 11

    GUI.GodModeLabel = Drawing.new("Text")
    GUI.GodModeLabel.Text = "Режим Бога"
    GUI.GodModeLabel.Size = 14
    GUI.GodModeLabel.Color = Color3.fromRGB(200, 200, 200)
    GUI.GodModeLabel.Position = Vector2.new(132, 156)
    GUI.GodModeLabel.Visible = true
    GUI.GodModeLabel.ZIndex = 11

    -- Slider: Speed
    GUI.SpeedSliderBG = Drawing.new("Square")
    GUI.SpeedSliderBG.Size = Vector2.new(120, 4)
    GUI.SpeedSliderBG.Position = Vector2.new(110, 185)
    GUI.SpeedSliderBG.Color = Color3.fromRGB(50, 50, 50)
    GUI.SpeedSliderBG.Filled = true
    GUI.SpeedSliderBG.Visible = true
    GUI.SpeedSliderBG.ZIndex = 11

    GUI.SpeedSliderFill = Drawing.new("Square")
    GUI.SpeedSliderFill.Size = Vector2.new(24, 4) -- Will update
    GUI.SpeedSliderFill.Position = Vector2.new(110, 185)
    GUI.SpeedSliderFill.Color = Color3.fromRGB(0, 170, 255)
    GUI.SpeedSliderFill.Filled = true
    GUI.SpeedSliderFill.Visible = true
    GUI.SpeedSliderFill.ZIndex = 12

    GUI.SpeedSliderKnob = Drawing.new("Square")
    GUI.SpeedSliderKnob.Size = Vector2.new(8, 12)
    GUI.SpeedSliderKnob.Position = Vector2.new(118, 181)
    GUI.SpeedSliderKnob.Color = Color3.fromRGB(255, 255, 255)
    GUI.SpeedSliderKnob.Filled = true
    GUI.SpeedSliderKnob.Visible = true
    GUI.SpeedSliderKnob.ZIndex = 13

    GUI.SpeedLabel = Drawing.new("Text")
    GUI.SpeedLabel.Text = "Скорость фарма: 24"
    GUI.SpeedLabel.Size = 14
    GUI.SpeedLabel.Color = Color3.fromRGB(200, 200, 200)
    GUI.SpeedLabel.Position = Vector2.new(110, 192)
    GUI.SpeedLabel.Visible = true
    GUI.SpeedLabel.ZIndex = 11

    -- Coins Counter
    GUI.CoinsLabel = Drawing.new("Text")
    GUI.CoinsLabel.Text = "Монет собрано: 0"
    GUI.CoinsLabel.Size = 14
    GUI.CoinsLabel.Color = Color3.fromRGB(200, 200, 200)
    GUI.CoinsLabel.Position = Vector2.new(110, 215)
    GUI.CoinsLabel.Visible = true
    GUI.CoinsLabel.ZIndex = 11

    -- State Variables
    GUI.AutoFarmEnabled = false
    GUI.GodModeEnabled = false
    GUI.SpeedValue = 24
    GUI.CoinsCollected = 0

    -- Dragging logic
    local dragging = false
    local dragStart = nil
    local winStart = nil

    GUI.Window.InputBegan = function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            winStart = GUI.Window.Position
        end
    end

    GUI.Window.InputEnded = function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end

    GUI.Window.MouseMoved = function(input)
        if dragging then
            local delta = input.Position - dragStart
            GUI.Window.Position = winStart + delta
            GUI.Border.Position = GUI.Window.Position - Vector2.new(1, 1)
        end
    end

    -- Slider interaction
    GUI.SpeedSliderKnob.InputBegan = function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local moveCon
            moveCon = UserInputService.InputChanged:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseMovement then
                    local mousePos = inp.Position.X
                    local sliderMin = 110
                    local sliderMax = 230
                    local clamped = math.clamp(mousePos, sliderMin, sliderMax)
                    local percent = (clamped - sliderMin) / (sliderMax - sliderMin)
                    GUI.SpeedValue = math.floor(16 + percent * (100 - 16))
                    GUI.SpeedSliderFill.Size = Vector2.new(clamped - sliderMin, 4)
                    GUI.SpeedSliderKnob.Position = Vector2.new(clamped - 4, 181)
                    GUI.SpeedLabel.Text = "Скорость фарма: " .. GUI.SpeedValue
                end
            end)
            local endCon
            endCon = UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                    moveCon:Disconnect()
                    endCon:Disconnect()
                end
            end)
        end
    end

    -- Checkbox toggles
    GUI.AutoFarmCB.InputBegan = function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            GUI.AutoFarmEnabled = not GUI.AutoFarmEnabled
            GUI.AutoFarmCB.Color = GUI.AutoFarmEnabled and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 60)
            if not GUI.AutoFarmEnabled then
                if Hum and Hum.Parent then
                    Hum.WalkSpeed = 16
                end
            end
        end
    end

    GUI.GodModeCB.InputBegan = function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            GUI.GodModeEnabled = not GUI.GodModeEnabled
            GUI.GodModeCB.Color = GUI.GodModeEnabled and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(60, 60, 60)
        end
    end

    -- Connect inputs
    GUI.Window.Visible = true
end

CreateGUI()

-- =================== ANTI-CHEAT BYPASS ===================
local oldNamecall
local oldIndex

oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local args = {...}
    local method = getnamecallmethod()
    if checkcaller() then
        if method == "FireServer" and tostring(self) == "Replicator" then
            -- Block suspicious remotes
            return
        end
    end
    return oldNamecall(self, ...)
end)

oldIndex = hookmetamethod(game, "__index", function(self, key)
    if checkcaller() then
        if key == "WalkSpeed" or key == "JumpPower" then
            if LP.Character and self == LP.Character:FindFirstChild("Humanoid") then
                if GUI.AutoFarmEnabled then
                    if key == "WalkSpeed" then
                        return GUI.SpeedValue
                    end
                end
            end
        end
        if key == "Health" then
            if GUI.GodModeEnabled and LP.Character and self == LP.Character:FindFirstChild("Humanoid") then
                return 100
            end
        end
    end
    return oldIndex(self, key)
end)

-- =================== AUTO FARM LOGIC ===================
local function findCoin()
    local bestCoin = nil
    local bestDist = math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.CanCollide == false and obj.Transparency > 0.3 then
            local name = obj.Name:lower()
            if name:find("coin") or name:find("_ground") or name:find("drop") then
                if LP.Character and HRP then
                    local dist = (HRP.Position - obj.Position).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        bestCoin = obj
                    end
                end
            end
        end
    end
    return bestCoin
end

local function collectCoin(coin)
    if not coin or not coin.Parent then return end
    if not HRP then return end
    local dist = (HRP.Position - coin.Position).Magnitude
    if dist > 200 then return end
    local tweenTime = dist / (GUI.SpeedValue * 1.5)
    if tweenTime > 0.5 then tweenTime = 0.5 end
    local tween = TweenService:Create(HRP, TweenInfo.new(tweenTime, Enum.EasingStyle.Linear), {CFrame = coin.CFrame})
    tween:Play()
    tween.Completed:Wait()
    GUI.CoinsCollected = GUI.CoinsCollected + 1
    GUI.CoinsLabel.Text = "Монет собрано: " .. GUI.CoinsCollected
end

local function killerCheck()
    if not LP.Character or not HRP then return end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character:FindFirstChild("HumanoidRootPart") then
            local enemyHRP = player.Character.HumanoidRootPart
            local enemyHum = player.Character.Humanoid
            if enemyHum.Health > 0 then
                -- Try to detect killer by holding knife (usually has a tool named 'Knife' or similar)
                local hasKnife = false
                for _, tool in ipairs(player.Character:GetChildren()) do
                    if tool:IsA("Tool") and (tool.Name:lower():find("knife") or tool.Name:lower():find("blade")) then
                        hasKnife = true
                        break
                    end
                end
                if hasKnife then
                    local dist = (HRP.Position - enemyHRP.Position).Magnitude
                    if dist < 15 then
                        -- Teleport away
                        local safePos = HRP.Position + Vector3.new(math.random(-30, 30), 0, math.random(-30, 30))
                        HRP.CFrame = CFrame.new(safePos)
                    end
                end
            end
        end
    end
end

-- =================== MAIN LOOPS ===================
task.spawn(function()
    while task.wait(0.1) do
        if GUI.AutoFarmEnabled and LP.Character and HRP and Hum and Hum.Health > 0 then
            Hum.WalkSpeed = GUI.SpeedValue
            local coin = findCoin()
            if coin then
                collectCoin(coin)
            end
            killerCheck()
        else
            if Hum and Hum.Parent then
                Hum.WalkSpeed = 16
            end
            task.wait(0.5)
        end
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if GUI.GodModeEnabled and LP.Character and Hum then
            if Hum.Health < 100 then
                Hum.Health = 100
            end
            -- God mode via setfflag / humanoid state fix
            if Hum:GetState() == Enum.HumanoidStateType.Dead then
                LP.Character:BreakJoints()
            end
        end
    end
end)

-- Character reconnection
LP.CharacterAdded:Connect(function(newChar)
    Char = newChar
    HRP = Char:WaitForChild("HumanoidRootPart")
    Hum = Char:WaitForChild("Humanoid")
    task.wait(1)
end)

LP.CharacterRemoving:Connect(function()
    Char = nil
    HRP = nil
    Hum = nil
end)

rconsoleprint("[MM2 AutoFarm Pro] Загружено. Удачи!")
```
