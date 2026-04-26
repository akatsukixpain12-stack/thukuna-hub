--// QUANTUM DRAGON v9.5 - FULL FEATURED BUILD
--// Draggable Tabbed UI | Silent Aim | Smooth Aimbot | ESP | Misc Features

local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local UserInputService= game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")
local Camera          = workspace.CurrentCamera
local player          = Players.LocalPlayer
local Mouse           = player:GetMouse()

-- ── Cleanup ──────────────────────────────────
if _G.QD_Connections then
    for _, c in ipairs(_G.QD_Connections) do pcall(function() c:Disconnect() end) end
end
_G.QD_Connections = {}
if _G.QD_Drawings then
    for _, d in ipairs(_G.QD_Drawings) do pcall(function() d:Remove() end) end
end
_G.QD_Drawings = {}
if player.PlayerGui:FindFirstChild("QuantumDragonV95") then
    player.PlayerGui.QuantumDragonV95:Destroy()
end

local function track(c) table.insert(_G.QD_Connections, c) end
local function trackD(d) table.insert(_G.QD_Drawings, d) end

-- ── Theme ─────────────────────────────────────
local C = {
    NEON    = Color3.fromRGB(0, 220, 255),
    NEON2   = Color3.fromRGB(255, 60, 120),
    BG      = Color3.fromRGB(8, 8, 14),
    BG2     = Color3.fromRGB(14, 14, 22),
    BTN     = Color3.fromRGB(20, 20, 30),
    DIM     = Color3.fromRGB(38, 38, 52),
    WHITE   = Color3.new(1,1,1),
    BLACK   = Color3.new(0,0,0),
    GREY    = Color3.fromRGB(120,120,140),
    GREEN   = Color3.fromRGB(0, 220, 100),
    RED     = Color3.fromRGB(255, 60, 60),
}

-- ── State ─────────────────────────────────────
local S = {
    aim         = false,
    silent      = false,
    showFOV     = false,
    esp         = false,
    espNames    = true,
    espHealth   = true,
    espDistance = true,
    spec        = false,
    noclip      = false,
    infJump     = false,
    crosshair   = false,
    teamCheck   = false,
    holdToAim   = false,
    aimPart     = "Head",       -- Head | HumanoidRootPart | Torso
    fovRadius   = 150,
    smooth      = 12,   -- stored as 1-30, divided by 100 at use site
    walkSpeed   = 16,
    jumpPower   = 50,
    tSpeed      = 275,
    target      = nil,
}

-- ── GUI Root ──────────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name = "QuantumDragonV95"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = player:WaitForChild("PlayerGui")

local W, H = 580, 580

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, W, 0, H)
main.Position = UDim2.new(0.5, -W/2, 0.5, -H/2)
main.BackgroundColor3 = C.BG
main.BorderSizePixel = 0
main.ClipsDescendants = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

-- Outer glow stroke
local stroke = Instance.new("UIStroke", main)
stroke.Color = C.NEON
stroke.Thickness = 1.5
stroke.Transparency = 0.3

-- ── Header ────────────────────────────────────
local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = C.BG2
header.BorderSizePixel = 0
header.ZIndex = 10
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)

-- fill bottom corners of header
local hFill = Instance.new("Frame", header)
hFill.Size = UDim2.new(1, 0, 0.5, 0)
hFill.Position = UDim2.new(0, 0, 0.5, 0)
hFill.BackgroundColor3 = C.BG2
hFill.BorderSizePixel = 0
hFill.ZIndex = 10

local titleLbl = Instance.new("TextLabel", header)
titleLbl.Size = UDim2.new(1, -90, 1, 0)
titleLbl.Position = UDim2.new(0, 14, 0, 0)
titleLbl.Text = "⚡  QUANTUM DRAGON  v9.5"
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 15
titleLbl.TextColor3 = C.NEON
titleLbl.BackgroundTransparency = 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 11

local minBtn = Instance.new("TextButton", header)
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -38, 0, 8)
minBtn.Text = "—"
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.BackgroundColor3 = C.BTN
minBtn.TextColor3 = C.WHITE
minBtn.BorderSizePixel = 0
minBtn.ZIndex = 12
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 4)

