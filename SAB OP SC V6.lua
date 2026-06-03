--[[
    🌟🌟🌟 AMBARUS BRAINROT ULTIMATE V3 🌟🌟🌟
    💎 AUTO TAKE + SELECTOR | SCAM | FREEZE | FAKE ACCEPT | HITBOX 💎
    👑 Untuk TUANKU AmbaQu | JMK48 👑
    🧠 STEAL A BRAINROT - FULL REQUEST 🧠
    📱 DELTA ANDROID OPTIMIZED 📱
]]

-- ============================================
-- ANTI DETECTION
-- ============================================
task.spawn(function()
    local mt = getrawmetatable(game)
    if mt then
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if m == "Kick" or m == "Ban" then return nil end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end
end)

for _, v in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
    pcall(function()
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            local n = v.Name:lower()
            if n:find("ban") or n:find("kick") or n:find("detect") then v:Destroy() end
        end
    end)
end

-- ============================================
-- SERVICES
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local VU = game:GetService("VirtualUser")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Cam = WS.CurrentCamera
local CG = (gethui and gethui()) or game:GetService("CoreGui")

local Plr = Players.LocalPlayer
local Char = Plr.Character or Plr.CharacterAdded:Wait()
local Hum = Char:WaitForChild("Humanoid")
local Root = Char:WaitForChild("HumanoidRootPart")

-- ============================================
-- FLAGS
-- ============================================
local F = {
    AutoTake = false, TargetPlayer = nil, TargetBrainrot = nil,
    SmartTP = true, ReturnBase = true,
    ScamMode = false, FreezeTrade = false, FakeAccept = false,
    HitboxOn = false, HitboxSize = 5,
    SpeedWalk = false, SpeedAmt = 50,
    Fly = false, FlySpd = 50, Noclip = false,
    InfJump = false, AntiVoid = false, AntiAFK = true,
    FullBright = false,
}

local HitboxPart = nil
local SavedBase = nil

-- ============================================
-- NOTIFY (SIMPLE)
-- ============================================
local function Notify(t, m)
    pcall(function()
        local f = Instance.new("Frame", CG)
        f.Size = UDim2.new(0, 280, 0, 45)
        f.Position = UDim2.new(0.5, -140, 0, -50)
        f.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
        f.BorderSizePixel = 0; f.ZIndex = 999
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
        local s = Instance.new("UIStroke", f); s.Thickness = 1.5; s.Color = Color3.fromRGB(255, 120, 0)
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(1, -12, 1, 0); l.Position = UDim2.new(0, 6, 0, 0)
        l.BackgroundTransparency = 1; l.Text = t .. ": " .. m
        l.TextColor3 = Color3.fromRGB(255, 255, 255); l.TextSize = 12; l.Font = Enum.Font.GothamBold; l.TextWrapped = true
        TweenService:Create(f, TweenInfo.new(0.3), {Position = UDim2.new(0.5, -140, 0, 8)}):Play()
        task.delay(2.5, function() pcall(function() TweenService:Create(f, TweenInfo.new(0.2), {Position = UDim2.new(0.5, -140, 0, -50)}):Play(); task.wait(0.2); f:Destroy() end) end)
    end)
end

-- ============================================
-- GETTERS
-- ============================================
local function GC() return Plr.Character end
local function GH() local c = GC() return c and c:FindFirstChild("Humanoid") end
local function GR() local c = GC() return c and c:FindFirstChild("HumanoidRootPart") end

-- ============================================
-- SCAN BRAINROT DARI BASE TARGET (REAL DATA!)
-- ============================================
local function ScanBrainrotsFromTarget(targetPlayer)
    local list = {}
    local seen = {}
    
    if not targetPlayer or not targetPlayer.Character then return list end
    
    local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return list end
    
    local targetPos = targetRoot.Position
    
    -- Scan area sekitar target (BASE mereka)
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("Tool") or (v:IsA("BasePart") and v.Name ~= "Handle" and v.Name ~= "Head" and v.Name ~= "HumanoidRootPart" and v.Name ~= "") then
            local vPos = nil
            if v:IsA("BasePart") then vPos = v.Position
            elseif v.PrimaryPart then vPos = v.PrimaryPart.Position end
            
            if vPos and (vPos - targetPos).Magnitude < 150 then
                local name = v.Name
                if not seen[name] and name ~= "" then
                    seen[name] = true
                    table.insert(list, {Name = name, Object = v, Position = vPos, IsTool = v:IsA("Tool")})
                end
            end
        end
    end
    
    -- Juga scan inventory target (backpack)
    for _, v in ipairs(targetPlayer.Backpack:GetChildren()) do
        if v:IsA("Tool") and not seen[v.Name] then
            seen[v.Name] = true
            table.insert(list, {Name = v.Name, Object = v, IsTool = true, InBackpack = true})
        end
    end
    
    return list
