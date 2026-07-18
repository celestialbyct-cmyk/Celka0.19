--[[
    Celka Client v1.0
    - Исправлено отображение на телефоне (PlayerGui)
    - Убрана смена цвета (фиксированный зеленый)
    - Добавлена красивая ватермарка
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Переменные состояния
local espEnabled = false
local guiVisible = true

-- Основное GUI (перенесено в PlayerGui для работы на телефоне)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CelkaClientGUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true -- Важно для мобильных устройств!
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Главное окно (уменьшили размер, так как убрали кнопки цветов)
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 180)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -90)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(0, 150, 255)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
titleBar.BackgroundTransparency = 0.5
titleBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -40, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Celka Client" -- Изменено название
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 30, 1, 0)
closeButton.Position = UDim2.new(1, -30, 0, 0)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 16
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = titleBar
closeButton.Activated:Connect(function()
    guiVisible = false
    mainFrame.Visible = false
end)

-- Содержимое
local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -30)
content.Position = UDim2.new(0, 0, 0, 30)
content.BackgroundTransparency = 1
content.Parent = mainFrame

-- Кнопка ESP (обновлена позиция)
local espButton = Instance.new("TextButton")
espButton.Size = UDim2.new(0, 150, 0, 40)
espButton.Position = UDim2.new(0.5, -75, 0.5, -40)
espButton.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
espButton.Text = "Включить ESP"
espButton.TextColor3 = Color3.fromRGB(255, 255, 255)
espButton.TextSize = 14
espButton.Font = Enum.Font.Gotham
espButton.Parent = content
espButton.Activated:Connect(function()
    espEnabled = not espEnabled
    espButton.Text = espEnabled and "Выключить ESP" or "Включить ESP"
    espButton.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(40, 40, 60)
end)

-- Кнопка скрыть GUI (обновлена позиция)
local hideButton = Instance.new("TextButton")
hideButton.Size = UDim2.new(0, 120, 0, 30)
hideButton.Position = UDim2.new(0.5, -60, 0.5, 30)
hideButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
hideButton.Text = "Скрыть GUI"
hideButton.TextColor3 = Color3.fromRGB(255, 255, 255)
hideButton.TextSize = 14
hideButton.Font = Enum.Font.Gotham
hideButton.Parent = content
hideButton.Activated:Connect(function()
    guiVisible = false
    mainFrame.Visible = false
end)

-- Мобильная кнопка открытия (шестеренка в левом углу)
local mobileToggleButton = Instance.new("TextButton")
mobileToggleButton.Size = UDim2.new(0, 60, 0, 60)
mobileToggleButton.Position = UDim2.new(0.02, 0, 0.12, 0)
mobileToggleButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
mobileToggleButton.BackgroundTransparency = 0.2
mobileToggleButton.Text = "⚙"
mobileToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
mobileToggleButton.TextSize = 35
mobileToggleButton.Font = Enum.Font.GothamBold
mobileToggleButton.BorderSizePixel = 3
mobileToggleButton.BorderColor3 = Color3.fromRGB(0, 200, 255)
mobileToggleButton.Parent = screenGui
local cornerMobile = Instance.new("UICorner")
cornerMobile.CornerRadius = UDim.new(1, 0)
cornerMobile.Parent = mobileToggleButton
mobileToggleButton.Activated:Connect(function()
    guiVisible = not guiVisible
    mainFrame.Visible = guiVisible
end)

-- ESP: вращающаяся иконка, фиксированный зеленый цвет
local espObjects = {}
local function createEspBox(player)
    if espObjects[player] then return end
    
    local box = Instance.new("ImageLabel")
    box.Size = UDim2.new(0, 50, 0, 50) 
    box.BackgroundTransparency = 1
    box.Image = "rbxassetid://12805040026" 
    box.ImageColor3 = Color3.fromRGB(57, 255, 20) -- Фиксированный ярко-зелёный цвет
    box.ImageTransparency = 0.2 
    box.Visible = false
    box.ZIndex = 10 -- Поднимаем повыше, чтобы не перекрывалось
    box.Parent = screenGui

    -- Вращение иконки
    local rotation = 0
    local rotateConnection
    rotateConnection = RunService.RenderStepped:Connect(function()
        if box.Visible then
            rotation = (rotation + 2) % 360
            box.Rotation = rotation
        end
    end)

    espObjects[player] = {
        Box = box,
        RotationConnection = rotateConnection
    }