-- Restore pill
local resBtn = Instance.new("TextButton", gui)
resBtn.Size = UDim2.new(0, 52, 0, 52)
resBtn.Position = UDim2.new(0, 14, 0.5, -26)
resBtn.Text = "QD"
resBtn.Font = Enum.Font.GothamBold
resBtn.TextSize = 13
resBtn.Visible = false
resBtn.BackgroundColor3 = C.BG2
resBtn.TextColor3 = C.NEON
resBtn.BorderSizePixel = 0
Instance.new("UICorner", resBtn).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", resBtn).Color = C.NEON

-- ── Drag ──────────────────────────────────────
do
    local drag, ds, sp = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true; ds = i.Position; sp = main.Position
        end
    end)
    track(UserInputService.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - ds
            main.Position = UDim2.new(sp.X.Scale, sp.X.Offset+d.X, sp.Y.Scale, sp.Y.Offset+d.Y)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end))
end

minBtn.MouseButton1Click:Connect(function() main.Visible = false; resBtn.Visible = true end)
resBtn.MouseButton1Click:Connect(function() main.Visible = true; resBtn.Visible = false end)

-- ── Tab Bar ───────────────────────────────────
local TAB_Y = 46
local tabBar = Instance.new("Frame", main)
tabBar.Size = UDim2.new(1, 0, 0, 36)
tabBar.Position = UDim2.new(0, 0, 0, TAB_Y)
tabBar.BackgroundColor3 = C.BG2
tabBar.BorderSizePixel = 0

local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 2)
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center

-- Content area
local CONTENT_Y = TAB_Y + 36 + 6
local content = Instance.new("Frame", main)
content.Size = UDim2.new(1, -16, 0, H - CONTENT_Y - 8)
content.Position = UDim2.new(0, 8, 0, CONTENT_Y)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0

local tabs = {}
local _activeTab = nil

local function makeTab(name)
    local btn2 = Instance.new("TextButton", tabBar)
    btn2.Size = UDim2.new(0, 110, 1, -6)
    btn2.Text = name
    btn2.Font = Enum.Font.GothamBold
    btn2.TextSize = 12
    btn2.BackgroundColor3 = C.BTN
    btn2.TextColor3 = C.GREY
    btn2.BorderSizePixel = 0
    Instance.new("UICorner", btn2).CornerRadius = UDim.new(0, 4)

    local page = Instance.new("ScrollingFrame", content)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C.NEON
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false

    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)

    local t = {btn = btn2, page = page, layout = layout}
    table.insert(tabs, t)

    btn2.MouseButton1Click:Connect(function()
        for _, tab in ipairs(tabs) do
            tab.page.Visible = false
            tab.btn.BackgroundColor3 = C.BTN
            tab.btn.TextColor3 = C.GREY
        end
        page.Visible = true
        btn2.BackgroundColor3 = C.NEON
        btn2.TextColor3 = C.BLACK
        _activeTab = t
    end)

    return t
end

local tabAim  = makeTab("🎯 AIMBOT")
local tabESP  = makeTab("👁 ESP")
local tabMisc = makeTab("⚙ MISC")
local tabPlrs = makeTab("👥 PLAYERS")

-- activate first tab
tabAim.page.Visible = true
tabAim.btn.BackgroundColor3 = C.NEON
tabAim.btn.TextColor3 = C.BLACK
_activeTab = tabAim

-- ── UI Helpers ────────────────────────────────
local function addPadding(page, top)
    local p = Instance.new("UIPadding", page)
    p.PaddingTop = UDim.new(0, top or 4)
    p.PaddingLeft = UDim.new(0, 4)
    p.PaddingRight = UDim.new(0, 4)
end