end

local function GetPlayers()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= Plr then table.insert(list, p) end end
    return list
end

local function FindBase()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Model") then
            local n = v.Name:lower()
            if n:find("base") or n:find("safe") or n:find("spawn") or n:find("lobby") then
                return v:GetPivot() or (v.PrimaryPart and v.PrimaryPart.CFrame) or v.CFrame
            end
        end
    end
    return CFrame.new(0, 50, 0)
end

local function FindTradeArea()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Model") then
            local n = v.Name:lower()
            if n:find("trade") or n:find("shop") or n:find("market") then
                return v:GetPivot() or (v.PrimaryPart and v.PrimaryPart.CFrame) or v.CFrame
            end
        end
    end
    return nil
end

-- ============================================
-- SMART STEAL - AMBIL BRAINROT DARI BASE TARGET!
-- ============================================
local function SmartSteal(target, brainrotName)
    if not target then return 0 end
    local stolen = 0
    local myRoot = GR()
    local myBase = SavedBase or FindBase()
    if not myRoot then return 0 end
    
    -- Scan brainrot DARI BASE TARGET
    local brainrots = ScanBrainrotsFromTarget(target)
    
    for _, br in ipairs(brainrots) do
        local match = (not brainrotName or brainrotName == "All" or br.Name:lower():find(brainrotName:lower()))
        if match and br.Object and br.Object.Parent then
            -- Smart Teleport ke brainrot
            if br.Position and F.SmartTP then
                myRoot.CFrame = CFrame.new(br.Position) + Vector3.new(0, 3, 0)
                task.wait(0.06)
            end
            
            -- Ambil brainrot
            pcall(function()
                if br.IsTool then
                    br.Object.Parent = Plr.Backpack
                else
                    firetouchinterest(myRoot, br.Object, 0)
                    firetouchinterest(myRoot, br.Object, 1)
                end
                stolen += 1
            end)
        end
    end
    
    -- Kembali ke base
    if stolen > 0 and F.ReturnBase and F.SmartTP then
        task.wait(0.1)
        myRoot.CFrame = myBase + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
    end
    
    return stolen
end

-- ============================================
-- HITBOX (SUBTLE - AGAK TRANSPARAN)
-- ============================================
local function CreateHitbox()
    if HitboxPart then HitboxPart:Destroy() end
    local root = GR()
    if not root then return end
    
    local part = Instance.new("Part")
    part.Name = "Hitbox"
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(F.HitboxSize, F.HitboxSize, F.HitboxSize)
    part.Position = root.Position
    part.Anchored = true
    part.CanCollide = false
    part.Transparency = 0.8
    part.Color = Color3.fromRGB(200, 255, 200)
    part.Material = Enum.Material.ForceField
    part.Parent = WS
    
    -- Outline sangat tipis
    local outline = Instance.new("SelectionBox")
    outline.Color3 = Color3.fromRGB(150, 255, 150)
    outline.LineThickness = 0.02
    outline.Transparency = 0.7
    outline.Adornee = part
    outline.Parent = part
    
    HitboxPart = part
end

local function UpdateHitbox()
    if not F.HitboxOn then
        if HitboxPart then HitboxPart:Destroy(); HitboxPart = nil end
        return
    end
    local root = GR()
    if not root then return end
    if not HitboxPart or not HitboxPart.Parent then CreateHitbox() end
    if HitboxPart then
        HitboxPart.Size = Vector3.new(F.HitboxSize, F.HitboxSize, F.HitboxSize)
        HitboxPart.Position = root.Position
    end
end

-- ============================================
-- SCAM + FREEZE + FAKE ACCEPT
-- ============================================
local function FreezeAllTrade()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") and v.Name:lower():find("trade") then
            v.Anchored = true
            v.Velocity = Vector3.new(0, 0, 0)
        end
    end
    Notify("Trade", "All trade FROZEN!")
end

local function FakeAcceptTrade()
    local myRoot = GR()
    if not myRoot then return end
    
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("accept") or v.Name:lower():find("confirm") or v.Name:lower():find("trade")) then
            firetouchinterest(myRoot, v, 0)
            firetouchinterest(myRoot, v, 1)
        end
    end
    Notify("Scam", "Fake accept sent!")
