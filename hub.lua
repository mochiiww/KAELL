--[[
    KAELL  ·  STORAGE HUNTERS - OPEN WORLD
    place 98800969324557
    UI   : KAELL skin over KochiUI v3 engine (kochidevv fork)
    bg   : kaell_bg.png -> getcustomasset / BG_ASSET_ID
    build: ratman4080
]]

--[[rscripts:analytics:start]]
task.spawn(function()
    pcall(function()
        loadstring(game:HttpGet("https://rscripts.net/api/telemetry/v2/client.lua?s=6a4212506bb72e180cc42a65"))()
    end)
end)
--[[rscripts:analytics:end]]

local Players     = game:GetService("Players")
local RS          = game:GetService("ReplicatedStorage")
local RunService  = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui     = game:GetService("CoreGui")

local LP = Players.LocalPlayer

local PLACE_ID  = 98800969324557
local HUB_NAME  = "KAELL"
local GUI_NAME  = "KAELL"

--==============================================================
-- UI LIBRARY (KochiUI)
--==============================================================

local LIB_URLS = {
    "https://raw.githubusercontent.com/kochidevv/KochiUI/refs/heads/main/KochiUI.lua?token=GHSAT0AAAAAAETNWZLNQG4SIZNSRJR2XGGO2YXAT7A",
    "https://raw.githubusercontent.com/kochidevv/KochiUI/refs/heads/main/KochiUI.lua",
    "https://raw.githubusercontent.com/kochidevv/KochiUI/main/KochiUI.lua",
    "https://cdn.jsdelivr.net/gh/kochidevv/KochiUI@main/KochiUI.lua",
}

