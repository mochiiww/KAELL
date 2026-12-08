--[[
    KAELL loader  ·  key gate + device lock
    usage:
        loadstring(game:HttpGet("https://raw.githubusercontent.com/mochiiww/KAELL/main/loader.lua"))()
    payload: obfuscated (Prometheus VM), fetched only after the key passes.
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LP      = Players.LocalPlayer
if not LP then
    repeat task.wait(0.1) until Players.LocalPlayer
    LP = Players.LocalPlayer
end

local KEYS_URL    = "https://raw.githubusercontent.com/mochiiww/KAELL-keys/main/keys.json"
local PAYLOAD_URL = "https://raw.githubusercontent.com/mochiiww/KAELL/main/payload.lua"
local DEV_FILE    = "kaell_device.txt"
local GUI_NAME    = "KAELL_AUTH"

local function notify(t, m)
    pcall(function() game:GetService("StarterGui"):SetCore("SendNotification", { Title = t, Text = m, Duration = 5 }) end)
end

--==============================================================
-- device id
--==============================================================
local function deviceId()
    local tries = {
        function() return tostring(gethwid()) end,
        function() return tostring(syn and syn.get_hwid and syn.get_hwid()) end,
        function() return game:GetService("RbxAnalyticsService"):GetClientId() end,
        function() return tostring(LP.UserId) end,
    }
    for _, f in ipairs(tries) do
        local ok, v = pcall(f)
        if ok and type(v) == "string" and #v > 3 and v ~= "nil" then return v end
    end
    return "unknown"
end

local HWID = deviceId()

local function readDev()
    if not (isfile and readfile) then return nil end
    if not isfile(DEV_FILE) then return nil end
    local ok, body = pcall(readfile, DEV_FILE)
    if not ok then return nil end
    local k, h = tostring(body):match("^(.-)\n(.*)$")
    return k, h
end

local function writeDev(key)
    if not writefile then return end
    pcall(writefile, DEV_FILE, key .. "\n" .. HWID)
end

--==============================================================
-- gate
--==============================================================
local gui, setStatus, destroy      -- diisi block UI di bawah
local checking = false

local function validate(key)
    key = tostring(key or ""):gsub("%s", "")
    if #key < 6 then return false, "key terlalu pendek" end

    local ok, body = pcall(function() return game:HttpGet(KEYS_URL, true) end)
    if not ok or type(body) ~= "string" or #body < 2 then
        return false, "gagal ambil key list (cek koneksi / url)"
    end
    if not body:find('"' .. key .. '"', 1, true) then
        return false, "key salah atau sudah dicabut"
    end

    local storedKey, storedHwid = readDev()
    if storedKey and storedKey == key and storedHwid and storedHwid ~= HWID then
        return false, "key ini kekunci di device lain"
    end
    return true, "ok"
end

local function boot(payload)
    local fn, err = loadstring(payload)
    if not fn then return false, "payload rusak: " .. tostring(err) end
    local ok, e = pcall(fn)
    if not ok then return false, "payload error: " .. tostring(e) end
    return true
end

local function run(key)
    if checking then return end
    checking = true
    setStatus("validasi key...", true)

    local valid, why = validate(key)
    if not valid then
        checking = false
        setStatus(why, false)
        return
    end

    writeDev(key)
    setStatus("download payload...", true)

    local ok, payload = pcall(function() return game:HttpGet(PAYLOAD_URL, true) end)
    if not ok or type(payload) ~= "string" or #payload < 5000 then
        checking = false
        setStatus("gagal download payload", false)
        return
    end

    setStatus("booting...", true)
    local launched, e = boot(payload)
    checking = false
    if not launched then
        setStatus(tostring(e), false)
        return
    end
    destroy()
end

--==============================================================
-- key ui (standalone, no library needed)
--==============================================================

do
    local playerGui = LP and LP:FindFirstChild("PlayerGui")
    for _, root in ipairs({ CoreGui, playerGui }) do
        local d = root and root:FindFirstChild(GUI_NAME)
        if d then pcall(function() d:Destroy() end) end
    end

    gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 9999
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(360, 190)
    frame.Position = UDim2.new(0.5, -180, 0.5, -95)
    frame.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = frame
    local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(52, 52, 60); s.Thickness = 1; s.Parent = frame

    local title = Instance.new("TextLabel")
    title.Text = "KAELL"
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.TextColor3 = Color3.fromRGB(240, 240, 245)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, -32, 0, 26)
    title.Position = UDim2.fromOffset(16, 14)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local sub = Instance.new("TextLabel")
    sub.Text = "masukin key buat akses hub"
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 12
    sub.TextColor3 = Color3.fromRGB(140, 140, 152)
    sub.BackgroundTransparency = 1
    sub.Size = UDim2.new(1, -32, 0, 16)
    sub.Position = UDim2.fromOffset(16, 40)
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = frame

    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, -32, 0, 36)
    box.Position = UDim2.fromOffset(16, 66)
    box.BackgroundColor3 = Color3.fromRGB(25, 25, 29)
    box.BorderSizePixel = 0
    box.Parent = frame
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = box

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -20, 1, 0)
    input.Position = UDim2.fromOffset(10, 0)
    input.BackgroundTransparency = 1
    input.PlaceholderText = "KAELL-XXXX-XXXX"
    input.PlaceholderColor3 = Color3.fromRGB(110, 110, 122)
    input.Text = ""
    input.ClearTextOnFocus = false
    input.Font = Enum.Font.GothamMedium
    input.TextSize = 13
    input.TextColor3 = Color3.fromRGB(240, 240, 245)
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.Parent = box

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -32, 0, 36)
    btn.Position = UDim2.fromOffset(16, 110)
    btn.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    btn.BorderSizePixel = 0
    btn.Text = "Masuk"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.AutoButtonColor = true
    btn.Parent = frame
    local bcc = Instance.new("UICorner"); bcc.CornerRadius = UDim.new(0, 8); bcc.Parent = btn

    local status = Instance.new("TextLabel")
    status.Text = ""
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.TextColor3 = Color3.fromRGB(140, 140, 152)
    status.BackgroundTransparency = 1
    status.Size = UDim2.new(1, -32, 0, 16)
    status.Position = UDim2.fromOffset(16, 156)
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextTruncate = Enum.TextTruncate.AtEnd
    status.Parent = frame

    local drag = false
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true end
    end)
    title.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    local UIS = game:GetService("UserInputService")
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            frame.Position = frame.Position + UDim2.fromOffset(i.Delta.X, i.Delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)

    setStatus = function(msg, good)
        status.Text = tostring(msg)
        status.TextColor3 = good and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(239, 68, 68)
    end

    destroy = function()
        pcall(function() gui:Destroy() end)
    end

    btn.MouseButton1Click:Connect(function() run(input.Text) end)
    input.FocusLost:Connect(function(enter) if enter then run(input.Text) end end)
end

notify("KAELL", "masukin key buat lanjut")