local function makeToggle(page, labelText, stateKey, order, onChange)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 36)
    row.BackgroundColor3 = C.BTN
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Text = labelText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = C.WHITE
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local pill = Instance.new("TextButton", row)
    pill.Size = UDim2.new(0, 44, 0, 22)
    pill.Position = UDim2.new(1, -52, 0.5, -11)
    pill.Text = ""
    pill.BorderSizePixel = 0
    pill.BackgroundColor3 = S[stateKey] and C.NEON or C.DIM
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = S[stateKey] and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = C.WHITE
    knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local on = S[stateKey]
        TweenService:Create(pill, TweenInfo.new(0.15), {BackgroundColor3 = on and C.NEON or C.DIM}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
        }):Play()
    end

    pill.MouseButton1Click:Connect(function()
        S[stateKey] = not S[stateKey]
        refresh()
        if onChange then onChange(S[stateKey]) end
    end)

    return row
end

local function makeSlider(page, labelText, stateKey, minV, maxV, order, fmt, onChange)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 52)
    row.BackgroundColor3 = C.BTN
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -10, 0, 22)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = C.WHITE
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local sliderTrack = Instance.new("Frame", row)
    sliderTrack.Size = UDim2.new(1, -20, 0, 6)
    sliderTrack.Position = UDim2.new(0, 10, 0, 32)
    sliderTrack.BackgroundColor3 = C.DIM
    sliderTrack.BorderSizePixel = 0
    Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", sliderTrack)
    fill.BackgroundColor3 = C.NEON
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new((S[stateKey] - minV)/(maxV - minV), 0, 1, 0)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function updateLabel(v)
        lbl.Text = labelText .. ":  " .. (fmt and string.format(fmt, v) or tostring(v))
    end
    updateLabel(S[stateKey])

    local sliding = false
    local function setVal(x)
        local pct = math.clamp((x - sliderTrack.AbsolutePosition.X) / sliderTrack.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        local v = math.floor(minV + pct * (maxV - minV))
        S[stateKey] = v
        updateLabel(v)
        if onChange then onChange(v) end
    end

    track(sliderTrack.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; setVal(i.Position.X) end
    end))
    track(UserInputService.InputChanged:Connect(function(i)
        if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then setVal(i.Position.X) end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
    end))

    return row
end

