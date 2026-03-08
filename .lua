local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

-- Создаем GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TeleportSystem"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local tpButton = Instance.new("TextButton")
tpButton.Size = UDim2.new(0, 120, 0, 50)
tpButton.Position = UDim2.new(0.5, 70, 0.5, 0) -- Рядом с твоими кнопками
tpButton.Text = "ТП (RAND)"
tpButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
tpButton.TextColor3 = Color3.new(1, 1, 1)
tpButton.Font = Enum.Font.SourceSansBold
tpButton.TextSize = 18
tpButton.Parent = screenGui

---------------------------------------------------------
-- ФУНКЦИЯ ТЕЛЕПОРТА
---------------------------------------------------------
local function teleportToRandom()
    local allPlayers = Players:GetPlayers()
    local targets = {}

    for _, p in pairs(allPlayers) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(targets, p)
        end
    end

    if #targets > 0 then
        local randomTarget = targets[math.random(1, #targets)]
        local targetPos = randomTarget.Character.HumanoidRootPart.Position
        
        -- Телепортация с небольшим отступом сверху, чтобы не застрять в текстурах
        player.Character.HumanoidRootPart.CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))
        
        tpButton.Text = "УЛЕТЕЛ! ✅"
        task.wait(1)
        tpButton.Text = "ТП (RAND)"
    else
        tpButton.Text = "НЕТ ЦЕЛЕЙ ❌"
        task.wait(1)
        tpButton.Text = "ТП (RAND)"
    end
end

---------------------------------------------------------
-- ЛОГИКА ЗАЖАТИЯ И ПЕРЕМЕЩЕНИЯ (2.5 сек)
---------------------------------------------------------
local dragging = false
local canMove = false
local holdTimer = 0
local dragStart, startPos
local holdDuration = 2.5

tpButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local currentHold = tick()
        holdTimer = currentHold
        canMove = false
        
        -- Визуал зарядки
        TweenService:Create(tpButton, TweenInfo.new(holdDuration, Enum.EasingStyle.Linear), {
            BackgroundColor3 = Color3.fromRGB(255, 150, 0) -- Оранжевый при зажатии
        }):Play()

        task.delay(holdDuration, function()
            if holdTimer == currentHold then
                canMove = true
                tpButton.BackgroundColor3 = Color3.fromRGB(0, 255, 150) -- Зеленый: можно тащить
                tpButton.Text = "ТАЩИ!"
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if canMove and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        if not dragging then
            dragging = true
            dragStart = input.Position
            startPos = tpButton.Position
        end

        local delta = input.Position - dragStart
        tpButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

tpButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        -- Если отпустили быстро (меньше 2.5 сек) — это просто ТП
        if not canMove then
            teleportToRandom()
        end
        
        -- Сброс
        holdTimer = 0
        dragging = false
        canMove = false
        tpButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        tpButton.Text = "ТП (RAND)"
    end
end)

print("Скрипт на ТП готов. Быстрый клик = телепорт, зажим 2.5 сек = перенос кнопки. 🚀")
