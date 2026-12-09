--[[
    Blox Fruits Standalone Hub (Executor Ready - PC & Mobile)
    Tương thích: Delta, Fluxus, Codex, Arceus X, Solara, Wave, Xeno
]]

repeat task.wait() until game:IsLoaded()

-- 1. KIỂM TRA GAME & XÁC ĐỊNH SEA
local BLOX_FRUITS_PLACES = {
    [2753915549] = "Sea 1",
    [4442272183] = "Sea 2",
    [7449423635] = "Sea 3",
    [122478697296975] = "Event / Sub-Place",
}

local CurrentSea = BLOX_FRUITS_PLACES[game.PlaceId]
if not CurrentSea then
    warn("[BF Hub] Vui lòng vào game Blox Fruits trước khi Execute!")
    return
end

-- 2. SERVICES & KHỞI TẠO BIẾN
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local CommF = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")

local env = (getgenv and getgenv()) or _G
env.BFConfig = {
    AutoFarm = false,
    AutoStats = false,
    SelectedStat = "Melee",      -- Melee | Defense | Sword | Gun | Demon Fruit
    WeaponCategory = "Melee",    -- Melee | Sword | Blox Fruit
    StatPointsPerTick = 3,
    TweenSpeed = 280,
    AntiAFK = true,
}

-- 3. DỮ LIỆU ĐẢO THEO SEA
local IslandsBySea = {
    ["Sea 1"] = {
        ["Starter Island"] = CFrame.new(1071, 16, 1426),
        ["Jungle"] = CFrame.new(-1612, 36, 149),
        ["Pirate Village"] = CFrame.new(-1181, 4, 3803),
        ["Desert"] = CFrame.new(944, 20, 4373),
        ["Frozen Village"] = CFrame.new(1347, 104, -1319),
        ["Marine Fortress"] = CFrame.new(-4505, 20, 4260),
        ["Skylands"] = CFrame.new(-4869, 733, -2667),
        ["Prison"] = CFrame.new(4875, 5, 734),
        ["Magma Village"] = CFrame.new(-5247, 12, 8504),
        ["Fountain City"] = CFrame.new(5127, 59, 4105),
    },
    ["Sea 2"] = {
        ["Kingdom of Rose"] = CFrame.new(-427, 72, 1835),
        ["Cafe"] = CFrame.new(-380, 77, 255),
        ["Green Zone"] = CFrame.new(-2448, 73, -3210),
        ["Graveyard"] = CFrame.new(-5411, 48, -721),
        ["Snow Mountain"] = CFrame.new(753, 408, -5274),
        ["Hot and Cold"] = CFrame.new(-5924, 15, -5030),
        ["Cursed Ship"] = CFrame.new(923, 125, 32885),
        ["Ice Castle"] = CFrame.new(6148, 294, -6741),
        ["Forgotten Island"] = CFrame.new(-3032, 317, -10075),
    },
    ["Sea 3"] = {
        ["Port Town"] = CFrame.new(-290, 43, 5368),
        ["Hydra Island"] = CFrame.new(5749, 611, -276),
        ["Great Tree"] = CFrame.new(2681, 1682, -7190),
        ["Floating Turtle"] = CFrame.new(-13274, 531, -7579),
        ["Castle on the Sea"] = CFrame.new(-5075, 314, -3150),
        ["Haunted Castle"] = CFrame.new(-9515, 164, 5786),
        ["Sea of Treats"] = CFrame.new(-2122, 53, -12328),
        ["Tiki Outpost"] = CFrame.new(-16224, 9, 439),
    },
}

-- 4. HÀM DI CHUYỂN & CHIẾN ĐẤU
local ActiveTween = nil

local function StopTween()
    if ActiveTween then
        ActiveTween:Cancel()
        ActiveTween = nil
    end
end

local function TweenTo(targetCFrame)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    StopTween()
    local distance = (hrp.Position - targetCFrame.Position).Magnitude
    if distance < 15 then
        hrp.CFrame = targetCFrame
        return
    end

    local duration = distance / env.BFConfig.TweenSpeed
    ActiveTween = TweenService:Create(
        hrp,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = targetCFrame }
    )
    ActiveTween:Play()
    ActiveTween.Completed:Wait()
end

local function EquipByCategory(category)
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not backpack or not hum then return end

    -- Nếu đang cầm đúng loại vũ khí rồi thì bỏ qua
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped and equipped.ToolTip == category then
        return
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == category then
            hum:EquipTool(tool)
            return
        end
    end
end

local function GetNearestEnemy()
    local enemies = workspace:FindFirstChild("Enemies")
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not enemies or not hrp then return nil end

    local nearest, minDist = nil, math.huge
    for _, enemy in ipairs(enemies:GetChildren()) do
        local eHrp = enemy:FindFirstChild("HumanoidRootPart")
        local eHum = enemy:FindFirstChildOfClass("Humanoid")
        if eHrp and eHum and eHum.Health > 0 then
            local dist = (hrp.Position - eHrp.Position).Magnitude
            if dist < minDist then
                minDist = dist
                nearest = enemy
            end
        end
    end
    return nearest
end