end

local function ScamAllTrades()
    local myRoot = GR()
    if not myRoot then return end
    
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("trade") or v.Name:lower():find("accept") or v.Name:lower():find("confirm")) then
            firetouchinterest(myRoot, v, 0)
            firetouchinterest(myRoot, v, 1)
        end
    end
    Notify("Scam", "Scam mode executed!")
end

-- ============================================
-- SCREEN GUI
-- ============================================
local SG = Instance.new("ScreenGui", CG)
SG.Name = "AmbarusBrainrotV3"; SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Logo = Instance.new("TextButton", SG)
Logo.Size = UDim2.new(0, 50, 0, 50); Logo.Position = UDim2.new(1, -60, 0.5, -25)
Logo.BackgroundColor3 = Color3.fromRGB(255, 100, 0); Logo.Text = "🧠"
Logo.TextSize = 24; Logo.Font = Enum.Font.GothamBold; Logo.BorderSizePixel = 0; Logo.ZIndex = 50
Instance.new("UICorner", Logo).CornerRadius = UDim.new(0, 25)
local LS = Instance.new("UIStroke", Logo); LS.Thickness = 2; LS.Color = Color3.fromRGB(255, 255, 255); LS.Transparency = 0.3

local Main = Instance.new("Frame", SG)
Main.Size = UDim2.new(0, 360, 0, 490); Main.Position = UDim2.new(0.5, -180, 0.5, -245)
Main.BackgroundColor3 = Color3.fromRGB(12, 12, 22); Main.BorderSizePixel = 0
Main.Visible = false; Main.Active = true; Main.Draggable = true; Main.ClipsDescendants = true; Main.ZIndex = 20
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local MS = Instance.new("UIStroke", Main); MS.Thickness = 2; MS.Color = Color3.fromRGB(255, 100, 0); MS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local Hdr = Instance.new("Frame", Main)
Hdr.Size = UDim2.new(1, 0, 0, 48); Hdr.BackgroundColor3 = Color3.fromRGB(16, 16, 28); Hdr.BorderSizePixel = 0
Instance.new("UICorner", Hdr).CornerRadius = UDim.new(0, 12)
local HC2 = Instance.new("Frame", Hdr); HC2.Size = UDim2.new(1, 0, 0.5, 0)
HC2.Position = UDim2.new(0, 0, 0.5, 0); HC2.BackgroundColor3 = Color3.fromRGB(16, 16, 28); HC2.BorderSizePixel = 0

local Ttl = Instance.new("TextLabel", Hdr); Ttl.Size = UDim2.new(0, 200, 0, 24)
Ttl.Position = UDim2.new(0, 10, 0, 6); Ttl.BackgroundTransparency = 1
Ttl.Text = "🧠 BRAINROT V3"; Ttl.TextColor3 = Color3.fromRGB(255, 255, 255)
Ttl.TextSize = 15; Ttl.Font = Enum.Font.GothamBlack; Ttl.TextXAlignment = Enum.TextXAlignment.Left

local Sub = Instance.new("TextLabel", Hdr); Sub.Size = UDim2.new(0, 200, 0, 14)
Sub.Position = UDim2.new(0, 10, 0, 30); Sub.BackgroundTransparency = 1
Sub.Text = "👑 TUANKU AmbaQu | JMK48"; Sub.TextColor3 = Color3.fromRGB(255, 150, 0)
Sub.TextSize = 9; Sub.Font = Enum.Font.Gotham; Sub.TextXAlignment = Enum.TextXAlignment.Left

local Close = Instance.new("TextButton", Hdr); Close.Size = UDim2.new(0, 26, 0, 26)
Close.Position = UDim2.new(1, -32, 0, 11); Close.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Close.Text = "✕"; Close.TextColor3 = Color3.fromRGB(255, 255, 255); Close.TextSize = 12
Close.Font = Enum.Font.GothamBold; Close.BorderSizePixel = 0
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 13)

-- TAB BAR
local TB = Instance.new("Frame", Main); TB.Size = UDim2.new(1, -6, 0, 38)
TB.Position = UDim2.new(0, 3, 0, 50); TB.BackgroundColor3 = Color3.fromRGB(18, 18, 30); TB.BorderSizePixel = 0; TB.ClipsDescendants = true
Instance.new("UICorner", TB).CornerRadius = UDim.new(0, 6)

