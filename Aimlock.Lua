-- AIMLOCK Script с меню (для Roblox, используй в executor типа Synapse/Krnl/Solara)
-- Нажми INSERT для открытия/закрытия меню

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/Library.lua"))()
local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/addons/SaveManager.lua"))()

local Window = Library:CreateWindow({
    Title = 'AimLock + Menu',
    Center = true,
    AutoShow = true,
})

local Tabs = {
    Main = Window:AddTab('Main'),
}

local AimlockTab = Tabs.Main:AddLeftGroupbox('AimLock Settings')

local aimlockEnabled = false
local targetPart = "Head"
local smoothness = 0.5
local fovRadius = 150
local teamCheck = true

local camera = workspace.CurrentCamera
local localPlayer = game.Players.LocalPlayer

-- Основная функция AimLock
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    
    for _, player in pairs(game.Players:GetPlayers()) do
        if player \~= localPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if not teamCheck or (player.Team \~= localPlayer.Team) then
                local humanoid = player.Character:FindFirstChild("Humanoid")
                if humanoid and humanoid.Health > 0 then
                    local screenPos, onScreen = camera:WorldToViewportPoint(player.Character[targetPart].Position)
                    if onScreen then
                        local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)).Magnitude
                        if distance < fovRadius and distance < shortestDistance then
                            shortestDistance = distance
                            closestPlayer = player
                        end
                    end
                end
            end
        end
    end
    return closestPlayer
end

game:GetService("RunService").RenderStepped:Connect(function()
    if not aimlockEnabled then return end
    
    local target = getClosestPlayer()
    if target and target.Character and target.Character:FindFirstChild(targetPart) then
        local targetPos = target.Character[targetPart].Position
        local currentCFrame = camera.CFrame
        camera.CFrame = currentCFrame:Lerp(CFrame.new(currentCFrame.Position, targetPos), smoothness)
    end
end)

-- Настройки в меню
AimlockTab:AddToggle('AimlockToggle', {
    Text = 'Включить AimLock',
    Default = false,
    Callback = function(Value)
        aimlockEnabled = Value
    end
})

AimlockTab:AddDropdown('TargetPart', {
    Text = 'Цель',
    Default = 'Head',
    Values = {'Head', 'HumanoidRootPart', 'UpperTorso', 'LowerTorso'},
    Callback = function(Value)
        targetPart = Value
    end
})

AimlockTab:AddSlider('Smoothness', {
    Text = 'Плавность',
    Default = 0.5,
    Min = 0.1,
    Max = 1,
    Rounding = 1,
    Callback = function(Value)
        smoothness = Value
    end
})

AimlockTab:AddSlider('FOV', {
    Text = 'Радиус FOV',
    Default = 150,
    Min = 50,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        fovRadius = Value
    end
})

AimlockTab:AddToggle('TeamCheck', {
    Text = 'Проверять команду',
    Default = true,
    Callback = function(Value)
        teamCheck = Value
    end
})

-- Кнопка для быстрого toggle
AimlockTab:AddButton({
    Text = 'Toggle AimLock (горячая клавиша)',
    Func = function()
        aimlockEnabled = not aimlockEnabled
        Library:Notify('AimLock ' .. (aimlockEnabled and 'ВКЛ' or 'ВЫКЛ'), 2)
    end
})

-- Меню открывается/закрывается по INSERT
Library.Keybind = Enum.KeyCode.Insert  -- ← Измени, если нужно

-- Дополнительно: FOV круг (опционально)
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 2
fovCircle.NumSides = 100
fovCircle.Radius = fovRadius
fovCircle.Filled = false
fovCircle.Transparency = 0.5
fovCircle.Color = Color3.fromRGB(255, 0, 0)
fovCircle.Visible = true

game:GetService("RunService").RenderStepped:Connect(function()
    fovCircle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    fovCircle.Radius = fovRadius
    fovCircle.Visible = aimlockEnabled
end)

Library:Notify('AimLock скрипт загружен! Нажми INSERT для меню.', 5)