local function makeDropdown(page, labelText, options, current, order, onChange)
    local open = false
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 36)
    row.BackgroundColor3 = C.BTN
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.ClipsDescendants = false
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.5, 0, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Text = labelText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = C.WHITE
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local selBtn = Instance.new("TextButton", row)
    selBtn.Size = UDim2.new(0, 140, 0, 26)
    selBtn.Position = UDim2.new(1, -148, 0.5, -13)
    selBtn.Text = current .. "  ▾"
    selBtn.Font = Enum.Font.GothamBold
    selBtn.TextSize = 12
    selBtn.BackgroundColor3 = C.DIM
    selBtn.TextColor3 = C.NEON
    selBtn.BorderSizePixel = 0
    Instance.new("UICorner", selBtn).CornerRadius = UDim.new(0, 4)

    local dropdown = Instance.new("Frame", row)
    dropdown.Size = UDim2.new(0, 140, 0, #options * 28 + 4)
    dropdown.Position = UDim2.new(1, -148, 1, 2)
    dropdown.BackgroundColor3 = C.BG2
    dropdown.BorderSizePixel = 0
    dropdown.Visible = false
    dropdown.ZIndex = 50
    Instance.new("UICorner", dropdown).CornerRadius = UDim.new(0, 4)
    Instance.new("UIStroke", dropdown).Color = C.DIM

    for i, opt in ipairs(options) do
        local ob = Instance.new("TextButton", dropdown)
        ob.Size = UDim2.new(1, -4, 0, 24)
        ob.Position = UDim2.new(0, 2, 0, (i-1)*28 + 2)
        ob.Text = opt
        ob.Font = Enum.Font.Gotham
        ob.TextSize = 12
        ob.BackgroundColor3 = C.BTN
        ob.TextColor3 = C.WHITE
        ob.BorderSizePixel = 0
        ob.ZIndex = 51
        Instance.new("UICorner", ob).CornerRadius = UDim.new(0, 3)
        ob.MouseButton1Click:Connect(function()
            selBtn.Text = opt .. "  ▾"
            dropdown.Visible = false
            open = false
            onChange(opt)
        end)
    end

    selBtn.MouseButton1Click:Connect(function()
        open = not open
        dropdown.Visible = open
    end)

    return row
end

local function makeSectionHeader(page, text, order)
    local f = Instance.new("Frame", page)
    f.Size = UDim2.new(1, 0, 0, 24)
    f.BackgroundTransparency = 1
    f.LayoutOrder = order
    local l = Instance.new("TextLabel", f)
    l.Size = UDim2.new(1, 0, 1, 0)
    l.Text = "── " .. text .. " ──"
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextColor3 = C.NEON
    l.BackgroundTransparency = 1
    l.TextXAlignment = Enum.TextXAlignment.Left
    return f
end

local function makeButton(page, text, order, onClick)
    local b = Instance.new("TextButton", page)
    b.Size = UDim2.new(1, 0, 0, 36)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BackgroundColor3 = C.BTN
    b.TextColor3 = C.NEON
    b.BorderSizePixel = 0
    b.LayoutOrder = order
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    Instance.new("UIStroke", b).Color = C.DIM
    b.MouseButton1Click:Connect(onClick)
    return b
end

-- ── AIMBOT TAB ────────────────────────────────
addPadding(tabAim.page, 4)
makeSectionHeader(tabAim.page, "AIMBOT", 0)
makeToggle(tabAim.page, "Aimbot Enabled", "aim", 1)
makeToggle(tabAim.page, "Hold Right-Click to Aim", "holdToAim", 2)
makeToggle(tabAim.page, "Team Check (skip teammates)", "teamCheck", 3)
makeToggle(tabAim.page, "Show FOV Circle", "showFOV", 4, function(v)
    -- handled in loop
end)

makeSectionHeader(tabAim.page, "AIM SETTINGS", 10)
makeDropdown(tabAim.page, "Aim Part", {"Head","HumanoidRootPart","Torso"}, S.aimPart, 11, function(v)
    S.aimPart = v
end)
makeSlider(tabAim.page, "FOV Radius", "fovRadius", 30, 600, 12, "%d px")
makeSlider(tabAim.page, "Smoothness (1=snap)", "smooth", 1, 30, 13, "%d")

makeSectionHeader(tabAim.page, "SILENT AIM", 20)
makeToggle(tabAim.page, "Silent Aim", "silent", 21)

-- ── ESP TAB ───────────────────────────────────
addPadding(tabESP.page, 4)
makeSectionHeader(tabESP.page, "ESP", 0)
makeToggle(tabESP.page, "ESP Boxes", "esp", 1)
makeToggle(tabESP.page, "Player Names", "espNames", 2)
makeToggle(tabESP.page, "Health Bars", "espHealth", 3)
makeToggle(tabESP.page, "Distance", "espDistance", 4)

-- ── MISC TAB ──────────────────────────────────
addPadding(tabMisc.page, 4)
makeSectionHeader(tabMisc.page, "MOVEMENT", 0)
makeToggle(tabMisc.page, "Noclip", "noclip", 1)
makeToggle(tabMisc.page, "Infinite Jump", "infJump", 2)
makeSlider(tabMisc.page, "Walk Speed", "walkSpeed", 16, 300, 3, "%d")
makeSlider(tabMisc.page, "Jump Power", "jumpPower", 50, 300, 4, "%d")

makeSectionHeader(tabMisc.page, "TWEEN TP", 10)
makeSlider(tabMisc.page, "Tween Speed", "tSpeed", 50, 600, 11, "%d")
makeButton(tabMisc.page, "⚡  TWEEN TO TARGET", 12, function()
    if not (S.target and S.target.Character and player.Character) then return end
    local myHRP = player.Character:FindFirstChild("HumanoidRootPart")
    local tHRP  = S.target.Character:FindFirstChild("HumanoidRootPart")
    if not (myHRP and tHRP) then return end
    local dist = (myHRP.Position - tHRP.Position).Magnitude
    local t = math.clamp(dist / S.tSpeed, 0.05, 6)
    TweenService:Create(myHRP, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {CFrame = tHRP.CFrame * CFrame.new(0, 3, 2.5)}):Play()
end)
makeButton(tabMisc.page, "🔁  TELEPORT TO TARGET (instant)", 13, function()
    if not (S.target and S.target.Character and player.Character) then return end
    local myHRP = player.Character:FindFirstChild("HumanoidRootPart")
    local tHRP  = S.target.Character:FindFirstChild("HumanoidRootPart")
    if myHRP and tHRP then
        myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 3, 2.5)
    end
end)