local TSc = Instance.new("ScrollingFrame", TB); TSc.Size = UDim2.new(1, -2, 1, 0)
TSc.Position = UDim2.new(0, 1, 0, 0); TSc.BackgroundTransparency = 1; TSc.BorderSizePixel = 0
TSc.ScrollBarThickness = 1; TSc.ScrollBarImageColor3 = Color3.fromRGB(255, 100, 0)
TSc.CanvasSize = UDim2.new(3, 0, 0, 0); TSc.ScrollingDirection = Enum.ScrollingDirection.XY
local TL = Instance.new("UIListLayout", TSc); TL.FillDirection = Enum.FillDirection.Horizontal
TL.SortOrder = Enum.SortOrder.LayoutOrder; TL.Padding = UDim.new(0, 2); TL.VerticalAlignment = Enum.VerticalAlignment.Center

local CA = Instance.new("Frame", Main); CA.Size = UDim2.new(1, -6, 1, -94)
CA.Position = UDim2.new(0, 3, 0, 90); CA.BackgroundColor3 = Color3.fromRGB(14, 14, 24)
CA.BorderSizePixel = 0; CA.ClipsDescendants = true
Instance.new("UICorner", CA).CornerRadius = UDim.new(0, 6)

-- TAB SYSTEM
local Tabs = {}; local Pages = {}

local function CreatePage(name)
    local p = Instance.new("Frame", CA); p.Size = UDim2.new(1, 0, 1, 0); p.BackgroundTransparency = 1; p.Visible = false
    local sc = Instance.new("ScrollingFrame", p); sc.Size = UDim2.new(1, -2, 1, -2)
    sc.Position = UDim2.new(0, 1, 0, 1); sc.BackgroundTransparency = 1; sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 2; sc.ScrollBarImageColor3 = Color3.fromRGB(255, 100, 0)
    sc.CanvasSize = UDim2.new(0, 0, 5, 0); sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
    local li = Instance.new("UIListLayout", sc); li.FillDirection = Enum.FillDirection.Vertical
    li.SortOrder = Enum.SortOrder.LayoutOrder; li.Padding = UDim.new(0, 4)
    local pad = Instance.new("UIPadding", sc); pad.PaddingTop = UDim.new(0, 3)
    pad.PaddingBottom = UDim.new(0, 3); pad.PaddingLeft = UDim.new(0, 2); pad.PaddingRight = UDim.new(0, 2)
    Pages[name] = {Frame = p, Scroll = sc}
    return p, sc
end

local function SwitchTab(name)
    for n, pg in pairs(Pages) do pg.Frame.Visible = (n == name) end
    for n, tb in pairs(Tabs) do
        TweenService:Create(tb.Btn, TweenInfo.new(0.15), {
            BackgroundColor3 = (n == name) and Color3.fromRGB(255, 100, 0) or Color3.fromRGB(30, 30, 44)
        }):Play()
        tb.Btn.TextColor3 = (n == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 180)
    end
end

local function CreateTab(name, icon, order)
    local btn = Instance.new("TextButton", TSc); btn.Size = UDim2.new(0, 80, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 44); btn.Text = icon .. " " .. name
    btn.TextColor3 = Color3.fromRGB(160, 160, 180); btn.TextSize = 9
    btn.Font = Enum.Font.GothamBold; btn.BorderSizePixel = 0; btn.LayoutOrder = order
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    btn.MouseButton1Click:Connect(function() SwitchTab(name) end)
    Tabs[name] = {Btn = btn}
    return btn
end

-- UI COMPONENTS (COMPACT)
local function Sec(sc, t, e)
    local s = Instance.new("Frame", sc); s.Size = UDim2.new(1, -2, 0, 28)
    s.BackgroundColor3 = Color3.fromRGB(20, 20, 34); s.BorderSizePixel = 0; s.LayoutOrder = 1
    Instance.new("UICorner", s).CornerRadius = UDim.new(0, 5)
    local l = Instance.new("TextLabel", s); l.Size = UDim2.new(1, -8, 1, 0)
    l.Position = UDim2.new(0, 6, 0, 0); l.BackgroundTransparency = 1
    l.Text = e .. " " .. t; l.TextColor3 = Color3.fromRGB(255, 150, 0); l.TextSize = 10
    l.Font = Enum.Font.GothamBold; l.TextXAlignment = Enum.TextXAlignment.Left
    return s
end

