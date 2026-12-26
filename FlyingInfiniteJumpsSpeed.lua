-- CodeNexus | Speed + Noclip (base) | Madium
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local lp = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

-- evita duplicar se executar duas vezes
if env.CN_Move and env.CN_Move.Destroy then
    pcall(env.CN_Move.Destroy)
end

local CFG = {
    speedOn = false,
    speed = 50,
    step = 5,
    minSpeed = 16,
    maxSpeed = 200,
    noclipOn = false,
}

local conns = {}
local function bind(sig, fn)
    local c = sig:Connect(fn)
    table.insert(conns, c)
    return c
end

local function getHum()
    local char = lp.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

---------------------------------------------------------------------
-- LÓGICA
---------------------------------------------------------------------
local originalSpeed = 16

local function setSpeed(on)
    CFG.speedOn = on
    local hum = getHum()
    if on then
        if hum then originalSpeed = hum.WalkSpeed end
    else
        if hum then hum.WalkSpeed = originalSpeed end
    end
end

-- reaplica a velocidade todo frame (jogos costumam resetar o WalkSpeed)
bind(RunService.Heartbeat, function()
    if not CFG.speedOn then return end
    local hum = getHum()
    if hum and hum.WalkSpeed ~= CFG.speed then
        hum.WalkSpeed = CFG.speed
    end
end)

-- noclip: guarda as partes alteradas para restaurar depois
local changed = {}

bind(RunService.Stepped, function()
    if not CFG.noclipOn then return end
    local char = lp.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then
            changed[p] = true
            p.CanCollide = false
        end
    end
end)

local function setNoclip(on)
    CFG.noclipOn = on
    if not on then
        for p in pairs(changed) do
            if p and p.Parent then p.CanCollide = true end
        end
        table.clear(changed)
    end
end

-- respawn: limpa estado de partes antigas e recaptura velocidade
bind(lp.CharacterAdded, function(char)
    table.clear(changed)
    local hum = char:WaitForChild("Humanoid", 10)
    if hum then
        originalSpeed = hum.WalkSpeed
    end
end)

---------------------------------------------------------------------
-- GUI
---------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "CN_Move"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true

local parented = false
if gethui then parented = pcall(function() gui.Parent = gethui() end) end
if not parented then
    parented = pcall(function() gui.Parent = game:GetService("CoreGui") end)
end
if not parented then gui.Parent = lp:WaitForChild("PlayerGui") end

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(210, 170)
frame.Position = UDim2.new(0, 20, 0.4, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 28)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
title.BorderSizePixel = 0
title.Text = "CodeNexus | Move"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 8)

local function makeBtn(text, pos, size, cb)
    local b = Instance.new("TextButton")
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.AutoButtonColor = true
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    bind(b.Activated, function() cb(b) end)
    return b
end

local ON, OFF = Color3.fromRGB(40, 150, 80), Color3.fromRGB(55, 55, 70)

local speedBtn = makeBtn("Speed: OFF", UDim2.new(0, 10, 0, 38), UDim2.new(1, -20, 0, 32), function(b)
    setSpeed(not CFG.speedOn)
    b.Text = "Speed: " .. (CFG.speedOn and "ON" or "OFF")
    b.BackgroundColor3 = CFG.speedOn and ON or OFF
end)

local valLabel = Instance.new("TextLabel")
valLabel.Position = UDim2.new(0, 55, 0, 78)
valLabel.Size = UDim2.new(1, -110, 0, 30)
valLabel.BackgroundTransparency = 1
valLabel.Text = tostring(CFG.speed)
valLabel.TextColor3 = Color3.new(1, 1, 1)
valLabel.Font = Enum.Font.GothamBold
valLabel.TextSize = 16
valLabel.Parent = frame

local function bump(d)
    CFG.speed = math.clamp(CFG.speed + d, CFG.minSpeed, CFG.maxSpeed)
    valLabel.Text = tostring(CFG.speed)
end
makeBtn("-", UDim2.new(0, 10, 0, 78), UDim2.fromOffset(40, 30), function() bump(-CFG.step) end)
makeBtn("+", UDim2.new(1, -50, 0, 78), UDim2.fromOffset(40, 30), function() bump(CFG.step) end)

makeBtn("Noclip: OFF", UDim2.new(0, 10, 0, 116), UDim2.new(1, -75, 0, 32), function(b)
    setNoclip(not CFG.noclipOn)
    b.Text = "Noclip: " .. (CFG.noclipOn and "ON" or "OFF")
    b.BackgroundColor3 = CFG.noclipOn and ON or OFF
end)

local function destroy()
    setSpeed(false)
    setNoclip(false)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    gui:Destroy()
    env.CN_Move = nil
end
env.CN_Move = { Destroy = destroy }

makeBtn("X", UDim2.new(1, -60, 0, 116), UDim2.fromOffset(50, 32), destroy).BackgroundColor3 = Color3.fromRGB(150, 50, 50)

-- arrastar pela barra de título (mouse + toque)
local dragging, dragStart, startPos
bind(title.InputBegan, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, frame.Position
    end
end)
bind(UIS.InputChanged, function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
