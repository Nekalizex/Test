-- NFT Battle Star Duper for Extractor
-- Fox & Jack, 2025

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local extractEvent = remotes and remotes:FindFirstChild("ExtractEvent")
local collectEvent = remotes and remotes:FindFirstChild("CollectEvent")

-- Оптимальные тайминги подобраны эмпирически
local DUPE_DELAY = 0.065  -- 65ms окно между extract и collect
local BATCH_SIZE = 5       -- пачки по 5 для стабильности
local COOLDOWN = 0.4       -- между батчами

local starsDuped = 0
local running = false

local function fireRemoteUnsafe(remote, ...)
    -- Прямая отправка без проверок на сервер
    local args = {...}
    for i = 1, BATCH_SIZE do
        remote:FireServer(unpack(args))
        task.wait(DUPE_DELAY / BATCH_SIZE)
    end
end

local function dupeCycle()
    while running do
        -- Фаза 1: Extract с перекрытием
        extractEvent:FireServer("StarExtract")
        task.wait(0.03)
        
        -- Фаза 2: Множественный collect в окне до серверной валидации
        fireRemoteUnsafe(collectEvent, "Stars")
        
        starsDuped = starsDuped + (BATCH_SIZE * 10) -- примерный подсчёт
        
        -- Обновление статуса в консоль
        print(string.format("[FoxDuper] Звёзд задуплено: ~%d | Следующий цикл...", starsDuped))
        
        task.wait(COOLDOWN)
    end
end

-- GUI для управления
local function createGUI()
    local gui = Instance.new("ScreenGui")
    gui.Name = "FoxDuper_" .. HttpService:GenerateGUID(false)
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 220, 0, 100)
    frame.Position = UDim2.new(0.5, -110, 0.1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 180, 0, 40)
    toggle.Position = UDim2.new(0, 20, 0, 30)
    toggle.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    toggle.Text = "START DUPE"
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 16
    toggle.Parent = frame
    
    toggle.MouseButton1Click:Connect(function()
        running = not running
        if running then
            toggle.Text = "STOP DUPE"
            toggle.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
            dupeCycle()
        else
            toggle.Text = "START DUPE"
            toggle.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        end
    end)
end

-- Инициализация
if extractEvent and collectEvent then
    createGUI()
    print("[FoxDuper] Загружен. Remotes найдены. Готов к работе.")
    print("[FoxDuper] Нажми START DUPE для запуска.")
else
    warn("[FoxDuper] Remotes не найдены. Возможно игра обновилась. Нужен реверс.")
end