local function loadLibrary()
    local gv = getgenv and getgenv() or _G
    if gv.SHFabronLib then
        return gv.SHFabronLib, gv.SHFabronLibSrc
    end

    local function compile(src)
        if type(src) ~= "string" or #src < 20000 then
            return nil
        end
        local fn = loadstring(src)
        if not fn then
            return nil
        end
        local ok, lib = pcall(fn)
        if not ok or type(lib) ~= "table" or not lib.CreateWindow then
            return nil
        end
        return lib
    end

    local sources = {}
    for _, u in ipairs(LIB_URLS) do
        sources[#sources + 1] = { kind = "url", v = u }
    end
    for _, f in ipairs({ "KochiUI.lua", "KochiUI.cache.lua", "KochiUICache.lua", "KochiUI_kochidev.lua" }) do
        sources[#sources + 1] = { kind = "file", v = f }
    end

    for _, s in ipairs(sources) do
        local ok, src = false, nil
        if s.kind == "url" then
            ok, src = pcall(function() return game:HttpGet(s.v) end)
        elseif readfile then
            ok, src = pcall(readfile, s.v)
        end
        if ok then
            local lib = compile(src)
            if lib then
                gv.SHFabronLib = lib
                gv.SHFabronLibSrc = s.v
                if s.kind == "url" and writefile then
                    pcall(writefile, "KochiUI.cache.lua", src)
                end
                return lib, s.v
            end
        end
    end
    return nil
end

local Library, libSource = loadLibrary()
if not Library then
    return warn("[KAELL] KochiUI gagal dimuat (semua remote 404 + tidak ada file lokal)")
end
if Library.AutoLoadIcons ~= nil then
    Library.AutoLoadIcons = false
end

--==============================================================
-- BACKGROUND IMAGE (kaell_bg.png)
--==============================================================

-- kalau gambar sudah di-upload ke Roblox:  BG_ASSET_ID = "rbxassetid://1234567890"
local BG_ASSET_ID = ""
local BG_URL  = "https://raw.githubusercontent.com/mochiiww/KAELL/main/kaell_bg.png"
local BG_FILE = "kaell_bg.png"
local BG_FILES = { BG_FILE, "kaell_bg.jpg", "KAELL_bg.png", "KAELL/bg.png" }

local function fileExists(f)
    if not isfile then return true end
    local ok, has = pcall(isfile, f)
    return ok and has and true or false
end

-- gambar belum ada di workspace -> ambil sekali dari repo, simpan, jadikan custom asset
local function fetchBackground()
    if not (writefile and BG_URL ~= "") then return false end
    if fileExists(BG_FILE) then return false end
    local ok, body = pcall(function() return game:HttpGet(BG_URL, true) end)
    if not ok or type(body) ~= "string" or #body < 1000 then return false end
    return (pcall(writefile, BG_FILE, body))
end

local function resolveBackground()
    if BG_ASSET_ID ~= "" then return BG_ASSET_ID end
    if not getcustomasset then return "" end
    for _, f in ipairs(BG_FILES) do
        if fileExists(f) then
            local ok, asset = pcall(getcustomasset, f)
            if ok and type(asset) == "string" and #asset > 0 then
                return asset
            end
        end
    end
    if fetchBackground() then
        local ok, asset = pcall(getcustomasset, BG_FILE)
        if ok and type(asset) == "string" and #asset > 0 then
            return asset
        end
    end
    return ""
end

local BACKGROUND = resolveBackground()

--==============================================================
-- CLEANUP (re-run tidak boleh numpuk window / loop)
--==============================================================

for _, root in ipairs({ CoreGui, LP:FindFirstChild("PlayerGui") }) do
    if root then
        for _, d in ipairs(root:GetChildren()) do
            if d:IsA("ScreenGui") and d.Name == GUI_NAME then
                pcall(function() d:Destroy() end)
            end
        end
    end
end

--==============================================================
-- GAME REMOTES
--==============================================================

local E = RS:WaitForChild("Events")

local R = {
    Bid              = E.Auction:WaitForChild("Bid"),
    ToggleBiddingUI  = E.Auction:WaitForChild("ToggleBiddingUI"),
    UpdateWinBid     = E.Auction:WaitForChild("UpdateCurrentWinningBid"),
    UseCalculator    = E.Auction:WaitForChild("UseCalculator"),
    UseXRay          = E.Auction:WaitForChild("UseXRay"),
    UseKickNPC       = E.Auction:WaitForChild("UseKickNPC"),

    GetVehicleItems  = E.Vehicles:WaitForChild("GetVehicleItems"),
    Unload           = E.Vehicles:WaitForChild("TransferVehicleItemsToInventory"),
    RequestSpawn     = E.Vehicles:WaitForChild("RequestSpawn"),

    GetWashable      = E.Wash:WaitForChild("GetWashableItems"),
    WashSlots        = E.Wash:WaitForChild("GetSlotState"),
    StartWash        = E.Wash:WaitForChild("StartWash"),
    CollectWash      = E.Wash:WaitForChild("CollectWash"),
    ClaimWash        = E.Wash:WaitForChild("ClaimWashedItem"),

    WrenchState      = E.WrenchShop:WaitForChild("GetState"),
    RepairWrench     = E.WrenchShop:WaitForChild("RepairWithWrench"),

    GetRepairable    = E.Repair:WaitForChild("GetRepairableItems"),
    RepairSlots      = E.Repair:WaitForChild("GetSlotState"),
    StartRepair      = E.Repair:WaitForChild("StartRepair"),
    CollectRepair    = E.Repair:WaitForChild("CollectRepair"),
    ClaimRepair      = E.Repair:WaitForChild("ClaimRepairedItem"),

    GetSellable      = E.Pawn:WaitForChild("GetSellableItems"),
    SellItems        = E.Pawn:WaitForChild("SellItems"),
    PawnState        = E.Pawn:WaitForChild("GetPawnState"),

    ShowOffer        = E.NPCShopper:WaitForChild("ShowOffer"),
    RespondOffer     = E.NPCShopper:WaitForChild("RespondOffer"),

    DrinkCatalog     = E.EnergyShop:WaitForChild("GetCatalog"),
    BuyDrink         = E.EnergyShop:WaitForChild("BuyDrink"),

    ClaimDaily       = E.DailyReward:WaitForChild("ClaimDailyReward"),
    AchStatus        = E.Achievements:WaitForChild("GetAchievementStatus"),
    ClaimAch         = E.Achievements:WaitForChild("ClaimAchievementReward"),
    CollState        = E.Collections:WaitForChild("GetCollectionState"),
    ClaimMilestone   = E.Collections:WaitForChild("ClaimMilestoneReward"),
    ClaimTier        = E.Collections:WaitForChild("ClaimTierReward"),
    GetLostItems     = E.UI:WaitForChild("GetLostItems"),
    ClaimLostItem    = E.UI:WaitForChild("ClaimLostItem"),

    GetPOIs          = E.GPS:WaitForChild("GetPOIs"),

    GetInventory     = E.Inventory:WaitForChild("GetPlayerInventory"),
    PlaceStock       = E.Plot:WaitForChild("PlaceStockItem"),
    PlotData         = E.Plot:WaitForChild("RequestPlotData"),
}

local ItemsDef, MutMod, GradeMults, ItemLoaderMod
pcall(function() ItemsDef      = require(RS.Modules.Items) end)
pcall(function() MutMod        = require(RS.Modules.MutatorModule) end)
pcall(function() GradeMults    = require(RS.Modules.GameConfig).Grading.GradeMultipliers end)
pcall(function() ItemLoaderMod = require(RS.Modules.ItemLoader) end)

--==============================================================
-- HELPERS
--==============================================================

local function notify(title, msg, dur)
    pcall(function()
        Library:Notify({ Title = tostring(title), Content = tostring(msg), Duration = dur or 4 })
    end)
end

local function safeInvoke(rf, ...)
    local ok, res = pcall(rf.InvokeServer, rf, ...)
    if ok then return res end
    return nil
end

local function itemDef(id) return ItemsDef and (ItemsDef[tostring(id)] or ItemsDef[id]) end

local sizeCache = {}
local function itemSize(id)
    if sizeCache[id] ~= nil then return sizeCache[id] end
    local def = itemDef(id)
    local sz = false
    if def and ItemLoaderMod then
        local ok, model = pcall(function() return ItemLoaderMod:GetItem(def.Name) end)
        if ok and model and model:IsA("Model") then
            local _, s = model:GetBoundingBox()
            sz = s
        end
    end
    sizeCache[id] = sz
    return sz
end

local function snapFits(att, sz)
    if not sz then return true end
    local w, d, h = att:GetAttribute("SlotWidth"), att:GetAttribute("SlotDepth"), att:GetAttribute("SlotHeight")
    if w and d then
        local fit = (sz.X <= w and sz.Z <= d) or (sz.Z <= w and sz.X <= d)
        if not fit then return false end
    end
    if h and sz.Y > h then return false end
    return true
end

local function cash()     return LP:GetAttribute("Cash")     or 0 end
local function diamonds() return LP:GetAttribute("Diamonds") or 0 end
local function netWorth() return LP:GetAttribute("MaxNetWorth") or 0 end

local function equippedVehicleGUID()
    return LP:GetAttribute("EquippedVehicle")
end

local function teleportTo(pos)
    local char = LP.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not (hrp and pos) then return false end
    hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    return true
end

-- generation tokens so rapid toggle on/off/on never stacks loop threads
local Gen = {}
local function runLoop(key, interval, body)
    Gen[key] = (Gen[key] or 0) + 1
    local myGen = Gen[key]
    task.spawn(function()
        while Gen[key] == myGen do
            pcall(body)
            task.wait(interval)
        end
    end)
end
local function stopLoop(key)
    Gen[key] = (Gen[key] or 0) + 1
end

--==============================================================
-- ANTI AFK
--==============================================================

LP.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

--==============================================================
-- AUCTION STATE
--==============================================================

local Bid = { active = false, nextPrice = 0, winner = nil }

R.ToggleBiddingUI.OnClientEvent:Connect(function(isActive)
    Bid.active = isActive and true or false
    if not Bid.active then
        Bid.nextPrice = 0
        Bid.winner = nil
    end
end)

R.UpdateWinBid.OnClientEvent:Connect(function(_, winnerName, _, nextPrice)
    Bid.winner = winnerName
    if type(nextPrice) == "number" then Bid.nextPrice = nextPrice end
end)

local autoAcceptOn = false
R.ShowOffer.OnClientEvent:Connect(function(offerId)
    if autoAcceptOn and offerId then
        pcall(function() R.RespondOffer:FireServer(offerId, true) end)
    end
end)

local selectedGarage = nil
local pawnMinRate    = 0.7
local sellToPawn     = false
local lastStartAt    = 0

--==============================================================
-- WORK PIPELINE
--==============================================================

local function processStep(getItems, getSlots, startFn, collectFn, claimFn)
    local st = safeInvoke(getSlots)
    local unlocked = (st and st.unlockedCount) or 1
    for slot = 1, unlocked do
        pcall(function() collectFn:InvokeServer(slot) end)
        pcall(function() claimFn:InvokeServer(slot) end)
    end
    local data = safeInvoke(getItems)
    local items = data and data.items
    if type(items) ~= "table" then return end
    local slot = 1
    for _, it in pairs(items) do
        if slot > unlocked then break end
        pcall(function()
            startFn:InvokeServer(slot, it.guid, it.source, it.vehicleGUID)
        end)
        slot = slot + 1
    end
end

local function pawnSellAll(force)
    if not force then
        local st = safeInvoke(R.PawnState)
        if not st or (st.rate or 0) < pawnMinRate then return false end
    end
    local items = safeInvoke(R.GetSellable)
    if type(items) ~= "table" then return false end
    local payload = {}
    for k, v in pairs(items) do
        if type(v) == "table" then payload[#payload + 1] = v.guid or v.id or k
        else payload[#payload + 1] = v end
    end
    if #payload == 0 then return false end
    pcall(function() R.SellItems:InvokeServer(payload) end)
    return true
end

local function inventoryFull()
    local cap = LP:GetAttribute("InventoryCap") or 0
    local cnt = LP:GetAttribute("InventoryCount") or 0
    return cap > 0 and cnt >= cap
end

local function findCar()
    local guid = equippedVehicleGUID()
    if not guid then return nil end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") and d:GetAttribute("VehicleGUID") == guid
           and d:GetAttribute("OwnerUserId") == LP.UserId
           and d:FindFirstChildWhichIsA("VehicleSeat", true) then
            return d
        end
    end
    return nil
end

local function ensureSeatedInCar()
    local car = findCar()
    if not car then
        pcall(function() R.RequestSpawn:FireServer(equippedVehicleGUID()) end)
        task.wait(2.5)
        car = findCar()
    end
    if not car then return nil end
    local seat = car:FindFirstChildWhichIsA("VehicleSeat", true)
    local hum  = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    local hrp  = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if seat and hum and hrp and hum.SeatPart ~= seat then
        hrp.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
        task.wait(0.3)
        pcall(function() seat:Sit(hum) end)
        task.wait(0.5)
    end
    return car, seat
end

local function driveCarTo(car, pos)
    if car and pos then pcall(function() car:PivotTo(CFrame.new(pos + Vector3.new(0, 4, 0))) end) end
end

local function unseat()
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.Sit = false; hum.Jump = true end
    task.wait(0.3)
end

local function firstPrompt(inst)
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("ProximityPrompt") then return d end
    end
end

local function vehicleItemCount()
    local items = safeInvoke(R.GetVehicleItems, equippedVehicleGUID())
    if type(items) ~= "table" then return 0 end
    local n = 0; for _ in pairs(items.items or items) do n = n + 1 end
    return n
end

local function unloadVehicle()
    local guid = equippedVehicleGUID()
    if not guid then return false end
    local items = safeInvoke(R.GetVehicleItems, guid)
    if type(items) ~= "table" then return false end
    local payload = {}
    for g, _ in pairs(items.items or items) do payload[#payload + 1] = g end
    if #payload == 0 then return true end
    pcall(function() R.Unload:FireServer(payload) end)
    return false
end

local function unloadAtPad(car)
    local pd = safeInvoke(R.PlotData)
    if not pd then return false end
    local pad = (CFrame.new(pd.OriginX, pd.OriginY, pd.OriginZ)
        * CFrame.Angles(0, math.rad(pd.RotationY or 0), 0)):PointToWorldSpace(Vector3.new(0, 0, -100))
    for _ = 1, 8 do
        if vehicleItemCount() == 0 then return true end
        driveCarTo(car, pad)
        task.wait(0.9)
        unloadVehicle()
        task.wait(1)
    end
    return vehicleItemCount() == 0
end

local function claimDaily()
    if LP:GetAttribute("DailyRewardClaimable") then
        safeInvoke(R.ClaimDaily)
    end
end

local function claimAchievements()
    local st = safeInvoke(R.AchStatus)
    if type(st) ~= "table" then return end
    for id, info in pairs(st) do
        if type(info) == "table" and info.Status and info.Status ~= "locked" and info.Status ~= "claimed" then
            pcall(function() R.ClaimAch:InvokeServer(id) end)
        end
    end
end

local function claimCollections()
    local st = safeInvoke(R.CollState)
    if type(st) ~= "table" then return end
    local ms = st.milestones
    if type(ms) == "table" then
        for area in pairs(ms) do
            local a = tostring(area):match("^(.-):") or tostring(area)
            pcall(function() R.ClaimMilestone:InvokeServer(a) end)
        end
    end
end

local function lostFoundAreas()
    local res = {}
    local areas = workspace:FindFirstChild("Areas")
    if not areas then return res end
    for _, a in ipairs(areas:GetChildren()) do
        local box = a:FindFirstChild("Lost and Found Box")
        local pr  = box and box:FindFirstChild("LostFoundPrompt", true)
        if pr and pr.Enabled then res[#res + 1] = a.Name end
    end
    return res
end

local function claimLostFound()
    for _, area in ipairs(lostFoundAreas()) do
        local data = safeInvoke(R.GetLostItems, area)
        local items = data and (data.items or data)
        if type(items) == "table" then
            for guid, it in pairs(items) do
                local g = (type(it) == "table" and (it.guid or it.id)) or guid
                pcall(function() R.ClaimLostItem:InvokeServer(area, g) end)
            end
        end
    end
end

local function bringCarTo(pos)
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not (hrp and pos) then return end
    hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    task.wait(0.5)
    pcall(function() R.RequestSpawn:FireServer(equippedVehicleGUID()) end)
    task.wait(2.5)
    unseat()
end

local function collectWon()
    local cy = workspace:FindFirstChild("_Carryables")
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not (cy and hrp) then return end
    local uid = LP.UserId
    local sum, n = Vector3.new(), 0
    for _, item in ipairs(cy:GetChildren()) do
        if item:GetAttribute("Owner") == uid then
            local b = item:FindFirstChild("Base")
            if b then sum = sum + b.Position; n = n + 1 end
        end
    end
    if n == 0 then return end
    bringCarTo(sum / n)
    for _, item in ipairs(cy:GetChildren()) do
        if item:GetAttribute("Owner") == uid then
            local p = firstPrompt(item)
            local base = item:FindFirstChild("Base")
            if p and base and p.ActionText == "Open" then
                hrp.CFrame = CFrame.new(base.Position + Vector3.new(0, 3, 2))
                task.wait(0.4)
                pcall(fireproximityprompt, p)
            end
        end
    end
    task.wait(0.5)
    for _, item in ipairs(cy:GetChildren()) do
        if item:GetAttribute("Owner") == uid then
            local p = firstPrompt(item)
            local base = item:FindFirstChild("Base")
            if p and base and p.ActionText == "Add to Vehicle" then
                hrp.CFrame = CFrame.new(base.Position + Vector3.new(0, 3, 2))
                task.wait(0.4)
                pcall(fireproximityprompt, p, p.HoldDuration)
                task.wait(0.4)
            end
        end
    end
end

local function priceForEntry(entry)
    local def = itemDef(entry.ItemId)
    if not (def and MutMod) then return 1 end
    local p = MutMod:CalculatePriceForEntry(def.BasePrice or 0, entry)
    if entry.Grade and GradeMults and GradeMults[entry.Grade] then
        p = math.floor(p * GradeMults[entry.Grade] * 100 + 0.5) / 100
    end
    return p
end

local function plotStockFolder()
    local data = safeInvoke(R.PlotData)
    local name = data and data.PlotName
    local plots = workspace:FindFirstChild("_Plots")
    local plot = name and plots and plots:FindFirstChild(name)
    return plot and plot:FindFirstChild("Stock")
end

local function placeStockOnShelves()
    local inv = safeInvoke(R.GetInventory)
    if type(inv) ~= "table" then return end
    local queue = {}
    for guid, entry in pairs(inv) do
        if type(entry) == "table" and entry.ItemId then
            queue[#queue + 1] = { guid = guid, entry = entry, value = priceForEntry(entry) }
        end
    end
    if #queue == 0 then return end
    table.sort(queue, function(a, b) return (a.value or 0) > (b.value or 0) end)

    local occupied = {}
    local stock = plotStockFolder()
    if stock then
        for _, s in ipairs(stock:GetChildren()) do
            local sg, sn = s:GetAttribute("ShelfGUID"), s:GetAttribute("SnapPointName")
            if sg and sn then
                occupied[sg] = occupied[sg] or {}
                occupied[sg][sn] = true
            end
        end
    end

    local freeSnaps = {}
    for _, shelf in ipairs(workspace:GetDescendants()) do
        if shelf:IsA("Model") and shelf:GetAttribute("IsShelf")
           and shelf:GetAttribute("PlacedBy") == LP.UserId then
            local sg = shelf:GetAttribute("GUID")
            local occ = occupied[sg] or {}
            for _, att in ipairs(shelf:GetDescendants()) do
                if att:IsA("Attachment") and att.Name:match("^SnapPoint") and not occ[att.Name] then
                    freeSnaps[#freeSnaps + 1] = { sg = sg, att = att, used = false }
                end
            end
        end
    end

    for _, item in ipairs(queue) do
        local sz = itemSize(item.entry.ItemId)
        for _, snap in ipairs(freeSnaps) do
            if not snap.used and snapFits(snap.att, sz) then
                local price = priceForEntry(item.entry)
                pcall(function()
                    R.PlaceStock:FireServer(item.guid, tostring(item.entry.ItemId),
                        snap.att.WorldCFrame, price, snap.sg, snap.att.Name)
                end)
                snap.used = true
                break
            end
        end
    end
end

local function buyBestDrink()
    local cat = safeInvoke(R.DrinkCatalog)
    local drinks = cat and cat.Drinks
    if type(drinks) ~= "table" then return end
    local best
    for _, d in pairs(drinks) do
        if (d.StockRemaining or 0) > 0
           and netWorth() >= (d.MinNetWorth or 0)
           and diamonds() >= (d.DiamondPrice or math.huge) then
            if not best or (d.LuckBonus or 0) > (best.LuckBonus or 0) then best = d end
        end
    end
    if best then pcall(function() R.BuyDrink:InvokeServer(best.EnergyDrinkId) end) end
end

local function claimAll()
    claimDaily(); claimAchievements(); claimCollections(); claimLostFound()
end

local function baseGarageName(id)
    return (tostring(id):gsub("%s*%d+$", ""))
end

local function startAuctionAt(target)
    if not target then return false end
    local deb = workspace:FindFirstChild("_Debris")
    local gar = deb and deb:FindFirstChild("Garages")
    if not gar then return false end
    for _, g in ipairs(gar:GetChildren()) do
        local okArea = (g:GetAttribute("AreaName") == target.area)
        local okId   = (target.id == nil) or (baseGarageName(g:GetAttribute("GarageId")) == target.id)
        if okArea and okId then
            local cost = g:GetAttribute("EntryCost") or 0
            if cash() >= cost then
                local prompt
                for _, d in ipairs(g:GetDescendants()) do
                    if d:IsA("ProximityPrompt") and d.ActionText == "Start Auction" then prompt = d break end
                end
                local part = prompt and prompt.Enabled and prompt.Parent
                if part and part:IsA("BasePart") then
                    teleportTo(part.Position)
                    task.wait(0.35)
                    pcall(fireproximityprompt, prompt, prompt.HoldDuration)
                    return true
                end
            end
        end
    end
    return false
end

--==============================================================
-- POI / GARAGE TABLES
--==============================================================

local telePOIs = {}
do
    local data = safeInvoke(R.GetPOIs)
    local pois = data and data.pois
    if type(pois) == "table" then
        for _, p in ipairs(pois) do
            if p.name and p.position then
                local otherShop = (p.category == "Player Shop") and (p.ownerUserId ~= LP.UserId)
                if not otherShop then
                    telePOIs[#telePOIs + 1] = {
                        label = string.format("%s  [%s]", p.name, tostring(p.category or "?")),
                        pos   = p.position,
                    }
                end
            end
        end
    end
end

local garageLabels, garageByLabel, labelCost = {}, {}, {}
do
    local deb = workspace:FindFirstChild("_Debris")
    local gar = deb and deb:FindFirstChild("Garages")
    if gar then
        for _, g in ipairs(gar:GetChildren()) do
            local id   = baseGarageName(g:GetAttribute("GarageId") or g.Name)
            local area = g:GetAttribute("AreaName") or "?"
            local cost = g:GetAttribute("EntryCost") or 0
            local label = string.format("%s - %s ($%s)", id, area, tostring(cost))
            if not garageByLabel[label] then
                garageByLabel[label] = { id = id, area = area }
                labelCost[label] = cost
                garageLabels[#garageLabels + 1] = label
            end
        end
    end
end
table.sort(garageLabels, function(a, b)
    if labelCost[a] ~= labelCost[b] then return labelCost[a] < labelCost[b] end
    return a < b
end)

local poiPos = {}
do
    local data = safeInvoke(R.GetPOIs)
    local pois = data and data.pois
    if type(pois) == "table" then
        for _, p in ipairs(pois) do
            if p.name and p.position then poiPos[p.name] = p.position end
        end
    end
end

--==============================================================
-- FARM STEPS
--==============================================================

local function farmCollect()
    collectWon()
end

local function farmUnload()
    local car = ensureSeatedInCar()
    if car then unloadAtPad(car) end
end

local function farmClean()
    unseat()
    if poiPos["Item Cleaning Services"] then
        teleportTo(poiPos["Item Cleaning Services"]); task.wait(0.6)
    end
    processStep(R.GetWashable, R.WashSlots, R.StartWash, R.CollectWash, R.ClaimWash)
end

local function farmRepair()
    unseat()
    if poiPos["Repair Shop"] then
        teleportTo(poiPos["Repair Shop"]); task.wait(0.6)
    end
    processStep(R.GetRepairable, R.RepairSlots, R.StartRepair, R.CollectRepair, R.ClaimRepair)
end

local function farmWrenchRepair()
    local st = safeInvoke(R.WrenchState)
    local owned = st and st.owned
    local hasWrench = false
    if type(owned) == "table" then for _ in pairs(owned) do hasWrench = true break end end
    if not hasWrench then return end
    local data = safeInvoke(R.GetRepairable)
    local items = data and (data.items or data)
    if type(items) ~= "table" then return end
    for k, it in pairs(items) do
        local guid = (type(it) == "table" and (it.guid or it.id)) or k
        if guid then
            pcall(function() R.RepairWrench:InvokeServer(guid) end)
            task.wait(0.4)
        end
    end
end

local function farmSell()
    local pd = safeInvoke(R.PlotData)
    if pd then
        local origin = Vector3.new(pd.OriginX, pd.OriginY, pd.OriginZ)
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp and (hrp.Position - origin).Magnitude > 120 then
            unseat()
            teleportTo(origin)
            task.wait(0.6)
        end
    end
    placeStockOnShelves()
end

local function goToPawn()
    unseat()
    local dest = poiPos["Quck Sell Shop"] or poiPos["Quick Sell Shop"]
    if dest then teleportTo(dest); task.wait(0.6) end
end

local function farmPawn()
    local st = safeInvoke(R.PawnState)
    if not st or (st.rate or 0) < pawnMinRate then return end
    goToPawn()
    pawnSellAll()
end

local function forcePawnIfFull()
    if not inventoryFull() then return end
    goToPawn()
    pawnSellAll(true)
end

local function lostFoundCount()
    return #lostFoundAreas()
end

local function lfBoxPos(area)
    local areas = workspace:FindFirstChild("Areas")
    local a = areas and areas:FindFirstChild(area)
    local box = a and a:FindFirstChild("Lost and Found Box")
    if not box then return nil end
    for _, d in ipairs(box:GetDescendants()) do if d:IsA("BasePart") then return d.Position end end
end

local function farmClaimLostFound()
    for _, area in ipairs(lostFoundAreas()) do
        local pos = lfBoxPos(area)
        if pos then bringCarTo(pos) end
        local data = safeInvoke(R.GetLostItems, area)
        local items = data and (data.items or data)
        if type(items) == "table" then
            for guid, it in pairs(items) do
                local g = (type(it) == "table" and (it.guid or it.id)) or guid
                pcall(function() R.ClaimLostItem:InvokeServer(area, g) end)
            end
        end
    end
end

local function processAndSell()
    unseat()
    farmClean()
    farmWrenchRepair()
    if sellToPawn then farmPawn() else farmSell() end
end

local function masterFarmCycle()
    forcePawnIfFull()
    if lostFoundCount() > 0 then
        farmClaimLostFound()
        local car = ensureSeatedInCar()
        if car then unloadAtPad(car) end
        processAndSell()
        return
    end
    if not Bid.active and selectedGarage then
        startAuctionAt(selectedGarage)
        local t0 = tick()
        repeat task.wait(0.3) until Bid.active or (tick() - t0) > 6
    end
    local t0 = tick()
    while Bid.active and (tick() - t0) < 35 do
        if Bid.winner ~= LP.Name and cash() >= (Bid.nextPrice or 0) then R.Bid:FireServer() end
        task.wait(0.15)
    end
    task.wait(1.2)
    collectWon()
    local car = ensureSeatedInCar()
    if car then unloadAtPad(car) end
    processAndSell()
end

--==============================================================
-- WINDOW
--==============================================================

local Window = Library:CreateWindow({
    Name = GUI_NAME,
    Title = HUB_NAME,
    Subtitle = "Open World · KAELL build",
    Size = UDim2.fromOffset(840, 560),
    ToggleKey = Enum.KeyCode.RightShift,
    ShowOnStart = true,
    Status = "KAELL",
    Footer = "ratman4080 · KAELL",
    ShowBadges = true,
    CollapsibleSections = true,

    -- background image (kaell_bg.png)
    Background = (BACKGROUND ~= "" and BACKGROUND or nil),
    BackgroundImageTransparency = 0.28,
    Transparency = 0.55,
    SidebarTransparency = 0.55,
})

-- gethui() bisa balikin ScreenGui (CoreGui.RobloxGui) -> menu tak pernah render.
-- pindah ke CoreGui beneran dulu.
do
    local gui = Window.Gui
    if gui then
        gui.ResetOnSpawn = false
        if gui.Parent ~= CoreGui then
            local okGui, err = pcall(function() gui.Parent = CoreGui end)
            if not okGui then
                pcall(function() gui.Parent = LP:WaitForChild("PlayerGui") end)
            end
        end
        if Window._setMain then pcall(function() Window._setMain(true) end) end
    end

    -- gambar nggak ketemu: kasih tint gelap biar tetap kebaca
    if BACKGROUND == "" and Window.Main then
        pcall(function()
            Window.Main.BackgroundColor3 = Color3.fromRGB(11, 11, 14)
            Window.Main.BackgroundTransparency = 0.05
        end)
    end
end

notify("KAELL", "loaded · bg: " .. (BACKGROUND ~= "" and "kaell_bg.png" or "none") .. " · lib: " .. tostring(libSource), 6)

--==============================================================
-- TAB: AUCTIONS
--==============================================================

local TabAuction = Window:AddTab({ Name = "Auctions", Icon = "coins" })
local SecAuc = TabAuction:AddSection("Auction", true)

if #garageLabels > 0 then
    SecAuc:AddDropdown({
        Name = "Garage Selector",
        Options = garageLabels,
        Default = garageLabels[1],
        Callback = function(opt)
            local label = (type(opt) == "table") and opt[1] or opt
            selectedGarage = garageByLabel[label]
        end,
    })
    selectedGarage = garageByLabel[garageLabels[1]]
else
    SecAuc:AddLabel("Garage list kosong - belum ada _Debris.Garages (tunggu spawn / rejoin).")
end

SecAuc:AddToggle({
    Name = "AUTO FARM - Full Cycle (bid > collect > unload > clean > repair > sell)",
    Default = false,
    Callback = function(on)
        if on then runLoop("AutoFarmFull", 1, masterFarmCycle) else stopLoop("AutoFarmFull") end
    end,
})

SecAuc:AddToggle({
    Name = "Sell to Pawn Shop (instant cash) - cycle jual ke pawn, bukan shelf",
    Default = false,
    Callback = function(on) sellToPawn = on end,
})

--==============================================================
-- TAB: SINGLE AUTOS
--==============================================================

local TabSingle = Window:AddTab({ Name = "Single Autos", Icon = "bot" })
local SecSteps = TabSingle:AddSection("Single Steps", true)

SecSteps:AddLabel("Tiap toggle jalan sendiri. Pakai AUTO FARM di tab Auctions kalau mau full otomatis. Auto Accept bisa nyala bareng apa aja.")

local function stepToggle(name, key, interval, body)
    SecSteps:AddToggle({
        Name = name,
        Default = false,
        Callback = function(on)
            if on then runLoop(key, interval, body) else stopLoop(key) end
        end,
    })
end

SecSteps:AddToggle({
    Name = "Auto Bid & Open Garage",
    Default = false,
    Callback = function(on)
        if on then
            runLoop("AutoBidGarage", 0.2, function()
                if Bid.active then
                    if Bid.winner ~= LP.Name and cash() >= (Bid.nextPrice or 0) then
                        R.Bid:FireServer()
                    end
                elseif selectedGarage and (tick() - lastStartAt) > 2.5 then
                    lastStartAt = tick()
                    startAuctionAt(selectedGarage)
                end
            end)
        else
            stopLoop("AutoBidGarage")
        end
    end,
})

stepToggle("Auto Collect Auction Item (open box + add to vehicle)", "AutoCollect", 2, farmCollect)
stepToggle("Auto Unload (vehicle > inventory)", "AutoUnload", 3, farmUnload)
stepToggle("Auto Sell (Shelf & Podium)", "AutoSellShelf", 4, farmSell)
stepToggle("Auto Clean", "AutoClean", 5, farmClean)
stepToggle("Auto Repair", "AutoRepair", 5, farmRepair)

SecSteps:AddToggle({
    Name = "Auto Accept NPC Offer",
    Default = false,
    Callback = function(on) autoAcceptOn = on end,
})

local SecPawn = TabSingle:AddSection("Pawn", true)
local pawnNote = SecPawn:AddLabel("Pawn rate: loading...")

runLoop("PawnNote", 2, function()
    local st = safeInvoke(R.PawnState)
    if st then
        pawnNote:Set(string.format("Pawn rate %.0f%%   |   next change %ds   |   auto-sell kalau >= %.0f%%",
            (st.rate or 0) * 100, st.secondsUntilNext or 0, pawnMinRate * 100))
    end
end)

SecPawn:AddSlider({
    Name = "Min Pawn Rate %",
    Min = 0,
    Max = 100,
    Step = 5,
    Default = 70,
    Callback = function(v) pawnMinRate = (tonumber(v) or 70) / 100 end,
})

SecPawn:AddToggle({
    Name = "Auto Sell All to Pawnshop (rate-gated, instant cash)",
    Default = false,
    Callback = function(on)
        if on then runLoop("AutoPawn", 5, farmPawn) else stopLoop("AutoPawn") end
    end,
})

--==============================================================
-- TAB: SHOP
--==============================================================

local TabShop = Window:AddTab({ Name = "Shop", Icon = "cart" })
local SecShop = TabShop:AddSection("Energy Drink", true)

SecShop:AddToggle({
    Name = "Auto Buy Luck Drink (best affordable)",
    Default = false,
    Callback = function(on)
        if on then runLoop("AutoDrink", 8, buyBestDrink) else stopLoop("AutoDrink") end
    end,
})

SecShop:AddButton({
    Name = "Buy Luck Drink (once)",
    Callback = buyBestDrink,
})

--==============================================================
-- TAB: CLAIMS
--==============================================================

local TabClaim = Window:AddTab({ Name = "Claims", Icon = "gift" })
local SecClaim = TabClaim:AddSection("Rewards", true)

SecClaim:AddToggle({
    Name = "Auto Claim All (daily / achievements / collections / lost & found)",
    Default = false,
    Callback = function(on)
        if on then runLoop("AutoClaim", 30, claimAll) else stopLoop("AutoClaim") end
    end,
})

SecClaim:AddButton({
    Name = "Claim All (once)",
    Callback = claimAll,
})

--==============================================================
-- TAB: TELEPORT
--==============================================================

local TabTele = Window:AddTab({ Name = "Teleport", Icon = "pin" })
local SecTele = TabTele:AddSection("POI", true)

if #telePOIs > 0 then
    for _, poi in ipairs(telePOIs) do
        SecTele:AddButton({
            Name = poi.label,
            Callback = function()
                if teleportTo(poi.pos) then
                    notify("Teleport", "-> " .. poi.label, 2)
                else
                    notify("Teleport", "Gagal (karakter belum spawn?)", 3)
                end
            end,
        })
    end
else
    SecTele:AddLabel("GPS.GetPOIs kosong - belum ada POI.")
end

--==============================================================
-- TUTUP
--==============================================================

notify("KAELL", "siap. RightShift buka/tutup menu.", 4)