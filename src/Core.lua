-- LUAHUB ULTIMATE - Core Module
-- Safe client-side UI configuration for your own Roblox Studio experience.
local Core = {}

Core.Config = {
    Brand = "LUAHUB ULTIMATE",
    Accent = Color3.fromRGB(235, 45, 55),
    Background = Color3.fromRGB(18, 18, 22),
    Panel = Color3.fromRGB(30, 30, 36),
    Text = Color3.fromRGB(245, 245, 248),
    Crosshair = {
        Enabled = true,
        Style = "Plus", -- Plus, Dot, X, Circle
        Size = 18,
        Thickness = 2,
        Gap = 5,
    },
    UI = {
        ToggleKey = Enum.KeyCode.RightShift,
        AnimationTime = 0.18,
    },
}

function Core.SetAccent(color)
    if typeof(color) == "Color3" then
        Core.Config.Accent = color
    end
end

function Core.SetCrosshairEnabled(enabled)
    Core.Config.Crosshair.Enabled = enabled == true
end

function Core.SetCrosshairStyle(style)
    local allowed = { Plus = true, Dot = true, X = true, Circle = true }
    if allowed[style] then
        Core.Config.Crosshair.Style = style
    end
end

return Core
