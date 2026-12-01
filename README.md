# LUAHUB ULTIMATE

A Roblox Studio client-side UI starter project. This repository contains two connected Luau scripts for a customizable interface and crosshair.

## Files

- `Client.client.lua` — LocalScript: settings panel, crosshair, theme controls, accent presets, RGB accent, draggable panel, and RightShift visibility toggle.
- `Core.lua` — ModuleScript: shared defaults, theme colors, accent presets, and utility functions.

## Install in Roblox Studio

1. In **ReplicatedStorage**, create a **ModuleScript** named `LUAHUB_Core` and paste the contents of `Core.lua`.
2. In **StarterPlayer > StarterPlayerScripts**, create a **LocalScript** named `LUAHUB_ULTIMATE` and paste the contents of `Client.client.lua`.
3. Press Play to test.

The LocalScript requires the ModuleScript using:

```lua
local Core = require(game:GetService("ReplicatedStorage"):WaitForChild("LUAHUB_Core"))
```

## Implemented features

- Crosshair enable/disable
- Plus, dot, X, and circle crosshair styles
- Crosshair size, thickness, gap, and opacity controls
- Dark and light themes
- Accent color presets
- Rainbow accent animation
- Smooth UI transitions toggle
- Draggable settings panel
- RightShift show/hide shortcut
- Reset settings

## Important notes

- Intended for Roblox Studio experiences you own or are authorized to edit.
- Smooth UI transitions affect interface animations; they do not change monitor refresh rate or guarantee improved FPS.
- This starter is a UI customization project, not a tool for targeting or tracking other players or bypassing another experience's rules.
- The 450-feature target is a roadmap, not a claim that 450 independent features are already implemented. Add and test features incrementally.
- Roblox scripts do not securely download and execute arbitrary Luau source directly from a GitHub raw URL. Install the scripts in Studio as described above.
