
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local target = nil

-- GUI меню
local gui = Instance.new("ScreenGui")
gui.Parent = player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 220)
frame.Position = UDim2.new(0.5, -130, 0.5, -110)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.BackgroundTransparency = 0.15
frame.BorderColor3 = Color3.fromRGB(255, 50, 50)
frame.BorderSizePixel = 2
frame.Active = true
frame.Draggable = true
frame.Parent = gui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "👸 PRINCESS KILLER"
title.TextColor3 = Color3.fromRGB(255, 0, 200)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Список игроков
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(0, 230, 0, 90)
list.Position = UDim2.new(0, 15, 0, 35)
list.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
list.BackgroundTransparency = 0.3
list.BorderColor3 = Color3.fromRGB(255, 255, 255)
list.BorderSizePixel = 1
list.Parent = frame

-- Кнопка "Убить"
local killBtn = Instance.new("TextButton")
killBtn.Size = UDim2.new(0, 220, 0, 30)
killBtn.Position = UDim2.new(0, 20, 0, 135)
killBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
killBtn.Text = "🔪 УБИТЬ"
killBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
killBtn.TextScaled = true
killBtn.Font = Enum.Font.GothamBold
killBtn.Parent = frame

-- Кнопка "Отправить в полёт"
local flyBtn = Instance.new("TextButton")
flyBtn.Size = UDim2.new(0, 220, 0, 30)
flyBtn.Position = UDim2.new(0, 20, 0, 170)
flyBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
flyBtn.Text = "🚀 В ПОЛЁТ"
flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyBtn.TextScaled = true
flyBtn.Font = Enum.Font.GothamBold
flyBtn.Parent = frame

-- Обновление списка игроков
local function updateList()
    for _, child in pairs(list:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    local y = 0
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= player then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, 210, 0, 25)
            btn.Position = UDim2.new(0, 10, 0, y)
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
            btn.Text = p.Name
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextScaled = true
            btn.Font = Enum.Font.Gotham
            btn.Parent = list
            btn.MouseButton1Click:Connect(function()
                target = p
                for _, b in pairs(list:GetChildren()) do
                    if b:IsA("TextButton") then
                        b.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
                    end
                end
                btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            end)
            y = y + 30
        end
    end
    list.CanvasSize = UDim2.new(0, 0, 0, y)
end

-- 🔥 Функция убийства (для Princess Tycoon)
local function killPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local char = targetPlayer.Character
    
    -- Ищем Humanoid
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        -- Устанавливаем здоровье в 0 (принудительно)
        humanoid.Health = 0
        -- Наносим урон больше чем здоровье (на всякий случай)
        humanoid:TakeDamage(200)
    end
    
    -- Ищем все части тела и уничтожаем их
    for _, part in pairs(char:GetChildren()) do
        if part:IsA("BasePart") then
            part:Destroy()
        end
    end
    
    -- Взрыв для эффекта
    local torso = char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    if torso then
        local exp = Instance.new("Explosion")
        exp.Position = torso.Position
        exp.BlastRadius = 10
        exp.BlastPressure = 100000
        exp.Parent = workspace
    end
    
    -- Удаляем персонажа через 0.5 секунды
    game:GetService("Debris"):AddItem(char, 0.5)
end

-- 🚀 Функция отправки в полёт
local function flyAway(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local char = targetPlayer.Character
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if hrp then
        local randomDir = Vector3.new(math.random(-100, 100), 500, math.random(-100, 100))
        hrp.Velocity = randomDir * 10
        hrp.CFrame = CFrame.new(hrp.Position + randomDir * 50)
        local bf = Instance.new("BodyForce")
        bf.Force = Vector3.new(0, 100000, 0)
        bf.Parent = hrp
        game:GetService("Debris"):AddItem(bf, 2)
    end
    local exp = Instance.new("Explosion")
    exp.Position = hrp.Position
    exp.BlastRadius = 5
    exp.BlastPressure = 0
    exp.Parent = workspace
end

-- Подключение кнопок
killBtn.MouseButton1Click:Connect(function()
    if target then killPlayer(target) end
end)

flyBtn.MouseButton1Click:Connect(function()
    if target then flyAway(target) end
end)

-- 🎯 Ручной режим: наводишь на цель и жмёшь X
mouse.KeyDown:Connect(function(key)
    if key == "x" then
        local hit = mouse.Target
        if hit then
            local char = hit.Parent
            if char and char:FindFirstChildOfClass("Humanoid") then
                local humanoid = char:FindFirstChildOfClass("Humanoid")
                humanoid.Health = 0
                humanoid:TakeDamage(200)
                for _, part in pairs(char:GetChildren()) do
                    if part:IsA("BasePart") then
                        part:Destroy()
                    end
                end
                game:GetService("Debris"):AddItem(char, 0.5)
            end
        end
    end
end)

-- Обновление списка
game.Players.PlayerAdded:Connect(updateList)
game.Players.PlayerRemoving:Connect(updateList)
updateList()

print("👸 Princess Tycoon скрипт загружен! Выбери игрока или жми X для ручного убийства.")
]])()