end

local function updateEsp()
    for player, data in pairs(espObjects) do
        local shouldShow = false
        if espEnabled and player ~= LocalPlayer then
            local character = player.Character
            if character then
                local rootPart = character:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    -- Смещение вверх 4.0
                    local worldPos = rootPart.Position + Vector3.new(0, 4.0, 0)
                    local screenPos, onScreen = Camera:WorldToViewportPoint(worldPos)
                    if onScreen and screenPos.Z > 0 then
                        shouldShow = true
                        local distance = (Camera.CFrame.Position - rootPart.Position).Magnitude
                        local size = math.clamp(70 / (distance + 1) * 20, 15, 60)
                        data.Box.Size = UDim2.new(0, size, 0, size)
                        data.Box.Position = UDim2.new(0, screenPos.X - size/2, 0, screenPos.Y - size/2)
                    end
                end
            end
        end
        data.Box.Visible = shouldShow
    end
end

-- Создать для всех игроков
for _, player in ipairs(Players:GetPlayers()) do
    createEspBox(player)
end

Players.PlayerAdded:Connect(function(player)
    createEspBox(player)
end)

Players.PlayerRemoving:Connect(function(player)
    if espObjects[player] then
        espObjects[player].Box:Destroy()
        espObjects[player].RotationConnection:Disconnect()
        espObjects[player] = nil
    end
end)

RunService.RenderStepped:Connect(updateEsp)

-- Горячая клавиша Insert (только для ПК)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.Insert then
        guiVisible = not guiVisible
        mainFrame.Visible = guiVisible
    end
end)

-- ============================================
-- ДОБАВЛЕНА КРАСИВАЯ ВАТЕРМАРКА
-- ============================================
local watermarkGui = Instance.new("ScreenGui")
watermarkGui.Name = "CelkaWatermark"
watermarkGui.ResetOnSpawn = false
watermarkGui.IgnoreGuiInset = true -- Для корректной работы на телефоне
watermarkGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local watermarkFrame = Instance.new("Frame")
watermarkFrame.AnchorPoint = Vector2.new(1, 0) -- Привязка к правому краю
watermarkFrame.Position = UDim2.new(1, -15, 0, 20) -- Отступ справа и сверху
watermarkFrame.Size = UDim2.new(0, 180, 0, 40)
watermarkFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
watermarkFrame.BackgroundTransparency = 0.4
watermarkFrame.BorderSizePixel = 0
watermarkFrame.Parent = watermarkGui

-- Закругленные края ватермарки
local wmCorner = Instance.new("UICorner")
wmCorner.CornerRadius = UDim.new(0, 12)
wmCorner.Parent = watermarkFrame

-- Светлая обводка ватермарки
local wmStroke = Instance.new("UIStroke")
wmStroke.Color = Color3.fromRGB(0, 200, 255)
wmStroke.Thickness = 1.5
wmStroke.Transparency = 0.5
wmStroke.Parent = watermarkFrame

-- Текст ватермарки
local wmLabel = Instance.new("TextLabel")
wmLabel.Size = UDim2.new(1, 0, 1, 0)
wmLabel.BackgroundTransparency = 1
wmLabel.Text = "Celka Client"
wmLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
wmLabel.TextSize = 16
wmLabel.Font = Enum.Font.GothamBold
wmLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
wmLabel.TextStrokeTransparency = 0.4
wmLabel.Parent = watermarkFrame

print("Celka Client v1.0 успешно загружен! (Работает на телефоне)")
