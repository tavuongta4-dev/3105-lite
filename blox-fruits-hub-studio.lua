--[[
    Blox Fruits Hub - Roblox Studio UI Edition
    PC + Mobile friendly UI scaffold for an experience you own or are authorized to edit.

    This file intentionally contains UI/settings only.
    It does not include executor APIs, automated farming, hidden RemoteEvent calls,
    anti-AFK evasion, or unauthorized teleport/combat automation.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
    AutoFarm = false,
    AutoStats = false,
    AntiAFK = false,
    WeaponCategory = "Melee",
    SelectedStat = "Melee",
}

local COLORS = {
    Background = Color3.fromRGB(24, 26, 32),
    Surface = Color3.fromRGB(36, 39, 48),
    SurfaceActive = Color3.fromRGB(46, 105, 78),
    Accent = Color3.fromRGB(255, 204, 77),
    Text = Color3.fromRGB(235, 235, 235),
    Muted = Color3.fromRGB(165, 170, 180),
}

local oldGui = playerGui:FindFirstChild("CustomBFHub")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "CustomBFHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function corner(instance, radius)
    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, radius or 8)
    uiCorner.Parent = instance
end

local function makeDraggable(handle, target)
    local dragging = false
    local dragStart
    local startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = target.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleMenu"
toggleButton.Size = UDim2.fromOffset(82, 36)
toggleButton.Position = UDim2.new(0, 16, 0.25, 0)
toggleButton.BackgroundColor3 = COLORS.Accent
toggleButton.TextColor3 = COLORS.Background
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 13
toggleButton.Text = "BF HUB"
toggleButton.Parent = gui
corner(toggleButton, 8)
makeDraggable(toggleButton, toggleButton)

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(390, 340)
main.Position = UDim2.new(0.5, -195, 0.5, -170)
main.BackgroundColor3 = COLORS.Background
main.BorderSizePixel = 0
main.Parent = gui
corner(main, 10)
makeDraggable(main, main)

toggleButton.Activated:Connect(function()
    main.Visible = not main.Visible
end)

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -24, 0, 38)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "BLOX FRUITS HUB  |  STUDIO"
title.TextColor3 = COLORS.Accent
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -24, 0, 20)
subtitle.Position = UDim2.fromOffset(12, 35)
subtitle.BackgroundTransparency = 1
subtitle.Text = "UI scaffold — connect only to your own game systems"
subtitle.TextColor3 = COLORS.Muted
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = main

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Settings"
scroll.Size = UDim2.new(1, -20, 1, -68)
scroll.Position = UDim2.fromOffset(10, 60)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 7)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

local function addSection(labelText)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -8, 0, 24)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = COLORS.Accent
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = scroll
    return label
end

local function addToggle(labelText, configKey)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -8, 0, 36)
    button.BackgroundColor3 = COLORS.Surface
    button.TextColor3 = COLORS.Text
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 12
    button.Parent = scroll
    corner(button, 7)

    local function refresh()
        local enabled = CONFIG[configKey]
        button.Text = labelText .. ": " .. (enabled and "ON" or "OFF")
        button.BackgroundColor3 = enabled and COLORS.SurfaceActive or COLORS.Surface
    end

    button.Activated:Connect(function()
        CONFIG[configKey] = not CONFIG[configKey]
        refresh()
    end)

    refresh()
end

local function addSelector(labelText, configKey, values)
    local index = 1
    for i, value in ipairs(values) do
        if value == CONFIG[configKey] then
            index = i
            break
        end
    end

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -8, 0, 36)
    button.BackgroundColor3 = COLORS.Surface
    button.TextColor3 = COLORS.Text
    button.Font = Enum.Font.Gotham
    button.TextSize = 12
    button.Parent = scroll
    corner(button, 7)

    local function refresh()
        button.Text = labelText .. ": " .. values[index]
    end

    button.Activated:Connect(function()
        index = (index % #values) + 1
        CONFIG[configKey] = values[index]
        refresh()
    end)

    refresh()
end

addSection("LOCAL UI SETTINGS")
addToggle("Auto Farm UI state", "AutoFarm")
addToggle("Auto Stats UI state", "AutoStats")
addToggle("Anti-AFK UI state", "AntiAFK")

addSection("SELECTIONS")
addSelector("Weapon category", "WeaponCategory", {
    "Melee",
    "Sword",
    "Blox Fruit",
})

addSelector("Stat selection", "SelectedStat", {
    "Melee",
    "Defense",
    "Sword",
    "Gun",
    "Demon Fruit",
})

addSection("ISLAND DESTINATIONS")
local islandNames = {
    "Starter Island",
    "Jungle",
    "Pirate Village",
    "Desert",
    "Frozen Village",
    "Marine Fortress",
    "Skylands",
    "Prison",
    "Magma Village",
    "Fountain City",
    "Kingdom of Rose",
    "Cafe",
    "Green Zone",
    "Graveyard",
    "Snow Mountain",
    "Hot and Cold",
    "Cursed Ship",
    "Ice Castle",
    "Forgotten Island",
    "Port Town",
    "Hydra Island",
    "Great Tree",
    "Floating Turtle",
    "Castle on the Sea",
    "Haunted Castle",
    "Sea of Treats",
    "Tiki Outpost",
}

for _, islandName in ipairs(islandNames) do
    local row = Instance.new("TextLabel")
    row.Size = UDim2.new(1, -8, 0, 30)
    row.BackgroundColor3 = COLORS.Surface
    row.TextColor3 = COLORS.Muted
    row.Font = Enum.Font.Gotham
    row.TextSize = 11
    row.Text = islandName .. "  — destination entry"
    row.Parent = scroll
    corner(row, 6)
end

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -16, 0, 24)
footer.BackgroundTransparency = 1
footer.Text = "Settings are UI-only; implement authorized game logic server-side."
footer.TextColor3 = COLORS.Muted
footer.Font = Enum.Font.Gotham
footer.TextSize = 9
footer.TextWrapped = true
footer.Parent = scroll
