-- [[ FANTOM CLOTHING SCANNER // LIGHTWEIGHT EDITION ]] --

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

-- Настройки сканера
local Settings = {
    ShowDistance = true,
    UpdateInterval = 0.5,
    ScanRadius = 5000
}

local ScannerFolder = Instance.new("Folder")
ScannerFolder.Name = "FantomClothingScanner"
ScannerFolder.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Функция проверки: является ли объект одеждой (ищем промпт)
local function IsClothing(obj)
    -- Фильтруем мусор, оставляем только те объекты, которые можно "Купить"
    local prompt = obj:FindFirstChildOfClass("ProximityPrompt", true)
    if prompt then
        local action = string.lower(prompt.ActionText)
        local object = string.lower(prompt.ObjectText)
        if string.find(action, "купи") or string.find(object, "одежд") or string.find(object, "вещ") then
            return true
        end
    end
    return false
end

-- Функция создания маркера
local function CreateMarker(part)
    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = part:GetDebugId()
    Billboard.Size = UDim2.new(0, 150, 0, 50)
    Billboard.AlwaysOnTop = true
    Billboard.Parent = ScannerFolder
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = part.Name
    Label.TextColor3 = Color3.fromRGB(255, 255, 0) -- Ярко-желтый для видимости
    Label.TextStrokeTransparency = 0
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 12
    Label.Parent = Billboard
    
    task.spawn(function()
        while part and part.Parent and Billboard.Parent do
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (LocalPlayer.Character.HumanoidRootPart.Position - part.Position).Magnitude
                if dist < Settings.ScanRadius then
                    Billboard.Adornee = part
                    Label.Text = part.Name .. "\n(" .. math.floor(dist) .. "м)"
                    Billboard.Enabled = true
                else
                    Billboard.Enabled = false
                end
            end
            task.wait(Settings.UpdateInterval)
        end
        Billboard:Destroy()
    end)
end

-- Запуск сканирования
local function RunScanner()
    for _, v in pairs(Workspace:GetDescendants()) do
        if (v:IsA("Model") or v:IsA("Part")) and IsClothing(v) then
            CreateMarker(v)
        end
    end
end

-- Подписка на новые объекты (чтобы не пересканировать каждый раз)
Workspace.DescendantAdded:Connect(function(obj)
    if (obj:IsA("Model") or obj:IsA("Part")) and IsClothing(obj) then
        task.wait(0.5) -- Ждем загрузки промпта
        CreateMarker(obj)
    end
end)

RunScanner()
print("Сканер одежды Fantom успешно запущен!")
