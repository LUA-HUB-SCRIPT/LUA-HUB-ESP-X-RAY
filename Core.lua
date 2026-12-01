-- LUAHUB ULTIMATE - Core Module
-- Place this ModuleScript in ReplicatedStorage as "LUAHUB_Core".
-- Safe client-side UI configuration for your own Roblox Studio experience.

local Core = {}

Core.Defaults = {
    Theme = "Dark",
    Accent = Color3.fromRGB(229, 57, 53),

    CrosshairEnabled = true,
    CrosshairStyle = "Plus",
    CrosshairSize = 14,
    CrosshairThickness = 2,
    CrosshairGap = 5,
    CrosshairOpacity = 0,

    RainbowEnabled = false,
    RainbowSpeed = 0.25,

    SmoothUI = true,
    UIAnimationDuration = 0.16,

    GUIVisible = true,
}

Core.ThemeColors = {
    Dark = {
        Background = Color3.fromRGB(19, 19, 23),
        Panel = Color3.fromRGB(29, 29, 35),
        Button = Color3.fromRGB(42, 42, 50),
        Text = Color3.fromRGB(245, 245, 248),
        Muted = Color3.fromRGB(165, 165, 175),
        Border = Color3.fromRGB(65, 65, 75),
    },
    Light = {
        Background = Color3.fromRGB(239, 240, 244),
        Panel = Color3.fromRGB(255, 255, 255),
        Button = Color3.fromRGB(226, 228, 234),
        Text = Color3.fromRGB(28, 29, 34),
        Muted = Color3.fromRGB(100, 102, 112),
        Border = Color3.fromRGB(205, 207, 215),
    },
}

Core.AccentPresets = {
    {Name = "Red", Color = Color3.fromRGB(229, 57, 53)},
    {Name = "Blue", Color = Color3.fromRGB(33, 150, 243)},
    {Name = "Purple", Color = Color3.fromRGB(156, 39, 176)},
    {Name = "Green", Color = Color3.fromRGB(0, 170, 120)},
    {Name = "Orange", Color = Color3.fromRGB(255, 152, 0)},
    {Name = "White", Color = Color3.fromRGB(245, 245, 245)},
}

function Core.NewConfig()
    local config = {}
    for key, value in pairs(Core.Defaults) do
        config[key] = value
    end
    return config
end

function Core.GetTheme(themeName)
    return Core.ThemeColors[themeName] or Core.ThemeColors.Dark
end

function Core.Clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

return Core