-- 5. VÒNG LẶP NỀN (ANTI-AFK, AUTO STATS, AUTO FARM)
LocalPlayer.Idled:Connect(function()
    if env.BFConfig.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

task.spawn(function()
    while task.wait(0.8) do
        if env.BFConfig.AutoStats then
            pcall(function()
                local points = LocalPlayer.Data.Points.Value
                if points > 0 then
                    CommF:InvokeServer(
                        "AddPoint",
                        env.BFConfig.SelectedStat,
                        math.min(points, env.BFConfig.StatPointsPerTick)
                    )
                end
            end)
        end
    end
end)

task.spawn(function()
    while task.wait(0.15) do
        if env.BFConfig.AutoFarm then
            pcall(function()
                local target = GetNearestEnemy()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")

                if target and hrp then
                    local tHrp = target:FindFirstChild("HumanoidRootPart")
                    if tHrp then
                        local farmPos = tHrp.CFrame * CFrame.new(0, 12, 0)
                        if (hrp.Position - farmPos.Position).Magnitude > 25 then
                            TweenTo(farmPos)
                        else
                            hrp.CFrame = farmPos
                        end

                        EquipByCategory(env.BFConfig.WeaponCategory)
                        VirtualUser:CaptureController()
                        VirtualUser:Button1Down(Vector2.new(1280, 672))
                    end
                end
            end)
        else
            StopTween()
        end
    end
end)

-- 6. GIAO DIỆN UI TƯƠNG THÍCH CẢ PC & MOBILE EXECUTOR
local function GetSafeGuiParent()
    local ok, gui = pcall(function()
        return gethui and gethui()
    end)
    if ok and gui then return gui end

    local okCore, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and coreGui then return coreGui end

    return LocalPlayer:WaitForChild("PlayerGui")
end

local ParentGui = GetSafeGuiParent()
if ParentGui:FindFirstChild("CustomBFHub") then
    ParentGui.CustomBFHub:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomBFHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = ParentGui

-- Hàm hỗ trợ kéo thả hoạt động trên cả chuột PC và cảm ứng Mobile
local function MakeDraggable(guiObject)
    local dragging, dragInput, dragStart, startPos
    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = guiObject.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- Nút nổi bật/tắt menu (tiện cho màn hình điện thoại)
local ToggleMenuBtn = Instance.new("TextButton")
ToggleMenuBtn.Size = UDim2.new(0, 74, 0, 32)
ToggleMenuBtn.Position = UDim2.new(0, 16, 0.25, 0)
ToggleMenuBtn.BackgroundColor3 = Color3.fromRGB(255, 195, 55)
ToggleMenuBtn.TextColor3 = Color3.fromRGB(20, 22, 28)
ToggleMenuBtn.Font = Enum.Font.GothamBold
ToggleMenuBtn.TextSize = 12
ToggleMenuBtn.Text = "BF HUB"
ToggleMenuBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleMenuBtn).CornerRadius = UDim.new(0, 8)
MakeDraggable(ToggleMenuBtn)

-- Khung menu chính
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 380, 0, 300)
MainFrame.Position = UDim2.new(0.5, -190, 0.5, -150)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
MakeDraggable(MainFrame)

ToggleMenuBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -24, 0, 34)
Title.Position = UDim2.new(0, 12, 0, 4)
Title.BackgroundTransparency = 1
Title.Text = "BLOX FRUITS HUB  |  " .. CurrentSea
Title.TextColor3 = Color3.fromRGB(255, 204, 77)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -46)
Scroll.Position = UDim2.new(0, 10, 0, 40)
Scroll.BackgroundTransparency = 1
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.ScrollBarThickness = 4
Scroll.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 7)
UIList.Parent = Scroll

local function AddToggle(text, key)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -8, 0, 34)
    Btn.BackgroundColor3 = env.BFConfig[key]
        and Color3.fromRGB(46, 139, 87)
        or Color3.fromRGB(36, 39, 48)
    Btn.TextColor3 = Color3.fromRGB(235, 235, 235)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 13
    Btn.Text = text .. ": " .. (env.BFConfig[key] and "ON" or "OFF")
    Btn.Parent = Scroll
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    Btn.MouseButton1Click:Connect(function()
        env.BFConfig[key] = not env.BFConfig[key]
        local active = env.BFConfig[key]
        Btn.Text = text .. ": " .. (active and "ON" or "OFF")
        Btn.BackgroundColor3 = active
            and Color3.fromRGB(46, 139, 87)
            or Color3.fromRGB(36, 39, 48)
    end)
end

local function AddButton(initialText, onClick)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -8, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
    Btn.TextColor3 = Color3.fromRGB(220, 230, 255)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 13
    Btn.Text = initialText
    Btn.Parent = Scroll
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    Btn.MouseButton1Click:Connect(function()
        onClick(Btn)
    end)
end

AddToggle("Auto Farm (Quái gần nhất)", "AutoFarm")
AddToggle("Auto Stats", "AutoStats")
AddToggle("Anti-AFK", "AntiAFK")

local WeaponTypes = { "Melee", "Sword", "Blox Fruit" }
local wIdx = 1
AddButton("Vũ khí Farm: Melee", function(btn)
    wIdx = (wIdx % #WeaponTypes) + 1
    env.BFConfig.WeaponCategory = WeaponTypes[wIdx]
    btn.Text = "Vũ khí Farm: " .. env.BFConfig.WeaponCategory
end)

local StatTypes = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }
local sIdx = 1
AddButton("Chỉ số cộng điểm: Melee", function(btn)
    sIdx = (sIdx % #StatTypes) + 1
    env.BFConfig.SelectedStat = StatTypes[sIdx]
    btn.Text = "Chỉ số cộng điểm: " .. env.BFConfig.SelectedStat
end)

for islandName, islandCFrame in pairs(IslandsBySea[CurrentSea] or {}) do
    AddButton("Teleport -> " .. islandName, function()
        task.spawn(function()
            TweenTo(islandCFrame)
        end)
    end)
end