local function Toggle(sc, n, d, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 42)
    f.BackgroundColor3 = Color3.fromRGB(24, 24, 38); f.BorderSizePixel = 0; f.LayoutOrder = 2
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(0.55, 0, 1, 0)
    lb.Position = UDim2.new(0, 8, 0, 0); lb.BackgroundTransparency = 1
    lb.Text = n; lb.TextColor3 = Color3.fromRGB(220, 220, 230); lb.TextSize = 10
    lb.Font = Enum.Font.Gotham; lb.TextXAlignment = Enum.TextXAlignment.Left
    local bg = Instance.new("Frame", f); bg.Size = UDim2.new(0, 42, 0, 22)
    bg.Position = UDim2.new(1, -52, 0.5, -11)
    bg.BackgroundColor3 = d and Color3.fromRGB(255, 100, 0) or Color3.fromRGB(170, 45, 45)
    bg.BorderSizePixel = 0; Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 11)
    local dot = Instance.new("Frame", bg); dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = d and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255); dot.BorderSizePixel = 0
    Instance.new("UICorner", dot).CornerRadius = UDim.new(0, 8)
    local toggled = d
    local clk = Instance.new("TextButton", f); clk.Size = UDim2.new(1, 0, 1, 0); clk.BackgroundTransparency = 1; clk.Text = ""
    clk.MouseButton1Click:Connect(function()
        toggled = not toggled
        bg.BackgroundColor3 = toggled and Color3.fromRGB(255, 100, 0) or Color3.fromRGB(170, 45, 45)
        TweenService:Create(dot, TweenInfo.new(0.2), {Position = toggled and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)}):Play()
        pcall(cb, toggled)
    end)
    return f
end

local function Slider(sc, n, minV, maxV, def, suf, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 60)
    f.BackgroundColor3 = Color3.fromRGB(24, 24, 38); f.BorderSizePixel = 0; f.LayoutOrder = 3
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, -16, 0, 16)
    lb.Position = UDim2.new(0, 8, 0, 3); lb.BackgroundTransparency = 1
    lb.Text = n .. ": " .. def .. " " .. suf; lb.TextColor3 = Color3.fromRGB(220, 220, 230)
    lb.TextSize = 9; lb.Font = Enum.Font.Gotham; lb.TextXAlignment = Enum.TextXAlignment.Left
    local sBg = Instance.new("Frame", f); sBg.Size = UDim2.new(1, -20, 0, 8)
    sBg.Position = UDim2.new(0, 10, 0, 26); sBg.BackgroundColor3 = Color3.fromRGB(45, 45, 60); sBg.BorderSizePixel = 0
    Instance.new("UICorner", sBg).CornerRadius = UDim.new(0, 4)
    local fill = Instance.new("Frame", sBg); local perc = (def - minV) / (maxV - minV)
    fill.Size = UDim2.new(perc, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(255, 120, 0); fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)
    local knob = Instance.new("Frame", sBg); knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(perc, -8, 0.5, -8); knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255); knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 8)
    local dragging = false
    local function upd(input)
        local pos = (input.Position.X - sBg.AbsolutePosition.X) / sBg.AbsoluteSize.X
        pos = math.clamp(pos, 0, 1); local val = math.floor(minV + (maxV - minV) * pos)
        fill.Size = UDim2.new(pos, 0, 1, 0); knob.Position = UDim2.new(pos, -8, 0.5, -8)
        lb.Text = n .. ": " .. val .. " " .. suf; pcall(cb, val)
    end
    knob.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end end)
    sBg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; upd(i) end end)
    UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    return f
end

