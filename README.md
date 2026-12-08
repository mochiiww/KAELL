# KAELL

Storage Hunters — Open World hub, KAELL skin.
Place: `98800969324557`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mochiiww/KAELL/main/hub.lua"))()
```

## What's inside

- KochiUI v3 engine, KAELL branding (window name `KAELL`, status pill `KAELL`).
- Background image `kaell_bg.png` dropped into the window (`opt.Background`).
  - First run downloads `kaell_bg.png` from this repo into the executor workspace,
    then hands it to `getcustomasset`.
  - No `getcustomasset`? Upload `kaell_bg.png` to Roblox and set `BG_ASSET_ID`
    in `hub.lua` (`local BG_ASSET_ID = "rbxassetid://..."`).
- Tabs: Auctions (full auto cycle), Single Autos, Shop, Claims, Teleport.
- Toggle menu: `RightShift`.

## Tweaks

```lua
local BG_ASSET_ID = ""                  -- rbxassetid://... to force your own image
BackgroundImageTransparency = 0.28      -- 0 = solid, 0.8 = faint
Transparency = 0.55                     -- window panel transparency
SidebarTransparency = 0.55
```

build: ratman4080
