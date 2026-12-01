-- LUAHUB ULTIMATE - Client
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Place the "LUAHUB_Core" ModuleScript in ReplicatedStorage.
-- This client provides a customizable UI and crosshair for your own experience.
-- Smooth UI affects interface transitions; it does not increase monitor refresh rate.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Core = require(ReplicatedStorage:WaitForChild("LUAHUB_Core"))
local Config = Core.NewConfig()

local gui = Instance.new("ScreenGui")
gui.Name = "LUAHUB_ULTIMATE"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local theme = Core.GetTheme(Config.Theme)
local accentIndex = 1
local rainbowHue = 0
local dragging = false
local dragInput
local dragStart
local startPosition

local function tween(object, properties)
    local duration = Config.SmoothUI and Config.UIAnimationDuration or 0
    if duration <= 0 then
        for property, value in pairs(properties) do
            object[property] = value
        end
        return
    end

    TweenService:Create(
        object,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    ):Play()
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(390, 470)
main.Position = UDim2.new(0.5, -195, 0.5, -235)
main.BackgroundColor3 = theme.Background
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Config.Accent
mainStroke.Thickness = 1.5
mainStroke.Parent = main

local header = Instance.new("TextButton")
header.Name = "Header"
header.Size = UDim2.new(1, -16, 0, 48)
header.Position = UDim2.fromOffset(8, 8)
header.BackgroundColor3 = theme.Panel
header.Text = "LUAHUB ULTIMATE   •   CLIENT"
header.TextColor3 = theme.Text
header.Font = Enum.Font.GothamBold
header.TextSize = 15
header.AutoButtonColor = false
header.Parent = main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 8)
headerCorner.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -24, 0, 20)
subtitle.Position = UDim2.fromOffset(12, 60)
subtitle.BackgroundTransparency = 1
subtitle.Text = "CUSTOM UI  /  CROSSHAIR  /  APPEARANCE"
subtitle.TextColor3 = theme.Muted
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = main

local content = Instance.new("ScrollingFrame")
content.Name = "Settings"
content.Position = UDim2.fromOffset(12, 86)
content.Size = UDim2.new(1, -24, 1, -98)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.ScrollBarImageColor3 = Config.Accent
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.CanvasSize = UDim2.new()
content.Parent = main

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 7)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = content

local function makeSection(title)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -4, 0, 25)
    label.BackgroundTransparency = 1
    label.Text = string.upper(title)
    label.TextColor3 = Config.Accent
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.Parent = content
    return label
end

local function makeButton(title, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -4, 0, 36)
    button.BackgroundColor3 = theme.Button
    button.TextColor3 = theme.Text
    button.Text = title
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 12
    button.AutoButtonColor = true
    button.Parent = content

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    button.Activated:Connect(callback)
    return button
end

local function refreshTheme()
    theme = Core.GetTheme(Config.Theme)
    tween(main, {BackgroundColor3 = theme.Background})
    tween(header, {BackgroundColor3 = theme.Panel, TextColor3 = theme.Text})
    tween(subtitle, {TextColor3 = theme.Muted})
    tween(mainStroke, {Color = Config.Accent})
    content.ScrollBarImageColor3 = Config.Accent

    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("TextButton") then
            tween(child, {BackgroundColor3 = theme.Button, TextColor3 = theme.Text})
        elseif child:IsA("TextLabel") then
            if child.Text == string.upper("Crosshair") or child.Text == string.upper("Appearance") then
                tween(child, {TextColor3 = Config.Accent})
            else
                tween(child, {TextColor3 = theme.Muted})
            end
        end
    end
end

-- Crosshair drawing
local crosshairRoot = Instance.new("Frame")
crosshairRoot.Name = "Crosshair"
crosshairRoot.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairRoot.Position = UDim2.fromScale(0.5, 0.5)
crosshairRoot.Size = UDim2.fromOffset(0, 0)
crosshairRoot.BackgroundTransparency = 1
crosshairRoot.Visible = Config.CrosshairEnabled
crosshairRoot.ZIndex = 20
crosshairRoot.Parent = gui

local crosshairParts = {}

local function clearCrosshair()
    for _, part in ipairs(crosshairParts) do
        if part and part.Parent then
            part:Destroy()
        end
    end
    table.clear(crosshairParts)
end

local function addCrosshairPart(size, position, rotation)
    local part = Instance.new("Frame")
    part.AnchorPoint = Vector2.new(0.5, 0.5)
    part.Size = size
    part.Position = position
    part.Rotation = rotation or 0
    part.BorderSizePixel = 0
    part.BackgroundColor3 = Config.Accent
    part.BackgroundTransparency = Config.CrosshairOpacity
    part.ZIndex = 21
    part.Parent = crosshairRoot
    table.insert(crosshairParts, part)
    return part
end