makeSectionHeader(tabMisc.page, "SPECTATE", 20)
makeToggle(tabMisc.page, "Spectate Target", "spec", 21, function(v)
    if not v and player.Character then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if hum then Camera.CameraSubject = hum end
    end
end)

-- ── PLAYERS TAB ───────────────────────────────
addPadding(tabPlrs.page, 4)

local plrScroll = Instance.new("ScrollingFrame", tabPlrs.page)
plrScroll.Size = UDim2.new(1, 0, 0, 340)
plrScroll.BackgroundColor3 = C.BG2
plrScroll.BorderSizePixel = 0
plrScroll.ScrollBarThickness = 3
plrScroll.ScrollBarImageColor3 = C.NEON
plrScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
plrScroll.LayoutOrder = 0
Instance.new("UICorner", plrScroll).CornerRadius = UDim.new(0, 5)

local plrLayout = Instance.new("UIListLayout", plrScroll)
plrLayout.Padding = UDim.new(0, 4)
plrLayout.SortOrder = Enum.SortOrder.LayoutOrder
plrLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    plrScroll.CanvasSize = UDim2.new(0, 0, 0, plrLayout.AbsoluteContentSize.Y + 8)
end)

local targetLbl = Instance.new("TextLabel", tabPlrs.page)
targetLbl.Size = UDim2.new(1, 0, 0, 30)
targetLbl.Text = "Target:  none"
targetLbl.Font = Enum.Font.GothamBold
targetLbl.TextSize = 13
targetLbl.TextColor3 = C.NEON
targetLbl.BackgroundTransparency = 1
targetLbl.TextXAlignment = Enum.TextXAlignment.Left
targetLbl.LayoutOrder = 1

local refreshBtn = makeButton(tabPlrs.page, "🔄  Refresh List", 2, function()
    -- called below
end)

local function updateList()
    for _, v in ipairs(plrScroll:GetChildren()) do
        if v:IsA("TextButton") then v:Destroy() end
    end
    local all = Players:GetPlayers()
    table.sort(all, function(a, b) return a.Name:lower() < b.Name:lower() end)
    local order = 0
    for _, p in ipairs(all) do
        if p == player then continue end
        local isTarget = S.target == p
        local pB = Instance.new("TextButton", plrScroll)
        pB.Size = UDim2.new(1, -8, 0, 30)
        pB.LayoutOrder = order
        pB.Text = "  " .. p.Name
        pB.Font = Enum.Font.Gotham
        pB.TextSize = 13
        pB.TextXAlignment = Enum.TextXAlignment.Left
        pB.BackgroundColor3 = isTarget and C.NEON or C.BTN
        pB.TextColor3 = isTarget and C.BLACK or C.WHITE
        pB.BorderSizePixel = 0
        Instance.new("UICorner", pB).CornerRadius = UDim.new(0, 4)
        pB.MouseButton1Click:Connect(function()
            if S.target == p then S.target = nil else S.target = p end
            targetLbl.Text = "Target:  " .. (S.target and S.target.Name or "none")
            updateList()
        end)
        order += 1
    end
end

if refreshBtn then refreshBtn.MouseButton1Click:Connect(updateList) end

Players.PlayerAdded:Connect(updateList)
Players.PlayerRemoving:Connect(function(p)
    if S.target == p then S.target = nil; targetLbl.Text = "Target:  none" end
    updateList()
end)

-- ── FOV Circle ────────────────────────────────
local FOV = Drawing.new("Circle")
FOV.Thickness = 1.5
FOV.NumSides = 128
FOV.Radius = S.fovRadius
FOV.Filled = false
FOV.Visible = false
FOV.Color = C.NEON
FOV.Transparency = 1
trackD(FOV)