local function Btn(sc, n, color, cb)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 38)
    f.BackgroundColor3 = color or Color3.fromRGB(255, 100, 0); f.BorderSizePixel = 0; f.LayoutOrder = 4
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, 0, 1, 0)
    lb.BackgroundTransparency = 1; lb.Text = n; lb.TextColor3 = Color3.fromRGB(255, 255, 255)
    lb.TextSize = 10; lb.Font = Enum.Font.GothamBold
    local clk = Instance.new("TextButton", f); clk.Size = UDim2.new(1, 0, 1, 0); clk.BackgroundTransparency = 1; clk.Text = ""
    clk.MouseButton1Click:Connect(function()
        TweenService:Create(f, TweenInfo.new(0.06), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        task.wait(0.06); TweenService:Create(f, TweenInfo.new(0.06), {BackgroundColor3 = color or Color3.fromRGB(255, 100, 0)}):Play()
        pcall(cb)
    end)
    return f
end

local function Lbl(sc, t, c)
    local f = Instance.new("Frame", sc); f.Size = UDim2.new(1, -2, 0, 26)
    f.BackgroundColor3 = Color3.fromRGB(24, 24, 38); f.BorderSizePixel = 0; f.LayoutOrder = 5
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local lb = Instance.new("TextLabel", f); lb.Size = UDim2.new(1, -8, 1, 0)
    lb.Position = UDim2.new(0, 4, 0, 0); lb.BackgroundTransparency = 1
    lb.Text = t; lb.TextColor3 = c or Color3.fromRGB(255, 255, 255); lb.TextSize = 9
    lb.Font = Enum.Font.Gotham; lb.TextWrapped = true
    return f
end

-- ============================================
-- CREATE PAGES & TABS (5 TABS!)
-- ============================================
local BrainPg, BrainSc = CreatePage("Brainrot")
local ScamPg, ScamSc = CreatePage("Scam")
local MovePg, MoveSc = CreatePage("Move")
local SetPg, SetSc = CreatePage("Set")

BrainPg.Visible = true

CreateTab("Brain", "🧠", 1)
CreateTab("Scam", "🤑", 2)
CreateTab("Move", "🚀", 3)
CreateTab("Set", "⚙️", 4)

SwitchTab("Brain")

-- ============================================
-- BRAINROT TAB - PLAYER SELECTOR + BRAINROT SELECTOR
-- ============================================
Sec(BrainSc, "PLAYER TARGET", "👤")
local playerList = GetPlayers()

Btn(BrainSc, "🔄 Refresh Players", Color3.fromRGB(100, 150, 200), function()
    playerList = GetPlayers()
    local names = {}
    for _, p in ipairs(playerList) do table.insert(names, p.Name) end
    Notify("Players", #playerList .. " players")
end)

for _, p in ipairs(playerList) do
    Btn(BrainSc, "👤 " .. p.Name, Color3.fromRGB(80, 120, 180), function()
        F.TargetPlayer = p
        Notify("Target", p.Name)
        -- Tampilkan brainrot dari target ini
        local brs = ScanBrainrotsFromTarget(p)
        local brNames = {}
        for _, br in ipairs(brs) do table.insert(brNames, br.Name) end
        if #brNames > 0 then
            Notify("Brainrots", #brNames .. ": " .. table.concat(brNames, ", "))
        else
            Notify("Brainrots", "Tidak ada brainrot di base " .. p.Name)
        end
    end)
end

Btn(BrainSc, "🎯 Target ALL", Color3.fromRGB(255, 150, 0), function()
    F.TargetPlayer = nil
    Notify("Target", "ALL Players")
end)

Sec(BrainSc, "BRAINROT SELECTOR", "🧠")

-- Tampilkan brainrot berdasarkan target terpilih
Btn(BrainSc, "🔄 Scan Brainrots Target", Color3.fromRGB(0, 200, 100), function()
    if F.TargetPlayer then
        local brs = ScanBrainrotsFromTarget(F.TargetPlayer)
        local brNames = {}
        for _, br in ipairs(brs) do table.insert(brNames, br.Name) end
        Notify("Scan", #brs .. " brainrots di base " .. F.TargetPlayer.Name)
        if #brNames > 0 then
            Notify("List", table.concat(brNames, ", "))
        end
    else
        Notify("Error", "Pilih player target dulu!")
    end
end)

-- Tampilkan brainrot yang tersedia (diambil dari scan semua player)
local allBrainrots = {}
for _, p in ipairs(playerList) do
    local brs = ScanBrainrotsFromTarget(p)
    for _, br in ipairs(brs) do
        if not allBrainrots[br.Name] then
            allBrainrots[br.Name] = br.Name
        end
    end
end

for name, _ in pairs(allBrainrots) do
    Btn(BrainSc, "🧠 " .. name, Color3.fromRGB(0, 180, 150), function()
        F.TargetBrainrot = name
        Notify("Brainrot", "Target: " .. name)
    end)
end

Btn(BrainSc, "🧠 Target ALL", Color3.fromRGB(0, 220, 100), function()
    F.TargetBrainrot = "All"
    Notify("Brainrot", "Target: ALL")
end)

Sec(BrainSc, "AUTO STEAL", "⚡")
Toggle(BrainSc, "Auto Take Brainrot", false, function(v)
    F.AutoTake = v
    Notify("Auto Take", v and "ON" or "OFF")
end)
Toggle(BrainSc, "Smart Teleport", true, function(v) F.SmartTP = v end)
Toggle(BrainSc, "Return to Base", true, function(v) F.ReturnBase = v end)

Btn(BrainSc, "🔫 STEAL NOW!", Color3.fromRGB(255, 50, 50), function()
    local target = F.TargetPlayer
    local brName = F.TargetBrainrot or "All"
    local total = 0
    
    if target then
        total = SmartSteal(target, brName)
        Notify("Steal", total .. " from " .. target.Name)
    else
        for _, p in ipairs(playerList) do
            total += SmartSteal(p, brName)
        end
        Notify("Mass Steal", total .. " total!")
    end
end)

Btn(BrainSc, "💾 Save My Base", Color3.fromRGB(200, 200, 50), function()
    local r = GR()
    if r then SavedBase = r.CFrame; Notify("Base", "Saved!") end
end)

Btn(BrainSc, "🏠 TP to Base", Color3.fromRGB(0, 200, 100), function()
    local r = GR()
    local base = SavedBase or FindBase()
    if r then r.CFrame = base; Notify("TP", "Base!") end
end)

-- ============================================
-- SCAM TAB
-- ============================================
Sec(ScamSc, "SCAM SYSTEM", "🤑")
Toggle(ScamSc, "Scam Mode", false, function(v)
    F.ScamMode = v
    Notify("Scam", v and "Scam Mode ON!" or "OFF")
end)

Sec(ScamSc, "TRADE CONTROL", "💱")
Toggle(ScamSc, "Freeze Trade", false, function(v)
    F.FreezeTrade = v
    if v then FreezeAllTrade() end
    Notify("Freeze", v and "Trade FROZEN!" or "Unfrozen")
end)

Btn(ScamSc, "🎭 Fake Accept Trade", Color3.fromRGB(255, 50, 50), function()
    FakeAcceptTrade()
    Notify("Fake", "Accept sent!")
end)

Btn(ScamSc, "💸 Scam All Trades", Color3.fromRGB(255, 80, 0), function()
    ScamAllTrades()
    Notify("Scam", "All trades scammed!")
end)

Btn(ScamSc, "📍 Teleport to Trade", Color3.fromRGB(0, 200, 200), function()
    local tradeCF = FindTradeArea()
    if tradeCF then
        local r = GR()
        if r then r.CFrame = tradeCF + Vector3.new(0, 3, 0); Notify("TP", "Trade!") end
    else
        Notify("Error", "Trade area not found!")
    end
end)

Btn(ScamSc, "🔒 Lock All Trades", Color3.fromRGB(200, 50, 50), function()
    for _, v in ipairs(WS:GetDescendants()) do
        if v:IsA("BasePart") and v.Name:lower():find("trade") then
            v.Anchored = true
            v.Transparency = 0.5
        end
    end
    Notify("Lock", "All trades locked!")
end)

-- ============================================
-- MOVEMENT TAB
-- ============================================
Sec(MoveSc, "SPEED & FLY", "⚡")
Toggle(MoveSc, "Speed Walk", false, function(v)
    F.SpeedWalk = v
    local h = GH()
    if h then h.WalkSpeed = v and F.SpeedAmt or 16 end
end)
Slider(MoveSc, "Speed", 16, 300, 50, "spd", function(v)
    F.SpeedAmt = v
    if F.SpeedWalk then local h = GH(); if h then h.WalkSpeed = v end end
end)
Toggle(MoveSc, "Fly [F]", false, function(v) F.Fly = v end)
Slider(MoveSc, "Fly Speed", 10, 500, 50, "spd", function(v) F.FlySpd = v end)

Sec(MoveSc, "PROTECTION", "🛡️")
Toggle(MoveSc, "Noclip", false, function(v) F.Noclip = v end)
Toggle(MoveSc, "Inf Jump", false, function(v) F.InfJump = v end)
Toggle(MoveSc, "Anti Void", false, function(v) F.AntiVoid = v end)

Sec(MoveSc, "SUBTLE HITBOX", "🎯")
Toggle(MoveSc, "Show Hitbox", false, function(v)
    F.HitboxOn = v
    if v then CreateHitbox() else if HitboxPart then HitboxPart:Destroy(); HitboxPart = nil end end
    Notify("Hitbox", v and "ON (Subtle)" or "OFF")
end)
Slider(MoveSc, "Hitbox Size", 1, 20, 5, "x", function(v)
    F.HitboxSize = v
    UpdateHitbox()
end)

-- ============================================
-- SETTINGS TAB
-- ============================================
Sec(SetSc, "PROTECTION", "🛡️")
Toggle(SetSc, "Anti AFK", true, function(v) F.AntiAFK = v end)
Toggle(SetSc, "Full Bright", false, function(v)
    F.FullBright = v
    Lighting.Brightness = v and 3 or 1
end)

Sec(SetSc, "UTILITY", "🔧")
Btn(SetSc, "🔄 Rejoin", Color3.fromRGB(50, 150, 220), function() TeleportService:Teleport(game.PlaceId, Plr) end)
Btn(SetSc, "📉 FPS Boost", Color3.fromRGB(150, 100, 200), function() settings().Rendering.QualityLevel = "Level01"; Lighting.GlobalShadows = false end)

Sec(SetSc, "CREDITS", "💎")
Lbl(SetSc, "🧠 Brainrot V3 🧠", Color3.fromRGB(255, 150, 0))
Lbl(SetSc, "👑 TUANKU AmbaQu 👑", Color3.fromRGB(255, 255, 255))
Lbl(SetSc, "💎 FULL REQUEST 💎", Color3.fromRGB(255, 120, 0))

-- ============================================
-- LOGO & CLOSE
-- ============================================
Logo.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Logo.Position = Main.Visible and UDim2.new(1, -60, 0.1, 0) or UDim2.new(1, -60, 0.5, -25)
end)
Close.MouseButton1Click:Connect(function()
    Main.Visible = false
    Logo.Position = UDim2.new(1, -60, 0.5, -25)
end)

-- ============================================
-- MAIN LOOP
-- ============================================
RunService.Heartbeat:Connect(function()
    local c = GC(); local h = GH(); local r = GR()
    if not c or not r then
        if HitboxPart then HitboxPart:Destroy(); HitboxPart = nil end
        return
    end
    
    -- Auto Take
    if F.AutoTake then
        local target = F.TargetPlayer
        local brName = F.TargetBrainrot or "All"
        local targets = target and {target} or playerList
        for _, p in ipairs(targets) do
            SmartSteal(p, brName)
        end
    end
    
    -- Fly
    if F.Fly then
        local bv = r:FindFirstChild("FBV") or Instance.new("BodyVelocity")
        local bg = r:FindFirstChild("FBG") or Instance.new("BodyGyro")
        bv.Name = "FBV"; bv.MaxForce = Vector3.new(400000,400000,400000); bv.Parent = r
        bg.Name = "FBG"; bg.MaxTorque = Vector3.new(400000,400000,400000); bg.P = 30000; bg.D = 1000
        bg.CFrame = Cam.CFrame; bg.Parent = r
        local dir = Vector3.new(0,0,0); local spd = F.FlySpd or 50
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end
        if dir.Magnitude > 1 then dir = dir.Unit end
        bv.Velocity = dir * spd
    else
        local bv = r:FindFirstChild("FBV"); local bg = r:FindFirstChild("FBG")
        if bv then bv:Destroy() end; if bg then bg:Destroy() end
    end
    
    -- Noclip
    if F.Noclip then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end
    
    -- Hitbox
    if F.HitboxOn then UpdateHitbox() end
    
    -- Freeze Trade
    if F.FreezeTrade then FreezeAllTrade() end
    
    -- Scam Mode
    if F.ScamMode then ScamAllTrades() end
    
    -- Inf Jump
    if F.InfJump and h then
        h:SetStateEnabled(Enum.HumanoidStateType.Landed, false)
        if h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end
    end
    
    -- Anti Void
    if F.AntiVoid and r.Position.Y < -50 then
        r.CFrame = CFrame.new(r.Position.X, 50, r.Position.Z)
    end
end)

-- Anti AFK
Plr.Idled:Connect(function()
    if F.AntiAFK then VU:CaptureController(); VU:ClickButton2(Vector2.new(0,0)) end
end)

-- Fly Keybind
UIS.InputBegan:Connect(function(i, g) if g then return end; if i.KeyCode == Enum.KeyCode.F then F.Fly = not F.Fly end end)

-- Character Handler
Plr.CharacterAdded:Connect(function(c)
    task.wait(0.5); Char = c; Hum = c:WaitForChild("Humanoid"); Root = c:WaitForChild("HumanoidRootPart")
    if F.SpeedWalk then Hum.WalkSpeed = F.SpeedAmt end
    if F.HitboxOn then CreateHitbox() end
end)

SavedBase = FindBase()
Notify("✅ BRAINROT V3", "AutoTake+Selector | Scam | Freeze | Fake Accept | JMK48!")
print("🧠 AMBARUS BRAINROT ULTIMATE V3 LOADED! 🧠")