local function updateCrosshair()
    clearCrosshair()
    crosshairRoot.Visible = Config.CrosshairEnabled
    if not Config.CrosshairEnabled then
        return
    end

    local size = Config.CrosshairSize
    local thickness = Config.CrosshairThickness
    local gap = Config.CrosshairGap
    local offset = gap / 2 + size / 2

    if Config.CrosshairStyle == "Dot" then
        local dot = addCrosshairPart(
            UDim2.fromOffset(thickness * 2, thickness * 2),
            UDim2.fromOffset(0, 0)
        )
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = dot

    elseif Config.CrosshairStyle == "Circle" then
        local circle = addCrosshairPart(
            UDim2.fromOffset(size, size),
            UDim2.fromOffset(0, 0)
        )
        circle.BackgroundTransparency = 1
        local stroke = Instance.new("UIStroke")
        stroke.Color = Config.Accent
        stroke.Thickness = thickness
        stroke.Parent = circle
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = circle

    elseif Config.CrosshairStyle == "X" then
        addCrosshairPart(UDim2.fromOffset(thickness, size), UDim2.fromOffset(0, 0), 45)
        addCrosshairPart(UDim2.fromOffset(thickness, size), UDim2.fromOffset(0, 0), -45)

    else
        addCrosshairPart(UDim2.fromOffset(thickness, size), UDim2.fromOffset(0, -offset))
        addCrosshairPart(UDim2.fromOffset(thickness, size), UDim2.fromOffset(0, offset))
        addCrosshairPart(UDim2.fromOffset(size, thickness), UDim2.fromOffset(-offset, 0))
        addCrosshairPart(UDim2.fromOffset(size, thickness), UDim2.fromOffset(offset, 0))
    end
end

makeSection("Crosshair")
makeButton("Crosshair: ON / OFF", function()
    Config.CrosshairEnabled = not Config.CrosshairEnabled
    updateCrosshair()
end)

makeButton("Style: " .. Config.CrosshairStyle .. "  •  Change", function()
    local styles = {"Plus", "Dot", "X", "Circle"}
    local index = table.find(styles, Config.CrosshairStyle) or 1
    Config.CrosshairStyle = styles[index % #styles + 1]
    updateCrosshair()
end)

makeButton("Size +", function()
    Config.CrosshairSize = Core.Clamp(Config.CrosshairSize + 2, 4, 60)
    updateCrosshair()
end)

makeButton("Size -", function()
    Config.CrosshairSize = Core.Clamp(Config.CrosshairSize - 2, 4, 60)
    updateCrosshair()
end)

makeButton("Thickness +", function()
    Config.CrosshairThickness = Core.Clamp(Config.CrosshairThickness + 1, 1, 10)
    updateCrosshair()
end)

makeButton("Thickness -", function()
    Config.CrosshairThickness = Core.Clamp(Config.CrosshairThickness - 1, 1, 10)
    updateCrosshair()
end)

makeButton("Gap +", function()
    Config.CrosshairGap = Core.Clamp(Config.CrosshairGap + 1, 0, 30)
    updateCrosshair()
end)

makeButton("Gap -", function()
    Config.CrosshairGap = Core.Clamp(Config.CrosshairGap - 1, 0, 30)
    updateCrosshair()
end)

makeButton("Opacity +", function()
    Config.CrosshairOpacity = Core.Clamp(Config.CrosshairOpacity + 0.1, 0, 0.9)
    updateCrosshair()
end)

makeButton("Opacity -", function()
    Config.CrosshairOpacity = Core.Clamp(Config.CrosshairOpacity - 0.1, 0, 0.9)
    updateCrosshair()
end)

makeSection("Appearance")
makeButton("Theme: " .. Config.Theme .. "  •  Toggle Dark / Light", function()
    Config.Theme = Config.Theme == "Dark" and "Light" or "Dark"
    refreshTheme()
end)

makeButton("Accent: " .. Core.AccentPresets[accentIndex].Name .. "  •  Next Color", function()
    accentIndex = accentIndex % #Core.AccentPresets + 1
    Config.Accent = Core.AccentPresets[accentIndex].Color
    refreshTheme()
    updateCrosshair()
end)

makeButton("Rainbow Accent: ON / OFF", function()
    Config.RainbowEnabled = not Config.RainbowEnabled
end)

makeButton("Smooth UI Transitions: ON / OFF", function()
    Config.SmoothUI = not Config.SmoothUI
end)

makeButton("Hide / Show Panel  •  RightShift", function()
    Config.GUIVisible = not Config.GUIVisible
    main.Visible = Config.GUIVisible
end)

makeButton("Reset Settings", function()
    Config = Core.NewConfig()
    accentIndex = 1
    Config.Accent = Core.AccentPresets[accentIndex].Color
    refreshTheme()
    updateCrosshair()
end)

-- Drag panel using mouse or touch
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        dragInput = input
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        Config.GUIVisible = not Config.GUIVisible
        main.Visible = Config.GUIVisible
    end
end)

RunService.RenderStepped:Connect(function(deltaTime)
    if Config.RainbowEnabled then
        rainbowHue = (rainbowHue + deltaTime * Config.RainbowSpeed) % 1
        Config.Accent = Color3.fromHSV(rainbowHue, 0.9, 1)
        mainStroke.Color = Config.Accent
        content.ScrollBarImageColor3 = Config.Accent
        for _, part in ipairs(crosshairParts) do
            if part:IsA("Frame") then
                part.BackgroundColor3 = Config.Accent
                local stroke = part:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = Config.Accent
                end
            end
        end
    end
end)

updateCrosshair()
refreshTheme()
print("[LUAHUB ULTIMATE] Client UI loaded successfully.")