-- ── Crosshair ─────────────────────────────────
local chH = Drawing.new("Line")
chH.Thickness = 1; chH.Color = C.NEON; chH.Transparency = 1; chH.Visible = false
local chV = Drawing.new("Line")
chV.Thickness = 1; chV.Color = C.NEON; chV.Transparency = 1; chV.Visible = false
trackD(chH); trackD(chV)

-- crosshair toggle in misc
makeSectionHeader(tabMisc.page, "VISUALS", 30)
makeToggle(tabMisc.page, "Crosshair", "crosshair", 31)

-- ── Silent Aim Hook ───────────────────────────
local oldIndex
oldIndex = hookmetamethod(game, "__index", function(self, key)
    if S.silent and self == Mouse and (key == "Hit" or key == "Target") then
        local t = S.target
        if t and t.Character then
            local part = t.Character:FindFirstChild(S.aimPart)
                      or t.Character:FindFirstChild("HumanoidRootPart")
            if part then
                return key == "Hit" and part.CFrame or part
            end
        end
    end
    return oldIndex(self, key)
end)

-- ── Aimbot helpers ────────────────────────────
local function isTeammate(p)
    if not S.teamCheck then return false end
    return p.Team and player.Team and p.Team == player.Team
end

local function getBestTarget()
    local mousePos = UserInputService:GetMouseLocation()
    local bestDist = S.fovRadius
    local best = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p == player then continue end
        if isTeammate(p) then continue end
        local char = p.Character
        if not char then continue end
        local part = char:FindFirstChild(S.aimPart) or char:FindFirstChild("Head")
        if not part then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        local sp, onScr = Camera:WorldToViewportPoint(part.Position)
        if not onScr then continue end
        local d = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
        if d < bestDist then bestDist = d; best = p end
    end
    return best
end

