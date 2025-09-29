-- SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer

-- STATES
local states = { Aimbot = false, ESP = false }

-- NOTIFICATION FUNCTION
local function notify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = 2
        })
    end)
end

-- ESP FUNCTION
local function doESP()
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("Head") then
            local esp = p.Character:FindFirstChild("ESP")
            if not esp then
                esp = Instance.new("BillboardGui", p.Character)
                esp.Name = "ESP"
                esp.Size = UDim2.new(0, 100, 0, 40)
                esp.AlwaysOnTop = true
                esp.Adornee = p.Character.Head

                local text = Instance.new("TextLabel", esp)
                text.Size = UDim2.new(1, 0, 1, 0)
                text.Text = p.Name
                text.TextScaled = true
                text.BackgroundTransparency = 1
                text.TextColor3 = (p.Team == player.Team) and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
            else
                local text = esp:FindFirstChildOfClass("TextLabel")
                if text then
                    text.TextColor3 = (p.Team == player.Team) and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
                end
            end
        end
    end
end

-- AIMBOT FUNCTION
local function doAimbot()
    if not states.Aimbot then return end
    local camera = workspace.CurrentCamera
    local closest, dist = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Team ~= player.Team and p.Character and p.Character:FindFirstChild("Head") then
            local pos, onScreen = camera:WorldToViewportPoint(p.Character.Head.Position)
            if onScreen then
                local diff = (Vector2.new(pos.X, pos.Y) - UIS:GetMouseLocation()).Magnitude
                if diff < dist then
                    dist = diff
                    closest = p
                end
            end
        end
    end
    if closest and closest.Character and closest.Character:FindFirstChild("Head") then
        camera.CFrame = CFrame.new(camera.CFrame.Position, closest.Character.Head.Position)
    end
end

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
    if states.ESP then doESP() end
    if states.Aimbot then doAimbot() end
end)

-- KEYBINDS
UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Z then
        states.ESP = not states.ESP
        notify("ESP", "ESP " .. (states.ESP and "включен" or "выключен"))
    elseif input.KeyCode == Enum.KeyCode.X then
        states.Aimbot = not states.Aimbot
        notify("Aimbot", "Aimbot " .. (states.Aimbot and "включен" or "выключен"))
    end
end)