-- ── Infinite Jump ─────────────────────────────
track(UserInputService.JumpRequest:Connect(function()
    if S.infJump and player.Character then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

-- ── Walk Speed / Jump Power apply ─────────────
local function applyCharStats()
    if not player.Character then return end
    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    hum.WalkSpeed = S.walkSpeed
    hum.JumpPower = S.jumpPower
end
track(player.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid")
    applyCharStats()
end))

-- ── Main Render Loop ──────────────────────────
track(RunService.RenderStepped:Connect(function()
    pcall(function()
        local mousePos = UserInputService:GetMouseLocation()
        local vp = Camera.ViewportSize

        -- FOV circle
        FOV.Visible = S.showFOV
        FOV.Radius = S.fovRadius
        FOV.Position = mousePos

        -- Crosshair
        if S.crosshair then
            local cx, cy = vp.X/2, vp.Y/2
            chH.Visible = true; chH.From = Vector2.new(cx-10, cy); chH.To = Vector2.new(cx+10, cy)
            chV.Visible = true; chV.From = Vector2.new(cx, cy-10); chV.To = Vector2.new(cx, cy+10)
        else
            chH.Visible = false; chV.Visible = false
        end

        -- Spectate
        if S.spec and S.target and S.target.Character then
            local hum = S.target.Character:FindFirstChildOfClass("Humanoid")
            if hum then Camera.CameraSubject = hum end
        end

        -- Walk speed / jump power continuous apply
        applyCharStats()

        -- Aimbot active check
        local aimActive = S.aim and (not S.holdToAim or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
        if not aimActive then return end

        -- Pick target
        local aimTarget = S.target
        if not aimTarget or not aimTarget.Character then
            aimTarget = getBestTarget()
        else
            -- validate target still alive and in FOV
            local part = aimTarget.Character:FindFirstChild(S.aimPart) or aimTarget.Character:FindFirstChild("Head")
            local hum = aimTarget.Character:FindFirstChildOfClass("Humanoid")
            if not part or not hum or hum.Health <= 0 then
                aimTarget = getBestTarget()
            end
        end

        if not aimTarget or not aimTarget.Character then return end
        local part = aimTarget.Character:FindFirstChild(S.aimPart)
                  or aimTarget.Character:FindFirstChild("Head")
        if not part then return end

        -- Velocity prediction
        local hrp = aimTarget.Character:FindFirstChild("HumanoidRootPart")
        local predictedPos = part.Position
        if hrp then
            predictedPos = part.Position + hrp.AssemblyLinearVelocity * 0.07
        end

        local sp, onScr = Camera:WorldToViewportPoint(predictedPos)
        if not onScr then return end
        if (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude > S.fovRadius then return end

        -- Smooth lerp
        local targetCF = CFrame.lookAt(Camera.CFrame.Position, predictedPos)
        Camera.CFrame = Camera.CFrame:Lerp(targetCF, S.smooth / 100)
    end)
end))

-- ── Noclip Loop ───────────────────────────────
track(RunService.Stepped:Connect(function()
    if not S.noclip then return end
    if not player.Character then return end
    for _, p in ipairs(player.Character:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = false
        end
    end
end))

-- ── ESP Loop ──────────────────────────────────
local espData = {}

track(RunService.Heartbeat:Connect(function()
    if not S.esp then
        for _, e in pairs(espData) do
            for _, d in pairs(e) do pcall(function() d.Visible = false end) end
        end
        return
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p == player then continue end
        local char = p.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")

        if not (hrp and hum) then
            if espData[p] then
                for _, d in pairs(espData[p]) do pcall(function() d.Visible = false end) end
            end
            continue
        end

        local sp, onScr = Camera:WorldToViewportPoint(hrp.Position)

        if not onScr then
            if espData[p] then
                for _, d in pairs(espData[p]) do pcall(function() d.Visible = false end) end
            end
            continue
        end

        -- Create drawings
        if not espData[p] then
            local box  = Drawing.new("Square"); trackD(box)
            local name = Drawing.new("Text");   trackD(name)
            local hpBg = Drawing.new("Square"); trackD(hpBg)
            local hpFg = Drawing.new("Square"); trackD(hpFg)
            local dist = Drawing.new("Text");   trackD(dist)
            name.Size = 13; name.Font = 2; name.Center = true; name.Outline = true
            dist.Size = 11; dist.Font = 2; dist.Center = true; dist.Outline = true
            espData[p] = {box=box, name=name, hpBg=hpBg, hpFg=hpFg, dist=dist}
        end

        local e = espData[p]
        local topY = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3.2, 0)).Y
        local botY = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.8, 0)).Y
        local sizeY = math.abs(botY - topY)
        local sizeX = sizeY * 0.55
        local posX  = sp.X - sizeX/2
        local posY  = math.min(topY, botY)
        local col   = (S.target == p) and C.RED or C.NEON
        local hpPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        local dist3 = math.floor((Camera.CFrame.Position - hrp.Position).Magnitude)

        -- Box
        e.box.Visible   = true
        e.box.Color     = col
        e.box.Thickness = S.target == p and 2 or 1
        e.box.Filled    = false
        e.box.Size      = Vector2.new(sizeX, sizeY)
        e.box.Position  = Vector2.new(posX, posY)

        -- Name
        e.name.Visible  = S.espNames
        e.name.Color    = col
        e.name.Text     = p.Name
        e.name.Position = Vector2.new(sp.X, posY - 16)

        -- Distance
        e.dist.Visible  = S.espDistance
        e.dist.Color    = C.WHITE
        e.dist.Text     = dist3 .. " studs"
        e.dist.Position = Vector2.new(sp.X, posY + sizeY + 2)

        -- Health bar bg
        e.hpBg.Visible   = S.espHealth
        e.hpBg.Color     = C.DIM
        e.hpBg.Filled    = true
        e.hpBg.Thickness = 1
        e.hpBg.Size      = Vector2.new(4, sizeY)
        e.hpBg.Position  = Vector2.new(posX - 8, posY)

        -- Health bar fg
        e.hpFg.Visible   = S.espHealth
        e.hpFg.Color     = Color3.fromRGB(math.floor(255*(1-hpPct)), math.floor(255*hpPct), 0)
        e.hpFg.Filled    = true
        e.hpFg.Thickness = 1
        e.hpFg.Size      = Vector2.new(4, sizeY * hpPct)
        e.hpFg.Position  = Vector2.new(posX - 8, posY + sizeY*(1-hpPct))
    end
end))

-- ── Init ──────────────────────────────────────
updateList()
applyCharStats()
