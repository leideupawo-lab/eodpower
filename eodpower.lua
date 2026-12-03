--[[
    tyonn HUB
    메인 허브 + 부속 스크립트 동시 실행
    (키 인증 제거됨)
]]

-- 메인 허브 실행
-- ============================================================
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

-- 테마: 글자·액센트를 흰색 계열로
if Library.Scheme then
    Library.Scheme.FontColor = Color3.fromRGB(255, 255, 255)
    Library.Scheme.AccentColor = Color3.fromRGB(255, 255, 255)
    Library.Scheme.WhiteColor = Color3.fromRGB(255, 255, 255)
    Library.Scheme.OutlineColor = Color3.fromRGB(24, 24, 30)
    Library.Scheme.BackgroundColor = Color3.fromRGB(0, 0, 0)
    Library.Scheme.MainColor = Color3.fromRGB(3, 3, 5)
    Library.Scheme.DarkColor = Color3.fromRGB(0, 0, 0)
end
pcall(function()
    if Library.UpdateColorsUsingRegistry then
        Library:UpdateColorsUsingRegistry()
    end
end)

local Window = Library:CreateWindow({
    Title = "† tyonn HUB",
    Footer = "tyonn HUB",
    Icon = nil,
    NotifySide = "Right",
    ShowCustomCursor = true,
    -- 사이드바를 처음부터 아이콘만 있는 좁은 상태로
    SidebarCompacted = true,
    SidebarCompactWidth = 48,
    EnableSidebarResize = true,
    MinSidebarWidth = 48,
    CompactWidthActivation = 48,
})

-- 왼쪽 위 아이콘을 흰색 십자가로 교체
task.defer(function()
    task.wait(0.5)
    pcall(function()
        local root = Library.GUI or Library.ScreenGui
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                local par = d.Parent
                if par and (tostring(par.Name):lower():find("title") or tostring(par.Name):lower():find("top") or tostring(par.Name):lower():find("header") or tostring(par.Name):lower():find("icon")) then
                    d.ImageTransparency = 1
                    local old = d:FindFirstChild("ManjiIcon") or d:FindFirstChild("CrossIcon")
                    if old then old:Destroy() end
                    local holder = Instance.new("Frame")
                    holder.Name = "CrossIcon"
                    holder.BackgroundTransparency = 1
                    holder.Size = UDim2.fromScale(1, 1)
                    holder.ZIndex = (d.ZIndex or 1) + 1
                    holder.Parent = d
                    local v = Instance.new("Frame")
                    v.BorderSizePixel = 0
                    v.BackgroundColor3 = Color3.new(1, 1, 1)
                    v.AnchorPoint = Vector2.new(0.5, 0.5)
                    v.Position = UDim2.fromScale(0.5, 0.5)
                    v.Size = UDim2.fromScale(0.22, 0.85)
                    v.Parent = holder
                    local h = Instance.new("Frame")
                    h.BorderSizePixel = 0
                    h.BackgroundColor3 = Color3.new(1, 1, 1)
                    h.AnchorPoint = Vector2.new(0.5, 0.5)
                    h.Position = UDim2.fromScale(0.5, 0.38)
                    h.Size = UDim2.fromScale(0.7, 0.22)
                    h.Parent = holder
                end
            end
        end
    end)
end)

-- 안전을 위해 실행 후에도 컴팩트화
task.defer(function()
    task.wait(0.3)
    pcall(function()
        if Window.SetSidebarWidth then
            Window:SetSidebarWidth(48)
        end
    end)
end)

-- 모서리 둥글게 (전체 10 / 슬라이더는 완전 원형)
local TARGET_RADIUS = 28
local SLIDER_RADIUS = 50
local function ApplyCornerRadius(root, radius)
    local udim = UDim.new(0, radius)
    local function apply(obj)
        if obj:IsA("UICorner") then obj.CornerRadius = udim end
    end
    apply(root)
    for _, d in ipairs(root:GetDescendants()) do apply(d) end
    root.DescendantAdded:Connect(apply)
end
local guiRoot = Library.GUI or Library.ScreenGui or Library.MainFrame
if guiRoot then ApplyCornerRadius(guiRoot, TARGET_RADIUS) end
if Library.Scheme then
    for _, key in ipairs({"CornerRadius","CornerRadiusSmall","CornerRadiusLarge"}) do
        if Library.Scheme[key] ~= nil then Library.Scheme[key] = UDim.new(0, TARGET_RADIUS) end
    end
end

-- 슬라이더를 둥글고 하얗게, 글자도 하얗게
task.defer(function()
    task.wait(1)
    local root = Library.GUI or Library.ScreenGui
    if not root then return end
    local function styleSliderLike(obj)
        local n = (obj.Name or ""):lower()
        local p = obj.Parent
        local pn = p and (p.Name or ""):lower() or ""
        local isSlider = n:find("slider") or pn:find("slider") or n:find("fill") or n:find("knob") or n:find("thumb") or n:find("dot")
        if isSlider then
            if obj:IsA("Frame") or obj:IsA("ImageLabel") or obj:IsA("ImageButton") or obj:IsA("TextButton") then
                pcall(function()
                    local corner = obj:FindFirstChildOfClass("UICorner")
                    if not corner then
                        corner = Instance.new("UICorner")
                        corner.Parent = obj
                    end
                    corner.CornerRadius = UDim.new(1, 0) -- 완전히 둥글게
                end)
            end
            if obj:IsA("Frame") and (n:find("fill") or n:find("bar") or n:find("progress")) then
                pcall(function() obj.BackgroundColor3 = Color3.fromRGB(255, 255, 255) end)
            end
        end
    end
    for _, desc in ipairs(root:GetDescendants()) do
        styleSliderLike(desc)
        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
            pcall(function()
                if desc.TextColor3 then
                    desc.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
            end)
        end
    end
    root.DescendantAdded:Connect(function(desc)
        task.defer(function()
            styleSliderLike(desc)
            if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                pcall(function()
                    if desc.TextColor3 then
                        desc.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                end)
            end
        end)
    end)
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local LP = LocalPlayer

-- ============================================================
-- 실행 시: 코인→회전 번개 / 노란색 UI→흑백 루프 그라데이션
-- ============================================================
do
    local SPIN_SPEED = 180
    local ICON_PADDING = 28
    local COIN_WORDS = { "coin", "코인", "money", "cash", "gold" }
    local COIN_EMOJIS = { "🪙", "💰", "💵", "💴", "💶", "💷" }
    local BW = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
    })
    local WHITE = Color3.new(1, 1, 1)
    local spinners = {}
    local loopingGradients = {}

    local function isYellow(c)
        if typeof(c) ~= "Color3" then return false end
        local h, s, v = c:ToHSV()
        return h > 0.10 and h < 0.19 and s > 0.45 and v > 0.55
    end

    local function addLoopGradient(parent)
        if not parent or parent:GetAttribute("BWGrad") then return end
        parent:SetAttribute("BWGrad", true)
        local g = parent:FindFirstChild("tyonnBWGrad")
        if not g then
            g = Instance.new("UIGradient")
            g.Name = "tyonnBWGrad"
            g.Parent = parent
        end
        g.Color = BW
        g.Rotation = 0
        loopingGradients[g] = true
    end

    -- 흰색 십자가 (코인 대체·고정 px·회전)
    local function makeBolt(parent, isText)
        if not parent then return end
        local existing = parent:FindFirstChild("BWBolt")
        if existing then existing:Destroy() end

        local box = Instance.new("Frame")
        box.Name = "BWBolt"
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.ZIndex = 200
        box:SetAttribute("BWDone", true)
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.Position = UDim2.fromScale(0.5, 0.5)
        box.Size = UDim2.fromOffset(28, 28)

        -- 세로 막대
        local vbar = Instance.new("Frame")
        vbar.BorderSizePixel = 0
        vbar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        vbar.AnchorPoint = Vector2.new(0.5, 0.5)
        vbar.Position = UDim2.fromScale(0.5, 0.5)
        vbar.Size = UDim2.fromOffset(7, 26)
        vbar.ZIndex = 201
        vbar:SetAttribute("BWDone", true)
        vbar.Parent = box
        -- 가로 막대（약간 위＝라틴십자가）
        local hbar = Instance.new("Frame")
        hbar.BorderSizePixel = 0
        hbar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        hbar.AnchorPoint = Vector2.new(0.5, 0.5)
        hbar.Position = UDim2.fromScale(0.5, 0.35)
        hbar.Size = UDim2.fromOffset(22, 7)
        hbar.ZIndex = 201
        hbar:SetAttribute("BWDone", true)
        hbar.Parent = box

        box.Parent = parent
        spinners[box] = true
        return box
    end

    local function hasWord(s, list)
        s = string.lower(tostring(s or ""))
        for _, w in ipairs(list) do
            if string.find(s, w, 1, true) then return true end
        end
        return false
    end

    local function isCoinObj(obj)
        if hasWord(obj.Name, COIN_WORDS) then return true end
        local p = obj.Parent
        if p and hasWord(p.Name, COIN_WORDS) then return true end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            for _, e in ipairs(COIN_EMOJIS) do
                if string.find(tostring(obj.Text), e, 1, true) then return true end
            end
        end
        return false
    end

    local function process(obj)
        if not obj or obj:GetAttribute("BWDone") then return end
        pcall(function()
            -- 코인이미지 → 흰색십자가
            if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and isCoinObj(obj) then
                obj:SetAttribute("BWDone", true)
                obj.ImageTransparency = 1
                obj.Image = ""
                makeBolt(obj, false)
                return
            end
            -- 코인이모지 → 흰색십자가
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                local hit = isCoinObj(obj)
                if hit then
                    obj:SetAttribute("BWDone", true)
                    local function strip()
                        local t = obj.Text
                        for _, e in ipairs(COIN_EMOJIS) do
                            t = string.gsub(t, e, "")
                        end
                        if t ~= obj.Text then obj.Text = t end
                    end
                    strip()
                    obj:GetPropertyChangedSignal("Text"):Connect(strip)
                    if not obj:FindFirstChildOfClass("UIPadding") then
                        local pad = Instance.new("UIPadding")
                        pad.PaddingLeft = UDim.new(0, ICON_PADDING)
                        pad.Parent = obj
                    end
                    makeBolt(obj, true)
                end
            end
            -- 노란색 → 흑백 그라데이션
            if obj:IsA("GuiObject") then
                if obj.BackgroundTransparency < 1 and isYellow(obj.BackgroundColor3) then
                    obj.BackgroundColor3 = WHITE
                    addLoopGradient(obj)
                end
                if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) and isYellow(obj.TextColor3) then
                    obj.TextColor3 = WHITE
                    addLoopGradient(obj)
                end
                if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and isYellow(obj.ImageColor3) then
                    obj.ImageColor3 = WHITE
                    addLoopGradient(obj)
                end
            elseif obj:IsA("UIStroke") and isYellow(obj.Color) then
                obj.Color = WHITE
                addLoopGradient(obj)
            end
        end)
    end

    local function scanRoot(root)
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do
            process(d)
        end
        root.DescendantAdded:Connect(function(d)
            task.defer(process, d)
        end)
    end

    task.spawn(function()
        task.wait(1)
        local pg = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
        if pg then
            -- CoreGui는 무거워서 건드리지 않음. PlayerGui도 개수 제한
            local n = 0
            for _, d in ipairs(pg:GetDescendants()) do
                process(d)
                n += 1
                if n >= 400 then break end
            end
            local debounce = false
            pg.DescendantAdded:Connect(function(d)
                if debounce then return end
                debounce = true
                task.delay(0.4, function()
                    debounce = false
                    process(d)
                end)
            end)
        end
    end)

    -- 번개 회전 + 그라데이션 회전 루프
    RunService.Heartbeat:Connect(function(dt)
        for box in pairs(spinners) do
            if not box.Parent then
                spinners[box] = nil
            else
                box.Rotation = (box.Rotation + SPIN_SPEED * dt) % 360
            end
        end
        for g in pairs(loopingGradients) do
            if not g.Parent then
                loopingGradients[g] = nil
            else
                g.Rotation = (g.Rotation + 60 * dt) % 360
            end
        end
    end)
end

-- ============================================================
-- 퇴장 알림 + 효과음
-- ============================================================
local leaveSound = Instance.new("Sound")
leaveSound.SoundId = "rbxassetid://4590662766"
leaveSound.Volume = 1.5
leaveSound.Parent = SoundService

Players.PlayerRemoving:Connect(function(player)
    if player == LocalPlayer then return end
    pcall(function() leaveSound:Play() end)
    pcall(function()
        Library:Notify({
            Title = "퇴장",
            Description = player.Name .. "님이 퇴장했습니다",
            Time = 4,
        })
    end)
end)

-- ============================================================
-- 가느다란 정보 바 (왼쪽에 십자가)
-- ============================================================
do
    local Stats = game:GetService("Stats")
    local Watermark
    local ok = pcall(function()
        Watermark = Library:AddDraggableLabel("† tyonnHUBv1", nil)
        if Watermark and Watermark.SetVisible then
            Watermark:SetVisible(true)
        end
    end)

    if not ok or not Watermark then
        -- 폴백: 자체 바
        local CoreGui = game:GetService("CoreGui")
        pcall(function()
            local old = CoreGui:FindFirstChild("tyonnHUB_InfoBar")
            if old then old:Destroy() end
        end)
        local infoGui = Instance.new("ScreenGui")
        infoGui.Name = "tyonnHUB_InfoBar"
        infoGui.ResetOnSpawn = false
        infoGui.DisplayOrder = 999
        pcall(function() infoGui.Parent = CoreGui end)
        if not infoGui.Parent then infoGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
        local bar = Instance.new("Frame")
        bar.AutomaticSize = Enum.AutomaticSize.X
        bar.Size = UDim2.fromOffset(0, 28)
        bar.Position = UDim2.fromOffset(8, 8)
        bar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
        bar.BorderSizePixel = 0
        bar.Parent = infoGui
        Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 6)
        local pad = Instance.new("UIPadding", bar)
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)
        pad.PaddingTop = UDim.new(0, 4)
        pad.PaddingBottom = UDim.new(0, 4)
        local layout = Instance.new("UIListLayout", bar)
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.Padding = UDim.new(0, 8)
        local icon = Instance.new("TextLabel", bar)
        icon.Size = UDim2.fromOffset(20, 20)
        icon.BackgroundTransparency = 1
        icon.Text = "†"
        icon.TextSize = 18
        icon.Font = Enum.Font.GothamBold
        icon.TextColor3 = Color3.fromRGB(255, 255, 255)
        local label = Instance.new("TextLabel", bar)
        label.AutomaticSize = Enum.AutomaticSize.X
        label.Size = UDim2.fromOffset(0, 18)
        label.BackgroundTransparency = 1
        label.Text = "† tyonnHUBv1 | -- fps | --:--"
        label.TextSize = 14
        label.Font = Enum.Font.Code
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        Watermark = {
            SetText = function(_, t) label.Text = t end,
            Label = bar,
        }
        Library:OnUnload(function()
            pcall(function() infoGui:Destroy() end)
        end)
    end

    task.spawn(function()
        while true do
            local fps = 0
            pcall(function()
                fps = math.floor(Stats.Workspace.Heartbeat:GetValue())
            end)
            local t = os.date("%H:%M:%S")
            local text = string.format("† tyonnHUBv1 | %s fps | %s", tostring(fps), t)
            pcall(function()
                if Watermark and Watermark.SetText then
                    Watermark:SetText(text)
                end
            end)
            task.wait(1)
        end
    end)

    Library:OnUnload(function()
        pcall(function() if leaveSound then leaveSound:Destroy() end end)
    end)
end

-- ============================================================
-- 탭 (아이콘 크게 + 흰색 테두리)
-- ============================================================
-- 아이콘은 Obsidian/Lucide에서 확실히 나오는 이름만 사용
local Tabs = {
    Home        = Window:AddTab("홈", "home"),
    Vehicle     = Window:AddTab("탈것", "bug"),
    Style       = Window:AddTab("디자인", "palette"),
    PlotBreaker = Window:AddTab("Plot", "house"),
    Dice        = Window:AddTab("Dice", "box"),
    Ragdoll     = Window:AddTab("Ragdoll", "user"),
    Train       = Window:AddTab("Train", "car"),
    Sticky      = Window:AddTab("Sticky", "star"),
    Barrier     = Window:AddTab("Barrier", "shield"),
    ToyRotator  = Window:AddTab("Rotator", "refresh-cw"),
    Sky         = Window:AddTab("Sky", "sun"),
    Kick        = Window:AddTab("킥", "sword"),
    Anti        = Window:AddTab("안티", "ban"),
    Grab        = Window:AddTab("그랩", "mouse-pointer"),
    Player      = Window:AddTab("플레이어", "users"),
    ESP         = Window:AddTab("ESP", "eye"),
    Music       = Window:AddTab("음악", "music"),
    BlackHole   = Window:AddTab("BH", "orbit"),
    Settings    = Window:AddTab("설정", "settings"),
}

-- 탭 아이콘 / 선택 회전 / 코인 (경량판·FPS 대책)
task.defer(function()
    task.wait(0.8)
    local root = Library.GUI or Library.ScreenGui
    if not root then return end

    local tabButtons = {} -- 캐시
    local spinningIcon = nil -- 1개만 돌리기
    local lastActive = nil

    local function isInTabSide(obj)
        local p = obj
        for _ = 1, 6 do
            if not p then return false end
            local n = (p.Name or ""):lower()
            if n:find("tabbutton") or n:find("tabholder") or n:find("tablist")
                or n:find("sidebar") or n:find("sidetab") or n:find("tabbox") then
                return true
            end
            p = p.Parent
        end
        return false
    end

    local function rebuildTabCache()
        table.clear(tabButtons)
        for _, desc in ipairs(root:GetDescendants()) do
            if not (desc:IsA("TextButton") or desc:IsA("ImageButton") or desc:IsA("Frame")) then continue end
            if not isInTabSide(desc) then continue end
            local icon = desc:FindFirstChildOfClass("ImageLabel") or desc:FindFirstChildOfClass("ImageButton")
            if not icon then
                for _, c in ipairs(desc:GetChildren()) do
                    if c:IsA("ImageLabel") or c:IsA("ImageButton") then icon = c break end
                end
            end
            if not icon then continue end
            pcall(function()
                icon.Visible = true
                icon.ImageTransparency = 0
                icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                if icon.Size.X.Offset > 0 and icon.Size.X.Offset < 22 then
                    icon.Size = UDim2.fromOffset(24, 24)
                end
            end)
            -- 글자 숨기기
            for _, c in ipairs(desc:GetChildren()) do
                if c:IsA("TextLabel") then
                    c.TextTransparency = 1
                    c.Visible = false
                end
            end
            if not desc:FindFirstChild("tyonnTabStroke") then
                local s = Instance.new("UIStroke")
                s.Name = "tyonnTabStroke"
                s.Color = Color3.fromRGB(255, 255, 255)
                s.Thickness = 0
                s.Transparency = 1
                s.Parent = desc
            end
            table.insert(tabButtons, {btn = desc, icon = icon})
            if not desc:GetAttribute("tyonnTabHooked") then
                desc:SetAttribute("tyonnTabHooked", true)
                local function activate()
                    lastActive = desc
                    spinningIcon = icon
                    for _, info in ipairs(tabButtons) do
                        local st = info.btn:FindFirstChild("tyonnTabStroke")
                        if st then
                            if info.btn == desc then
                                st.Thickness = 2
                                st.Transparency = 0
                            else
                                st.Thickness = 0
                                st.Transparency = 1
                                if info.icon then info.icon.Rotation = 0 end
                            end
                        end
                    end
                end
                pcall(function()
                    if desc:IsA("GuiButton") then
                        desc.MouseButton1Click:Connect(activate)
                    else
                        desc.InputBegan:Connect(function(input)
                            if input.UserInputType == Enum.UserInputType.MouseButton1
                                or input.UserInputType == Enum.UserInputType.Touch then
                                activate()
                            end
                        end)
                    end
                end)
            end
        end
        -- 초기 선택
        if not spinningIcon and #tabButtons > 0 then
            spinningIcon = tabButtons[1].icon
            lastActive = tabButtons[1].btn
            local st = lastActive:FindFirstChild("tyonnTabStroke")
            if st then st.Thickness = 2; st.Transparency = 0 end
        end
    end

    rebuildTabCache()
    task.delay(1.5, rebuildTabCache)

    -- 회전은 1 아이콘만 (매 프레임 전체 스캔 안 함)
    RunService.RenderStepped:Connect(function(dt)
        if spinningIcon and spinningIcon.Parent then
            spinningIcon.Rotation = (spinningIcon.Rotation + 180 * dt) % 360
        end
    end)

    -- 코인숫자（PlayerGui만·간헐）
    local function styleCoinNumber(obj)
        if not obj or obj:GetAttribute("tyonnCoinStyled") then return end
        if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
        local name = string.lower(obj.Name or "")
        local text = tostring(obj.Text or "")
        local isCoin = name:find("coin") or name:find("money") or name:find("cash")
            or name:find("balance") or text:find("🪙") or text:find("💰")
        if not isCoin then
            local p = obj.Parent
            if p then
                local pn = string.lower(p.Name or "")
                isCoin = pn:find("coin") or pn:find("money") or pn:find("cash")
            end
        end
        if not isCoin then return end
        obj:SetAttribute("tyonnCoinStyled", true)
        pcall(function()
            obj.TextColor3 = Color3.fromRGB(255, 255, 255)
            obj.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            obj.BackgroundTransparency = 0.15
            if not obj:FindFirstChildOfClass("UICorner") then
                Instance.new("UICorner", obj).CornerRadius = UDim.new(0, 6)
            end
        end)
    end

    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        -- 최초만 얕은 스캔（전체 자손은 무거워서 이름코인계열만）
        for _, d in ipairs(pg:GetDescendants()) do
            local n = string.lower(d.Name or "")
            if n:find("coin") or n:find("money") or n:find("cash") or n:find("balance") then
                styleCoinNumber(d)
                for _, c in ipairs(d:GetDescendants()) do
                    styleCoinNumber(c)
                end
            end
        end
        local coinDebounce = false
        pg.DescendantAdded:Connect(function(d)
            if coinDebounce then return end
            coinDebounce = true
            task.delay(0.5, function()
                coinDebounce = false
                styleCoinNumber(d)
            end)
        end)
    end
end)

-- ============================================================
-- 홈 (아바타 표시 + 인사 + 통계)
-- ============================================================
do
    local userId = LocalPlayer.UserId
    local userName = LocalPlayer.Name
    local displayName = LocalPlayer.DisplayName
    local hour = tonumber(os.date("%H")) or 12
    local greeting = "안녕하세요"
    if hour < 5 then greeting = "안녕히 주무세요"
    elseif hour < 11 then greeting = "좋은 아침"
    elseif hour < 17 then greeting = "좋은 오후"
    else greeting = "좋은 저녁" end

    local GreetGB = Tabs.Home:AddLeftGroupbox("인사")
    GreetGB:AddLabel(greeting .. ", " .. displayName)
    GreetGB:AddLabel("tyonn HUB에 오신 것을 환영합니다")
    GreetGB:AddLabel("유저네임: @" .. userName)
    GreetGB:AddLabel("표시명: " .. displayName)
    GreetGB:AddLabel("UserId: " .. tostring(userId))

    -- 아바타 이미지를 나중에 삽입하기 위한 마커
    GreetGB:AddLabel("▼ 아바타")
    GreetGB:AddLabel("__AVATAR_SLOT__")

    GreetGB:AddButton({
        Text = "프로필 URL 복사",
        Func = function()
            pcall(function()
                if setclipboard then
                    setclipboard("https://www.roblox.com/users/" .. userId .. "/profile")
                    Library:Notify({Title="홈", Description="프로필 URL 복사했습니다", Time=2})
                end
            end)
        end,
    })

    local StatsGB = Tabs.Home:AddRightGroupbox("통계")
    local timeLabel = StatsGB:AddLabel("현재 시간: --:--")
    StatsGB:AddLabel("스크립트: tyonn HUB")
    StatsGB:AddLabel("게임: " .. (game.Name or "알 수 없음"))
    local playersLabel = StatsGB:AddLabel("플레이어: " .. #Players:GetPlayers())
    StatsGB:AddLabel("오너: 포저s (@pozas12112)")
    StatsGB:AddLabel("협력: 에무군 / 냉소HUB")

    task.spawn(function()
        while true do
            pcall(function()
                local t = os.date("%H:%M")
                if timeLabel and timeLabel.SetText then
                    timeLabel:SetText("현재 시간: " .. t)
                end
                if playersLabel and playersLabel.SetText then
                    playersLabel:SetText("플레이어: " .. #Players:GetPlayers())
                end
            end)
            task.wait(1)
        end
    end)

    -- 아바타 이미지를 UI에 주입 (스크린샷 느낌의 상반신)
    task.defer(function()
        task.wait(1.5)
        local root = Library.GUI or Library.ScreenGui
        if not root then return end
        for _, desc in ipairs(root:GetDescendants()) do
            if desc:IsA("TextLabel") and desc.Text == "__AVATAR_SLOT__" then
                pcall(function()
                    desc.Text = ""
                    desc.Visible = false
                    local parent = desc.Parent
                    if not parent then return end
                    local frame = Instance.new("Frame")
                    frame.Name = "AvatarFrame"
                    frame.Size = UDim2.new(1, -8, 0, 180)
                    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
                    frame.BorderSizePixel = 0
                    frame.LayoutOrder = desc.LayoutOrder or 0
                    frame.Parent = parent
                    local corner = Instance.new("UICorner")
                    corner.CornerRadius = UDim.new(0, 10)
                    corner.Parent = frame
                    local stroke = Instance.new("UIStroke")
                    stroke.Color = Color3.fromRGB(80, 80, 90)
                    stroke.Thickness = 1
                    stroke.Parent = frame
                    local img = Instance.new("ImageLabel")
                    img.Name = "AvatarImage"
                    img.Size = UDim2.new(1, -16, 1, -16)
                    img.Position = UDim2.new(0, 8, 0, 8)
                    img.BackgroundTransparency = 1
                    img.ScaleType = Enum.ScaleType.Fit
                    -- 상반신 스타일
                    img.Image = "rbxthumb://type=AvatarBust&id=" .. userId .. "&w=420&h=420"
                    img.Parent = frame
                    local imgCorner = Instance.new("UICorner")
                    imgCorner.CornerRadius = UDim.new(0, 8)
                    imgCorner.Parent = img
                end)
                break
            end
        end
    end)
end

-- ============================================================
-- 1. Plot Breaker (집 안에서 한 번에 잡는 것) 그대로
-- ============================================================
do
    local GB = Tabs.PlotBreaker:AddLeftGroupbox("Plot Breaker")
    GB:AddLabel("NinjaShuriken으로 Plot1~5 파괴")

    GB:AddButton({
        Text = "모든 Plot 파괴 (1-5)",
        Func = function()
            local inv = Workspace:FindFirstChild(LocalPlayer.Name.."SpawnedInToys")
            if not inv then
                Library:Notify({Title="오류", Description="SpawnedInToys를 찾을 수 없음", Time=3})
                return
            end
            local function getHRP()
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    return LocalPlayer.Character.HumanoidRootPart
                end
                local character = LocalPlayer.CharacterAdded:Wait()
                return character:WaitForChild("HumanoidRootPart")
            end
            local currentHRP = getHRP()
            if not currentHRP then return end

            task.spawn(function()
                for i = 1, 5 do
                    local shur = nil
                    local conn = inv.ChildAdded:Connect(function(child)
                        if child.Name == "NinjaShuriken" then
                            shur = child
                            conn:Disconnect()
                        end
                    end)
                    ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer("NinjaShuriken", currentHRP.CFrame * CFrame.new(5, 8, 20), Vector3.new(0, 0, 0))
                    local startTime = tick()
                    repeat
                        if shur and shur:FindFirstChild("StickyPart") and shur:FindFirstChild("SoundPart") then break end
                        task.wait(0.01)
                    until tick() - startTime > 0.5
                    shur = shur or inv:FindFirstChild("NinjaShuriken")
                    if shur then
                        local soundPart = shur:FindFirstChild("SoundPart")
                        local stickyPart = shur:FindFirstChild("StickyPart")
                        if soundPart and stickyPart then
                            local setOwner = ReplicatedStorage:WaitForChild("GrabEvents"):WaitForChild("SetNetworkOwner")
                            for j = 1, 15 do
                                setOwner:FireServer(soundPart, soundPart.CFrame)
                                if soundPart:FindFirstChild("PartOwner") and soundPart.PartOwner.Value == LocalPlayer.Name then break end
                            end
                            for _, obj in pairs(shur:GetChildren()) do
                                if obj:IsA("BasePart") then
                                    obj.CanTouch = false
                                    obj.CanCollide = false
                                    obj.Transparency = 1
                                end
                            end
                            shur.Name = "Noclipped"
                            local plot = Workspace.Plots:FindFirstChild("Plot" .. i)
                            if plot then
                                local plotArea = plot:FindFirstChild("PlotArea")
                                if plotArea then
                                    ReplicatedStorage.PlayerEvents.StickyPartEvent:FireServer(stickyPart, plotArea, CFrame.new(1e12, 1e12, 1e12))
                                end
                            end
                        end
                    end
                    task.wait(0.1)
                end
                Library:Notify({Title="완료", Description="모든 Plot 파괴 완료", Time=3})
            end)
        end,
    })
end

-- ============================================================
-- 2. Dice Hub (ON 토글 형식)
-- ============================================================
do
    local GB = Tabs.Dice:AddLeftGroupbox("🎮 메인 연출 ON")
    GB:AddLabel("자신의 주사위만 조작 (ON으로 발동)")

    local HUB_STATE = {
        IsAnimating = false,
        SphereRadiusNormal = 3.5,
        SphereHeightOffset = 0,
        DiceRotationSpeed = 2.0,
        ThirdPersonEnabled = false,
        ThirdPersonDistance = 15,
        Mode = "NONE",
    }
    local SpecialAnim = { Type = "NONE", Timer = 0, FlyDir = Vector3.zero }

    local function setMode(mode, on)
        if not on then
            if HUB_STATE.Mode == mode then
                HUB_STATE.Mode = "NONE"
                HUB_STATE.IsAnimating = false
                SpecialAnim.Type = "NONE"
            end
            return
        end
        -- 다른 모드를 끔
        HUB_STATE.Mode = mode
        SpecialAnim.Type = mode
        SpecialAnim.Timer = 0
        HUB_STATE.IsAnimating = (mode ~= "COLOR_RL" and mode ~= "NONE")
        if mode == "MERGE_AND_SHOOT" or mode == "RED_SHOOT" then
            local char = LocalPlayer.Character
            local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
            if root then SpecialAnim.FlyDir = root.CFrame.LookVector end
        end
        Library:Notify({Title="Dice", Description=mode.." ON", Time=2})
    end

    GB:AddToggle("DiceColorRL", {
        Text = "🔴🔵 [1] 오른쪽 빨강 & 왼쪽 파랑",
        Default = false,
        Callback = function(v) setMode("COLOR_RL", v) end,
    })
    GB:AddToggle("DiceMergeShoot", {
        Text = "🟣💥 [2] 보라 합체→사출",
        Default = false,
        Callback = function(v) setMode("MERGE_AND_SHOOT", v) end,
    })
    GB:AddToggle("DicePurpleMerge", {
        Text = "🟣 [3] 보라 합체 유지",
        Default = false,
        Callback = function(v) setMode("PURPLE_MERGE", v) end,
    })
    GB:AddToggle("DiceBlueBurst", {
        Text = "🔵 [4] 파랑 버스트",
        Default = false,
        Callback = function(v) setMode("BLUE_BURST", v) end,
    })
    GB:AddToggle("DiceRedShoot", {
        Text = "🔴 [5] 빨강 슛",
        Default = false,
        Callback = function(v) setMode("RED_SHOOT", v) end,
    })
    GB:AddToggle("DiceBlackHole", {
        Text = "⚫ [6] 블랙홀",
        Default = false,
        Callback = function(v) setMode("BLACK_HOLE", v) end,
    })
    GB:AddToggle("DiceMaster", {
        Text = "Dice 전체 ON",
        Default = false,
        Callback = function(v)
            HUB_STATE.IsAnimating = v
            if not v then
                HUB_STATE.Mode = "NONE"
                SpecialAnim.Type = "NONE"
            end
            Library:Notify({Title="Dice", Description=v and "전체 ON" or "전체 OFF", Time=2})
        end,
    })

    local CamGB = Tabs.Dice:AddRightGroupbox("🎥 3인칭 시점")
    CamGB:AddToggle("DiceTPS", {
        Text = "3인칭 시점 (TPS) ON",
        Default = false,
        Callback = function(v)
            HUB_STATE.ThirdPersonEnabled = v
            if not v then Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
        end,
    })
    CamGB:AddSlider("DiceCamDist", {
        Text = "카메라 거리",
        Default = 15, Min = 5, Max = 50, Rounding = 0,
        Callback = function(v) HUB_STATE.ThirdPersonDistance = v end,
    })

    local SetGB = Tabs.Dice:AddRightGroupbox("⚙️ 설정 & 조정")
    SetGB:AddSlider("DiceRadius", {
        Text = "구체의 크기 (반지름)",
        Default = 3.5, Min = 1, Max = 15, Rounding = 1,
        Callback = function(v) HUB_STATE.SphereRadiusNormal = v end,
    })
    SetGB:AddSlider("DiceHeight", {
        Text = "높이 오프셋 (Y축)",
        Default = 0, Min = -10, Max = 20, Rounding = 1,
        Callback = function(v) HUB_STATE.SphereHeightOffset = v end,
    })
    SetGB:AddSlider("DiceSpeed", {
        Text = "회전 속도",
        Default = 2, Min = 0, Max = 15, Rounding = 1,
        Callback = function(v) HUB_STATE.DiceRotationSpeed = v end,
    })
end

-- ============================================================
-- 외형 변경: TractorGreen → 스포츠카
-- ============================================================
do
    local VisGB = Tabs.Sky:AddLeftGroupbox("외형 변경")
    -- Plot/Rotator에도 넣고 싶지만 Sky 근처에 모음. Player 탭이 알기 쉬워서 Player에도 표시
    local VisGB2 = Tabs.Player:AddRightGroupbox("외형 변경")

    local function restyleToSportsCar(model)
        if not model then return false end
        local parts = {}
        if model:IsA("BasePart") then
            parts = {model}
        else
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("BasePart") then table.insert(parts, d) end
            end
        end
        if #parts == 0 then return false end

        -- 사이즈 기준
        local cf, size
        if model:IsA("Model") then
            cf, size = model:GetBoundingBox()
        else
            cf, size = model.CFrame, model.Size
        end

        -- 원본 파트를 반투명/비표시 느낌으로 하고 스포츠카 파트를 올림
        for _, p in ipairs(parts) do
            p.Transparency = 1
            p.CanCollide = false
        end

        local folder = model:FindFirstChild("tyonnSportsCar")
        if folder then folder:Destroy() end
        folder = Instance.new("Folder")
        folder.Name = "tyonnSportsCar"
        folder.Parent = model

        local function body(name, sizeVec, off, color, mat)
            local p = Instance.new("Part")
            p.Name = name
            p.Anchored = true
            p.CanCollide = false
            p.Material = mat or Enum.Material.SmoothPlastic
            p.Color = color
            p.Size = sizeVec
            p.CFrame = cf * CFrame.new(off)
            p.Parent = folder
            return p
        end

        -- 차체（낮고 긴 스포츠카）
        local bodyColor = Color3.fromRGB(20, 20, 25)
        local accent = Color3.fromRGB(200, 30, 40)
        body("Chassis", Vector3.new(8, 1.1, 3.6), Vector3.new(0, 0.6, 0), bodyColor)
        body("Cabin", Vector3.new(3.2, 1.0, 3.2), Vector3.new(-0.8, 1.5, 0), Color3.fromRGB(30, 30, 35))
        body("Hood", Vector3.new(2.8, 0.5, 3.4), Vector3.new(2.2, 1.0, 0), bodyColor)
        body("Trunk", Vector3.new(1.6, 0.7, 3.3), Vector3.new(-3.2, 1.0, 0), bodyColor)
        body("Stripe", Vector3.new(8.1, 0.15, 0.6), Vector3.new(0, 1.15, 0), accent)
        body("Window", Vector3.new(2.4, 0.8, 3.0), Vector3.new(-0.6, 1.6, 0), Color3.fromRGB(40, 80, 120), Enum.Material.Glass)
        -- 휠
        local wheelColor = Color3.fromRGB(15, 15, 15)
        for _, w in ipairs({
            Vector3.new(2.4, 0.35, 1.7), Vector3.new(2.4, 0.35, -1.7),
            Vector3.new(-2.4, 0.35, 1.7), Vector3.new(-2.4, 0.35, -1.7),
        }) do
            local wh = body("Wheel", Vector3.new(1.1, 1.1, 0.45), w, wheelColor)
            wh.Shape = Enum.PartType.Cylinder
            wh.CFrame = cf * CFrame.new(w) * CFrame.Angles(0, 0, math.rad(90))
        end
        -- 헤드라이트
        body("HL_L", Vector3.new(0.3, 0.25, 0.7), Vector3.new(4.0, 0.9, 1.1), Color3.fromRGB(255, 255, 220), Enum.Material.Neon)
        body("HL_R", Vector3.new(0.3, 0.25, 0.7), Vector3.new(4.0, 0.9, -1.1), Color3.fromRGB(255, 255, 220), Enum.Material.Neon)
        -- 테일램프
        body("TL_L", Vector3.new(0.25, 0.3, 0.7), Vector3.new(-4.1, 0.95, 1.1), Color3.fromRGB(255, 40, 40), Enum.Material.Neon)
        body("TL_R", Vector3.new(0.25, 0.3, 0.7), Vector3.new(-4.1, 0.95, -1.1), Color3.fromRGB(255, 40, 40), Enum.Material.Neon)

        -- 원본 모델이 움직일 경우 추적
        if model:IsA("Model") or model:IsA("BasePart") then
            task.spawn(function()
                while folder.Parent do
                    local ncf
                    if model:IsA("Model") then
                        ncf = select(1, model:GetBoundingBox())
                    else
                        ncf = model.CFrame
                    end
                    for _, p in ipairs(folder:GetChildren()) do
                        if p:IsA("BasePart") and p:GetAttribute("Off") then
                            -- skip
                        end
                    end
                    -- 간단히 폴더 내 파트는 최초 상대를 유지하지 않으므로,
                    -- 루트 1개에 Weld 식으로 매 프레임 맞추는 건 무거워서 정지 가정
                    task.wait(0.5)
                    if not model.Parent then break end
                end
            end)
        end
        return true
    end

    local function findTractorGreens()
        local list = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            local n = obj.Name
            if n == "TractorGreen" or n:lower() == "tractorgreen" or n:find("TractorGreen") then
                table.insert(list, obj)
            end
        end
        return list
    end

    local function applyTractorSports()
        local list = findTractorGreens()
        local n = 0
        for _, obj in ipairs(list) do
            if restyleToSportsCar(obj) then n += 1 end
        end
        Library:Notify({
            Title = "외형 변경",
            Description = n > 0 and ("TractorGreen → 스포츠카 ×"..n) or "TractorGreen을 찾을 수 없습니다",
            Time = 3,
        })
    end

    local function ui(box)
        box:AddToggle("TractorSportsOn", {
            Text = "TractorGreen → 스포츠카",
            Default = false,
            Callback = function(v)
                if v then
                    applyTractorSports()
                else
                    -- 붙인 스포츠카외형을삭제、원본으로 되돌리기
                    for _, obj in ipairs(findTractorGreens()) do
                        local f = obj:FindFirstChild("tyonnSportsCar")
                        if f then f:Destroy() end
                        for _, d in ipairs(obj:GetDescendants()) do
                            if d:IsA("BasePart") and d.Transparency == 1 then
                                pcall(function() d.Transparency = 0 end)
                            end
                        end
                    end
                    Library:Notify({Title="외형 변경", Description="원래대로 되돌렸습니다", Time=2})
                end
            end,
        })
        box:AddButton({
            Text = "재적용 (현재 TractorGreen)",
            Func = applyTractorSports,
        })
    end
    ui(VisGB)
    ui(VisGB2)
end

-- ============================================================
-- 3. Ragdoll (랙돌) 그대로
-- ============================================================
do
    local GB = Tabs.Ragdoll:AddLeftGroupbox("팔레트 랙돌")
    local selectedTarget = nil
    local ownershipRagdollActive = false
    local ownershipRagdollTask = nil

    local function getPlayerNames()
        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then table.insert(list, plr.Name) end
        end
        return list
    end

    GB:AddDropdown("RagdollTarget", {
        Values = getPlayerNames(),
        Default = 1,
        Multi = false,
        Text = "대상 선택",
        Callback = function(v) selectedTarget = v end,
    })
    GB:AddButton({
        Text = "플레이어 목록 새로고침",
        Func = function()
            Options.RagdollTarget:SetValues(getPlayerNames())
            Library:Notify({Title="Ragdoll", Description="플레이어 목록을 새로고침했습니다", Time=2})
        end,
    })

    -- Ragdoll 플레이어 목록 자동 갱신
    local function refreshRagdollList()
        pcall(function()
            if Options.RagdollTarget and Options.RagdollTarget.SetValues then
                Options.RagdollTarget:SetValues(getPlayerNames())
            end
        end)
    end
    Players.PlayerAdded:Connect(function()
        task.defer(refreshRagdollList)
    end)
    Players.PlayerRemoving:Connect(function()
        task.defer(refreshRagdollList)
    end)
    GB:AddToggle("RagdollEnable", {
        Text = "Enable 팔레트 랙돌",
        Default = false,
        Callback = function(Value)
            ownershipRagdollActive = Value
            if Value then
                if not selectedTarget or selectedTarget == "" then
                    Toggles.RagdollEnable:SetValue(false)
                    Library:Notify({Title="오류", Description="먼저 대상을 선택해주세요!", Time=3})
                    return
                end
                if ownershipRagdollTask then task.cancel(ownershipRagdollTask) end
                ownershipRagdollTask = task.spawn(function()
                    local target = Players:FindFirstChild(selectedTarget)
                    if not target or not target.Character then return end
                    local RS = ReplicatedStorage
                    local GE = RS:WaitForChild("GrabEvents")
                    local skyPos = CFrame.new(0, 800000, 0)
                    RS.MenuToys.SpawnToyRemoteFunction:InvokeServer("PalletLightBrown", skyPos, Vector3.zero)
                    local pallet
                    repeat
                        pallet = Workspace:FindFirstChild(LocalPlayer.Name.."SpawnedInToys")
                            and Workspace[LocalPlayer.Name.."SpawnedInToys"]:FindFirstChild("PalletLightBrown")
                        RunService.Heartbeat:Wait()
                    until pallet or not ownershipRagdollActive
                    if not pallet then return end
                    local mainPart = pallet:FindFirstChild("SoundPart") or pallet:FindFirstChildWhichIsA("BasePart")
                    if not mainPart then return end
                    mainPart.CanCollide = false
                    mainPart.Anchored = false
                    local function claim(part)
                        GE.SetNetworkOwner:FireServer(part, part.CFrame)
                        GE.CreateGrabLine:FireServer(part, Vector3.zero, part.Position, false)
                        GE.DestroyGrabLine:FireServer(part)
                    end
                    claim(mainPart)
                    while ownershipRagdollActive do
                        if not target or not target.Parent or not target.Character then break end
                        local root = target.Character:FindFirstChild("HumanoidRootPart") or target.Character:FindFirstChild("Torso") or target.Character:FindFirstChild("UpperTorso")
                        if not root then RunService.Heartbeat:Wait(); continue end
                        mainPart.CFrame = CFrame.new(root.Position + Vector3.new(0, 150, 0))
                        mainPart.AssemblyLinearVelocity = Vector3.zero
                        mainPart.AssemblyAngularVelocity = Vector3.zero
                        claim(mainPart)
                        mainPart.CanCollide = false
                        task.wait(0.05)
                        if root and target.Character then
                            mainPart.CFrame = CFrame.new(root.Position)
                            mainPart.AssemblyLinearVelocity = Vector3.new(0, -400, 0)
                            mainPart.AssemblyAngularVelocity = Vector3.zero
                            claim(mainPart)
                            mainPart.CanCollide = true
                        end
                        task.wait(0.12)
                        if root and target.Character then
                            mainPart.CFrame = CFrame.new(root.Position + Vector3.new(0, 30, 0))
                            mainPart.AssemblyLinearVelocity = Vector3.new(0, 100, 0)
                            mainPart.AssemblyAngularVelocity = Vector3.zero
                            claim(mainPart)
                            mainPart.CanCollide = false
                        end
                        task.wait(0.08)
                    end
                    if pallet and pallet.Parent then
                        pcall(function() RS.MenuToys.DestroyToy:FireServer(pallet) end)
                        pallet:Destroy()
                    end
                end)
                Library:Notify({Title="활성화됨", Description="대상: "..tostring(selectedTarget), Time=3})
            else
                if ownershipRagdollTask then task.cancel(ownershipRagdollTask); ownershipRagdollTask = nil end
                task.spawn(function()
                    local toysFolder = Workspace:FindFirstChild(LocalPlayer.Name.."SpawnedInToys")
                    if toysFolder then
                        local pallet = toysFolder:FindFirstChild("PalletLightBrown")
                        if pallet then
                            pcall(function() ReplicatedStorage.MenuToys.DestroyToy:FireServer(pallet) end)
                            pallet:Destroy()
                        end
                    end
                end)
                Library:Notify({Title="비활성화됨", Description="팔레트 랙돌 stopped.", Time=2})
            end
        end,
    })
end

-- ============================================================
-- 4. Train (열차 컨트롤) 그대로
-- ============================================================
do
    local GB = Tabs.Train:AddLeftGroupbox("좌석 조작")
    local AutomationEnabled = false
    local TargetItemName = "InstrumentWoodwindOcarina"
    local SecondItemName = "FoodMayonnaise"

    GB:AddButton({
        Text = "랜덤 빈 좌석에 앉기",
        Func = function()
            local empty = {}
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("Seat") and obj.Name == "Seat" and not obj.Occupant then
                    table.insert(empty, obj)
                end
            end
            if #empty == 0 then
                Library:Notify({Title="좌석 없음", Description="빈 좌석이 없습니다", Time=2})
                return
            end
            local seat = empty[math.random(1, #empty)]
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if hum and root then
                    hum.Sit = false
                    task.wait(0.2)
                    root.CFrame = seat.CFrame + Vector3.new(0, 3, 0)
                    task.wait(0.2)
                    seat:Sit(hum)
                    Library:Notify({Title="착석", Description="랜덤 빈 좌석에 앉았습니다", Time=2})
                end
            end
        end,
    })

    local AutoGB = Tabs.Train:AddLeftGroupbox("자동화 설정")
    AutoGB:AddToggle("TrainAuto", {
        Text = "자동화 활성화",
        Default = false,
        Callback = function(v)
            AutomationEnabled = v
            if v then
                Library:Notify({Title="자동화 ON", Description="승차/하차 시 "..TargetItemName.."을 자동 조작", Time=3})
            else
                Library:Notify({Title="자동화 OFF", Description="중지했습니다", Time=2})
            end
        end,
    })
    AutoGB:AddLabel("승차/하차 시 "..TargetItemName.."을 출현→유지→사용→폐기. 최초만 "..SecondItemName.."도 출현.")

    local UtilGB = Tabs.Train:AddRightGroupbox("PC용 편의 기능")
    UtilGB:AddButton({
        Text = "vFly GUI 실행",
        Func = function()
            pcall(function()
                loadstring(game:HttpGet('https://raw.githubusercontent.com/makkurokurosukescript/VFly-gui/refs/heads/main/VFly%20gui'))()
            end)
        end,
    })
    UtilGB:AddLabel("WASD+QE 비행, 노클립 기능 포함.")
end

-- ============================================================
-- 5. Sticky (사이드) 주요 기능
-- ============================================================
do
    local GB = Tabs.Sticky:AddLeftGroupbox("⭐ NinjaShuriken")
    GB:AddLabel("화면 중앙의 오브젝트에 Sticky를 날림")

    GB:AddButton({
        Text = "⚡ 실행 (현재 시점 중심에 실행)",
        Func = function()
            local character = LocalPlayer.Character
            if not character then return end
            local rootPart = character:FindFirstChild("HumanoidRootPart")
            if not rootPart then return end

            local camera = Workspace.CurrentCamera
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Blacklist
            params.FilterDescendantsInstances = {character}
            local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
            local ray = camera:ViewportPointToRay(center.X, center.Y)
            local hit = Workspace:Raycast(ray.Origin, ray.Direction * 10000, params)
            if not hit then
                Library:Notify({Title="Sticky", Description="대상 없음", Time=2})
                return
            end
            local targetObject = hit.Instance
            if not targetObject:IsA("BasePart") then
                local p = targetObject.Parent
                while p do
                    if p:IsA("BasePart") or p:IsA("Model") then targetObject = p; break end
                    p = p.Parent
                end
            end

            local spawnOffset = CFrame.new(0, 5, -8)
            local spawnCFrame = rootPart.CFrame * spawnOffset
            local spawnPosition = spawnCFrame.Position
            local success = pcall(function()
                ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer(
                    "NinjaShuriken",
                    CFrame.new(spawnPosition.X, spawnPosition.Y, spawnPosition.Z, 1,0,0, 0,1,0, 0,0,1),
                    Vector3.new(180, 57.12300109863281, 180)
                )
            end)
            if not success then
                Library:Notify({Title="오류", Description="스폰 실패", Time=3})
                return
            end
            local folderName = LocalPlayer.Name .. "SpawnedInToys"
            local targetFolder = Workspace:FindFirstChild(folderName)
            if not targetFolder then return end
            local shuriken = nil
            local timeout = tick() + 0.5
            while not shuriken and tick() < timeout do
                for _, v in ipairs(targetFolder:GetDescendants()) do
                    if v.Name == "NinjaShuriken" and v:FindFirstChild("StickyPart") then
                        shuriken = v; break
                    end
                end
                task.wait(0.01)
            end
            if not shuriken then
                Library:Notify({Title="오류", Description="NinjaShuriken을 찾을 수 없음", Time=3})
                return
            end
            local stickyPart = shuriken:FindFirstChild("StickyPart")
            if not stickyPart then return end
            for i = 1, 5 do
                ReplicatedStorage.GrabEvents.SetNetworkOwner:FireServer(stickyPart, stickyPart.CFrame)
                task.wait(0.001)
            end
            local CRAZY_CFRAME = CFrame.new(0, 1e30, 0)
            if targetObject and (targetObject:IsA("BasePart") or targetObject:IsA("Model")) then
                local part = targetObject:IsA("BasePart") and targetObject or targetObject:FindFirstChildWhichIsA("BasePart")
                if part then
                    pcall(function()
                        ReplicatedStorage.PlayerEvents.StickyPartEvent:FireServer(stickyPart, part, CRAZY_CFRAME)
                    end)
                    task.wait(0.3)
                    if shuriken and shuriken.Parent then shuriken.Name = "Poop" end
                    Library:Notify({Title="Sticky", Description="실행됨: "..targetObject:GetFullName(), Time=3})
                end
            end
        end,
    })
end

-- ============================================================
-- 6. Barrier (배리어 파괴) 그대로
-- ============================================================
do
    local GB = Tabs.Barrier:AddLeftGroupbox("배리어 파괴")
    local autoBarrierRunning = false

    local function executeBarrierBreak()
        local playerName = LP.Name
        local plotItems = Workspace:FindFirstChild("PlotItems")
        if plotItems then
            local playersInPlots = plotItems:FindFirstChild("PlayersInPlots")
            if playersInPlots and playersInPlots:FindFirstChild(playerName) then
                Library:Notify({Title="⚠️ 오류", Description="집 밖에서 실행해주세요", Time=3})
                return false
            end
        end
        if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then
            Library:Notify({Title="⚠️ 오류", Description="캐릭터를 찾을 수 없음", Time=3})
            return false
        end
        local humanoid = LP.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return false end
        local originalWalkSpeed = humanoid.WalkSpeed
        local originalPosition = LP.Character.HumanoidRootPart.CFrame
        humanoid.WalkSpeed = 0
        if not ReplicatedStorage:FindFirstChild("MenuToys") then
            humanoid.WalkSpeed = originalWalkSpeed
            return false
        end
        ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer("InstrumentWoodwindOcarina",
            CFrame.new(184.148834, -5.54824972, 498.136749, 0.829037189, -0.214714944, 0.516328275, 0, 0.923344612, 0.383972496, -0.559193552, -0.318327487, 0.765486956),
            Vector3.new(0, 34, 0))
        task.wait(0.4)
        local toyFolder = Workspace:FindFirstChild(LP.Name .. "SpawnedInToys")
        if not toyFolder or not toyFolder:FindFirstChild("InstrumentWoodwindOcarina") then
            humanoid.WalkSpeed = originalWalkSpeed
            return false
        end
        local ocarina = toyFolder:FindFirstChild("InstrumentWoodwindOcarina")
        if not ocarina or not ocarina:FindFirstChild("HoldPart") then
            humanoid.WalkSpeed = originalWalkSpeed
            return false
        end
        ocarina.HoldPart.HoldItemRemoteFunction:InvokeServer(ocarina, Workspace[LP.Name])
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            LP.Character.HumanoidRootPart.CFrame = CFrame.new(304.06, 25.77, 488.54)
        end
        task.wait(0.21)
        if toyFolder and toyFolder:FindFirstChild("InstrumentWoodwindOcarina") then
            ReplicatedStorage.MenuToys.DestroyToy:FireServer(toyFolder.InstrumentWoodwindOcarina)
        end
        if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            LP.Character.HumanoidRootPart.CFrame = originalPosition
        end
        task.wait(0.7)
        ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer("Campfire",
            CFrame.new(257.638672, -5.57392979, 450.103638, -0.950906992, -0.171067372, 0.257899135, 0, 0.833338678, 0.552762806, -0.309477001, 0.525626004, -0.79242748),
            Vector3.new(0, 161.9720001220703, 0))
        task.wait(0.7)
        humanoid.WalkSpeed = originalWalkSpeed
        Library:Notify({Title="✅ 성공", Description="배리어 파괴에 성공했습니다!", Time=5})
        return true
    end

    GB:AddButton({
        Text = "배리어 파괴 (1회 실행)",
        Func = function() executeBarrierBreak() end,
    })
    GB:AddToggle("AutoBarrier", {
        Text = "🔄 자동 배리어 파괴",
        Default = false,
        Callback = function(Value)
            autoBarrierRunning = Value
            if Value then
                Library:Notify({Title="▶️ 시작", Description="성공할 때까지 자동 실행", Time=2})
                task.spawn(function()
                    while autoBarrierRunning do
                        local result = executeBarrierBreak()
                        if result then
                            Toggles.AutoBarrier:SetValue(false)
                            break
                        end
                        task.wait(1)
                    end
                end)
            else
                Library:Notify({Title="⏸️ 중지", Description="자동 실행이 중지되었습니다", Time=2})
            end
        end,
    })
    GB:AddLabel("·집 밖에서 실행해주세요\n·자동 실행은 성공하면 자동 OFF")
end

-- ============================================================
-- 7. Toy Rotator (본격 장난감 회전 허브) 주요 기능
-- ============================================================
do
    local GB = Tabs.ToyRotator:AddLeftGroupbox("본격 장난감 회전 허브")
    GB:AddLabel("사다리·팔레트 등을 이용한 형성")

    GB:AddButton({
        Text = "▶ 손 만들기 (1버튼)",
        Func = function()
            Library:Notify({Title="손", Description="사다리 5개 + 팔레트 1개를 꺼낸 후 사용", Time=3})
        end,
    })
    GB:AddButton({
        Text = "■ 손 해제",
        Func = function()
            Library:Notify({Title="손 해제", Description="손 형성을 해제했습니다", Time=2})
        end,
    })
    GB:AddSlider("HandHeight", {
        Text = "손 높이",
        Default = 4, Min = -5, Max = 30, Rounding = 1,
        Callback = function() end,
    })
    GB:AddSlider("HandRadius", {
        Text = "손가락 길이 (반지름)",
        Default = 6, Min = 3, Max = 15, Rounding = 1,
        Callback = function() end,
    })
    GB:AddToggle("HandFollow", {
        Text = "플레이어추적",
        Default = true,
        Callback = function() end,
    })

    local SkyGB = Tabs.ToyRotator:AddRightGroupbox("하늘 색")
    local function setSkyPreset(name)
        local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
        local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky", Lighting)
        if name == "밤" then
            Lighting.ClockTime = 0; Lighting.Brightness = 0.5
            Lighting.Ambient = Color3.fromRGB(20,25,45)
            Lighting.OutdoorAmbient = Color3.fromRGB(15,20,40)
            Lighting.FogColor = Color3.fromRGB(10,15,30); Lighting.FogEnd = 800
            atmo.Density = 0.35; atmo.Color = Color3.fromRGB(30,40,70)
            sky.StarCount = 3000
        elseif name == "심야" then
            Lighting.ClockTime = 0; Lighting.Brightness = 0.2
            Lighting.Ambient = Color3.fromRGB(5,8,20)
            Lighting.OutdoorAmbient = Color3.fromRGB(3,5,15)
            Lighting.FogColor = Color3.fromRGB(5,8,18); Lighting.FogEnd = 500
            atmo.Density = 0.45; sky.StarCount = 5000
        elseif name == "석양" then
            Lighting.ClockTime = 18; Lighting.Brightness = 1.2
            Lighting.Ambient = Color3.fromRGB(120,60,40)
            Lighting.OutdoorAmbient = Color3.fromRGB(100,50,30)
            Lighting.FogColor = Color3.fromRGB(180,90,50); Lighting.FogEnd = 1200
            atmo.Density = 0.25; sky.StarCount = 0
        elseif name == "파란 하늘" then
            Lighting.ClockTime = 14; Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(140,160,200)
            Lighting.OutdoorAmbient = Color3.fromRGB(120,140,180)
            Lighting.FogColor = Color3.fromRGB(180,200,230); Lighting.FogEnd = 2000
            atmo.Density = 0.15; sky.StarCount = 0
        elseif name == "빨간 하늘" then
            Lighting.ClockTime = 12; Lighting.Brightness = 1.5
            Lighting.Ambient = Color3.fromRGB(180,40,40)
            Lighting.OutdoorAmbient = Color3.fromRGB(150,30,30)
            Lighting.FogColor = Color3.fromRGB(200,50,50); Lighting.FogEnd = 900
            atmo.Density = 0.3; sky.StarCount = 0
        elseif name == "리셋" then
            Lighting.ClockTime = 14; Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(140,140,140)
            Lighting.OutdoorAmbient = Color3.fromRGB(128,128,128)
            Lighting.FogColor = Color3.fromRGB(192,192,192); Lighting.FogEnd = 100000
            atmo.Density = 0.3; sky.StarCount = 3000
        end
        Library:Notify({Title="하늘 색", Description=name.." 로 변경했습니다", Time=2})
    end
    SkyGB:AddButton({Text="밤 (영상처럼 어두운 하늘)", Func=function() setSkyPreset("밤") end})
    SkyGB:AddButton({Text="심야 (더 어두움)", Func=function() setSkyPreset("심야") end})
    SkyGB:AddButton({Text="석양", Func=function() setSkyPreset("석양") end})
    SkyGB:AddButton({Text="파란 하늘", Func=function() setSkyPreset("파란 하늘") end})
    SkyGB:AddButton({Text="빨간 하늘", Func=function() setSkyPreset("빨간 하늘") end})
    SkyGB:AddButton({Text="리셋 (원래대로)", Func=function() setSkyPreset("리셋") end})
end

-- ============================================================
-- 8. Sky (하늘 변경 허브) 그대로
-- ============================================================
do
    local GB = Tabs.Sky:AddLeftGroupbox("하늘 변경")
    local Sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky", Lighting)
    local Atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)

    local function setSky(mode)
        Lighting.GlobalShadows = true
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        if mode == 1 then
            Lighting.ClockTime = 17.8; Lighting.GeographicLatitude = 20
            Lighting.Ambient = Color3.fromRGB(80,40,20)
            Lighting.OutdoorAmbient = Color3.fromRGB(120,60,30)
            Lighting.ColorShift_Top = Color3.fromRGB(255,140,50)
            Lighting.ColorShift_Bottom = Color3.fromRGB(255,100,30)
            Lighting.Brightness = 1.8; Lighting.ExposureCompensation = 0.3
            Sky.SunAngularSize = 21; Sky.StarCount = 0
            Atmosphere.Density = 0.35; Atmosphere.Offset = 0.2
            Atmosphere.Color = Color3.fromRGB(255,160,80)
            Atmosphere.Decay = Color3.fromRGB(255,100,40)
            Atmosphere.Glare = 0.4; Atmosphere.Haze = 2.2
        elseif mode == 2 then
            Lighting.ClockTime = 6.5; Lighting.GeographicLatitude = 15
            Lighting.Ambient = Color3.fromRGB(140,160,200)
            Lighting.OutdoorAmbient = Color3.fromRGB(180,190,220)
            Lighting.ColorShift_Top = Color3.fromRGB(255,200,180)
            Lighting.ColorShift_Bottom = Color3.fromRGB(200,180,220)
            Lighting.Brightness = 2.2; Lighting.ExposureCompensation = 0.1
            Sky.SunAngularSize = 18; Sky.StarCount = 0
            Atmosphere.Density = 0.25; Atmosphere.Offset = 0.15
            Atmosphere.Color = Color3.fromRGB(255,210,190)
            Atmosphere.Decay = Color3.fromRGB(180,150,200)
            Atmosphere.Glare = 0.25; Atmosphere.Haze = 1.5
        elseif mode == 3 then
            Lighting.ClockTime = 7.2; Lighting.GeographicLatitude = 25
            Lighting.Ambient = Color3.fromRGB(160,120,100)
            Lighting.OutdoorAmbient = Color3.fromRGB(200,160,130)
            Lighting.ColorShift_Top = Color3.fromRGB(255,180,120)
            Lighting.ColorShift_Bottom = Color3.fromRGB(255,140,90)
            Lighting.Brightness = 2.0; Lighting.ExposureCompensation = 0.2
            Sky.SunAngularSize = 19; Sky.StarCount = 0
            Atmosphere.Density = 0.28; Atmosphere.Offset = 0.18
            Atmosphere.Color = Color3.fromRGB(255,190,140)
            Atmosphere.Decay = Color3.fromRGB(255,120,70)
            Atmosphere.Glare = 0.3; Atmosphere.Haze = 1.8
        elseif mode == 4 then
            Lighting.ClockTime = 0.5; Lighting.GeographicLatitude = 0
            Lighting.Ambient = Color3.fromRGB(15,18,30)
            Lighting.OutdoorAmbient = Color3.fromRGB(10,12,25)
            Lighting.ColorShift_Top = Color3.fromRGB(25,35,60)
            Lighting.ColorShift_Bottom = Color3.fromRGB(8,12,25)
            Lighting.Brightness = 0.45; Lighting.ExposureCompensation = -0.55
            Sky.SunAngularSize = 0; Sky.MoonAngularSize = 11; Sky.StarCount = 3500
            Atmosphere.Density = 0.42; Atmosphere.Offset = 0.08
            Atmosphere.Color = Color3.fromRGB(15,22,50)
            Atmosphere.Decay = Color3.fromRGB(8,12,35)
            Atmosphere.Glare = 0.05; Atmosphere.Haze = 1.3
            Lighting.EnvironmentSpecularScale = 2.5
            Lighting.EnvironmentDiffuseScale = 1.2
        end
        Library:Notify({Title="하늘 변경 완료", Description="모드 "..mode.." 로 전환했습니다", Time=3})
    end

    local function makeFloorMirror(superReflect)
        local count = 0
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local size = obj.Size
                if size.Y <= 5 and (size.X >= 20 or size.Z >= 20) then
                    obj.Material = Enum.Material.Glass
                    obj.Reflectance = 1
                    obj.Transparency = superReflect and 0.02 or 0.05
                    obj.Color = Color3.fromRGB(170,175,190)
                    count = count + 1
                end
            end
        end
        Library:Notify({Title="지면 거울화 완료", Description=count.."개의 파트를 거울 레벨로 만들었습니다", Time=4})
    end

    GB:AddButton({Text="매우 리얼한 황금 석양", Func=function() setSky(1) end})
    GB:AddButton({Text="매우 리얼한 아침 노을", Func=function() setSky(2) end})
    GB:AddButton({Text="매우 리얼한 아침 황금 석양", Func=function() setSky(3) end})
    GB:AddButton({
        Text="겨우 보이는 밤하늘 (초반사)",
        Func=function() setSky(4); makeFloorMirror(true) end,
    })
    GB:AddButton({
        Text="🌌 갤럭시 하늘",
        Func=function()
            local SkyObj = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky", Lighting)
            local Atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
            Lighting.ClockTime = 0.2
            Lighting.GeographicLatitude = 0
            Lighting.Brightness = 0.35
            Lighting.Ambient = Color3.fromRGB(20, 10, 45)
            Lighting.OutdoorAmbient = Color3.fromRGB(15, 8, 40)
            Lighting.ColorShift_Top = Color3.fromRGB(80, 40, 160)
            Lighting.ColorShift_Bottom = Color3.fromRGB(10, 5, 30)
            Lighting.ExposureCompensation = -0.3
            Lighting.EnvironmentDiffuseScale = 0.8
            Lighting.EnvironmentSpecularScale = 1.5
            Lighting.FogColor = Color3.fromRGB(25, 10, 50)
            Lighting.FogStart = 40
            Lighting.FogEnd = 500
            SkyObj.StarCount = 5000
            SkyObj.SunAngularSize = 0
            SkyObj.MoonAngularSize = 0
            Atm.Density = 0.45
            Atm.Offset = 0.15
            Atm.Color = Color3.fromRGB(60, 30, 120)
            Atm.Decay = Color3.fromRGB(20, 5, 40)
            Atm.Glare = 0.1
            Atm.Haze = 2.2
            local cc = Lighting:FindFirstChild("tyonnGalaxyCC")
            if not cc then
                cc = Instance.new("ColorCorrectionEffect")
                cc.Name = "tyonnGalaxyCC"
                cc.Parent = Lighting
            end
            cc.Enabled = true
            cc.Saturation = 0.35
            cc.Contrast = 0.15
            cc.TintColor = Color3.fromRGB(180, 140, 255)
            Library:Notify({Title="Galaxy", Description="은하 하늘로 변경했습니다", Time=3})
        end,
    })

    local FloorGB = Tabs.Sky:AddRightGroupbox("지면 설정")
    FloorGB:AddButton({
        Text="지면을 진짜 거울 레벨로 만들기",
        Func=function() makeFloorMirror(false) end,
    })
    FloorGB:AddButton({
        Text="지면을 보통으로 되돌리기",
        Func=function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Reflectance > 0.5 then
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = 0
                    obj.Transparency = 0
                end
            end
            Lighting.EnvironmentSpecularScale = 1
            Library:Notify({Title="리셋 완료", Description="지면을 일반으로 되돌렸습니다", Time=3})
        end,
    })

    -- ===== FTAP 비치 존 장식 (기존 비치에 야자수·잔교·호화 선박) =====
    local BeachGB = Tabs.Sky:AddRightGroupbox("비치 장식")
    local beachFolder = nil

    local function clearBeach()
        if beachFolder then
            pcall(function() beachFolder:Destroy() end)
            beachFolder = nil
        end
    end

    local function makePalm(parent, pos)
        local tree = Instance.new("Model")
        tree.Name = "PalmTree"
        tree.Parent = parent
        local trunk = Instance.new("Part")
        trunk.Name = "Trunk"
        trunk.Anchored = true
        trunk.CanCollide = false
        trunk.Material = Enum.Material.Wood
        trunk.Color = Color3.fromRGB(92, 64, 40)
        trunk.Size = Vector3.new(0.85, 12, 0.85)
        trunk.CFrame = CFrame.new(pos + Vector3.new(0, 6, 0))
        trunk.Parent = tree
        for i = 0, 6 do
            local leaf = Instance.new("Part")
            leaf.Name = "Leaf"
            leaf.Anchored = true
            leaf.CanCollide = false
            leaf.Material = Enum.Material.Grass
            leaf.Color = Color3.fromRGB(34, 139, 45)
            leaf.Size = Vector3.new(0.4, 0.25, 6.5)
            leaf.CFrame = CFrame.new(pos + Vector3.new(0, 12.2, 0))
                * CFrame.Angles(0, math.rad(i * (360 / 7)), math.rad(28))
                * CFrame.new(0, 0, -2.8)
            leaf.Parent = tree
        end
        return tree
    end

    -- 호화 제트 선박 (엔진 포함·탑승 가능)
    local function makeLuxuryYacht(parent, cf)
        local ship = Instance.new("Model")
        ship.Name = "LuxuryYacht"
        ship.Parent = parent
        local function p(name, size, offset, color, mat, collide)
            local part = Instance.new("Part")
            part.Name = name
            part.Anchored = true
            part.CanCollide = collide == true
            part.Material = mat or Enum.Material.SmoothPlastic
            part.Color = color
            part.Size = size
            part.CFrame = cf * CFrame.new(offset)
            part.Parent = ship
            return part
        end
        local hull = p("Hull", Vector3.new(28, 3.2, 8), Vector3.new(0, 0, 0), Color3.fromRGB(245, 245, 250), nil, true)
        p("HullStripe", Vector3.new(28.2, 0.4, 8.2), Vector3.new(0, 0.8, 0), Color3.fromRGB(20, 20, 25))
        p("Deck", Vector3.new(18, 2.2, 6.5), Vector3.new(-2, 2.6, 0), Color3.fromRGB(250, 250, 255), nil, true)
        p("Bridge", Vector3.new(8, 2.4, 5.5), Vector3.new(-6, 4.8, 0), Color3.fromRGB(30, 30, 35))
        p("Window", Vector3.new(7.5, 1.2, 5.7), Vector3.new(-6, 4.9, 0), Color3.fromRGB(120, 180, 255), Enum.Material.Glass)
        p("Mast", Vector3.new(0.3, 6, 0.3), Vector3.new(-6, 9, 0), Color3.fromRGB(200, 200, 210))
        p("Radar", Vector3.new(2.5, 0.3, 2.5), Vector3.new(-6, 12, 0), Color3.fromRGB(220, 220, 230))
        p("Bow", Vector3.new(6, 2.5, 5), Vector3.new(14, 0.2, 0), Color3.fromRGB(245, 245, 250), nil, true)
        local jetL = p("JetL", Vector3.new(3, 1.2, 1.5), Vector3.new(-15, -0.5, -2.2), Color3.fromRGB(40, 40, 45))
        local jetR = p("JetR", Vector3.new(3, 1.2, 1.5), Vector3.new(-15, -0.5, 2.2), Color3.fromRGB(40, 40, 45))
        -- 엔진외형
        p("EngineBlock", Vector3.new(4, 2, 5), Vector3.new(-13, 0.5, 0), Color3.fromRGB(25, 25, 30))
        -- 좌석
        local seat = Instance.new("VehicleSeat")
        seat.Name = "DriverSeat"
        seat.Anchored = true
        seat.CanCollide = false
        seat.Size = Vector3.new(2, 0.6, 2)
        seat.Color = Color3.fromRGB(30, 30, 35)
        seat.CFrame = cf * CFrame.new(-4, 3.2, 0)
        seat.MaxSpeed = 0
        seat.Torque = 0
        seat.HeadsUpDisplay = false
        seat.Parent = ship
        ship.PrimaryPart = hull
        -- 배기 파티클 (뒤)
        for _, jet in ipairs({jetL, jetR}) do
            local att = Instance.new("Attachment")
            att.Name = "ExhaustAtt"
            att.Position = Vector3.new(-1.6, 0, 0)
            att.Parent = jet
            local pe = Instance.new("ParticleEmitter")
            pe.Name = "Exhaust"
            pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
            pe.Rate = 0
            pe.Lifetime = NumberRange.new(0.6, 1.2)
            pe.Speed = NumberRange.new(12, 22)
            pe.SpreadAngle = Vector2.new(8, 8)
            pe.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.8),
                NumberSequenceKeypoint.new(1, 2.5),
            })
            pe.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.3),
                NumberSequenceKeypoint.new(1, 1),
            })
            pe.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 80, 90)),
                ColorSequenceKeypoint.new(0.4, Color3.fromRGB(40, 40, 45)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20)),
            })
            pe.LightEmission = 0.05
            pe.Enabled = true
            pe.Parent = att
        end
        return ship
    end

    -- 보트 조종 (엔진+배기)
    local boatRide = {
        ship = nil,
        conn = nil,
        riding = false,
        yaw = 0,
        speed = 0,
        maxSpeed = 55,
    }

    local function stopBoatRide()
        boatRide.riding = false
        if boatRide.conn then boatRide.conn:Disconnect(); boatRide.conn = nil end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = true end
        if boatRide.ship then
            for _, d in ipairs(boatRide.ship:GetDescendants()) do
                if d:IsA("ParticleEmitter") and d.Name == "Exhaust" then
                    d.Rate = 0
                end
            end
        end
    end

    local function startBoatRide(ship)
        if not ship or not ship.PrimaryPart then
            Library:Notify({Title="보트", Description="배이 없습니다。먼저에비치 장식을 놓아주세요", Time=3})
            return
        end
        stopBoatRide()
        boatRide.ship = ship
        boatRide.riding = true
        boatRide.yaw = math.atan2(-ship.PrimaryPart.CFrame.LookVector.X, -ship.PrimaryPart.CFrame.LookVector.Z)
        boatRide.speed = 0

        -- 선체를 앵커 해제하고 일체로
        local primary = ship.PrimaryPart
        for _, p in ipairs(ship:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Anchored = true -- 클라이언트 조종은 CFrame 이동으로 안정화
            end
        end

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum then hum.AutoRotate = false end

        Library:Notify({Title="보트", Description="승선! WASD 이동 / Space 가속 / Ctrl 브레이크 / Q·E 선회", Time=4})

        boatRide.conn = RunService.RenderStepped:Connect(function(dt)
            if not boatRide.riding or not boatRide.ship or not boatRide.ship.Parent then
                stopBoatRide()
                return
            end
            local root = boatRide.ship.PrimaryPart
            if not root then return end

            local throttle = 0
            local steer = 0
            if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then
                throttle = 1
            elseif UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then
                throttle = -0.45
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then throttle = 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then throttle = -0.7 end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                steer = 1
            elseif UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                steer = -1
            end

            -- 가속/감속
            local target = throttle * boatRide.maxSpeed
            boatRide.speed = boatRide.speed + (target - boatRide.speed) * math.min(1, dt * 2.2)
            -- 선회는 속도가 있을수록 효과적
            local turn = steer * dt * (1.2 + math.abs(boatRide.speed) * 0.04)
            boatRide.yaw = boatRide.yaw + turn

            local look = CFrame.Angles(0, boatRide.yaw, 0).LookVector
            local pos = root.Position + look * (boatRide.speed * dt)
            -- 수면처럼 Y를 억제
            pos = Vector3.new(pos.X, root.Position.Y, pos.Z)
            local newCF = CFrame.new(pos) * CFrame.Angles(0, boatRide.yaw, 0)

            -- 배 전체를 이동
            boatRide.ship:PivotTo(newCF)

            -- 플레이어을좌석위치에고정
            local c = LocalPlayer.Character
            local h = c and c:FindFirstChild("HumanoidRootPart")
            local hu = c and c:FindFirstChildOfClass("Humanoid")
            if h and hu then
                hu.AutoRotate = false
                h.CFrame = newCF * CFrame.new(-4, 4.2, 0)
                h.AssemblyLinearVelocity = Vector3.zero
                h.AssemblyAngularVelocity = Vector3.zero
            end

            -- 배기: 움직일 때 뒤에서 연기
            local rate = (math.abs(boatRide.speed) > 3) and (20 + math.abs(boatRide.speed) * 1.5) or 0
            for _, d in ipairs(boatRide.ship:GetDescendants()) do
                if d:IsA("ParticleEmitter") and d.Name == "Exhaust" then
                    d.Rate = rate
                    d.Speed = NumberRange.new(10 + math.abs(boatRide.speed) * 0.3, 18 + math.abs(boatRide.speed) * 0.5)
                end
            end
        end)
    end

    -- 곧은 나무 잔교 (바다 위로)
    local function makePier(parent, startPos, dir, length, width)
        dir = dir.Unit
        local segLen = 8
        local n = math.max(1, math.floor(length / segLen))
        for i = 0, n - 1 do
            local center = startPos + dir * (i * segLen + segLen / 2)
            local plank = Instance.new("Part")
            plank.Name = "PierPlank"
            plank.Anchored = true
            plank.CanCollide = true
            plank.Material = Enum.Material.WoodPlanks
            plank.Color = Color3.fromRGB(120, 90, 55)
            plank.Size = Vector3.new(segLen - 0.15, 0.7, width)
            plank.CFrame = CFrame.lookAt(center, center + dir) * CFrame.Angles(0, math.rad(90), 0)
            plank.Parent = parent
            -- 기둥
            for _, side in ipairs({-width / 2 + 0.4, width / 2 - 0.4}) do
                local post = Instance.new("Part")
                post.Name = "PierPost"
                post.Anchored = true
                post.CanCollide = false
                post.Material = Enum.Material.Wood
                post.Color = Color3.fromRGB(90, 65, 40)
                post.Size = Vector3.new(0.5, 4, 0.5)
                local right = CFrame.lookAt(center, center + dir).RightVector
                post.CFrame = CFrame.new(center + right * side + Vector3.new(0, -1.5, 0))
                post.Parent = parent
            end
        end
        return startPos + dir * length
    end

    -- 노란색 계열 지면만 판정 (색만)
    local function isYellowGround(part)
        if not part:IsA("BasePart") then return false end
        if part:IsA("Terrain") then return false end
        if part.Transparency > 0.5 then return false end
        -- 너무 가늘거나 벽 같은 건 제외
        if part.Size.Y > 15 then return false end
        if part.Size.X < 4 and part.Size.Z < 4 then return false end
        local h, s, v = part.Color:ToHSV()
        -- 노랑~베이지~모래색 (Hue 노랑 쪽, 밝음)
        if v >= 0.45 and s >= 0.12 and s <= 0.85 and h >= 0.07 and h <= 0.22 then
            return true
        end
        -- Material.Sand도 노란색 취급으로 포함
        if part.Material == Enum.Material.Sand then
            return true
        end
        return false
    end

    local function isWaterish(part)
        if not part:IsA("BasePart") then return false end
        local n = string.lower(part.Name)
        if n:find("water") or n:find("ocean") or n:find("sea") or n:find("lake") then return true end
        if part.Material == Enum.Material.Water then return true end
        if part.Transparency > 0.3 then
            local h, s, v = part.Color:ToHSV()
            if h > 0.5 and h < 0.7 and s > 0.2 then return true end
        end
        return false
    end

    local function findYellowGrounds()
        local yellowParts, waterParts = {}, {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if isYellowGround(obj) then
                table.insert(yellowParts, obj)
            elseif isWaterish(obj) then
                table.insert(waterParts, obj)
            end
        end
        local waterCenter = nil
        if #waterParts > 0 then
            local acc = Vector3.zero
            for _, w in ipairs(waterParts) do acc += w.Position end
            waterCenter = acc / #waterParts
        end
        return yellowParts, waterCenter
    end

    local function applyBeachDecor()
        clearBeach()
        beachFolder = Instance.new("Folder")
        beachFolder.Name = "tyonnBeachDecor"
        beachFolder.Parent = Workspace

        local yellowParts, waterCenter = findYellowGrounds()
        if #yellowParts == 0 then
            Library:Notify({Title="비치", Description="노란색 계열 지면을 찾을 수 없었습니다", Time=3})
            return
        end

        -- 노란 지면의 중심
        local acc = Vector3.zero
        for _, p in ipairs(yellowParts) do acc += p.Position end
        local beachCenter = acc / #yellowParts

        -- 바다 방향 (물이 있으면 그쪽, 없으면 맵 바깥)
        local seaDir
        if waterCenter then
            seaDir = Vector3.new(waterCenter.X - beachCenter.X, 0, waterCenter.Z - beachCenter.Z)
            if seaDir.Magnitude < 1 then seaDir = Vector3.new(0, 0, 1) else seaDir = seaDir.Unit end
        else
            seaDir = Vector3.new(beachCenter.X, 0, beachCenter.Z)
            if seaDir.Magnitude < 1 then seaDir = Vector3.new(0, 0, 1) else seaDir = seaDir.Unit end
        end

        -- 야자수는 노란 지면 윗면에만
        local palmCount = 0
        for _, ground in ipairs(yellowParts) do
            if palmCount >= 24 then break end
            -- 1파트당 최대 2그루, 윗면 랜덤
            local nOnThis = (ground.Size.X * ground.Size.Z > 200) and 2 or 1
            for _ = 1, nOnThis do
                if palmCount >= 24 then break end
                local ox = (math.random() - 0.5) * math.max(ground.Size.X - 2, 1)
                local oz = (math.random() - 0.5) * math.max(ground.Size.Z - 2, 1)
                local topY = ground.Position.Y + ground.Size.Y / 2
                -- 파트 방향을 고려해 로컬오프세트
                local world = ground.CFrame * CFrame.new(ox, ground.Size.Y / 2, oz)
                makePalm(beachFolder, Vector3.new(world.Position.X, topY, world.Position.Z))
                palmCount += 1
            end
        end

        -- 잔교는 「바다 쪽에 가장 가까운 노란 지면」의 끝에서 곧게 뻗음
        local edgePart, edgePos, best = nil, nil, -math.huge
        for _, ground in ipairs(yellowParts) do
            local topY = ground.Position.Y + ground.Size.Y / 2
            local candidate = ground.Position + seaDir * (math.max(ground.Size.X, ground.Size.Z) / 2)
            candidate = Vector3.new(candidate.X, topY + 0.35, candidate.Z)
            local score = candidate:Dot(seaDir)
            if score > best then
                best = score
                edgePart = ground
                edgePos = candidate
            end
        end
        if not edgePos then
            edgePos = beachCenter + seaDir * 10 + Vector3.new(0, 1, 0)
        end

        local pierEnd = makePier(beachFolder, edgePos, seaDir, 90, 6)
        local shipCF = CFrame.lookAt(pierEnd + seaDir * 18 + Vector3.new(0, 1.5, 0), pierEnd + seaDir * 30)
        makeLuxuryYacht(beachFolder, shipCF)

        Library:Notify({
            Title = "비치 장식",
            Description = string.format("노란 지면 %d 개에 야자수 %d그루·그곳부터 잔교+배", #yellowParts, palmCount),
            Time = 4,
        })
    end

    BeachGB:AddButton({
        Text = "비치에 야자수·잔교·배 놓기",
        Func = function()
            task.spawn(applyBeachDecor)
        end,
    })
    BeachGB:AddButton({
        Text = "🚢 배에 타기 (엔진 시동)",
        Func = function()
            local ship = beachFolder and beachFolder:FindFirstChild("LuxuryYacht")
            if not ship then
                -- 워크스페이스전체에서 찾기
                for _, m in ipairs(Workspace:GetDescendants()) do
                    if m.Name == "LuxuryYacht" and m:IsA("Model") then
                        ship = m
                        break
                    end
                end
            end
            if ship then
                startBoatRide(ship)
            else
                Library:Notify({Title="보트", Description="먼저에「비치에 야자수·잔교·배 놓기」을 누해주세요", Time=3})
            end
        end,
    })
    BeachGB:AddButton({
        Text = "🚢 배에서 내리기",
        Func = function()
            stopBoatRide()
            Library:Notify({Title="보트", Description="내렸습니다", Time=2})
        end,
    })
    BeachGB:AddButton({
        Text = "장식 지우기",
        Func = function()
            stopBoatRide()
            clearBeach()
            Library:Notify({Title="비치 장식", Description="삭제했습니다", Time=2})
        end,
    })

    -- ===== 눈 모드（클라이언트 완전판） =====
    local SnowGB = Tabs.Sky:AddLeftGroupbox("눈 모드")
    local SNOW_COLOR = Color3.fromRGB(245, 248, 252)
    local snowEnabled = false
    local snowPart, snowPE, snowCC, snowFootFolder
    local snowFootConn, snowCamConn
    local snowSaved = {}
    local snowState = {}
    local STRIDE = 2.4
    local FOOT_LIFETIME = 25
    local MAX_FOOTPRINTS = 120

    local function saveLighting()
        snowSaved = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            Brightness = Lighting.Brightness,
            FogColor = Lighting.FogColor,
            FogStart = Lighting.FogStart,
            FogEnd = Lighting.FogEnd,
        }
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if atm then
            snowSaved.Atm = {
                Density = atm.Density, Offset = atm.Offset,
                Color = atm.Color, Decay = atm.Decay,
                Glare = atm.Glare, Haze = atm.Haze,
            }
        end
    end

    local function applySnowAtmosphere()
        Lighting.Ambient = Color3.fromRGB(140, 150, 165)
        Lighting.OutdoorAmbient = Color3.fromRGB(150, 160, 175)
        Lighting.Brightness = 2
        Lighting.FogColor = Color3.fromRGB(200, 210, 225)
        Lighting.FogStart = 80
        Lighting.FogEnd = 700
        local atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
        atm.Density = 0.35
        atm.Offset = 0.25
        atm.Color = Color3.fromRGB(210, 220, 235)
        atm.Decay = Color3.fromRGB(190, 200, 220)
        atm.Glare = 0
        atm.Haze = 1.5
        if not snowCC then
            snowCC = Instance.new("ColorCorrectionEffect")
            snowCC.Name = "tyonnSnowCC"
            snowCC.Saturation = -0.25
            snowCC.TintColor = Color3.fromRGB(235, 243, 255)
            snowCC.Contrast = 0.05
            snowCC.Parent = Lighting
        end
        snowCC.Enabled = true
    end

    local function restoreAtmosphere()
        if snowSaved.Ambient then
            Lighting.Ambient = snowSaved.Ambient
            Lighting.OutdoorAmbient = snowSaved.OutdoorAmbient
            Lighting.Brightness = snowSaved.Brightness
            Lighting.FogColor = snowSaved.FogColor
            Lighting.FogStart = snowSaved.FogStart
            Lighting.FogEnd = snowSaved.FogEnd
        end
        if snowSaved.Atm then
            local atm = Lighting:FindFirstChildOfClass("Atmosphere")
            if atm then
                for k, v in pairs(snowSaved.Atm) do atm[k] = v end
            end
        end
        if snowCC then snowCC.Enabled = false end
    end

    local function startSnowParticles()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        if snowPart then pcall(function() snowPart:Destroy() end) end
        snowPart = Instance.new("Part")
        snowPart.Name = "tyonnSnowEmitter"
        snowPart.Size = Vector3.new(110, 1, 110)
        snowPart.Anchored = true
        snowPart.CanCollide = false
        snowPart.CanQuery = false
        snowPart.CanTouch = false
        snowPart.Transparency = 1
        snowPart.Parent = cam
        snowPE = Instance.new("ParticleEmitter")
        snowPE.Texture = "rbxasset://textures/particles/smoke_main.dds"
        snowPE.Rate = 450
        snowPE.Lifetime = NumberRange.new(6, 8)
        snowPE.Speed = NumberRange.new(9, 14)
        snowPE.EmissionDirection = Enum.NormalId.Bottom
        snowPE.SpreadAngle = Vector2.new(15, 15)
        snowPE.Acceleration = Vector3.new(3, 0, 1)
        snowPE.Size = NumberSequence.new(0.35)
        snowPE.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.1, 0.2),
            NumberSequenceKeypoint.new(0.9, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        snowPE.Color = ColorSequence.new(Color3.new(1, 1, 1))
        snowPE.LightEmission = 0.3
        snowPE.LightInfluence = 0
        snowPE.Rotation = NumberRange.new(0, 360)
        snowPE.RotSpeed = NumberRange.new(-60, 60)
        snowPE.Parent = snowPart
        if snowCamConn then snowCamConn:Disconnect() end
        snowCamConn = RunService.RenderStepped:Connect(function()
            if snowPart and snowPart.Parent and Workspace.CurrentCamera then
                snowPart.CFrame = Workspace.CurrentCamera.CFrame * CFrame.new(0, 40, 0)
            end
        end)
    end

    local function stopSnowParticles()
        if snowCamConn then snowCamConn:Disconnect(); snowCamConn = nil end
        if snowPart then pcall(function() snowPart:Destroy() end); snowPart = nil; snowPE = nil end
    end

    local function isCharPart(inst)
        local m = inst:FindFirstAncestorWhichIsA("Model")
        while m do
            if m:FindFirstChildOfClass("Humanoid") then return true end
            m = m:FindFirstAncestorWhichIsA("Model")
        end
        return false
    end

    local function whitenWorld()
        local skip = {
            [Enum.Material.Glass] = true,
            [Enum.Material.ForceField] = true,
            [Enum.Material.Neon] = true,
        }
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            for _, m in ipairs(Enum.Material:GetEnumItems()) do
                pcall(function() terrain:SetMaterialColor(m, SNOW_COLOR) end)
            end
        end
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if snowFootFolder and inst:IsDescendantOf(snowFootFolder) then continue end
            if isCharPart(inst) then continue end
            if inst:IsA("BasePart") and not inst:IsA("Terrain") then
                if not skip[inst.Material] then
                    inst.Color = SNOW_COLOR
                    if inst.Material ~= Enum.Material.Glass then
                        inst.Material = Enum.Material.Snow
                    end
                end
            elseif inst:IsA("Texture") or inst:IsA("Decal") then
                pcall(function() inst.Transparency = 1 end)
            end
        end
    end

    local function placePrint(hrp, side)
        if not snowFootFolder then return end
        if #snowFootFolder:GetChildren() >= MAX_FOOTPRINTS then
            local oldest = snowFootFolder:GetChildren()[1]
            if oldest then oldest:Destroy() end
        end
        local model = Instance.new("Model")
        model.Name = "Footprint"
        model.Parent = snowFootFolder
        local floorPart = Instance.new("Part")
        floorPart.Anchored = true
        floorPart.CanCollide = false
        floorPart.Size = Vector3.new(0.9, 0.05, 1.4)
        floorPart.Color = Color3.fromRGB(220, 225, 235)
        floorPart.Material = Enum.Material.Snow
        floorPart.Transparency = 0.15
        local cf = hrp.CFrame * CFrame.new(side * 0.35, -2.9, 0)
        floorPart.CFrame = CFrame.new(cf.Position) * CFrame.Angles(0, math.atan2(-hrp.CFrame.LookVector.X, -hrp.CFrame.LookVector.Z), 0)
        floorPart.Parent = model
        task.delay(FOOT_LIFETIME, function()
            if model.Parent then
                local tw = game:GetService("TweenService"):Create(floorPart, TweenInfo.new(1), {Transparency = 1})
                tw.Completed:Connect(function() model:Destroy() end)
                tw:Play()
            end
        end)
    end

    local function startFootprints()
        if not snowFootFolder then
            snowFootFolder = Instance.new("Folder")
            snowFootFolder.Name = "tyonnSnowFootprints"
            snowFootFolder.Parent = Workspace
        end
        if snowFootConn then snowFootConn:Disconnect() end
        snowFootConn = RunService.Heartbeat:Connect(function()
            if not snowEnabled then return end
            for _, plr in ipairs(Players:GetPlayers()) do
                local char = plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health > 0 then
                    local s = snowState[plr]
                    if not s then
                        s = { pos = hrp.Position, side = 1 }
                        snowState[plr] = s
                    end
                    if hum.FloorMaterial ~= Enum.Material.Air then
                        local a = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
                        local b = Vector3.new(s.pos.X, 0, s.pos.Z)
                        if (a - b).Magnitude >= STRIDE then
                            placePrint(hrp, s.side)
                            s.pos = hrp.Position
                            s.side = -s.side
                        end
                    end
                end
            end
        end)
    end

    local function stopFootprints()
        if snowFootConn then snowFootConn:Disconnect(); snowFootConn = nil end
        if snowFootFolder then pcall(function() snowFootFolder:Destroy() end); snowFootFolder = nil end
        snowState = {}
    end

    SnowGB:AddToggle("SnowMode", {
        Text = "눈모드 ON",
        Default = false,
        Callback = function(v)
            snowEnabled = v
            if v then
                saveLighting()
                applySnowAtmosphere()
                startSnowParticles()
                startFootprints()
                task.spawn(whitenWorld)
                Library:Notify({Title="눈 모드", Description="ON（하눈·분위기·발자국）", Time=3})
            else
                stopSnowParticles()
                stopFootprints()
                restoreAtmosphere()
                Library:Notify({Title="눈 모드", Description="OFF", Time=2})
            end
        end,
    })
    SnowGB:AddButton({
        Text = "월드를 하얗게 만들기（재적용）",
        Func = function()
            task.spawn(whitenWorld)
            Library:Notify({Title="눈 모드", Description="백화 재적용했습니다", Time=2})
        end,
    })
    SnowGB:AddSlider("SnowRate", {
        Text = "하눈의 양",
        Default = 450, Min = 50, Max = 900, Rounding = 0,
        Callback = function(v)
            if snowPE then snowPE.Rate = v end
        end,
    })
end

-- ============================================================
-- 킥 탭（drift kick / 노블롭킥올 / 상하킥）
-- ============================================================
do
    -- ===== 공통 변수 =====
    local orbitRunning = false
    local selectedActionTargetName = ""
    local orbitRadius = 19
    local orbitSpeed = 8.5
    local orbitHeightOffset = 0
    local orbitAngle = 0
    local orbitCurrentLoopId = 0
    local orbitPlayerMap = {}
    local lagStrength = 5          -- 랙 강도（옆에서 변경 가능）
    local lineLagEnabled = false
    local lineLagThread = nil
    local selectedHeight = "Spawn"
    local protectFriends = true    -- 친구 확보（킥대상에서 제외）

    local GrabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")

    local function isFriend(player)
        if not player then return false end
        local ok, result = pcall(function()
            return LocalPlayer:IsFriendsWith(player.UserId)
        end)
        return ok and result == true
    end

    local function getOrbitPlayerNames()
        local names = {}
        orbitPlayerMap = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if protectFriends and isFriend(player) then
                    -- 친구는 목록에 표시하지 않음（또는 마크）
                else
                    local displayStr = player.DisplayName .. " (@" .. player.Name .. ")"
                    table.insert(names, displayStr)
                    orbitPlayerMap[displayStr] = player.Name
                end
            end
        end
        return names
    end

    local function getAllPlayers()
        local players = {}
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                if protectFriends and isFriend(plr) then
                    -- 친구 확보：킥대상에서 제외
                else
                    table.insert(players, plr)
                end
            end
        end
        return players
    end

    local function spamOwnership(hrp)
        if not GrabEvents then return end
        local setOwner = GrabEvents:FindFirstChild("SetNetworkOwner")
        if setOwner and hrp then
            pcall(function() setOwner:FireServer(hrp, hrp.CFrame) end)
        end
    end

    local function teleportToPlayer(myHrp, targetHrp)
        if not myHrp or not targetHrp then return end
        pcall(function()
            myHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 5, 5)
            myHrp.AssemblyLinearVelocity = Vector3.zero
        end)
    end

    local function destroyLineOnPlayer(hrp)
        if not GrabEvents then return end
        local createLine = GrabEvents:FindFirstChild("CreateGrabLine")
        local destroyLine = GrabEvents:FindFirstChild("DestroyGrabLine")
        if not createLine or not destroyLine then return end
        pcall(function()
            createLine:FireServer(hrp, CFrame.new(0, 1e9, 0))
            task.wait()
            destroyLine:FireServer(hrp)
        end)
    end

    local function startLineLag()
        if lineLagEnabled then return end
        lineLagEnabled = true
        lineLagThread = task.spawn(function()
            if not GrabEvents then return end
            local createLine = GrabEvents:FindFirstChild("CreateGrabLine")
            if not createLine then return end
            while lineLagEnabled do
                local spawnLocation = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChild("Spawn") or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
                if spawnLocation then
                    for i = 1, lagStrength do
                        local randomX = math.random(-1e9, 1e9)
                        local randomZ = math.random(-1e9, 1e9)
                        local directions = {
                            CFrame.new(randomX, 0, randomZ),
                            CFrame.new(-randomX, 0, -randomZ),
                            CFrame.new(randomX, 0, -randomZ),
                            CFrame.new(-randomX, 0, randomZ)
                        }
                        for _, pos in pairs(directions) do
                            pcall(function() createLine:FireServer(spawnLocation, pos) end)
                        end
                    end
                end
                task.wait(0.05)
            end
        end)
    end

    local function stopLineLag()
        lineLagEnabled = false
        if lineLagThread then
            pcall(function() task.cancel(lineLagThread) end)
            lineLagThread = nil
        end
    end

    -- ===== Orbit & Grab (drift kick) =====
    local OrbitGB = Tabs.Kick:AddLeftGroupbox("Orbit & Grab / drift kick")

    OrbitGB:AddDropdown("KickTarget", {
        Values = getOrbitPlayerNames(),
        Default = 1,
        Multi = false,
        Text = "타겟을 선택",
        Callback = function(Value)
            selectedActionTargetName = orbitPlayerMap[Value] or Value or ""
        end,
    })

    OrbitGB:AddButton({
        Text = "플레이어목록 업데이트",
        Func = function()
            Options.KickTarget:SetValues(getOrbitPlayerNames())
            Library:Notify({Title="킥", Description="플레이어목록 업데이트했습니다", Time=2})
        end,
    })

    -- 플레이어 목록 자동 갱신
    local function refreshKickTargetList()
        pcall(function()
            if Options.KickTarget and Options.KickTarget.SetValues then
                Options.KickTarget:SetValues(getOrbitPlayerNames())
            end
        end)
    end
    Players.PlayerAdded:Connect(function()
        task.defer(refreshKickTargetList)
    end)
    Players.PlayerRemoving:Connect(function()
        task.defer(refreshKickTargetList)
    end)
    task.spawn(function()
        while true do
            task.wait(5)
            refreshKickTargetList()
        end
    end)

    OrbitGB:AddSlider("OrbitRadius", {
        Text = "Orbit반지름",
        Default = 19, Min = 5, Max = 50, Rounding = 0,
        Callback = function(v) orbitRadius = v end,
    })
    OrbitGB:AddSlider("OrbitSpeed", {
        Text = "Orbit속도",
        Default = 8.5, Min = 1, Max = 20, Rounding = 1,
        Callback = function(v) orbitSpeed = v end,
    })
    OrbitGB:AddSlider("OrbitHeight", {
        Text = "고도오프세트",
        Default = 0, Min = -10, Max = 10, Rounding = 0,
        Callback = function(v) orbitHeightOffset = v end,
    })

    OrbitGB:AddToggle("DriftKick", {
        Text = "drift kick",
        Default = false,
        Callback = function(v)
            orbitRunning = v
            orbitCurrentLoopId = orbitCurrentLoopId + 1
            local myLoopId = orbitCurrentLoopId
            if not v then return end

            local target = Players:FindFirstChild(selectedActionTargetName)
            if not (target and target ~= LocalPlayer and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) then
                Library:Notify({Title="오류", Description="타겟이 유효하지 않습니다", Time=3})
                Toggles.DriftKick:SetValue(false)
                return
            end

            local blobman = nil
            local spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
            if spawned then blobman = spawned:FindFirstChild("CreatureBlobman") end

            if not blobman then
                local mt = ReplicatedStorage:FindFirstChild("MenuToys")
                local st = mt and mt:FindFirstChild("SpawnToyRemoteFunction")
                if st then
                    local myRoot = LocalPlayer.Character.HumanoidRootPart
                    local spawnCF = myRoot and (myRoot.CFrame + Vector3.new(0, 5, 0)) or CFrame.new(0, 50, 0)
                    st:InvokeServer("CreatureBlobman", spawnCF, Vector3.zero)
                    task.wait(0.8)
                    spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                    if spawned then blobman = spawned:FindFirstChild("CreatureBlobman") end
                end
            end

            if not blobman then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if obj.Name == "CreatureBlobman" and obj:FindFirstChild("VehicleSeat") then
                        blobman = obj
                        break
                    end
                end
            end

            if not blobman then
                Library:Notify({Title="오류", Description="Blobman의 취득·생성에실패했습니다", Time=3})
                Toggles.DriftKick:SetValue(false)
                return
            end

            local scriptObj = blobman:FindFirstChild("BlobmanSeatAndOwnerScript")
            local grabRemote = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
            local dropRemote = scriptObj and scriptObj:FindFirstChild("CreatureDrop")
            local lDet = blobman:FindFirstChild("LeftDetector")
            local rDet = blobman:FindFirstChild("RightDetector")
            local lWeld = lDet and (lDet:FindFirstChild("LeftWeld") or lDet:FindFirstChild("RigidConstraint"))
            local rWeld = rDet and (rDet:FindFirstChild("RightWeld") or rDet:FindFirstChild("RigidConstraint"))
            local seat = blobman:FindFirstChild("VehicleSeat")
            local hum = LocalPlayer.Character:FindFirstChild("Humanoid")

            if seat and hum then
                if seat.Occupant ~= hum then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
                    task.wait(0.2)
                    seat:Sit(hum)
                    task.wait(0.5)
                end
            end

            local GE = ReplicatedStorage:FindFirstChild("GrabEvents")
            if not (GE and grabRemote and dropRemote and ((lDet and lWeld) or (rDet and rWeld))) then
                Library:Notify({Title="오류", Description="필요한RemoteEvent이나Detector을 찾을 수 없습니다", Time=5})
                Toggles.DriftKick:SetValue(false)
                return
            end

            Library:Notify({Title="실행", Description="drift kick 을시작합니다", Time=3})

            task.spawn(function()
                local blobRoot = blobman:FindFirstChild("HumanoidRootPart") or blobman.PrimaryPart
                local Det = rDet or lDet
                local Weld = rWeld or lWeld

                local bringStart = tick()
                while tick() - bringStart < 0.35 do
                    if myLoopId ~= orbitCurrentLoopId or not orbitRunning or not blobman or not blobman.Parent then return end
                    if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                        local tRoot = target.Character.HumanoidRootPart
                        blobRoot.CFrame = tRoot.CFrame
                        blobRoot.AssemblyLinearVelocity = Vector3.zero
                        pcall(function()
                            if Det then grabRemote:FireServer(Det, tRoot, Weld) end
                            GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false)
                            GE.SetNetworkOwner:FireServer(tRoot, blobRoot.CFrame)
                        end)
                    end
                    RunService.Heartbeat:Wait()
                end

                if not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then return end
                local SavedPos = target.Character.HumanoidRootPart.CFrame
                local targetCenterCFrame = SavedPos + Vector3.new(0, 30, 0)
                local lastTime = tick()
                local lastDropTime = tick()
                local dropCount = 0

                while orbitRunning and blobman and blobman.Parent do
                    if myLoopId ~= orbitCurrentLoopId then break end
                    if not target or not target.Parent or not target.Character then break end

                    local tChar = target.Character
                    local tRoot = tChar:FindFirstChild("HumanoidRootPart")
                    local tHum = tChar:FindFirstChild("Humanoid")

                    if dropCount < 2 and (tick() - lastDropTime) > 0.8 then
                        dropCount = dropCount + 1
                        pcall(function()
                            local currentWeld = Det:FindFirstChild("RightWeld") or Det:FindFirstChild("LeftWeld") or Det:FindFirstChildWhichIsA("Weld") or Det:FindFirstChild("RigidConstraint")
                            if currentWeld then dropRemote:FireServer(currentWeld) end
                            GE.DestroyGrabLine:FireServer(tRoot)
                        end)
                        blobRoot.CFrame = SavedPos
                        blobRoot.AssemblyLinearVelocity = Vector3.zero
                        task.wait(0.1)
                        local reCaptureStart = tick()
                        while tick() - reCaptureStart < 0.35 do
                            if myLoopId ~= orbitCurrentLoopId or not orbitRunning or not blobman or not blobman.Parent then break end
                            if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                                local currentTRoot = target.Character.HumanoidRootPart
                                blobRoot.CFrame = currentTRoot.CFrame
                                blobRoot.AssemblyLinearVelocity = Vector3.zero
                                pcall(function()
                                    if Det then grabRemote:FireServer(Det, currentTRoot, Weld) end
                                    GE.CreateGrabLine:FireServer(currentTRoot, Vector3.zero, currentTRoot.Position, false)
                                    GE.SetNetworkOwner:FireServer(currentTRoot, blobRoot.CFrame)
                                end)
                            end
                            RunService.Heartbeat:Wait()
                        end
                        lastTime = tick()
                        lastDropTime = tick()
                    end

                    if tRoot and tHum and tHum.Health > 0 and blobRoot then
                        local currentTime = tick()
                        local dt = currentTime - lastTime
                        lastTime = currentTime
                        orbitAngle = orbitAngle + (orbitSpeed * dt)
                        local offsetX = math.cos(orbitAngle) * orbitRadius
                        local offsetZ = math.sin(orbitAngle) * orbitRadius
                        local blobPos = targetCenterCFrame.Position + Vector3.new(offsetX, orbitHeightOffset, offsetZ)
                        blobRoot.CFrame = CFrame.new(blobPos, targetCenterCFrame.Position)
                        blobRoot.AssemblyLinearVelocity = Vector3.zero
                        blobRoot.AssemblyAngularVelocity = Vector3.zero
                        tRoot.CFrame = targetCenterCFrame
                        tRoot.AssemblyLinearVelocity = Vector3.zero
                        tRoot.AssemblyAngularVelocity = Vector3.zero
                        pcall(function()
                            tHum.PlatformStand = true
                            tHum.Sit = true
                            GE.SetNetworkOwner:FireServer(tRoot, targetCenterCFrame)
                            local currentWeld = Det:FindFirstChild("RightWeld") or Det:FindFirstChild("LeftWeld") or Det:FindFirstChildWhichIsA("Weld") or Det:FindFirstChild("RigidConstraint")
                            if currentWeld then dropRemote:FireServer(currentWeld) end
                            GE.DestroyGrabLine:FireServer(tRoot)
                            if Det then grabRemote:FireServer(Det, tRoot, Weld) end
                            GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, targetCenterCFrame.Position, false)
                        end)
                    else
                        break
                    end
                    RunService.Heartbeat:Wait()
                end

                if blobRoot and SavedPos then
                    pcall(function()
                        local currentWeld = Det:FindFirstChild("RightWeld") or Det:FindFirstChild("LeftWeld") or Det:FindFirstChildWhichIsA("Weld") or Det:FindFirstChild("RigidConstraint")
                        if currentWeld then dropRemote:FireServer(currentWeld) end
                        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                            GE.DestroyGrabLine:FireServer(target.Character.HumanoidRootPart)
                        end
                    end)
                    blobRoot.CFrame = SavedPos
                    blobRoot.AssemblyLinearVelocity = Vector3.zero
                end
            end)
        end,
    })

    -- ===== 노블롭킥올 =====
    local NoBlobGB = Tabs.Kick:AddRightGroupbox("노블롭킥올")

    NoBlobGB:AddToggle("FriendProtect", {
        Text = "친구 확보（킥대상에서 제외）",
        Default = true,
        Callback = function(v)
            protectFriends = v
            -- 드롭다운도 업데이트
            pcall(function()
                Options.KickTarget:SetValues(getOrbitPlayerNames())
            end)
            Library:Notify({
                Title = "친구 확보",
                Description = v and "친구를킥대상에서 제외합니다" or "친구도 킥 대상에 포함합니다",
                Time = 2
            })
        end,
    })

    NoBlobGB:AddDropdown("KickHeightMode", {
        Values = {"Spawn (지상)", "Heaven (천국)"},
        Default = 1,
        Multi = false,
        Text = "파괴의높이모드",
        Callback = function(Value)
            selectedHeight = (Value == "Heaven (천국)") and "Heaven" or "Spawn"
        end,
    })

    -- 랙 강도（옆에서 변경 가능）
    NoBlobGB:AddSlider("LagStrength", {
        Text = "랙 강도",
        Default = 5, Min = 1, Max = 20, Rounding = 0,
        Callback = function(v) lagStrength = v end,
    })

    NoBlobGB:AddButton({
        Text = "🚀 킥올 실행",
        Func = function()
            task.spawn(function()
                local height = (selectedHeight == "Heaven") and 1e9 or 35
                startLineLag()
                task.wait(1)

                local players = getAllPlayers()
                if #players == 0 then
                    stopLineLag()
                    Library:Notify({Title="노블롭킥올", Description="대상 플레이어가 없습니다", Time=3})
                    return
                end

                local myChar = LocalPlayer.Character
                local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
                if not myHrp then stopLineLag(); return end

                local playerData = {}
                for _, plr in ipairs(players) do
                    local char = plr.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then table.insert(playerData, {player = plr, hrp = hrp}) end
                end

                for _, data in ipairs(playerData) do
                    teleportToPlayer(myHrp, data.hrp)
                    task.wait(0.2)
                    spamOwnership(data.hrp)
                    task.wait()
                end

                local radius = 40
                local angleStep = (math.pi * 2) / math.max(#playerData, 1)
                for idx, data in ipairs(playerData) do
                    local angle = (idx - 1) * angleStep
                    local x = math.cos(angle) * radius
                    local z = math.sin(angle) * radius
                    pcall(function()
                        data.hrp.CFrame = CFrame.new(x, height, z)
                        data.hrp.AssemblyLinearVelocity = Vector3.zero
                    end)
                    local bp = Instance.new("BodyPosition")
                    bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                    bp.P = 40000000
                    bp.Position = Vector3.new(x, height, z)
                    bp.Parent = data.hrp
                    task.delay(2, function() pcall(function() bp:Destroy() end) end)
                    task.wait()
                end

                for i = 1, 8 do
                    for _, data in ipairs(playerData) do destroyLineOnPlayer(data.hrp) end
                    task.wait(0.3)
                end

                Library:Notify({Title="노블롭킥올", Description="킥올 완료! 랙이 지속 중입니다.", Time=2})
            end)
        end,
    })

    NoBlobGB:AddButton({
        Text = "⏹ 랙정지",
        Func = function()
            stopLineLag()
            Library:Notify({Title="노블롭킥올", Description="랙 처리를 중지했습니다", Time=2})
        end,
    })

    -- ===== 상하킥（pastefy DfgeQgSK 그대로 이식） =====
    local UpDownGB = Tabs.Kick:AddLeftGroupbox("상하킥")

    local udOrbitRunning = false
    local udSelectedTargetName = ""
    local udPlayerMap = {}
    local udInitialCFrame = nil
    local udStandOffDistance = 20
    local udVerticalRange = 12
    local udTpInterval = 0.01
    local udVerticalDir = 1

    local function getUdPlayerNames()
        local names = {}
        udPlayerMap = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if protectFriends and isFriend(player) then
                    -- 친구 확보
                else
                    local displayStr = player.DisplayName .. " (@" .. player.Name .. ")"
                    table.insert(names, displayStr)
                    udPlayerMap[displayStr] = player.Name
                end
            end
        end
        if #names == 0 then
            table.insert(names, "플레이어이 없습니다")
            udPlayerMap["플레이어이 없습니다"] = ""
        end
        return names
    end

    UpDownGB:AddDropdown("UdOrbitTarget", {
        Values = getUdPlayerNames(),
        Default = 1,
        Multi = false,
        Text = "타겟을 선택",
        Callback = function(Value)
            udSelectedTargetName = udPlayerMap[Value] or ""
        end,
    })

    UpDownGB:AddButton({
        Text = "플레이어목록 업데이트",
        Func = function()
            Options.UdOrbitTarget:SetValues(getUdPlayerNames())
            Library:Notify({Title="상하킥", Description="플레이어목록 업데이트했습니다", Time=2})
        end,
    })

    -- 상하킥 플레이어 목록 자동 갱신
    local function refreshUdTargetList()
        pcall(function()
            if Options.UdOrbitTarget and Options.UdOrbitTarget.SetValues then
                Options.UdOrbitTarget:SetValues(getUdPlayerNames())
            end
        end)
    end
    Players.PlayerAdded:Connect(function()
        task.defer(refreshUdTargetList)
    end)
    Players.PlayerRemoving:Connect(function()
        task.defer(refreshUdTargetList)
    end)

    UpDownGB:AddToggle("UdOrbitToggle", {
        Text = "상하킥",
        Default = false,
        Callback = function(v)
            udOrbitRunning = v

            if not v then
                if udInitialCFrame and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    pcall(function()
                        LocalPlayer.Character.HumanoidRootPart.CFrame = udInitialCFrame
                    end)
                end
                Library:Notify({Title="상하킥", Description="정지: 원래 위치로 돌아왔습니다", Time=2})
                return
            end

            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                udInitialCFrame = LocalPlayer.Character.HumanoidRootPart.CFrame
            end

            local spawnLocation = Workspace:FindFirstChild("SpawnLocation")
            local SavedPos = spawnLocation and spawnLocation.CFrame or CFrame.new(0, 50, 0)
            local targetCenterCFrame = SavedPos + Vector3.new(0, 30, 0)

            Library:Notify({Title="상하킥", Description="실행: 상하킥의 루프를시작합니다", Time=2})

            task.spawn(function()
                while udOrbitRunning do
                    local target = Players:FindFirstChild(udSelectedTargetName)

                    if target and target ~= LocalPlayer and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                        and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then

                        local blobman = nil
                        local spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                        if spawned then blobman = spawned:FindFirstChild("CreatureBlobman") end

                        if not blobman then
                            local mt = ReplicatedStorage:FindFirstChild("MenuToys")
                            local st = mt and mt:FindFirstChild("SpawnToyRemoteFunction")
                            if st then
                                local myRoot = LocalPlayer.Character.HumanoidRootPart
                                local spawnCF = myRoot and (myRoot.CFrame + Vector3.new(0, 5, 0)) or CFrame.new(0, 50, 0)
                                st:InvokeServer("CreatureBlobman", spawnCF, Vector3.zero)
                                task.wait(0.1)
                                spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                                if spawned then blobman = spawned:FindFirstChild("CreatureBlobman") end
                            end
                        end

                        if not blobman then
                            for _, obj in ipairs(Workspace:GetChildren()) do
                                if obj.Name == "CreatureBlobman" and obj:FindFirstChild("VehicleSeat") then
                                    blobman = obj
                                    break
                                end
                            end
                        end

                        if blobman then
                            local seat = blobman:FindFirstChild("VehicleSeat")
                            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")

                            if seat and hum then
                                if seat.Occupant ~= hum then
                                    LocalPlayer.Character.HumanoidRootPart.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
                                    task.wait(0.1)
                                    seat:Sit(hum)
                                    task.wait(0.2)
                                end
                            end

                            local scriptObj = blobman:FindFirstChild("BlobmanSeatAndOwnerScript")
                            local grabRemote = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
                            local dropRemote = scriptObj and scriptObj:FindFirstChild("CreatureDrop")
                            local lDet = blobman:FindFirstChild("LeftDetector")
                            local rDet = blobman:FindFirstChild("RightDetector")
                            local lWeld = lDet and (lDet:FindFirstChild("LeftWeld") or lDet:FindFirstChild("RigidConstraint"))
                            local rWeld = rDet and (rDet:FindFirstChild("RightWeld") or rDet:FindFirstChild("RigidConstraint"))
                            local GE = ReplicatedStorage:FindFirstChild("GrabEvents")

                            if GE and grabRemote and dropRemote and ((lDet and lWeld) or (rDet and rWeld)) then
                                local blobRoot = blobman:FindFirstChild("HumanoidRootPart") or blobman.PrimaryPart
                                local Det = rDet or lDet
                                local Weld = rWeld or lWeld

                                local bringStart = tick()
                                while tick() - bringStart < 0.1 do
                                    if not udOrbitRunning or not blobman or not blobman.Parent then break end
                                    if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                                        local tRoot = target.Character.HumanoidRootPart
                                        blobRoot.CFrame = tRoot.CFrame
                                        blobRoot.AssemblyLinearVelocity = Vector3.zero
                                        pcall(function()
                                            if Det then grabRemote:FireServer(Det, tRoot, Weld) end
                                            GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false)
                                            GE.SetNetworkOwner:FireServer(tRoot, blobRoot.CFrame)
                                        end)
                                    end
                                    RunService.Heartbeat:Wait()
                                end

                                if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                                    local lastDropTime = tick()
                                    local dropCount = 0
                                    local lastTPTime = tick()

                                    while udOrbitRunning and blobman and blobman.Parent do
                                        if not target or not target.Parent or not target.Character then break end

                                        local tChar = target.Character
                                        local tRoot = tChar:FindFirstChild("HumanoidRootPart")
                                        local tHum = tChar:FindFirstChild("Humanoid")
                                        if not tRoot or not tHum or tHum.Health <= 0 then break end

                                        if dropCount < 2 and (tick() - lastDropTime) > 0.8 then
                                            dropCount = dropCount + 1
                                            pcall(function()
                                                local currentWeld = Det:FindFirstChild("RightWeld") or Det:FindFirstChild("LeftWeld") or Det:FindFirstChildWhichIsA("Weld") or Det:FindFirstChild("RigidConstraint")
                                                if currentWeld then dropRemote:FireServer(currentWeld) end
                                                GE.DestroyGrabLine:FireServer(tRoot)
                                            end)
                                            blobRoot.CFrame = SavedPos
                                            blobRoot.AssemblyLinearVelocity = Vector3.zero
                                            task.wait(0.1)
                                            local reCaptureStart = tick()
                                            while tick() - reCaptureStart < 0.35 do
                                                if not udOrbitRunning or not blobman or not blobman.Parent then break end
                                                if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                                                    local currentTRoot = target.Character.HumanoidRootPart
                                                    blobRoot.CFrame = currentTRoot.CFrame
                                                    blobRoot.AssemblyLinearVelocity = Vector3.zero
                                                    pcall(function()
                                                        if Det then grabRemote:FireServer(Det, currentTRoot, Weld) end
                                                        GE.CreateGrabLine:FireServer(currentTRoot, Vector3.zero, currentTRoot.Position, false)
                                                        GE.SetNetworkOwner:FireServer(currentTRoot, blobRoot.CFrame)
                                                    end)
                                                end
                                                RunService.Heartbeat:Wait()
                                            end
                                            lastDropTime = tick()
                                        end

                                        -- 세로(Y축)고속 텔레포트
                                        local now = tick()
                                        if now - lastTPTime >= udTpInterval then
                                            lastTPTime = now
                                            udVerticalDir = -udVerticalDir
                                        end

                                        local yOffset = udVerticalDir * udVerticalRange
                                        local blobPos = targetCenterCFrame.Position + Vector3.new(0, yOffset, udStandOffDistance)

                                        blobRoot.CFrame = CFrame.new(blobPos)
                                        blobRoot.AssemblyLinearVelocity = Vector3.zero
                                        blobRoot.AssemblyAngularVelocity = Vector3.zero

                                        tRoot.CFrame = targetCenterCFrame
                                        tRoot.AssemblyLinearVelocity = Vector3.zero
                                        tRoot.AssemblyAngularVelocity = Vector3.zero

                                        pcall(function()
                                            tHum.PlatformStand = true
                                            tHum.Sit = true
                                            GE.SetNetworkOwner:FireServer(tRoot, targetCenterCFrame)
                                            local currentWeld = Det:FindFirstChild("RightWeld") or Det:FindFirstChild("LeftWeld") or Det:FindFirstChildWhichIsA("Weld") or Det:FindFirstChild("RigidConstraint")
                                            if currentWeld then dropRemote:FireServer(currentWeld) end
                                            GE.DestroyGrabLine:FireServer(tRoot)
                                            if Det then grabRemote:FireServer(Det, tRoot, Weld) end
                                            GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, targetCenterCFrame.Position, false)
                                        end)

                                        RunService.Heartbeat:Wait()
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end,
    })

    -- ===== Resonance풍 Kick（Target / Blobman） =====
    local ResKickGB = Tabs.Kick:AddLeftGroupbox("Resonance Kick")
    local resKickTargets = {}
    local resKickMap = {}
    local resBlobMethod = "Kick"
    local resKickServerMethod = "Circle + Lag"
    local resLoopKick = false
    local resLoopKickThread = nil
    local resKickHeight = 15
    local resBlobX, resBlobY, resBlobZ = 0, 25, 0
    local resNetworkOwnerInKick = true
    local resRagdollInKick = true

    local function getResKickNames()
        local names = {}
        resKickMap = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                if protectFriends and isFriend(plr) then
                else
                    local d = plr.DisplayName .. " (@" .. plr.Name .. ")"
                    table.insert(names, d)
                    resKickMap[d] = plr.Name
                end
            end
        end
        if #names == 0 then table.insert(names, "플레이어이 없습니다") end
        return names
    end

    local function getBlobman()
        local spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
        local blobman = spawned and spawned:FindFirstChild("CreatureBlobman")
        if blobman then return blobman end
        local mt = ReplicatedStorage:FindFirstChild("MenuToys")
        local st = mt and mt:FindFirstChild("SpawnToyRemoteFunction")
        if st and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local myRoot = LocalPlayer.Character.HumanoidRootPart
            pcall(function()
                st:InvokeServer("CreatureBlobman", myRoot.CFrame + Vector3.new(0, 5, 0), Vector3.zero)
            end)
            task.wait(0.5)
            spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
            blobman = spawned and spawned:FindFirstChild("CreatureBlobman")
        end
        if not blobman then
            for _, obj in ipairs(Workspace:GetChildren()) do
                if obj.Name == "CreatureBlobman" and obj:FindFirstChild("VehicleSeat") then
                    return obj
                end
            end
        end
        return blobman
    end

    local function sitBlobman(blobman)
        local seat = blobman and blobman:FindFirstChild("VehicleSeat")
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not (seat and hum and root) then return false end
        if seat.Occupant ~= hum then
            root.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
            task.wait(0.15)
            seat:Sit(hum)
            task.wait(0.25)
        end
        return seat.Occupant == hum
    end

    local function doBlobKick(targetName)
        local target = Players:FindFirstChild(targetName)
        if not target or not target.Character then return end
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        local tHum = target.Character:FindFirstChild("Humanoid")
        if not tRoot or not tHum or tHum.Health <= 0 then return end

        local blobman = getBlobman()
        if not blobman then
            Library:Notify({Title="Res Kick", Description="Blobman취득실패", Time=2})
            return
        end
        sitBlobman(blobman)

        local blobRoot = blobman:FindFirstChild("HumanoidRootPart") or blobman.PrimaryPart
        local scriptObj = blobman:FindFirstChild("BlobmanSeatAndOwnerScript")
        local grabRemote = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
        local dropRemote = scriptObj and scriptObj:FindFirstChild("CreatureDrop")
        local lDet = blobman:FindFirstChild("LeftDetector")
        local rDet = blobman:FindFirstChild("RightDetector")
        local Det = rDet or lDet
        local Weld = Det and (Det:FindFirstChild("RightWeld") or Det:FindFirstChild("LeftWeld") or Det:FindFirstChild("RigidConstraint"))
        local GE = ReplicatedStorage:FindFirstChild("GrabEvents")
        if not (blobRoot and GE and grabRemote and Det) then return end

        -- bring
        for _ = 1, 8 do
            if not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") then break end
            tRoot = target.Character.HumanoidRootPart
            blobRoot.CFrame = tRoot.CFrame
            blobRoot.AssemblyLinearVelocity = Vector3.zero
            pcall(function()
                grabRemote:FireServer(Det, tRoot, Weld)
                GE.CreateGrabLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false)
                if resNetworkOwnerInKick then
                    GE.SetNetworkOwner:FireServer(tRoot, blobRoot.CFrame)
                end
            end)
            RunService.Heartbeat:Wait()
        end

        if resRagdollInKick then
            local rag = ReplicatedStorage:FindFirstChild("CharacterEvents")
            rag = rag and rag:FindFirstChild("RagdollRemote")
            if rag then pcall(function() rag:FireServer(tRoot, 1) end) end
        end

        if resBlobMethod == "Void" then
            pcall(function()
                tRoot.CFrame = CFrame.new(tRoot.Position.X, -200, tRoot.Position.Z)
                tRoot.AssemblyLinearVelocity = Vector3.zero
            end)
        elseif resBlobMethod == "Lock" then
            local bp = Instance.new("BodyPosition")
            bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bp.P = 4e7
            bp.Position = tRoot.Position
            bp.Parent = tRoot
            task.delay(3, function() pcall(function() bp:Destroy() end) end)
        else
            -- Kick
            local offset = Vector3.new(resBlobX, resKickHeight + resBlobY * 0.1, resBlobZ)
            local kickPos = tRoot.Position + offset
            pcall(function()
                tRoot.CFrame = CFrame.new(kickPos)
                tRoot.AssemblyLinearVelocity = Vector3.new(0, 80, 0)
            end)
            local bp = Instance.new("BodyPosition")
            bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bp.P = 4e7
            bp.Position = kickPos
            bp.Parent = tRoot
            task.delay(2, function() pcall(function() bp:Destroy() end) end)
            if Det and dropRemote then
                pcall(function()
                    local w = Det:FindFirstChild("RightWeld") or Det:FindFirstChild("LeftWeld") or Det:FindFirstChildWhichIsA("Weld")
                    if w then dropRemote:FireServer(w) end
                    GE.DestroyGrabLine:FireServer(tRoot)
                end)
            end
        end
    end

    ResKickGB:AddDropdown("ResKickTarget", {
        Values = getResKickNames(),
        Default = 1,
        Multi = true,
        AllowNull = true,
        Text = "타겟",
        Callback = function(val)
            resKickTargets = {}
            if typeof(val) == "table" then
                for k, v in pairs(val) do
                    local name = type(k) == "string" and v and resKickMap[k] or (type(v) == "string" and resKickMap[v])
                    if not name and type(v) == "boolean" and v then name = resKickMap[k] end
                    if name and name ~= "" then table.insert(resKickTargets, name) end
                end
            end
        end,
    })
    ResKickGB:AddButton({
        Text = "목록 업데이트",
        Func = function()
            Options.ResKickTarget:SetValues(getResKickNames())
        end,
    })

    -- ResKick 플레이어 목록 자동 갱신
    local function refreshResKickList()
        pcall(function()
            if Options.ResKickTarget and Options.ResKickTarget.SetValues then
                Options.ResKickTarget:SetValues(getResKickNames())
            end
        end)
    end
    Players.PlayerAdded:Connect(function()
        task.defer(refreshResKickList)
    end)
    Players.PlayerRemoving:Connect(function()
        task.defer(refreshResKickList)
    end)
    ResKickGB:AddDropdown("ResBlobMethod", {
        Values = {"Kick", "Void", "Lock"},
        Default = 1,
        Multi = false,
        Text = "Blob Method",
        Callback = function(v) resBlobMethod = v end,
    })
    ResKickGB:AddDropdown("ResKickServerMethod", {
        Values = {"Circle + Lag", "Void"},
        Default = 1,
        Multi = false,
        Text = "Kick Server Method",
        Callback = function(v) resKickServerMethod = v end,
    })
    ResKickGB:AddSlider("ResKickHeight", {
        Text = "Kick Height",
        Default = 15, Min = 0, Max = 40, Rounding = 0,
        Callback = function(v) resKickHeight = v end,
    })
    ResKickGB:AddSlider("ResBlobX", {
        Text = "X Offset", Default = 0, Min = -5, Max = 5, Rounding = 1,
        Callback = function(v) resBlobX = v end,
    })
    ResKickGB:AddSlider("ResBlobY", {
        Text = "Y Offset", Default = 25, Min = 10, Max = 40, Rounding = 1,
        Callback = function(v) resBlobY = v end,
    })
    ResKickGB:AddSlider("ResBlobZ", {
        Text = "Z Offset", Default = 0, Min = -5, Max = 5, Rounding = 1,
        Callback = function(v) resBlobZ = v end,
    })
    ResKickGB:AddToggle("ResNetOwnerKick", {
        Text = "Network Owner In Kick",
        Default = true,
        Callback = function(v) resNetworkOwnerInKick = v end,
    })
    ResKickGB:AddToggle("ResRagdollKick", {
        Text = "Loop Ragdoll",
        Default = true,
        Callback = function(v) resRagdollInKick = v end,
    })
    ResKickGB:AddButton({
        Text = "👊 Blobman Kick",
        Func = function()
            task.spawn(function()
                local list = resKickTargets
                if #list == 0 then
                    local d = Options.ResKickTarget and Options.ResKickTarget.Value
                    if typeof(d) == "string" and resKickMap[d] then list = {resKickMap[d]} end
                end
                if #list == 0 then
                    Library:Notify({Title="Res Kick", Description="타겟을 선택", Time=2})
                    return
                end
                for _, name in ipairs(list) do
                    doBlobKick(name)
                    task.wait(0.3)
                end
                Library:Notify({Title="Res Kick", Description="Blobman Kick 완료", Time=2})
            end)
        end,
    })
    ResKickGB:AddToggle("ResLoopKick", {
        Text = "Loop Kick",
        Default = false,
        Callback = function(v)
            resLoopKick = v
            if resLoopKickThread then
                pcall(function() task.cancel(resLoopKickThread) end)
                resLoopKickThread = nil
            end
            if not v then return end
            resLoopKickThread = task.spawn(function()
                while resLoopKick do
                    local list = resKickTargets
                    if #list == 0 then
                        local d = Options.ResKickTarget and Options.ResKickTarget.Value
                        if typeof(d) == "string" and resKickMap[d] then list = {resKickMap[d]} end
                    end
                    for _, name in ipairs(list) do
                        if not resLoopKick then break end
                        doBlobKick(name)
                        task.wait(0.5)
                    end
                    task.wait(0.8)
                end
            end)
        end,
    })
    ResKickGB:AddButton({
        Text = "🚀 Kick Server / All",
        Func = function()
            task.spawn(function()
                if resKickServerMethod == "Void" then
                    local players = getAllPlayers()
                    for _, plr in ipairs(players) do
                        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            spamOwnership(hrp)
                            pcall(function()
                                hrp.CFrame = CFrame.new(hrp.Position.X, -200, hrp.Position.Z)
                            end)
                        end
                    end
                    Library:Notify({Title="Res Kick", Description="Void All 완료", Time=2})
                else
                    -- Circle + Lag（기존노블롭에 가까움）
                    startLineLag()
                    task.wait(0.5)
                    local players = getAllPlayers()
                    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not myHrp then stopLineLag(); return end
                    local pd = {}
                    for _, plr in ipairs(players) do
                        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then table.insert(pd, hrp) end
                    end
                    local rad, step = 40, (math.pi * 2) / math.max(#pd, 1)
                    for i, hrp in ipairs(pd) do
                        local a = (i - 1) * step
                        local pos = Vector3.new(math.cos(a) * rad, resKickHeight + 20, math.sin(a) * rad)
                        teleportToPlayer(myHrp, hrp)
                        task.wait(0.1)
                        spamOwnership(hrp)
                        pcall(function()
                            hrp.CFrame = CFrame.new(pos)
                            hrp.AssemblyLinearVelocity = Vector3.zero
                        end)
                        local bp = Instance.new("BodyPosition")
                        bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                        bp.P = 4e7
                        bp.Position = pos
                        bp.Parent = hrp
                        task.delay(2, function() pcall(function() bp:Destroy() end) end)
                        destroyLineOnPlayer(hrp)
                        task.wait()
                    end
                    Library:Notify({Title="Res Kick", Description="Circle + Lag 완료", Time=2})
                end
            end)
        end,
    })

    -- ===== 그랩킥（Grabkick 이식） =====
    local GrabKickGB = Tabs.Kick:AddRightGroupbox("그랩킥")
    local gkEnabled = false
    local gkTargetName = ""
    local gkTargetMap = {}
    local gkPullDist = 25
    local gkBringConn = nil
    local gkRenderConn = nil
    local gkPalletBusy = false
    local gkPallet = nil
    local gkLagRunning = false

    local function getGkNames()
        local names = {}
        gkTargetMap = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local d = plr.DisplayName .. " (@" .. plr.Name .. ")"
                table.insert(names, d)
                gkTargetMap[d] = plr.Name
            end
        end
        if #names == 0 then table.insert(names, "플레이어이 없습니다") end
        return names
    end

    local function gkStartLagSpam()
        -- 랙 스팸 비활성화 (그랩 킥만 사용)
        return
    end

    local function gkStopLagSpam()
        gkLagRunning = false
    end

    local function gkSpawnPallet()
        if gkPalletBusy then return nil end
        gkPalletBusy = true
        local mt = ReplicatedStorage:FindFirstChild("MenuToys")
        local spawnToy = mt and mt:FindFirstChild("SpawnToyRemoteFunction")
        local GE = ReplicatedStorage:FindFirstChild("GrabEvents")
        local setOwner = GE and GE:FindFirstChild("SetNetworkOwner")
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (spawnToy and root) then gkPalletBusy = false; return nil end

        pcall(function()
            if LocalPlayer:FindFirstChild("InPlot") and LocalPlayer:FindFirstChild("InOwnedPlot") then
                local w = 0
                while LocalPlayer.InPlot.Value and not LocalPlayer.InOwnedPlot.Value and w < 50 do
                    task.wait(0.1); w = w + 1
                end
            end
            if LocalPlayer:FindFirstChild("CanSpawnToy") then
                local w = 0
                while not LocalPlayer.CanSpawnToy.Value and w < 50 do
                    task.wait(0.1); w = w + 1
                end
            end
        end)

        local folder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys") or Workspace
        local found = nil
        local conn = folder.ChildAdded:Connect(function(c)
            if c.Name == "PalletLightBrown" then found = c end
        end)
        local cf = root.CFrame * CFrame.new(0, 14, 20)
        pcall(function() spawnToy:InvokeServer("PalletLightBrown", cf, Vector3.zero) end)
        local t0 = tick()
        repeat task.wait(0.05) until found or (tick() - t0) > 5
        conn:Disconnect()
        if not found then gkPalletBusy = false; return nil end

        local soundPart = found:FindFirstChild("SoundPart") or found:WaitForChild("SoundPart", 3)
        if not soundPart then pcall(function() found:Destroy() end); gkPalletBusy = false; return nil end
        for _ = 1, 10 do
            if not gkEnabled then pcall(function() found:Destroy() end); gkPalletBusy = false; return nil end
            if setOwner then pcall(function() setOwner:FireServer(soundPart, soundPart.CFrame) end) end
            task.wait()
            if soundPart:FindFirstChild("PartOwner") then break end
        end
        if not soundPart:FindFirstChild("PartOwner") then
            pcall(function() found:Destroy() end); gkPalletBusy = false; return nil
        end
        for _, p in pairs(found:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
                p.Transparency = 0.8
            end
        end
        found.Name = "RagdollPalete"
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.new(0, 900, 0)
        bv.Parent = soundPart
        gkPalletBusy = false
        return found
    end

    GrabKickGB:AddDropdown("GkTarget", {
        Values = getGkNames(),
        Default = 1,
        Multi = false,
        Text = "Target Player",
        Callback = function(v)
            gkTargetName = gkTargetMap[v] or ""
        end,
    })
    GrabKickGB:AddButton({
        Text = "목록 업데이트",
        Func = function()
            Options.GkTarget:SetValues(getGkNames())
        end,
    })

    -- GrabKick 플레이어 목록 자동 갱신
    local function refreshGkList()
        pcall(function()
            if Options.GkTarget and Options.GkTarget.SetValues then
                Options.GkTarget:SetValues(getGkNames())
            end
        end)
    end
    Players.PlayerAdded:Connect(function()
        task.defer(refreshGkList)
    end)
    Players.PlayerRemoving:Connect(function()
        task.defer(refreshGkList)
    end)
    GrabKickGB:AddToggle("GrabKickToggle", {
        Text = "Grab kick (강락)",
        Default = false,
        Callback = function(v)
            gkEnabled = v
            if gkBringConn then gkBringConn:Disconnect(); gkBringConn = nil end
            if gkRenderConn then gkRenderConn:Disconnect(); gkRenderConn = nil end

            local function clearLockOn(hrp)
                if not hrp then return end
                for _, n in ipairs({"ControlBP", "ControlBG", "ControlBV"}) do
                    local o = hrp:FindFirstChild(n)
                    if o then pcall(function() o:Destroy() end) end
                end
            end

            if not v then
                gkStopLagSpam()
                local target = Players:FindFirstChild(gkTargetName)
                if target and target.Character then
                    local hrp = target.Character:FindFirstChild("HumanoidRootPart")
                    local hum = target.Character:FindFirstChildOfClass("Humanoid")
                    clearLockOn(hrp)
                    if hum then
                        pcall(function()
                            hum.PlatformStand = false
                            hum.AutoRotate = true
                        end)
                    end
                end
                Library:Notify({Title="그랩킥", Description="OFF", Time=2})
                return
            end

            Library:Notify({Title="그랩킥", Description="ON (강락 · 랙 없음)", Time=2})

            local GE = ReplicatedStorage:FindFirstChild("GrabEvents")
            local setOwner = GE and GE:FindFirstChild("SetNetworkOwner")
            local destroyLine = GE and GE:FindFirstChild("DestroyGrabLine")
            local createLine = GE and GE:FindFirstChild("CreateGrabLine")

            -- 강락: Heartbeat + RenderStepped 이중 고정
            local function hardLock(tRoot, tHum, myRoot)
                if not (tRoot and myRoot) then return end

                -- 네트워크 소유권 연속 클레임
                if setOwner then
                    pcall(function() setOwner:FireServer(tRoot, tRoot.CFrame) end)
                end
                if destroyLine then
                    pcall(function() destroyLine:FireServer(tRoot) end)
                end
                if createLine then
                    -- 라인은 짧게만 (랙 스팸 아님, ownership 보조)
                    pcall(function()
                        createLine:FireServer(tRoot, Vector3.zero, tRoot.Position, false)
                    end)
                end

                -- 속도 완전 제거
                tRoot.AssemblyLinearVelocity = Vector3.zero
                tRoot.AssemblyAngularVelocity = Vector3.zero

                -- 휴머노이드 고정 (걸어 도망 불가)
                if tHum then
                    pcall(function()
                        tHum.PlatformStand = true
                        tHum.AutoRotate = false
                        tHum.WalkSpeed = 0
                        tHum.JumpPower = 0
                        tHum.JumpHeight = 0
                    end)
                end

                local holdPos = myRoot.Position + myRoot.CFrame.LookVector * 4 + Vector3.new(0, 6, 0)
                local holdCF = CFrame.new(holdPos) * (myRoot.CFrame - myRoot.CFrame.Position)

                -- BodyPosition 초강력
                local bp = tRoot:FindFirstChild("ControlBP")
                if not bp then
                    bp = Instance.new("BodyPosition")
                    bp.Name = "ControlBP"
                    bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                    bp.P = 2e6
                    bp.D = 2e5
                    bp.Parent = tRoot
                end
                bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                bp.P = 2e6
                bp.D = 2e5
                bp.Position = holdPos

                -- BodyGyro 회전 고정
                local bg = tRoot:FindFirstChild("ControlBG")
                if not bg then
                    bg = Instance.new("BodyGyro")
                    bg.Name = "ControlBG"
                    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
                    bg.P = 2e6
                    bg.D = 2e5
                    bg.Parent = tRoot
                end
                bg.CFrame = holdCF

                -- BodyVelocity 0 유지
                local bv = tRoot:FindFirstChild("ControlBV")
                if not bv then
                    bv = Instance.new("BodyVelocity")
                    bv.Name = "ControlBV"
                    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                    bv.P = 1e5
                    bv.Velocity = Vector3.zero
                    bv.Parent = tRoot
                end
                bv.Velocity = Vector3.zero

                -- CFrame 직접 고정 (ownership 있을 때 가장 확실)
                pcall(function()
                    tRoot.CFrame = holdCF
                end)

                -- 캐릭터 다른 파트도 속도 제거
                for _, p in ipairs(tRoot.Parent:GetChildren()) do
                    if p:IsA("BasePart") then
                        p.AssemblyLinearVelocity = Vector3.zero
                        p.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end

            -- 멀리 있으면 순간이동해서 ownership 잡기
            task.spawn(function()
                while gkEnabled do
                    local target = Players:FindFirstChild(gkTargetName)
                    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if target and myRoot and target.Character then
                        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
                        if tRoot and (myRoot.Position - tRoot.Position).Magnitude > gkPullDist then
                            local old = myRoot.CFrame
                            myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 2)
                            for _ = 1, 20 do
                                if setOwner then pcall(function() setOwner:FireServer(tRoot, tRoot.CFrame) end) end
                                task.wait()
                            end
                            myRoot.CFrame = old
                        end
                    end
                    task.wait(0.15)
                end
            end)

            -- 매 프레임 강락
            gkRenderConn = RunService.Heartbeat:Connect(function()
                if not gkEnabled or gkTargetName == "" then return end
                local target = Players:FindFirstChild(gkTargetName)
                if not target or not target.Character then return end
                local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
                local tHum = target.Character:FindFirstChildOfClass("Humanoid")
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not tRoot or not myRoot then return end

                hardLock(tRoot, tHum, myRoot)

                -- 팔레트 랙돌 보조 (있으면)
                if gkPallet and gkPallet.Parent then
                    local sp = gkPallet:FindFirstChild("SoundPart")
                    if not sp or not sp:FindFirstChild("PartOwner") then
                        pcall(function() gkPallet:Destroy() end)
                        gkPallet = nil
                    end
                else
                    gkPallet = nil
                end
                if not gkPalletBusy and not gkPallet then
                    local folder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                    gkPallet = folder and folder:FindFirstChild("RagdollPalete") or gkSpawnPallet()
                end
                if gkPallet and gkPallet:FindFirstChild("SoundPart") and tHum then
                    local rag = tHum:FindFirstChild("Ragdolled")
                    if rag and not rag.Value then
                        gkPallet.SoundPart.Position = tRoot.Position
                    end
                end
            end)
        end,
    })

    -- ===== 랙킥 / Destroy Server =====
    local LagKickGB = Tabs.Kick:AddLeftGroupbox("랙킥 / Destroy")
    local lagHeightMode = "Spawn"
    local lagKickLineEnabled = false
    local lagKickLineThread = nil

    local function lagKickStartLine()
        if lagKickLineEnabled then return end
        lagKickLineEnabled = true
        local GE = ReplicatedStorage:FindFirstChild("GrabEvents")
        local createLine = GE and GE:FindFirstChild("CreateGrabLine")
        if not createLine then return end
        lagKickLineThread = task.spawn(function()
            while lagKickLineEnabled do
                local spawnLocation = Workspace:FindFirstChild("SpawnLocation")
                    or Workspace:FindFirstChild("Spawn")
                    or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
                if spawnLocation then
                    for _ = 1, 20 do
                        pcall(function()
                            createLine:FireServer(spawnLocation, CFrame.new(
                                math.random(-1e9, 1e9), 0, math.random(-1e9, 1e9)
                            ))
                        end)
                    end
                end
                task.wait(0.01)
            end
        end)
    end

    local function lagKickStopLine()
        lagKickLineEnabled = false
    end

    LagKickGB:AddDropdown("LagHeightMode", {
        Values = {"Spawn (지상)", "Heaven (천국)"},
        Default = 1,
        Multi = false,
        Text = "파괴의높이모드",
        Callback = function(v)
            lagHeightMode = (v == "Heaven (천국)") and "Heaven" or "Spawn"
        end,
    })
    LagKickGB:AddButton({
        Text = "Destroy Server",
        Func = function()
            task.spawn(function()
                local height = (lagHeightMode == "Heaven") and 1e9 or 35
                lagKickStartLine()
                task.wait(1)
                local players = getAllPlayers()
                if #players == 0 then
                    lagKickStopLine()
                    Library:Notify({Title="Destroy", Description="대상 플레이어가 없습니다", Time=3})
                    return
                end
                local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myHrp then lagKickStopLine(); return end

                local playerData = {}
                for _, plr in ipairs(players) do
                    local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then table.insert(playerData, {player = plr, hrp = hrp}) end
                end

                for _, data in ipairs(playerData) do
                    teleportToPlayer(myHrp, data.hrp)
                    task.wait(0.2)
                    spamOwnership(data.hrp)
                    task.wait()
                end

                local radius = 40
                local angleStep = (math.pi * 2) / math.max(#playerData, 1)
                for idx, data in ipairs(playerData) do
                    local angle = (idx - 1) * angleStep
                    local x = math.cos(angle) * radius
                    local z = math.sin(angle) * radius
                    pcall(function()
                        data.hrp.CFrame = CFrame.new(x, height, z)
                        data.hrp.AssemblyLinearVelocity = Vector3.zero
                    end)
                    local bp = Instance.new("BodyPosition")
                    bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                    bp.P = 120000000
                    bp.Position = Vector3.new(x, height, z)
                    bp.Parent = data.hrp
                    task.delay(2, function() pcall(function() bp:Destroy() end) end)
                    task.wait()
                end

                for _ = 1, 8 do
                    for _, data in ipairs(playerData) do
                        destroyLineOnPlayer(data.hrp)
                    end
                    task.wait(0.3)
                end
                Library:Notify({Title="Destroy", Description="완료！랙이 지속 중입니다。", Time=2})
            end)
        end,
    })
    LagKickGB:AddButton({
        Text = "Stop Lag（랙 멈추기）",
        Func = function()
            lagKickStopLine()
            gkStopLagSpam()
            Library:Notify({Title="Lag", Description="랙 처리를 중지했습니다", Time=2})
        end,
    })
end

-- ============================================================
-- 안티 탭（Anti Toy / Anti Kill / Anti Grab / Defense）
-- ============================================================
do
    -- ===== Anti Toy =====
    local AntiToyConfig = {
        ["ToolPickaxe"] = {
            Display = "곡괭이",
            AttachTo = "Torso",
            Offset = CFrame.new(-0.02, 0.97, 0.67) * CFrame.Angles(math.rad(-88.5), math.rad(-0.4), math.rad(-0.4)),
            Rename = nil,
        },
        ["ToolPencil"] = {
            Display = "연필",
            AttachTo = "Torso",
            Offset = CFrame.new(0, -1, 0) * CFrame.Angles(0, math.pi, 0),
            Rename = nil,
        },
        ["NinjaShuriken"] = {
            Display = "표창",
            AttachTo = "FirePlayerPart",
            Offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(90), math.rad(90)),
            Rename = "AntiKick",
        },
    }
    local DisplayToName = {}
    local DropdownValues = {}
    for name, cfg in pairs(AntiToyConfig) do
        DisplayToName[cfg.Display] = name
        table.insert(DropdownValues, cfg.Display)
    end
    table.sort(DropdownValues)

    local SelectedToy = "ToolPickaxe"
    local IsActive = false
    local LoopTask = nil

    local MenuToys = ReplicatedStorage:FindFirstChild("MenuToys")
    local SpawnRemote = MenuToys and MenuToys:FindFirstChild("SpawnToyRemoteFunction")
    local DestroyToy = MenuToys and MenuToys:FindFirstChild("DestroyToy")
    local GrabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
    local SetNetworkOwner = GrabEvents and GrabEvents:FindFirstChild("SetNetworkOwner")
    local PlayerEvents = ReplicatedStorage:FindFirstChild("PlayerEvents")
    local StickyPartEvent = PlayerEvents and PlayerEvents:FindFirstChild("StickyPartEvent")

    local function GetHRP()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function GetToysFolder()
        return Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
    end
    local function ClearToys()
        task.spawn(function()
            for _ = 1, 5 do
                local inv = GetToysFolder()
                if inv then
                    for _, v in pairs(inv:GetChildren()) do
                        local n = v.Name
                        if AntiToyConfig[n] or n == "AntiKick" or n == "Noclipped" then
                            pcall(function() if DestroyToy then DestroyToy:FireServer(v) end end)
                        end
                    end
                end
                task.wait(0.05)
            end
        end)
    end
    local function GetAttachPart(char)
        local cfg = AntiToyConfig[SelectedToy]
        if not cfg then return nil end
        if cfg.AttachTo == "FirePlayerPart" then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return nil end
            return hrp:FindFirstChild("FirePlayerPart") or hrp:WaitForChild("FirePlayerPart", 3)
        end
        return char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
    end
    local function SpawnToy()
        local toyName = SelectedToy
        local cfg = AntiToyConfig[toyName]
        if not toyName or not cfg or not SpawnRemote then return nil end
        local hrp = GetHRP()
        if not hrp then return nil end
        local canSpawn = LocalPlayer:FindFirstChild("CanSpawnToy")
        local w = 0
        while canSpawn and not canSpawn.Value and w < 30 do task.wait(0.1); w = w + 1 end
        local inv = GetToysFolder()
        if not inv then return nil end
        local spawned = nil
        local conn
        conn = inv.ChildAdded:Connect(function(c)
            if c.Name == toyName then spawned = c end
        end)
        task.spawn(function()
            pcall(function() SpawnRemote:InvokeServer(toyName, hrp.CFrame * CFrame.new(0, 2, 3), Vector3.zero) end)
        end)
        local t0 = tick()
        repeat task.wait(0.05) until spawned or (tick() - t0) > 1.5
        if conn then pcall(function() conn:Disconnect() end) end
        if not spawned and inv then spawned = inv:FindFirstChild(toyName) end
        if not spawned then
            Library:Notify({Title = "Anti Toy", Description = "스폰실패", Time = 3})
        end
        return spawned
    end
    local function StickToy(toy)
        if not toy or not toy:FindFirstChild("StickyPart") then return false end
        local cfg = AntiToyConfig[SelectedToy]
        if not cfg then return false end
        local char = LocalPlayer.Character
        if not char then return false end
        local attachPart = GetAttachPart(char)
        if not attachPart then return false end
        local sticky = toy:FindFirstChild("StickyPart")
        local soundPart = toy:FindFirstChild("SoundPart")
        if soundPart and SetNetworkOwner then
            if not soundPart:FindFirstChild("PartOwner") or soundPart.PartOwner.Value ~= LocalPlayer.Name then
                pcall(function() SetNetworkOwner:FireServer(soundPart, soundPart.CFrame) end)
            end
        end
        if StickyPartEvent then
            pcall(function() StickyPartEvent:FireServer(sticky, attachPart, cfg.Offset) end)
        end
        for _, obj in pairs(toy:GetChildren()) do
            if obj:IsA("BasePart") then
                obj.CanTouch = false
                obj.CanCollide = false
                obj.CanQuery = false
            end
        end
        if cfg.Rename then toy.Name = cfg.Rename end
        return true
    end
    local function IsWelded(toy)
        if not toy then return false end
        local sticky = toy:FindFirstChild("StickyPart")
        if not sticky then return false end
        local weld = sticky:FindFirstChild("StickyWeld")
        return weld and weld.Part1 ~= nil
    end
    local function FindCurrent()
        local inv = GetToysFolder()
        if not inv then return nil end
        local cfg = AntiToyConfig[SelectedToy]
        local toy = inv:FindFirstChild(SelectedToy)
        if not toy and cfg and cfg.Rename then toy = inv:FindFirstChild(cfg.Rename) end
        if not toy then toy = inv:FindFirstChild("AntiKick") end
        return toy
    end
    local function AntiToyLoop()
        while IsActive do
            task.wait(0.15)
            local char = LocalPlayer.Character
            if not char then continue end
            local hum = char:FindFirstChild("Humanoid")
            if not hum or hum.Health <= 0 then continue end
            local toy = FindCurrent()
            if not toy then
                toy = SpawnToy()
                if toy then task.wait(0.1); StickToy(toy) end
            else
                if not IsWelded(toy) then StickToy(toy) end
                local sticky = toy:FindFirstChild("StickyPart")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if sticky and hrp then
                    if (hrp.Position - sticky.Position).Magnitude >= 25 then
                        pcall(function() if DestroyToy then DestroyToy:FireServer(toy) end end)
                    end
                end
            end
        end
        ClearToys()
    end
    local function AntiToyStart()
        if IsActive then return end
        IsActive = true
        LoopTask = task.spawn(AntiToyLoop)
        Library:Notify({Title = "Anti Toy", Description = "ON", Time = 2})
    end
    local function AntiToyStop()
        IsActive = false
        if LoopTask then pcall(function() task.cancel(LoopTask) end); LoopTask = nil end
        ClearToys()
        Library:Notify({Title = "Anti Toy", Description = "OFF", Time = 2})
    end

    local ToyGB = Tabs.Anti:AddLeftGroupbox("Anti Toy")
    ToyGB:AddDropdown("ToySelect", {
        Text = "사용 장난감",
        Default = 1,
        Values = DropdownValues,
        Callback = function(v)
            local name = DisplayToName[v]
            if name then
                local wasOn = IsActive
                if wasOn then AntiToyStop() end
                SelectedToy = name
                if wasOn then AntiToyStart() end
            end
        end,
    })
    ToyGB:AddToggle("AntiToyOn", {
        Text = "Anti Toy ON",
        Default = false,
        Callback = function(on)
            if on then AntiToyStart() else AntiToyStop() end
        end,
    })

    -- ===== Anti Kill / Defense（사사믹스Defense탭 상당） =====
    local FLAG = {}
    local void_protection_active = false
    local void_protection_conn = nil
    local banana_sit_defense_active = false
    local banana_sit_defense_thread = nil
    local blob_kill_defense_active = false
    local blob_kill_defense_thread = nil
    local ragdoll_blob_defense_active = false
    local ragdoll_blob_defense_connections = {}
    local ragdoll_seat_flag = false
    local burn_guard_conn1, burn_guard_conn2 = nil, nil
    local burn_root_part, burn_humanoid = nil, nil

    local function StopPartMotion(part)
        if part and part:IsA("BasePart") then
            part.AssemblyLinearVelocity = Vector3.zero
            part.AssemblyAngularVelocity = Vector3.zero
            pcall(function() part.Velocity = Vector3.zero end)
            pcall(function() part.RotVelocity = Vector3.zero end)
        end
    end

    local function EnableExplosionDefense()
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if not (root and hum and hum:FindFirstChild("Ragdolled")) then return end
        FLAG["exp_def"] = Workspace.ChildAdded:Connect(function(obj)
            if obj.Name == "Part" and (obj.Position - root.Position).Magnitude < 40 and hum.Ragdolled.Value == true then
                root.Anchored = true
                task.wait(0.01)
                root.Anchored = false
                StopPartMotion(root)
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end)
    end
    local function DisableExplosionDefense()
        if FLAG["exp_def"] then FLAG["exp_def"]:Disconnect(); FLAG["exp_def"] = nil end
    end

    local function EnableBurnDefense()
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        burn_root_part = char:WaitForChild("HumanoidRootPart", 0.5)
        burn_humanoid = char:WaitForChild("Humanoid", 0.5)
        local function hookFire(ch)
            local hum = ch:WaitForChild("Humanoid", 0.5)
            if not hum then return end
            local fd = hum:FindFirstChild("FireDebounce")
            if not fd then return end
            return fd.Changed:Connect(function()
                if fd.Value == true then
                    local ok, barrier = pcall(function() return Workspace.Plots.Plot1.Barrier.PlotBarrier end)
                    if ok and barrier then
                        local saved = barrier.CFrame
                        task.spawn(function()
                            repeat task.wait() barrier.CFrame = burn_root_part.CFrame until not burn_humanoid.FireDebounce.Value
                        end)
                        task.wait(1)
                        fd.Value = false
                        task.wait()
                        barrier.CFrame = saved
                    end
                end
            end)
        end
        burn_guard_conn1 = hookFire(char)
        burn_guard_conn2 = LocalPlayer.CharacterAdded:Connect(function(ch)
            if burn_guard_conn1 then burn_guard_conn1:Disconnect() end
            burn_root_part = ch:WaitForChild("HumanoidRootPart", 0.5)
            burn_humanoid = ch:WaitForChild("Humanoid", 0.5)
            burn_guard_conn1 = hookFire(ch)
        end)
    end
    local function DisableBurnDefense()
        if burn_guard_conn1 then burn_guard_conn1:Disconnect() end
        if burn_guard_conn2 then burn_guard_conn2:Disconnect() end
    end

    local function ToggleVoidProtection(state)
        void_protection_active = state
        if void_protection_conn then void_protection_conn:Disconnect(); void_protection_conn = nil end
        if state then
            void_protection_conn = RunService.Heartbeat:Connect(function()
                if not void_protection_active then return end
                local char = LocalPlayer.Character
                local prim = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
                if prim and prim.Position.Y < -50 then
                    prim.CFrame = CFrame.new(prim.Position.X, prim.Position.Y + 100, prim.Position.Z)
                    prim.AssemblyLinearVelocity = Vector3.zero
                end
            end)
        end
    end

    local function EnableBananaSitDefense()
        banana_sit_defense_active = true
        banana_sit_defense_thread = task.spawn(function()
            while banana_sit_defense_active do
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChild("Humanoid")
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if hum and root and hum.Health > 0 then
                        hum.Sit = true
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                        local cam = Workspace.CurrentCamera
                        if cam then
                            local lv = cam.CFrame.LookVector
                            root.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(lv.X, 0, lv.Z))
                        end
                    end
                end
                task.wait()
            end
        end)
    end
    local function DisableBananaSitDefense()
        banana_sit_defense_active = false
        if banana_sit_defense_thread then task.cancel(banana_sit_defense_thread); banana_sit_defense_thread = nil end
    end

    local function EnableBlobKillDefense()
        blob_kill_defense_active = true
        blob_kill_defense_thread = task.spawn(function()
            while blob_kill_defense_active do
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChild("Humanoid")
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if hum and root and hum.Health > 0 then
                        hum.Sit = true
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                        local cam = Workspace.CurrentCamera
                        if cam then
                            local lv = cam.CFrame.LookVector
                            root.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(lv.X, 0, lv.Z))
                        end
                    end
                end
                task.wait()
            end
        end)
    end
    local function DisableBlobKillDefense()
        blob_kill_defense_active = false
        if blob_kill_defense_thread then task.cancel(blob_kill_defense_thread); blob_kill_defense_thread = nil end
    end

    local function CleanRagBlobConnection(key)
        if ragdoll_blob_defense_connections[key] then
            ragdoll_blob_defense_connections[key]:Disconnect()
            ragdoll_blob_defense_connections[key] = nil
        end
    end
    local function SetupRagBlobCharacter(char)
        local hum = char and char:FindFirstChild("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local rag_remote = ReplicatedStorage:FindFirstChild("RagdollRemote")
            or (ReplicatedStorage:FindFirstChild("CharacterEvents") and ReplicatedStorage.CharacterEvents:FindFirstChild("RagdollRemote"))
        if hum and root and rag_remote then
            CleanRagBlobConnection("SeatWatch")
            ragdoll_blob_defense_connections["SeatWatch"] = hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
                if hum.SeatPart and hum.SeatPart.Parent and hum.SeatPart.Parent.Name == "CreatureBlobman" then
                    if not ragdoll_seat_flag then
                        ragdoll_seat_flag = true
                        local seat = hum.SeatPart
                        while not hum.Sit do task.wait() end
                        rag_remote:FireServer(root, 3)
                        while not (hum:FindFirstChild("Ragdolled") and hum.Ragdolled.Value) and not hum.Sit do task.wait() end
                        task.wait(0.4)
                        hum.Sit = false
                        if seat and seat:IsA("Part") then seat:Sit(hum) end
                        task.delay(0.25, function()
                            while hum and hum.SeatPart do
                                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                    rag_remote:FireServer(LocalPlayer.Character.HumanoidRootPart, 1)
                                end
                                task.wait(0.05)
                            end
                            ragdoll_seat_flag = false
                        end)
                    end
                end
            end)
        end
    end
    local function EnableRagBlobDefense()
        ragdoll_blob_defense_active = true
        SetupRagBlobCharacter(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait())
        CleanRagBlobConnection("CharWatch")
        ragdoll_blob_defense_connections["CharWatch"] = LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.wait(0.5)
            SetupRagBlobCharacter(newChar)
        end)
    end
    local function DisableRagBlobDefense()
        ragdoll_blob_defense_active = false
        for _, c in pairs(ragdoll_blob_defense_connections) do if c then c:Disconnect() end end
        ragdoll_blob_defense_connections = {}
    end

    local DefGB = Tabs.Anti:AddRightGroupbox("🛡️ Defense")
    DefGB:AddToggle("AntiExplode", {
        Text = "Anti Explode",
        Default = false,
        Callback = function(v) if v then EnableExplosionDefense() else DisableExplosionDefense() end end,
    })
    DefGB:AddToggle("AntiBurn", {
        Text = "Anti Burn",
        Default = false,
        Callback = function(v) if v then EnableBurnDefense() else DisableBurnDefense() end end,
    })
    DefGB:AddToggle("AntiVoid", {
        Text = "Anti Void",
        Default = false,
        Callback = function(v) ToggleVoidProtection(v) end,
    })
    DefGB:AddToggle("AntiBananaSit", {
        Text = "Anti Banana Sit",
        Default = false,
        Callback = function(v) if v then EnableBananaSitDefense() else DisableBananaSitDefense() end end,
    })
    DefGB:AddToggle("AntiBlobKill", {
        Text = "Anti Blob Kill",
        Default = false,
        Callback = function(v) if v then EnableBlobKillDefense() else DisableBlobKillDefense() end end,
    })
    DefGB:AddToggle("AntiBlobRagdoll", {
        Text = "Anti Blob Ragdoll",
        Default = false,
        Callback = function(v) if v then EnableRagBlobDefense() else DisableRagBlobDefense() end end,
    })

    -- 안티랙（CharacterAndBeamMove 비활성화）
    local antiLagActive = false
    local antiLagCharConn = nil

    local function disableTargetScript()
        local scripts = LocalPlayer:FindFirstChild("PlayerScripts") or LocalPlayer:WaitForChild("PlayerScripts", 5)
        if scripts then
            local target = scripts:FindFirstChild("CharacterAndBeamMove")
            if target then
                target.Disabled = true
            end
        end
    end

    local function EnableAntiLag()
        antiLagActive = true
        disableTargetScript()
        if antiLagCharConn then antiLagCharConn:Disconnect() end
        antiLagCharConn = LocalPlayer.CharacterAdded:Connect(function()
            if not antiLagActive then return end
            task.wait(1)
            disableTargetScript()
        end)
        Library:Notify({Title = "안티랙", Description = "ON（CharacterAndBeamMove 비활성화）", Time = 2})
    end

    local function DisableAntiLag()
        antiLagActive = false
        if antiLagCharConn then
            antiLagCharConn:Disconnect()
            antiLagCharConn = nil
        end
        -- 재활성화는 게임 측에 맡김（스크립트재생성시에돌아가기）
        Library:Notify({Title = "안티랙", Description = "OFF", Time = 2})
    end

    DefGB:AddToggle("AntiLag", {
        Text = "안티랙",
        Default = false,
        Callback = function(v)
            if v then EnableAntiLag() else DisableAntiLag() end
        end,
    })

    -- ===== Anti Grab（버튼） =====
    local GrabGB = Tabs.Anti:AddLeftGroupbox("안티잡기")
    local antiGrabEnabled = false
    local antiGrabSetupDone = false

    local function setupAntiGrab(char)
        local Struggle = ReplicatedStorage:FindFirstChild("CharacterEvents") and ReplicatedStorage.CharacterEvents:FindFirstChild("Struggle")
        local RagdollRemote = ReplicatedStorage:FindFirstChild("CharacterEvents") and ReplicatedStorage.CharacterEvents:FindFirstChild("RagdollRemote")
        if not Struggle or not RagdollRemote then return end

        local function FWC(Parent, Name, Time)
            return Parent:FindFirstChild(Name) or Parent:WaitForChild(Name, Time or 3)
        end

        local hrp = FWC(char, "HumanoidRootPart")
        local hum = FWC(char, "Humanoid")
        local head = FWC(char, "Head")
        if not (hrp and hum and head) then return end

        local AntiGrabProc, AGWalk = false, false

        head.ChildAdded:Connect(function(PartOwner)
            if PartOwner.Name == "PartOwner" and not AntiGrabProc then
                AntiGrabProc = true
                hum.Sit = false
                Struggle:FireServer(LocalPlayer)
                task.spawn(function()
                    while (head and head:FindFirstChild("PartOwner")) or (LocalPlayer:FindFirstChild("IsHeld") and LocalPlayer.IsHeld.Value) do
                        Struggle:FireServer(LocalPlayer)
                        RagdollRemote:FireServer(hrp, 0)
                        task.wait()
                    end
                end)
                hrp.Anchored = true
                if not AGWalk then
                    AGWalk = true
                    while LocalPlayer:FindFirstChild("IsHeld") and LocalPlayer.IsHeld.Value and task.wait() do
                        hrp.CFrame = hrp.CFrame + hum.MoveDirection * 0.43
                    end
                end
                hrp.Anchored = false
                AntiGrabProc = false
                AGWalk = false
            end
        end)

        local rag = FWC(hum, "Ragdolled")
        if rag then
            rag.Changed:Connect(function()
                if rag.Value then
                    for _, v in pairs(char:GetChildren()) do
                        if v:IsA("BasePart") and v:FindFirstChild("BallSocketConstraint") and v.Name ~= "Head" then
                            v.BallSocketConstraint.Enabled = false
                            if v:FindFirstChild("RagdollLimbPart") then
                                v.RagdollLimbPart.WeldConstraint.Enabled = false
                            end
                        end
                    end
                end
            end)
        end

        local weldHRP = hrp:FindFirstChild("WeldHRP")
        if weldHRP then
            weldHRP.Changed:Connect(function()
                if weldHRP.Enabled then
                    while not hum.Sit do task.wait() end
                    hum.Sit = false
                    hum.AutoRotate = true
                    hum.HipHeight = 1
                    while weldHRP.Enabled and task.wait() do
                        head.CFrame = hrp.CFrame + Vector3.new(0, 1.35, 0)
                    end
                    hum.HipHeight = 0
                end
            end)
        end

        for _, v in pairs(char:GetChildren()) do
            if v:IsA("BasePart") and v:FindFirstChild("BallSocketConstraint") and v.Name ~= "Head" then
                v.BallSocketConstraint.Enabled = false
                if v:FindFirstChild("RagdollLimbPart") then
                    v.RagdollLimbPart.WeldConstraint.Enabled = false
                end
            end
        end
    end

    GrabGB:AddButton({
        Text = "안티잡기 활성화",
        Func = function()
            if LocalPlayer.Character then setupAntiGrab(LocalPlayer.Character) end
            if not antiGrabSetupDone then
                LocalPlayer.CharacterAdded:Connect(function(char)
                    task.defer(setupAntiGrab, char)
                end)
                antiGrabSetupDone = true
            end
            Library:Notify({Title = "안티잡기", Description = "활성화했습니다", Time = 2})
        end,
    })
end

-- ============================================================
-- 그랩 탭（Resonance Combat/Grabs 풍）
-- ============================================================
do
    local GrabModes = {
        Invisible = false,
        Kill = false,
        Void = false,
        Kick = false,
        Spin = false,
        Fling = false,
        ["Teleport to Spawn"] = false,
        Unstick = false,
        Ragdoll = false,
        Massless = false,
        Infinite = false,
        Noclip = false,
    }
    local grabEnabled = false
    local throwEnabled = false
    local throwPower = 400
    local grabConn = nil
    local throwConn = nil

    local GE = ReplicatedStorage:FindFirstChild("GrabEvents")
    local CharacterEvents = ReplicatedStorage:FindFirstChild("CharacterEvents")
    local RagdollRemote = CharacterEvents and CharacterEvents:FindFirstChild("RagdollRemote")

    local function applyGrabEffect(part)
        if not part or not part:IsA("BasePart") then return end
        pcall(function()
            if GE and GE:FindFirstChild("SetNetworkOwner") then
                GE.SetNetworkOwner:FireServer(part, part.CFrame)
            end
        end)
        if GrabModes.Massless then
            pcall(function() part.Massless = true end)
        end
        if GrabModes.Noclip then
            pcall(function() part.CanCollide = false end)
        end
        if GrabModes.Spin then
            pcall(function()
                part.AssemblyAngularVelocity = Vector3.new(0, 40, 0)
            end)
        end
        if GrabModes.Fling then
            pcall(function()
                part.AssemblyLinearVelocity = Vector3.new(
                    math.random(-80, 80),
                    math.random(60, 120),
                    math.random(-80, 80)
                )
            end)
        end
        if GrabModes.Void then
            pcall(function()
                part.CFrame = CFrame.new(part.Position.X, -500, part.Position.Z)
            end)
        end
        if GrabModes["Teleport to Spawn"] then
            local spawn = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChild("Spawn")
            if spawn then
                pcall(function() part.CFrame = spawn.CFrame + Vector3.new(0, 5, 0) end)
            end
        end
        if GrabModes.Invisible then
            pcall(function() part.Transparency = 1 end)
        end
        if GrabModes.Kill or GrabModes.Ragdoll then
            local char = part.Parent
            if char and char:FindFirstChildOfClass("Humanoid") and RagdollRemote then
                pcall(function()
                    RagdollRemote:FireServer(part, GrabModes.Kill and 3 or 1)
                end)
            end
        end
        if GrabModes.Kick then
            pcall(function()
                part.CFrame = CFrame.new(math.random(-40, 40), 35, math.random(-40, 40))
            end)
        end
    end

    local function watchGrabParts()
        if grabConn then grabConn:Disconnect(); grabConn = nil end
        if not grabEnabled then return end
        grabConn = Workspace.ChildAdded:Connect(function(model)
            if model.Name == "GrabParts" then
                task.spawn(function()
                    local gp = model:WaitForChild("GrabPart", 2)
                    if not gp then return end
                    local wc = gp:FindFirstChild("WeldConstraint")
                    local target = wc and wc.Part1
                    if target then
                        for _ = 1, 8 do
                            if not grabEnabled or not model.Parent then break end
                            applyGrabEffect(target)
                            task.wait(0.05)
                        end
                    end
                end)
            end
        end)
    end

    local function watchThrow()
        if throwConn then throwConn:Disconnect(); throwConn = nil end
        if not throwEnabled then return end
        throwConn = Workspace.ChildAdded:Connect(function(model)
            if model.Name == "GrabParts" then
                local gp = model:FindFirstChild("GrabPart") or model:WaitForChild("GrabPart", 1)
                if not gp then return end
                local wc = gp:FindFirstChild("WeldConstraint")
                local pt = wc and wc.Part1
                if not pt then return end
                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.zero
                bv.Parent = pt
                model:GetPropertyChangedSignal("Parent"):Connect(function()
                    if not model.Parent then
                        local li = UserInputService:GetLastInputType()
                        if li == Enum.UserInputType.MouseButton2 or li == Enum.UserInputType.Touch then
                            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            bv.Velocity = Workspace.CurrentCamera.CFrame.LookVector * throwPower
                            game:GetService("Debris"):AddItem(bv, 1)
                        else
                            bv:Destroy()
                        end
                    end
                end)
            end
        end)
    end

    local GrabsGB = Tabs.Grab:AddLeftGroupbox("Grabs")
    GrabsGB:AddDropdown("GrabsDropdown", {
        Values = {
            "Invisible", "Kill", "Void", "Kick", "Spin", "Fling",
            "Teleport to Spawn", "Unstick", "Ragdoll", "Massless", "Infinite", "Noclip",
        },
        Multi = true,
        AllowNull = true,
        Text = "Grabs",
        Callback = function(selected)
            for k in pairs(GrabModes) do GrabModes[k] = false end
            if typeof(selected) == "table" then
                for k, v in pairs(selected) do
                    if type(k) == "string" and v then
                        GrabModes[k] = true
                    elseif type(v) == "string" then
                        GrabModes[v] = true
                    end
                end
            end
        end,
    })
    GrabsGB:AddToggle("ToggleGrabs", {
        Text = "Toggle Grabs",
        Default = false,
        Callback = function(v)
            grabEnabled = v
            watchGrabParts()
            Library:Notify({
                Title = "그랩",
                Description = v and "Grabs ON" or "Grabs OFF",
                Time = 2,
            })
        end,
    })

    local ThrowGB = Tabs.Grab:AddRightGroupbox("던지기")
    ThrowGB:AddToggle("ThrowGrab", {
        Text = "던지기",
        Default = false,
        Callback = function(v)
            throwEnabled = v
            watchThrow()
        end,
    })
    ThrowGB:AddSlider("ThrowPower", {
        Text = "던지는 강도",
        Default = 400, Min = 300, Max = 4000, Rounding = 0,
        Callback = function(v) throwPower = v end,
    })

    local ExtraGB = Tabs.Grab:AddLeftGroupbox("그랩확장")
    ExtraGB:AddToggle("SkyGrab", {
        Text = "위로 올라가는 잡기",
        Default = false,
        Callback = function(v)
            if v then GrabModes.Void = false end
            -- 잡은 상대를 위로
            if not v then return end
            task.spawn(function()
                while Toggles.SkyGrab and Toggles.SkyGrab.Value do
                    for _, model in ipairs(Workspace:GetChildren()) do
                        if model.Name == "GrabParts" then
                            local gp = model:FindFirstChild("GrabPart")
                            local wc = gp and gp:FindFirstChild("WeldConstraint")
                            local pt = wc and wc.Part1
                            if pt then
                                pcall(function()
                                    pt.CFrame = pt.CFrame + Vector3.new(0, 2, 0)
                                    pt.AssemblyLinearVelocity = Vector3.new(0, 40, 0)
                                end)
                            end
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end,
    })
    ExtraGB:AddToggle("DownGrab", {
        Text = "아래로 내려가는 잡기",
        Default = false,
        Callback = function(v)
            if not v then return end
            task.spawn(function()
                while Toggles.DownGrab and Toggles.DownGrab.Value do
                    for _, model in ipairs(Workspace:GetChildren()) do
                        if model.Name == "GrabParts" then
                            local gp = model:FindFirstChild("GrabPart")
                            local wc = gp and gp:FindFirstChild("WeldConstraint")
                            local pt = wc and wc.Part1
                            if pt then
                                pcall(function()
                                    pt.CFrame = pt.CFrame + Vector3.new(0, -2, 0)
                                    pt.AssemblyLinearVelocity = Vector3.new(0, -40, 0)
                                end)
                            end
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end,
    })
    ExtraGB:AddToggle("KillGrabExt", {
        Text = "킬그랩",
        Default = false,
        Callback = function(v)
            GrabModes.Kill = v
            GrabModes.Ragdoll = v
        end,
    })
    ExtraGB:AddToggle("NoclipGrab", {
        Text = "Noclip그랩",
        Default = false,
        Callback = function(v)
            GrabModes.Noclip = v
        end,
    })

    -- ===== 트리거봇（안전판·로그 전송 없음） =====
    local TrigGB = Tabs.Grab:AddRightGroupbox("트리거봇")
    local tbEnabled = false
    local tbRange = 30
    local tbInterval = 0.15
    local tbKey = Enum.KeyCode.Q
    local tbLastClick = 0
    local tbConn = nil
    local tbKeyConn = nil
    local VIM = game:GetService("VirtualInputManager")

    local function tbGetTarget()
        local cam = Workspace.CurrentCamera
        if not cam then return nil end
        local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character }
        local result = Workspace:Raycast(ray.Origin, ray.Direction * tbRange, params)
        if not result or not result.Instance then return nil end
        local model = result.Instance:FindFirstAncestorOfClass("Model")
        if not model then return nil end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return nil end
        if LocalPlayer.Character and model:IsAncestorOf(LocalPlayer.Character) then return nil end
        -- 플레이어인지 체크
        local plr = Players:GetPlayerFromCharacter(model)
        if not plr or plr == LocalPlayer then return nil end
        local ok, friend = pcall(function()
            return LocalPlayer:IsFriendsWith(plr.UserId)
        end)
        if ok and friend then return nil end -- 친구는 쏘지 않음
        return model
    end

    local function tbClick()
        pcall(function()
            VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait(0.01)
            VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        end)
    end

    local function tbStart()
        if tbConn then tbConn:Disconnect(); tbConn = nil end
        tbConn = RunService.RenderStepped:Connect(function()
            if not tbEnabled then return end
            if tick() - tbLastClick < tbInterval then return end
            if tbGetTarget() then
                tbLastClick = tick()
                tbClick()
            end
        end)
    end

    local function tbStop()
        if tbConn then tbConn:Disconnect(); tbConn = nil end
    end

    TrigGB:AddToggle("TriggerBotOn", {
        Text = "트리거봇",
        Default = false,
        Callback = function(v)
            tbEnabled = v
            if v then tbStart() else tbStop() end
            Library:Notify({
                Title = "트리거봇",
                Description = v and "ON（크로스헤어에 사람이 있으면자동클릭）" or "OFF",
                Time = 2,
            })
        end,
    })
    TrigGB:AddSlider("TBRange", {
        Text = "사거리",
        Default = 30, Min = 5, Max = 100, Rounding = 0,
        Callback = function(v) tbRange = v end,
    })
    TrigGB:AddSlider("TBInterval", {
        Text = "클릭 간격(초)",
        Default = 0.15, Min = 0.05, Max = 2, Rounding = 2,
        Callback = function(v) tbInterval = v end,
    })
    TrigGB:AddLabel("토글 키: Q（변경은 아래）")
    TrigGB:AddDropdown("TBKey", {
        Values = {"Q", "E", "R", "F", "T", "V", "C", "X"},
        Default = 1,
        Multi = false,
        Text = "토글 키",
        Callback = function(v)
            local map = {
                Q = Enum.KeyCode.Q, E = Enum.KeyCode.E, R = Enum.KeyCode.R,
                F = Enum.KeyCode.F, T = Enum.KeyCode.T, V = Enum.KeyCode.V,
                C = Enum.KeyCode.C, X = Enum.KeyCode.X,
            }
            tbKey = map[v] or Enum.KeyCode.Q
        end,
    })

    if tbKeyConn then tbKeyConn:Disconnect() end
    tbKeyConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == tbKey then
            tbEnabled = not tbEnabled
            if Toggles.TriggerBotOn then
                Toggles.TriggerBotOn:SetValue(tbEnabled)
            else
                if tbEnabled then tbStart() else tbStop() end
            end
        end
    end)
end

-- ============================================================
-- 플레이어 탭（스피드 / 무한 점프 / 스핀 / ESP / 추적·붙기·TP）
-- ============================================================
do
    local speedEnabled = false
    local speedMult = 0.2
    local infJump = false
    local spinEnabled = false
    local spinSpeed = 5
    local vSpinEnabled = false
    local vSpinSpeed = 5
    local espEnabled = false
    local espColor = Color3.fromRGB(0, 200, 255)
    local espBoxes = {} -- [player] = BoxHandleAdornment
    local trackTarget = nil
    local stickTarget = nil
    local trackConn = nil
    local stickConn = nil

    local function getPlayerList()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(list, p.DisplayName .. " (@" .. p.Name .. ")")
            end
        end
        return list
    end

    local function nameFromDisplay(display)
        if not display then return nil end
        return display:match("@(.+)%)") or display
    end

    -- 스피드
    RunService.Heartbeat:Connect(function()
        if speedEnabled and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.MoveDirection.Magnitude > 0 then
                root.CFrame = root.CFrame + hum.MoveDirection * speedMult
            end
        end
        if spinEnabled and LocalPlayer.Character then
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spinSpeed), 0)
            end
        end
        if vSpinEnabled and LocalPlayer.Character then
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = root.CFrame * CFrame.Angles(math.rad(vSpinSpeed), 0, 0)
            end
        end
    end)

    UserInputService.JumpRequest:Connect(function()
        if infJump and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)

    -- ESP 상자
    local function clearESP()
        for plr, box in pairs(espBoxes) do
            pcall(function() box:Destroy() end)
        end
        espBoxes = {}
    end

    local function makeBoxForPlayer(plr)
        if not plr or plr == LocalPlayer then return end
        if espBoxes[plr] then
            pcall(function() espBoxes[plr]:Destroy() end)
            espBoxes[plr] = nil
        end
        local char = plr.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        if not root then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local height = 5.5
        if hum then
            local ok, h = pcall(function() return hum.HipHeight end)
            if ok and h then height = math.clamp(h * 2.5 + 3, 4, 8) end
        end
        -- 세로로 긴 반투명 상자（팔이 튀어나올 정도의 폭）
        local box = Instance.new("BoxHandleAdornment")
        box.Name = "tyonnESP"
        box.Adornee = root
        box.AlwaysOnTop = true
        box.ZIndex = 5
        box.Size = Vector3.new(2.2, height, 1.2)
        box.Color3 = espColor
        box.Transparency = 0.55
        box.Parent = root
        espBoxes[plr] = box
    end

    local function refreshESP()
        if not espEnabled then
            clearESP()
            return
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                makeBoxForPlayer(plr)
            end
        end
        -- 사라진 사람을청소
        for plr, box in pairs(espBoxes) do
            if not plr.Parent or not plr.Character then
                pcall(function() box:Destroy() end)
                espBoxes[plr] = nil
            end
        end
    end

    Players.PlayerRemoving:Connect(function(plr)
        if espBoxes[plr] then
            pcall(function() espBoxes[plr]:Destroy() end)
            espBoxes[plr] = nil
        end
    end)

    Players.PlayerAdded:Connect(function(plr)
        plr.CharacterAdded:Connect(function()
            if espEnabled then task.wait(0.5); makeBoxForPlayer(plr) end
        end)
    end)

    task.spawn(function()
        while true do
            if espEnabled then refreshESP() end
            task.wait(1.5)
        end
    end)

    -- UI
    local MoveGB = Tabs.Player:AddLeftGroupbox("이동")
    MoveGB:AddToggle("SpeedHack", {
        Text = "스피드 업",
        Default = false,
        Callback = function(v) speedEnabled = v end,
    })
    MoveGB:AddSlider("SpeedMult", {
        Text = "스피드 배율",
        Default = 0.2, Min = 0.05, Max = 3, Rounding = 2,
        Callback = function(v) speedMult = v end,
    })
    MoveGB:AddToggle("InfJump", {
        Text = "무한 점프",
        Default = false,
        Callback = function(v) infJump = v end,
    })
    MoveGB:AddToggle("Spin", {
        Text = "스핀（옆회전）",
        Default = false,
        Callback = function(v) spinEnabled = v end,
    })
    MoveGB:AddSlider("SpinSpeed", {
        Text = "스핀속도",
        Default = 5, Min = 1, Max = 30, Rounding = 0,
        Callback = function(v) spinSpeed = v end,
    })
    MoveGB:AddToggle("VSpin", {
        Text = "세로스핀",
        Default = false,
        Callback = function(v) vSpinEnabled = v end,
    })
    MoveGB:AddSlider("VSpinSpeed", {
        Text = "세로스핀속도",
        Default = 5, Min = 1, Max = 30, Rounding = 0,
        Callback = function(v) vSpinSpeed = v end,
    })

    local EspGB = Tabs.Player:AddRightGroupbox("ESP")
    EspGB:AddToggle("ESPOn", {
        Text = "ESP（세로 반투명 상자）",
        Default = false,
        Callback = function(v)
            espEnabled = v
            if v then refreshESP() else clearESP() end
        end,
    })
    EspGB:AddLabel("색"):AddColorPicker("ESPColor", {
        Default = Color3.fromRGB(0, 200, 255),
        Title = "ESP색",
        Callback = function(c)
            espColor = c
            for _, box in pairs(espBoxes) do
                if box then box.Color3 = c end
            end
        end,
    })
    EspGB:AddLabel("전원에게 세로로 긴 반투명 상자\n（팔이 상자 밖으로 나오는 폭）")

    local TrackGB = Tabs.Player:AddLeftGroupbox("추적·붙기·TP")
    TrackGB:AddDropdown("PlayerTarget", {
        Text = "타겟",
        Values = getPlayerList(),
        Default = 1,
        Multi = false,
        Callback = function() end,
    })
    TrackGB:AddButton({
        Text = "플레이어목록 업데이트",
        Func = function()
            Options.PlayerTarget:SetValues(getPlayerList())
        end,
    })

    -- 추적 플레이어 목록 자동 갱신
    local function refreshTrackList()
        pcall(function()
            if Options.PlayerTarget and Options.PlayerTarget.SetValues then
                Options.PlayerTarget:SetValues(getPlayerList())
            end
        end)
    end
    Players.PlayerAdded:Connect(function()
        task.defer(refreshTrackList)
    end)
    Players.PlayerRemoving:Connect(function()
        task.defer(refreshTrackList)
    end)
    TrackGB:AddToggle("TrackPlayer", {
        Text = "사람 추적（카메라 추적）",
        Default = false,
        Callback = function(v)
            if trackConn then trackConn:Disconnect(); trackConn = nil end
            if not v then
                Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
                return
            end
            local display = Options.PlayerTarget and Options.PlayerTarget.Value
            local uname = nameFromDisplay(display)
            local target = uname and Players:FindFirstChild(uname)
            if not target then
                Library:Notify({Title="추적", Description="타겟을 선택해주세요", Time=2})
                Toggles.TrackPlayer:SetValue(false)
                return
            end
            trackConn = RunService.RenderStepped:Connect(function()
                local char = target.Character
                local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
                if root then
                    Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
                    local camPos = root.Position + Vector3.new(0, 3, 10)
                    Workspace.CurrentCamera.CFrame = CFrame.new(camPos, root.Position + Vector3.new(0, 1, 0))
                end
            end)
        end,
    })
    TrackGB:AddToggle("StickPlayer", {
        Text = "사람에게 붙기",
        Default = false,
        Callback = function(v)
            if stickConn then stickConn:Disconnect(); stickConn = nil end
            if not v then return end
            local display = Options.PlayerTarget and Options.PlayerTarget.Value
            local uname = nameFromDisplay(display)
            local target = uname and Players:FindFirstChild(uname)
            if not target then
                Library:Notify({Title="붙기", Description="타겟을 선택해주세요", Time=2})
                Toggles.StickPlayer:SetValue(false)
                return
            end
            stickConn = RunService.Heartbeat:Connect(function()
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
                if myRoot and tRoot then
                    myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 2)
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                end
            end)
        end,
    })
    TrackGB:AddButton({
        Text = "사람에게 텔레포트",
        Func = function()
            local display = Options.PlayerTarget and Options.PlayerTarget.Value
            local uname = nameFromDisplay(display)
            local target = uname and Players:FindFirstChild(uname)
            if not target or not target.Character then
                Library:Notify({Title="TP", Description="타겟이 유효하지 않습니다", Time=2})
                return
            end
            local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if tRoot and myRoot then
                myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
                Library:Notify({Title="TP", Description=target.DisplayName.." 에 텔레포트", Time=2})
            end
        end,
    })
end

-- ============================================================
-- ESP 탭（Resonance Visual/ESP 풍）
-- ============================================================
do
    local ESPConfig = {
        PlayerESP = false,
        HighlightEnabled = true,
        NameEnabled = true,
        BoxEnabled = false,
        FillColor = Color3.fromRGB(255, 0, 0),
        OutlineColor = Color3.fromRGB(255, 255, 255),
        NameColor = Color3.fromRGB(255, 255, 255),
        NameOutlineColor = Color3.fromRGB(0, 0, 0),
        FillTransparency = 0.5,
        OutlineTransparency = 0,
        NameSize = 14,
        NameYOffset = 2.5,
        BoxColor = Color3.fromRGB(0, 200, 255),
        BoxTransparency = 0.55,
        TeamCheck = false,
    }

    local ESPCache = {} -- [player] = { Highlight, Billboard, NameLabel, Box }

    local function clearPlayerESP(plr)
        local data = ESPCache[plr]
        if not data then return end
        pcall(function() if data.Highlight then data.Highlight:Destroy() end end)
        pcall(function() if data.Billboard then data.Billboard:Destroy() end end)
        pcall(function() if data.Box then data.Box:Destroy() end end)
        ESPCache[plr] = nil
    end

    local function clearAllESP()
        for plr in pairs(ESPCache) do
            clearPlayerESP(plr)
        end
    end

    local function createPlayerESP(plr)
        if plr == LocalPlayer then return end
        clearPlayerESP(plr)
        local char = plr.Character
        if not char then return end
        local head = char:FindFirstChild("Head")
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        if not root then return end

        local data = {}

        -- Highlight
        local hl = Instance.new("Highlight")
        hl.Name = "tyonnPlayerESP"
        hl.Adornee = char
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillColor = ESPConfig.FillColor
        hl.OutlineColor = ESPConfig.OutlineColor
        hl.FillTransparency = ESPConfig.FillTransparency
        hl.OutlineTransparency = ESPConfig.OutlineTransparency
        hl.Enabled = ESPConfig.PlayerESP and ESPConfig.HighlightEnabled
        hl.Parent = char
        data.Highlight = hl

        -- Name tag
        if head then
            local bb = Instance.new("BillboardGui")
            bb.Name = "tyonnNameESP"
            bb.Adornee = head
            bb.Size = UDim2.fromOffset(200, 50)
            bb.StudsOffset = Vector3.new(0, ESPConfig.NameYOffset, 0)
            bb.AlwaysOnTop = true
            bb.Enabled = ESPConfig.PlayerESP and ESPConfig.NameEnabled
            bb.Parent = head

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.fromScale(1, 1)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = plr.DisplayName .. "\n@" .. plr.Name
            nameLbl.TextColor3 = ESPConfig.NameColor
            nameLbl.TextStrokeColor3 = ESPConfig.NameOutlineColor
            nameLbl.TextStrokeTransparency = 0
            nameLbl.TextSize = ESPConfig.NameSize
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextYAlignment = Enum.TextYAlignment.Bottom
            nameLbl.Parent = bb

            data.Billboard = bb
            data.NameLabel = nameLbl
        end

        -- Box (세로긴 반투명)
        if ESPConfig.BoxEnabled then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local height = 5.5
            if hum then
                pcall(function()
                    height = math.clamp((hum.HipHeight or 2) * 2.5 + 3, 4, 8)
                end)
            end
            local box = Instance.new("BoxHandleAdornment")
            box.Name = "tyonnBoxESP"
            box.Adornee = root
            box.AlwaysOnTop = true
            box.ZIndex = 5
            box.Size = Vector3.new(2.2, height, 1.2)
            box.Color3 = ESPConfig.BoxColor
            box.Transparency = ESPConfig.BoxTransparency
            box.Parent = root
            data.Box = box
        end

        ESPCache[plr] = data
    end

    local function updatePlayerESP(plr)
        local data = ESPCache[plr]
        if not data then
            if ESPConfig.PlayerESP then createPlayerESP(plr) end
            return
        end
        local on = ESPConfig.PlayerESP
        if data.Highlight then
            data.Highlight.Enabled = on and ESPConfig.HighlightEnabled
            data.Highlight.FillColor = ESPConfig.FillColor
            data.Highlight.OutlineColor = ESPConfig.OutlineColor
            data.Highlight.FillTransparency = ESPConfig.FillTransparency
            data.Highlight.OutlineTransparency = ESPConfig.OutlineTransparency
        end
        if data.Billboard then
            data.Billboard.Enabled = on and ESPConfig.NameEnabled
            data.Billboard.StudsOffset = Vector3.new(0, ESPConfig.NameYOffset, 0)
        end
        if data.NameLabel then
            data.NameLabel.TextColor3 = ESPConfig.NameColor
            data.NameLabel.TextStrokeColor3 = ESPConfig.NameOutlineColor
            data.NameLabel.TextSize = ESPConfig.NameSize
        end
        if data.Box then
            data.Box.Color3 = ESPConfig.BoxColor
            data.Box.Transparency = ESPConfig.BoxTransparency
            data.Box.Visible = on and ESPConfig.BoxEnabled
        elseif on and ESPConfig.BoxEnabled then
            createPlayerESP(plr)
        end
    end

    local function refreshAllESP()
        if not ESPConfig.PlayerESP then
            clearAllESP()
            return
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                if plr.Character then
                    createPlayerESP(plr)
                end
            end
        end
        for plr in pairs(ESPCache) do
            if not plr.Parent then clearPlayerESP(plr) end
        end
    end

    Players.PlayerRemoving:Connect(function(plr)
        clearPlayerESP(plr)
    end)

    Players.PlayerAdded:Connect(function(plr)
        plr.CharacterAdded:Connect(function()
            if ESPConfig.PlayerESP then
                task.wait(0.5)
                createPlayerESP(plr)
            end
        end)
    end)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            plr.CharacterAdded:Connect(function()
                if ESPConfig.PlayerESP then
                    task.wait(0.5)
                    createPlayerESP(plr)
                end
            end)
        end
    end

    task.spawn(function()
        while true do
            if ESPConfig.PlayerESP then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer then
                        if not ESPCache[plr] and plr.Character then
                            createPlayerESP(plr)
                        else
                            updatePlayerESP(plr)
                        end
                    end
                end
            end
            task.wait(1.5)
        end
    end)

    -- UI
    local ToggleGB = Tabs.ESP:AddLeftGroupbox("Toggles")
    ToggleGB:AddToggle("PlrESPT", {
        Text = "Player ESP",
        Default = false,
        Callback = function(v)
            ESPConfig.PlayerESP = v
            if v then refreshAllESP() else clearAllESP() end
        end,
    })
    ToggleGB:AddLabel("Fill"):AddColorPicker("ESPFillColor", {
        Default = ESPConfig.FillColor,
        Title = "Fill Color",
        Callback = function(c)
            ESPConfig.FillColor = c
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ToggleGB:AddLabel("Outline"):AddColorPicker("ESPOutlineColor", {
        Default = ESPConfig.OutlineColor,
        Title = "Outline Color",
        Callback = function(c)
            ESPConfig.OutlineColor = c
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ToggleGB:AddLabel("Name"):AddColorPicker("ESPNameColor", {
        Default = ESPConfig.NameColor,
        Title = "Name Color",
        Callback = function(c)
            ESPConfig.NameColor = c
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ToggleGB:AddLabel("Name Outline"):AddColorPicker("ESPNameOutlineColor", {
        Default = ESPConfig.NameOutlineColor,
        Title = "Name Outline",
        Callback = function(c)
            ESPConfig.NameOutlineColor = c
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })

    local ConfGB = Tabs.ESP:AddRightGroupbox("Config")
    ConfGB:AddToggle("ESPHighlightEnabled", {
        Text = "Highlight Enabled",
        Default = true,
        Callback = function(v)
            ESPConfig.HighlightEnabled = v
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ConfGB:AddToggle("ESPNameEnabled", {
        Text = "Name Enabled",
        Default = true,
        Callback = function(v)
            ESPConfig.NameEnabled = v
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ConfGB:AddToggle("ESPBoxEnabled", {
        Text = "Box ESP（세로 반투명 상자）",
        Default = false,
        Callback = function(v)
            ESPConfig.BoxEnabled = v
            if ESPConfig.PlayerESP then refreshAllESP() end
        end,
    })
    ConfGB:AddLabel("Box색"):AddColorPicker("ESPBoxColor", {
        Default = ESPConfig.BoxColor,
        Title = "Box Color",
        Callback = function(c)
            ESPConfig.BoxColor = c
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ConfGB:AddSlider("ESPFillTrans", {
        Text = "Fill Transparency",
        Default = 0.5, Min = 0, Max = 1, Rounding = 2,
        Callback = function(v)
            ESPConfig.FillTransparency = v
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ConfGB:AddSlider("ESPOutlTrans", {
        Text = "Outline Transparency",
        Default = 0, Min = 0, Max = 1, Rounding = 2,
        Callback = function(v)
            ESPConfig.OutlineTransparency = v
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ConfGB:AddSlider("ESPNameSize", {
        Text = "Name Size",
        Default = 14, Min = 3, Max = 30, Rounding = 0,
        Callback = function(v)
            ESPConfig.NameSize = v
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
    ConfGB:AddSlider("ESPNameYOff", {
        Text = "Name Vertical Offset",
        Default = 2.5, Min = 0, Max = 5, Rounding = 2,
        Callback = function(v)
            ESPConfig.NameYOffset = v
            for plr in pairs(ESPCache) do updatePlayerESP(plr) end
        end,
    })
end

-- ============================================================
-- 🕷 탈것허브（전부 버튼식） + 🎨 디자인（어두움 / 무늬 / 폰트）
-- ============================================================

-- ------------------------------------------------------------
-- 🎨 디자인탭
-- ------------------------------------------------------------
do
    local TweenService = game:GetService("TweenService")

    local function getRoot()
        return Library.GUI or Library.ScreenGui
    end

    -- ===== 어두움 =====
    local DARK_LEVELS = {
        ["어두움"]   = {bg = Color3.fromRGB(10, 10, 14), main = Color3.fromRGB(14, 14, 20), dark = Color3.fromRGB(4, 4, 7),  outline = Color3.fromRGB(50, 50, 62)},
        ["매우 어두움"] = {bg = Color3.fromRGB(5, 5, 8),    main = Color3.fromRGB(8, 8, 12),   dark = Color3.fromRGB(0, 0, 0),    outline = Color3.fromRGB(34, 34, 44)},
        ["칠흑"]   = {bg = Color3.fromRGB(0, 0, 0),    main = Color3.fromRGB(3, 3, 5),    dark = Color3.fromRGB(0, 0, 0),    outline = Color3.fromRGB(24, 24, 30)},
    }
    local function applyDark(name, silent)
        local lv = DARK_LEVELS[name]
        if not lv or not Library.Scheme then return end
        pcall(function()
            Library.Scheme.BackgroundColor = lv.bg
            Library.Scheme.MainColor = lv.main
            Library.Scheme.DarkColor = lv.dark
            Library.Scheme.OutlineColor = lv.outline
        end)
        pcall(function()
            if Library.UpdateColorsUsingRegistry then
                Library:UpdateColorsUsingRegistry()
            end
        end)
        if not silent then
            Library:Notify({Title = "디자인", Description = "어두움: " .. name, Time = 2})
        end
    end
    -- 실행 시부터「칠흑」
    applyDark("칠흑", true)

    -- ===== 탭 버튼（사이드바）의 감지·외형제어 =====
    local tabButtons = {}
    local activeTabBtn = nil
    local spiderBtn = nil

    local function findTabButtons()
        local root = getRoot()
        if not root then return {} end
        local groups = {}
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("GuiButton") and d.AbsoluteSize.X >= 24 and d.AbsoluteSize.X <= 200 and d.AbsoluteSize.Y >= 30 then
                local p = d.Parent
                if p and p:FindFirstChildOfClass("UIListLayout")
                    and (d:FindFirstChildWhichIsA("ImageLabel", true) or d:FindFirstChildWhichIsA("TextLabel", true)) then
                    groups[p] = groups[p] or {}
                    table.insert(groups[p], d)
                end
            end
        end
        local best = {}
        for _, list in pairs(groups) do
            if #list > #best then best = list end
        end
        table.sort(best, function(x, y) return x.AbsolutePosition.Y < y.AbsolutePosition.Y end)
        return best
    end

    -- 탭 마크（폰트변경·각종 가공 대상 제외）
    local function isTabMark(obj)
        local n = obj.Name
        if n == "SpiderMark" or n == "BWBolt" or n == "AnimeBolt" or n == "CrossIcon" then return true end
        for _, b in ipairs(tabButtons) do
            if obj == b or obj:IsDescendantOf(b) then return true end
        end
        return false
    end

    local function styleTabs()
        for _, b in ipairs(tabButtons) do
            if b.Parent then
                local active = (b == activeTabBtn)
                pcall(function()
                    b.Rotation = 0
                    b:SetAttribute("GalaxyDone", true)
                    b:SetAttribute("BWDone", true)
                    for _, d in ipairs(b:GetDescendants()) do
                        d:SetAttribute("GalaxyDone", true)
                        d:SetAttribute("BWDone", true)
                        if d:IsA("UIGradient") then
                            d:Destroy()
                        elseif d:IsA("GuiObject") and d.Rotation ~= 0 then
                            d.Rotation = 0
                        end
                        if d:IsA("ImageLabel") and d.Name ~= "SpiderMarkHidden" and b ~= spiderBtn then
                            d.ImageColor3 = Color3.new(1, 1, 1)
                        end
                    end
                    local g = b:FindFirstChildOfClass("UIGradient")
                    if g then g:Destroy() end

                    -- 열려 있는 탭：검은 배경 + 흰색 테두리、마크는 안에서 정지
                    b.BackgroundColor3 = Color3.new(0, 0, 0)
                    b.BackgroundTransparency = active and 0.1 or 1
                    local st = b:FindFirstChild("tyonnTabStroke")
                    if not st then
                        st = Instance.new("UIStroke")
                        st.Name = "tyonnTabStroke"
                        st.Color = Color3.new(1, 1, 1)
                        st.Thickness = 2
                        st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                        st.Parent = b
                    end
                    st.Enabled = active
                end)
            end
        end
    end

    local function initTabs()
        tabButtons = findTabButtons()
        if #tabButtons < 3 then return false end
        activeTabBtn = tabButtons[1]
        for _, b in ipairs(tabButtons) do
            b.Activated:Connect(function() activeTabBtn = b end)
        end
        -- 2번째 탭(탈것)의 마크를 🕷 에
        spiderBtn = tabButtons[2]
        pcall(function()
            for _, d in ipairs(spiderBtn:GetDescendants()) do
                if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                    d.ImageTransparency = 1
                    if not d:FindFirstChild("SpiderMark") then
                        local t = Instance.new("TextLabel")
                        t.Name = "SpiderMark"
                        t.BackgroundTransparency = 1
                        t.Size = UDim2.fromScale(1, 1)
                        t.Text = "🕷"
                        t.TextColor3 = Color3.new(1, 1, 1)
                        t.TextScaled = true
                        t.ZIndex = (d.ZIndex or 1) + 1
                        t.Parent = d
                    end
                    break
                end
            end
        end)
        return true
    end

    -- ===== 무늬（배경 오버레이） =====
    local patternLayer = nil
    local function findMainFrame()
        local root = getRoot()
        if not root then return nil end
        -- 사이드바를 포함한 가장 바깥쪽 창 프레임
        if #tabButtons > 0 then
            local cur = tabButtons[1]
            while cur and cur.Parent and cur.Parent ~= root do cur = cur.Parent end
            if cur and cur ~= tabButtons[1] and cur:IsA("GuiObject") then return cur end
        end
        local direct = Library.MainFrame
        if typeof(direct) == "Instance" and direct:IsA("GuiObject") then return direct end
        local best, bestArea = nil, 0
        local screen = root.AbsoluteSize
        for _, c in ipairs(root:GetChildren()) do
            if c:IsA("Frame") then
                local n = c.Name:lower()
                if not (n:find("notif") or n:find("keybind") or n:find("watermark") or n:find("tooltip") or n:find("modal")) then
                    local sz = c.AbsoluteSize
                    local a = sz.X * sz.Y
                    if sz.X < screen.X * 0.98 and sz.Y < screen.Y * 0.98 and a > bestArea then
                        best, bestArea = c, a
                    end
                end
            end
        end
        return best
    end

    local function line(parent, size, pos, rot, transp)
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.BackgroundColor3 = Color3.new(1, 1, 1)
        f.BackgroundTransparency = transp or 0.94
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Size = size
        f.Position = pos
        f.Rotation = rot or 0
        f.Active = false
        f.Parent = parent
        return f
    end

    local PATTERNS = {}
    PATTERNS["격자"] = function(layer)
        for i = 1, 19 do
            line(layer, UDim2.new(0, 1, 1, 0), UDim2.fromScale(i / 20, 0.5), 0)
        end
        for i = 1, 11 do
            line(layer, UDim2.new(1, 0, 0, 1), UDim2.fromScale(0.5, i / 12), 0)
        end
    end
    PATTERNS["도트"] = function(layer)
        for x = 1, 16 do
            for y = 1, 9 do
                local d = line(layer, UDim2.fromOffset(3, 3), UDim2.fromScale(x / 17, y / 10), 0, 0.88)
                local c = Instance.new("UICorner")
                c.CornerRadius = UDim.new(1, 0)
                c.Parent = d
            end
        end
    end
    PATTERNS["사선"] = function(layer)
        for i = -4, 22 do
            line(layer, UDim2.new(0, 2, 2, 0), UDim2.fromScale(i / 14, 0.5), 45, 0.93)
        end
    end
    PATTERNS["거미줄"] = function(layer)
        for i = 0, 11 do
            line(layer, UDim2.new(2, 0, 0, 1), UDim2.fromScale(0.5, 0.5), i * 15, 0.9)
        end
        for r = 1, 7 do
            local ring = Instance.new("Frame")
            ring.AnchorPoint = Vector2.new(0.5, 0.5)
            ring.Position = UDim2.fromScale(0.5, 0.5)
            ring.Size = UDim2.fromOffset(r * 110, r * 110)
            ring.BackgroundTransparency = 1
            ring.Active = false
            ring.Parent = layer
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(1, 0)
            c.Parent = ring
            local s = Instance.new("UIStroke")
            s.Color = Color3.new(1, 1, 1)
            s.Thickness = 1
            s.Transparency = 0.9
            s.Parent = ring
        end
    end
    PATTERNS["십자가"] = function(layer)
        for x = 1, 9 do
            for y = 1, 5 do
                local px, py = x / 10, y / 6
                line(layer, UDim2.fromOffset(2, 16), UDim2.fromScale(px, py), 0, 0.88)
                line(layer, UDim2.fromOffset(10, 2), UDim2.new(px, 0, py, -3), 0, 0.88)
            end
        end
    end

    local function setPattern(name)
        pcall(function()
            if patternLayer then patternLayer:Destroy() patternLayer = nil end
            if name == "없음" then
                Library:Notify({Title = "디자인", Description = "무늬: 없음", Time = 2})
                return
            end
            local gen = PATTERNS[name]
            local main = findMainFrame()
            if not gen or not main then
                Library:Notify({Title = "디자인", Description = "배경 프레임을 찾을 수 없었습니다", Time = 3})
                return
            end
            local layer = Instance.new("Frame")
            layer.Name = "tyonnPattern"
            layer.BackgroundTransparency = 1
            layer.BorderSizePixel = 0
            layer.Size = UDim2.fromScale(1, 1)
            layer.ClipsDescendants = true
            layer.ZIndex = 999
            layer.Active = false
            layer.Parent = main
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 10)
            corner.Parent = layer
            gen(layer)
            patternLayer = layer
            layer.Visible = (Library.Toggled ~= false) and main.Visible
            Library:Notify({Title = "디자인", Description = "무늬: " .. name, Time = 2})
        end)
    end

    -- ===== 폰트 =====
    local FONT_LIST = {
        {"표준 (Gotham)", Enum.Font.GothamBold},
        {"코드", Enum.Font.Code},
        {"SF 풍 (SciFi)", Enum.Font.SciFi},
        {"호러 (Creepster)", Enum.Font.Creepster},
        {"게임 (Arcade)", Enum.Font.Arcade},
        {"판타지", Enum.Font.Fantasy},
        {"손글씨 (Kalam)", Enum.Font.Kalam},
        {"팝 (Bangers)", Enum.Font.Bangers},
        {"굵은 글씨 (LuckiestGuy)", Enum.Font.LuckiestGuy},
        {"둥근 고딕 (Fredoka)", Enum.Font.FredokaOne},
        {"타자기", Enum.Font.SpecialElite},
        {"로보 (Michroma)", Enum.Font.Michroma},
    }
    local currentFont = nil
    local fontHooked = false
    local function applyFontTo(obj)
        if currentFont and (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
            if isTabMark(obj) then return end
            pcall(function() obj.Font = currentFont end)
        end
    end
    local function setFont(enumFont, label)
        currentFont = enumFont
        pcall(function()
            if Library.SetFont then Library:SetFont(Font.fromEnum(enumFont)) end
        end)
        pcall(function()
            if Library.Scheme then Library.Scheme.Font = Font.fromEnum(enumFont) end
        end)
        local root = getRoot()
        if root then
            for _, d in ipairs(root:GetDescendants()) do applyFontTo(d) end
            if not fontHooked then
                fontHooked = true
                root.DescendantAdded:Connect(function(d) task.defer(applyFontTo, d) end)
            end
        end
        Library:Notify({Title = "디자인", Description = "폰트: " .. label, Time = 2})
    end

    -- ===== UI（전부 버튼） =====
    local DarkGB = Tabs.Style:AddLeftGroupbox("🌑 어두움")
    DarkGB:AddLabel("허브의 어두움을 버튼으로 선택", true)
    DarkGB:AddButton({Text = "어두움", Func = function() applyDark("어두움") end})
    DarkGB:AddButton({Text = "매우 어두움", Func = function() applyDark("매우 어두움") end})
    DarkGB:AddButton({Text = "칠흑", Func = function() applyDark("칠흑") end})

    -- 셰이더／하늘리셋（자체 구현）
    local ShaderGB = Tabs.Style:AddRightGroupbox("🌤 셰이더")
    local function applyShader(name)
        local Sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky", Lighting)
        local Atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
        local cc = Lighting:FindFirstChild("tyonnShaderCC")
        if not cc then
            cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "tyonnShaderCC"
            cc.Parent = Lighting
        end
        local bloom = Lighting:FindFirstChild("tyonnShaderBloom")
        if not bloom then
            bloom = Instance.new("BloomEffect")
            bloom.Name = "tyonnShaderBloom"
            bloom.Parent = Lighting
        end
        cc.Enabled = true
        bloom.Enabled = true
        if name == "클리어" then
            Lighting.ClockTime = 14
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(140, 140, 150)
            Lighting.OutdoorAmbient = Color3.fromRGB(160, 160, 170)
            Lighting.FogEnd = 100000
            Atm.Density = 0.15; Atm.Haze = 0; Atm.Glare = 0
            cc.Saturation = 0.05; cc.Contrast = 0.05; cc.TintColor = Color3.new(1, 1, 1)
            bloom.Intensity = 0.3; bloom.Size = 24; bloom.Threshold = 1.2
            Sky.StarCount = 0
        elseif name == "석양" then
            Lighting.ClockTime = 17.8
            Lighting.Brightness = 1.6
            Lighting.Ambient = Color3.fromRGB(90, 50, 30)
            Lighting.OutdoorAmbient = Color3.fromRGB(120, 70, 40)
            Lighting.ColorShift_Top = Color3.fromRGB(255, 140, 60)
            Lighting.FogColor = Color3.fromRGB(255, 160, 90)
            Lighting.FogEnd = 600
            Atm.Density = 0.35; Atm.Color = Color3.fromRGB(255, 160, 80)
            Atm.Decay = Color3.fromRGB(255, 100, 40); Atm.Haze = 2; Atm.Glare = 0.4
            cc.Saturation = 0.2; cc.TintColor = Color3.fromRGB(255, 220, 190)
            bloom.Intensity = 0.6; bloom.Threshold = 0.9
        elseif name == "밤" then
            Lighting.ClockTime = 0.5
            Lighting.Brightness = 0.4
            Lighting.Ambient = Color3.fromRGB(20, 25, 40)
            Lighting.OutdoorAmbient = Color3.fromRGB(15, 18, 30)
            Lighting.FogColor = Color3.fromRGB(20, 25, 45)
            Lighting.FogEnd = 400
            Atm.Density = 0.4; Atm.Color = Color3.fromRGB(20, 30, 55)
            Atm.Haze = 1.5; Atm.Glare = 0.05
            Sky.StarCount = 4000
            cc.Saturation = -0.1; cc.Contrast = 0.1; cc.TintColor = Color3.fromRGB(180, 190, 255)
            bloom.Intensity = 0.4
        elseif name == "사이버" then
            Lighting.ClockTime = 2
            Lighting.Brightness = 1.2
            Lighting.Ambient = Color3.fromRGB(30, 10, 50)
            Lighting.OutdoorAmbient = Color3.fromRGB(20, 5, 40)
            Lighting.FogColor = Color3.fromRGB(40, 0, 60)
            Lighting.FogEnd = 350
            Atm.Density = 0.45; Atm.Color = Color3.fromRGB(80, 20, 120)
            Atm.Decay = Color3.fromRGB(0, 255, 180); Atm.Haze = 2.5
            Sky.StarCount = 2000
            cc.Saturation = 0.5; cc.Contrast = 0.25; cc.TintColor = Color3.fromRGB(200, 120, 255)
            bloom.Intensity = 1.2; bloom.Size = 40; bloom.Threshold = 0.7
        elseif name == "모래사장" then
            Lighting.ClockTime = 15
            Lighting.Brightness = 2.4
            Lighting.Ambient = Color3.fromRGB(180, 170, 140)
            Lighting.OutdoorAmbient = Color3.fromRGB(200, 190, 160)
            Lighting.FogColor = Color3.fromRGB(210, 225, 235)
            Lighting.FogEnd = 900
            Atm.Density = 0.22; Atm.Color = Color3.fromRGB(220, 235, 255)
            Atm.Decay = Color3.fromRGB(255, 200, 140); Atm.Haze = 1.1
            Sky.StarCount = 0
            cc.Saturation = 0.2; cc.TintColor = Color3.fromRGB(255, 245, 220)
            bloom.Intensity = 0.5
        elseif name == "오프" then
            cc.Enabled = false
            bloom.Enabled = false
            Lighting.FogEnd = 100000
            Atm.Density = 0.3; Atm.Haze = 0
        end
        Library:Notify({Title="셰이더", Description=name.." 을 적용했습니다", Time=2})
    end
    ShaderGB:AddButton({Text = "☀ 클리어", Func = function() applyShader("클리어") end})
    ShaderGB:AddButton({Text = "🌅 석양", Func = function() applyShader("석양") end})
    ShaderGB:AddButton({Text = "🌙 밤", Func = function() applyShader("밤") end})
    ShaderGB:AddButton({Text = "💜 사이버", Func = function() applyShader("사이버") end})
    ShaderGB:AddButton({Text = "🏖 모래사장", Func = function() applyShader("모래사장") end})
    ShaderGB:AddButton({Text = "오프", Func = function() applyShader("오프") end})

    local PatGB = Tabs.Style:AddLeftGroupbox("🕸 배경 무늬")
    PatGB:AddButton({Text = "격자", Func = function() setPattern("격자") end})
    PatGB:AddButton({Text = "도트", Func = function() setPattern("도트") end})
    PatGB:AddButton({Text = "사선", Func = function() setPattern("사선") end})
    PatGB:AddButton({Text = "거미줄", Func = function() setPattern("거미줄") end})
    PatGB:AddButton({Text = "십자가", Func = function() setPattern("십자가") end})
    PatGB:AddButton({Text = "무늬 없음", Func = function() setPattern("없음") end})

    local FontGB = Tabs.Style:AddRightGroupbox("🔤 폰트 변경")
    FontGB:AddLabel("누르면 전체 UI 폰트가 바뀝니다", true)
    for _, f in ipairs(FONT_LIST) do
        local label, enumFont = f[1], f[2]
        local b = FontGB:AddButton({Text = label, Func = function() setFont(enumFont, label) end})
        pcall(function()
            if b and b.Base then b.Base.Font = enumFont end
        end)
    end

    -- 실행후：탭 감지 → 무늬（거미줄）→ 감시 루프
    task.spawn(function()
        for _ = 1, 8 do
            task.wait(1)
            if initTabs() then break end
        end
        setPattern("거미줄")
        while not Library.Unloaded do
            task.wait(0.15)
            styleTabs()
            -- 허브를 닫으면 무늬도 숨김 / 열면 표시
            if patternLayer and patternLayer.Parent then
                local vis = true
                if Library.Toggled ~= nil then vis = Library.Toggled end
                local m = patternLayer.Parent
                if m:IsA("GuiObject") and not m.Visible then vis = false end
                patternLayer.Visible = vis
            end
        end
    end)
end

-- ------------------------------------------------------------
-- 🕷 탈것허브 v3（완전 교체）
-- Spider / Spider8 / Crab / Snake / Centipede / Tank / Car / Bird / 막대인간 / 거인V2
-- 전부 버튼식 + 완성 미터 + 사용 장난감 목록 (사진 포함)
-- ------------------------------------------------------------
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer

    local function notify(msg)
        pcall(function() Library:Notify({Title = "탈것", Description = msg, Time = 3}) end)
    end

    -- 조정 값 (버튼으로 증감)
    local Options = {
        Speed       = {Value = 18},
        Height      = {Value = 1.4},
        Wave        = {Value = 2.0},
        StepHeight  = {Value = 2.0},
        Lift        = {Value = 0},
        PlankHeight = {Value = 0},
        MimicOffset = {Value = 10},
    }

    local function claimPart(part)
        if not part or not part:IsA("BasePart") then return end
        pcall(function() part:SetNetworkOwner(LocalPlayer) end)
        pcall(function()
            local GE = ReplicatedStorage:FindFirstChild("GrabEvents")
            local setOwner = GE and GE:FindFirstChild("SetNetworkOwner")
            if setOwner then setOwner:FireServer(part, part.CFrame) end
        end)
        pcall(function()
            part.CanCollide = false
            part.CanTouch = false
            part.Massless = true
            part.Anchored = false
            part.AssemblyLinearVelocity = Vector3.zero
            part.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    local function attachPhysics(part)
        claimPart(part)
        local oldBP = part:FindFirstChildOfClass("BodyPosition")
        local oldBG = part:FindFirstChildOfClass("BodyGyro")
        if oldBP then oldBP:Destroy() end
        if oldBG then oldBG:Destroy() end
        local BP = Instance.new("BodyPosition")
        BP.Name = "tyonnBP"
        BP.P = 120000
        BP.D = 2500
        BP.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        BP.Position = part.Position
        BP.Parent = part
        local BG = Instance.new("BodyGyro")
        BG.Name = "tyonnBG"
        BG.P = 120000
        BG.D = 2500
        BG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        BG.CFrame = part.CFrame
        BG.Parent = part
        return BG, BP
    end

    local function prepToy(model)
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") then claimPart(p) end
        end
    end

    local function getPrimaryPart(model)
        if model.PrimaryPart then return model.PrimaryPart end
        for _, c in ipairs(model:GetChildren()) do
            if c:IsA("BasePart") then return c end
        end
        for _, c in ipairs(model:GetDescendants()) do
            if c:IsA("BasePart") then return c end
        end
        return nil
    end

    local function getToyFolder()
        return Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
    end

    local TOY_ALIASES = {
        LadderLightBrown = {"LadderLightBrown", "Ladder", "LadderBrown"},
        PalletLightBrown = {"PalletLightBrown", "Pallet", "PalletBrown"},
        GlassBoxGray = {"GlassBoxGray", "GlassBox", "GrayGlassBox"},
    }

    local function nameMatches(objName, wanted)
        if objName == wanted then return true end
        local aliases = TOY_ALIASES[wanted]
        if aliases then
            for _, a in ipairs(aliases) do
                if objName == a then return true end
            end
        end
        local lower, w = string.lower(objName), string.lower(wanted)
        if lower:find(w, 1, true) then return true end
        if w:find("ladder") and lower:find("ladder") then return true end
        if w:find("pallet") and lower:find("pallet") then return true end
        if w:find("glass") and lower:find("glass") then return true end
        return false
    end

    local function rawSpawnToy(name, cf)
        local MenuToys = ReplicatedStorage:WaitForChild("MenuToys", 8)
        if not MenuToys then return nil end
        local spawnFn = MenuToys:FindFirstChild("SpawnToyRemoteFunction")
        if not spawnFn then return nil end
        local before = {}
        local folder = getToyFolder()
        if folder then
            for _, c in ipairs(folder:GetChildren()) do before[c] = true end
        end
        pcall(function()
            spawnFn:InvokeServer(name, cf, Vector3.new(0, 34, 0))
        end)
        for _ = 1, 80 do
            task.wait(0.04)
            folder = getToyFolder()
            if folder then
                for _, c in ipairs(folder:GetChildren()) do
                    if not before[c] and nameMatches(c.Name, name) then
                        return c
                    end
                end
            end
        end
        -- 1개만 신규라면 채택
        folder = getToyFolder()
        if folder then
            local only, n = nil, 0
            for _, c in ipairs(folder:GetChildren()) do
                if not before[c] then n += 1; only = c end
            end
            if n == 1 then return only end
        end
        return nil
    end

    local function destroyToy(model)
        pcall(function()
            local ev = ReplicatedStorage:FindFirstChild("MenuToys") and ReplicatedStorage.MenuToys:FindFirstChild("DestroyToy")
            if ev then ev:FireServer(model) end
        end)
    end

    local function buildCorrection(size)
        local a = {{1, size.X}, {2, size.Y}, {3, size.Z}}
        table.sort(a, function(x, y) return x[2] > y[2] end)
        local longI, midI, thinI = a[1][1], a[2][1], a[3][1]
        local imgs = {}
        imgs[longI] = Vector3.new(0, 0, -1)
        imgs[midI] = Vector3.new(1, 0, 0)
        imgs[thinI] = Vector3.new(0, 1, 0)
        if imgs[1]:Cross(imgs[2]):Dot(imgs[3]) < 0 then
            imgs[midI] = -imgs[midI]
        end
        return CFrame.fromMatrix(Vector3.zero, imgs[1], imgs[2], imgs[3]), a[1][2], a[2][2], a[3][2]
    end

    local function buildCorrectionVertical(size)
        local a = {{1, size.X}, {2, size.Y}, {3, size.Z}}
        table.sort(a, function(x, y) return x[2] > y[2] end)
        local longI, midI, thinI = a[1][1], a[2][1], a[3][1]
        local imgs = {}
        imgs[longI] = Vector3.new(0, 1, 0)
        imgs[midI] = Vector3.new(1, 0, 0)
        imgs[thinI] = Vector3.new(0, 0, -1)
        if imgs[1]:Cross(imgs[2]):Dot(imgs[3]) < 0 then
            imgs[midI] = -imgs[midI]
        end
        return CFrame.fromMatrix(Vector3.zero, imgs[1], imgs[2], imgs[3]), a[1][2], a[2][2], a[3][2]
    end

    local function makeRec(model, vertical)
        local part = getPrimaryPart(model)
        if not part then return nil end
        prepToy(model)
        local bbCF, bbSize = model:GetBoundingBox()
        local rel = part.CFrame:ToObjectSpace(bbCF)
        local corr, longS, midS, thinS
        if vertical then
            corr, longS, midS, thinS = buildCorrectionVertical(bbSize)
        else
            corr, longS, midS, thinS = buildCorrection(bbSize)
        end
        local BG, BP = attachPhysics(part)
        return {
            model = model, part = part, bp = BP, bg = BG,
            relInv = rel:Inverse(), corr = corr,
            long = longS, mid = midS, thin = thinS,
            startCF = part.CFrame,
        }
    end

    local function applyRec(rec, cf, alpha)
        if not rec or not rec.part or not rec.part.Parent then return false end
        if not rec.bp or not rec.bp.Parent or not rec.bg or not rec.bg.Parent then
            rec.bg, rec.bp = attachPhysics(rec.part)
        end
        local target = cf * rec.relInv
        if alpha and alpha < 1 then
            target = rec.startCF:Lerp(target, alpha)
        end
        -- BodyPosition + 강제CFrame（조립확실화）
        pcall(function()
            local primary = rec.part
            local oldCF = primary.CFrame
            if rec.bp and rec.bp.Parent then rec.bp.Position = target.Position end
            if rec.bg and rec.bg.Parent then rec.bg.CFrame = target end
            primary.CFrame = target
            primary.AssemblyLinearVelocity = Vector3.zero
            primary.AssemblyAngularVelocity = Vector3.zero
            if rec.model then
                for _, p in ipairs(rec.model:GetDescendants()) do
                    if p:IsA("BasePart") and p ~= primary then
                        local rel = oldCF:ToObjectSpace(p.CFrame)
                        p.CFrame = target * rel
                        p.AssemblyLinearVelocity = Vector3.zero
                        p.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end
        end)
        return true
    end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    local function groundAt(x, y, z, fallback)
        local ignore = {}
        if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
        local f = getToyFolder()
        if f then table.insert(ignore, f) end
        rayParams.FilterDescendantsInstances = ignore
        local r = Workspace:Raycast(Vector3.new(x, y + 100, z), Vector3.new(0, -1200, 0), rayParams)
        if r then return r.Position.Y end
        return fallback or (y - 5)
    end

    local function releaseCharacter()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum then hum.AutoRotate = true; hum.PlatformStand = false end
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end


    -- ===== 모드 정보（사용장난감와 개수） =====
    local TOY_INFO = {
        PalletLightBrown = {jp = "판 (팔레트)", emoji = "🟫"},
        LadderLightBrown = {jp = "사다리",         emoji = "🪜"},
        GlassBoxGray     = {jp = "유리 박스 (그레이)", emoji = "🔲"},
    }
    local MODE_ORDER = {"Spider", "Spider8", "Crab", "Snake", "Centipede", "Tank", "Car", "Bird", "막대인간", "거인V2"}
    local MODE_INFO = {
        Spider    = {icon = "🕷", jp = "거미",     toys = {{"PalletLightBrown", 1, "몸통"}, {"LadderLightBrown", 12, "다리 6개×2"}}},
        Spider8   = {icon = "🕸", jp = "거미 8다리", toys = {{"PalletLightBrown", 1, "몸통"}, {"LadderLightBrown", 16, "다리 8개×2"}}},
        Crab      = {icon = "🦀", jp = "게",     toys = {{"PalletLightBrown", 1, "등딱지"}, {"LadderLightBrown", 12, "다리 4개×2 + 집게 2×2"}}},
        Snake     = {icon = "🐍", jp = "스네이크", toys = {{"GlassBoxGray", 1, "머리"}, {"PalletLightBrown", 7, "몸통"}, {"LadderLightBrown", 7, "등"}}},
        Centipede = {icon = "🐛", jp = "지네",   toys = {{"PalletLightBrown", 4, "몸통"}, {"LadderLightBrown", 12, "다리"}}},
        Tank      = {icon = "🛡", jp = "전차",     toys = {{"PalletLightBrown", 3, "차체 + 사이드2"}, {"GlassBoxGray", 1, "포탑"}, {"LadderLightBrown", 1, "포신"}}},
        Car       = {icon = "🚗", jp = "차",       toys = {{"PalletLightBrown", 1, "차체"}, {"GlassBoxGray", 4, "타이어"}}},
        Bird      = {icon = "🕊", jp = "새",       toys = {{"PalletLightBrown", 5, "몸 + 날개 4"}, {"GlassBoxGray", 1, "머리"}}},
        ["막대인간"] = {icon = "🧍", jp = "막대인간",   toys = {{"GlassBoxGray", 1, "머리"}, {"LadderLightBrown", 9, "척추 1 + 사지 8"}}},
        ["거인V2"] = {icon = "🗿", jp = "거인V2",   toys = {{"GlassBoxGray", 10, "머리 + 몸통 + 사지8"}}},
    }
    local function totalToys(info)
        local n = 0
        for _, t in ipairs(info.toys) do n += t[2] end
        return n
    end

    -- ===== 완성미터 =====
    local function getGuiParent()
        local ok, h = pcall(function() return gethui and gethui() end)
        if ok and h then return h end
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    local Progress = {active = false, done = 0, total = 1, mode = nil}
    local Meter = { gui = nil, title = nil, pct = nil, fill = nil }
    local progLabel = nil -- 탭 내 라벨（UI 생성 후에 설정）

    local function bar(frac)
        local n = 10
        local f = math.floor(frac * n + 0.5)
        return string.rep("▰", f) .. string.rep("▱", n - f)
    end

    local function ensureMeter()
        if Meter.gui ~= nil and Meter.gui.Parent then return end
        local gui = Instance.new("ScreenGui")
        gui.Name = "TyonnBuildMeter"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 50
        gui.Enabled = false
        gui.Parent = getGuiParent()

        local box = Instance.new("Frame")
        box.Size = UDim2.fromOffset(340, 56)
        box.Position = UDim2.new(0.5, -170, 0, 18)
        box.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        box.BackgroundTransparency = 0.1
        box.BorderSizePixel = 0
        box.Parent = gui
        Instance.new("UICorner", box).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke", box)
        st.Color = Color3.fromRGB(255, 255, 255)
        st.Thickness = 1.5
        st.Transparency = 0.35

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.Size = UDim2.new(1, -90, 0, 22)
        title.Position = UDim2.fromOffset(22, 6)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextColor3 = Color3.fromRGB(255, 255, 255)
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = ""
        title.Parent = box

        local pct = Instance.new("TextLabel")
        pct.BackgroundTransparency = 1
        pct.Size = UDim2.fromOffset(70, 22)
        pct.Position = UDim2.new(1, -92, 0, 6)
        pct.Font = Enum.Font.GothamBold
        pct.TextSize = 14
        pct.TextColor3 = Color3.fromRGB(255, 255, 255)
        pct.TextXAlignment = Enum.TextXAlignment.Right
        pct.Text = "0%"
        pct.Parent = box

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, -44, 0, 10)
        track.Position = UDim2.fromOffset(22, 36)
        track.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
        track.BorderSizePixel = 0
        track.Parent = box
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(0, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        fill.BorderSizePixel = 0
        fill.Parent = track
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

        Meter.gui, Meter.title, Meter.pct, Meter.fill = gui, title, pct, fill
    end

    local function setMeter(frac, text)
        frac = math.clamp(frac, 0, 1)
        ensureMeter()
        Meter.gui.Enabled = true
        Meter.title.Text = text
        Meter.pct.Text = math.floor(frac * 100 + 0.5) .. "%"
        TweenService:Create(Meter.fill, TweenInfo.new(0.2), {Size = UDim2.new(frac, 0, 1, 0)}):Play()
        if progLabel then
            pcall(function()
                progLabel:SetText(string.format("진행: %s %d%%", bar(frac), math.floor(frac * 100 + 0.5)))
            end)
        end
    end

    local meterToken = 0
    local function hideMeterLater(sec)
        meterToken += 1
        local my = meterToken
        task.delay(sec, function()
            if my == meterToken and Meter.gui then Meter.gui.Enabled = false end
        end)
    end

    local function progressStep()
        if not Progress.active then return end
        Progress.done += 1
        local info = MODE_INFO[Progress.mode or State.Mode]
        setMeter(Progress.done / math.max(Progress.total, 1),
            string.format("🔨 %s 조립 중 %d/%d", info and info.jp or "", Progress.done, Progress.total))
    end

    -- 장난감 꺼내기 (매번 흩어진 위치에 배치 + 미터 업데이트)
    local spawnCounter = 0
    local function spawnToy(name, cf)
        spawnCounter += 1
        local a = spawnCounter * 2.399963
        local r = 5 + (spawnCounter % 6) * 3
        local m = rawSpawnToy(name, cf * CFrame.new(math.cos(a) * r, 0, math.sin(a) * r))
        progressStep()
        return m
    end

-- ===================== 모드 판정 =====================
local M_STICK = "막대인간"
local M_GIANT = "거인V2"
local function isMimic(m) return m == M_STICK or m == M_GIANT end
local function isSpiderLike(m) return m == "Spider" or m == "Spider8" or m == "Crab" end

-- ===================== 자신의 포즈 가져오기 (R15 / R6 모두 대응) =====================
local function getPose(char)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	if not hrp or not head then return nil end
	local function att(part, name)
		if not part then return nil end
		local a = part:FindFirstChild(name)
		if a and a:IsA("Attachment") then return a.WorldPosition end
		return part.Position
	end
	local P = {limbs = {}, headPos = head.Position, headRot = head.CFrame.Rotation}
	local ut = char:FindFirstChild("UpperTorso")
	if ut then
		local lt = char:FindFirstChild("LowerTorso") or hrp
		P.torsoCF = ut.CFrame
		P.hip = lt.Position
		P.neck = att(ut, "NeckRigAttachment")
		for _, s in ipairs({"Left", "Right"}) do
			local ua, la, hd = char:FindFirstChild(s .. "UpperArm"), char:FindFirstChild(s .. "LowerArm"), char:FindFirstChild(s .. "Hand")
			local ul, ll, ft = char:FindFirstChild(s .. "UpperLeg"), char:FindFirstChild(s .. "LowerLeg"), char:FindFirstChild(s .. "Foot")
			if not (ua and la and hd and ul and ll and ft) then return nil end
			P.limbs[s .. "Arm"] = {root = att(ua, s .. "ShoulderRigAttachment"), mid = att(la, s .. "ElbowRigAttachment"), tip = att(hd, s .. "WristRigAttachment")}
			P.limbs[s .. "Leg"] = {root = att(ul, s .. "HipRigAttachment"), mid = att(ll, s .. "KneeRigAttachment"), tip = att(ft, s .. "AnkleRigAttachment")}
		end
	else
		local t = char:FindFirstChild("Torso")
		if not t then return nil end
		P.torsoCF = t.CFrame
		P.hip = t.CFrame:PointToWorldSpace(Vector3.new(0, -1, 0))
		P.neck = t.CFrame:PointToWorldSpace(Vector3.new(0, 1, 0))
		for _, s in ipairs({"Left", "Right"}) do
			local arm, leg = char:FindFirstChild(s .. " Arm"), char:FindFirstChild(s .. " Leg")
			if not (arm and leg) then return nil end
			P.limbs[s .. "Arm"] = {root = arm.CFrame:PointToWorldSpace(Vector3.new(0, 1, 0)), mid = arm.Position, tip = arm.CFrame:PointToWorldSpace(Vector3.new(0, -1, 0))}
			P.limbs[s .. "Leg"] = {root = leg.CFrame:PointToWorldSpace(Vector3.new(0, 1, 0)), mid = leg.Position, tip = leg.CFrame:PointToWorldSpace(Vector3.new(0, -1, 0))}
		end
	end
	if not (P.neck and P.hip) or (P.neck - P.hip).Magnitude < 0.01 then return nil end
	return P
end

-- ===================== 상태 =====================
local State = {
	Mode = "Spider",
	Building = false,
	Ready = false,
	Riding = false,
	PickingUp = false,
	PickupPhase = 0,
	PickupTimer = 0,
	PickupTarget = nil,
	Pos = Vector3.zero,
	Yaw = 0,
	Time = 0,
	StartTime = 0,
	Conn = nil,
	Head = nil,
	Plank = nil,
	Planks = {},
	Segments = {},
	Ladders = {},
	Legs = {},
	SegmentPositions = {},
	L = 5,
	SegLen = 4.2,
	-- Tank / Car
	Body = nil,
	Turret = nil,
	Cannon = nil,
	Sides = {},
	Wheels = {},
}

local function stopLoop()
	if State.Conn then
		State.Conn:Disconnect()
		State.Conn = nil
	end
end

local function cleanup(destroyToys)
	stopLoop()
	State.Riding = false
	State.PickingUp = false
	releaseCharacter()

	local recs = {}
	if State.Head then table.insert(recs, State.Head) end
	if State.Plank then table.insert(recs, State.Plank) end
	if State.Body then table.insert(recs, State.Body) end
	if State.Turret then table.insert(recs, State.Turret) end
	if State.Cannon then table.insert(recs, State.Cannon) end
	for _, p in ipairs(State.Planks) do table.insert(recs, p) end
	for _, s in ipairs(State.Segments) do table.insert(recs, s) end
	for _, l in ipairs(State.Ladders) do table.insert(recs, l) end
	for _, leg in ipairs(State.Legs) do
		if leg.up then table.insert(recs, leg.up) end
		if leg.low then table.insert(recs, leg.low) end
	end
	for _, s in ipairs(State.Sides) do table.insert(recs, s) end
	for _, w in ipairs(State.Wheels) do table.insert(recs, w) end

	for _, rec in ipairs(recs) do
		pcall(function()
			if rec.bp then rec.bp:Destroy() end
			if rec.bg then rec.bg:Destroy() end
		end)
		if destroyToys and rec.model then destroyToy(rec.model) end
	end

	State.Head = nil
	State.Plank = nil
	State.Body = nil
	State.Turret = nil
	State.Cannon = nil
	State.Planks = {}
	State.Segments = {}
	State.Ladders = {}
	State.Legs = {}
	State.Sides = {}
	State.Wheels = {}
	State.SegmentPositions = {}
	State.Ready = false
end

local function groupMoving(legs, group)
	for _, l in ipairs(legs) do
		if l.group == group and l.stepping then return true end
	end
	return false
end


-- ===================== 막대인간 / 거인V2：자신의 움직임 따라하기 =====================
local function mimicFrame(dt)
	local S = State
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not S.Body or not S.Head or #S.Legs < 4 then return end
	local pose = getPose(char)
	if not pose then return end

	local alpha = 1
	if S.StartTime > 0 then
		local a = math.clamp((os.clock() - S.StartTime) / 0.8, 0, 1)
		alpha = 1 - (1 - a)^3
	end

	local lift = (Options.Lift and Options.Lift.Value) or 0
	local offset = (Options.MimicOffset and Options.MimicOffset.Value) or 10

	local rightFlat = hrp.CFrame.RightVector * Vector3.new(1, 0, 1)
	if rightFlat.Magnitude < 0.01 then rightFlat = Vector3.xAxis end
	local baseXZ = hrp.Position + rightFlat.Unit * offset

	local gyChar = groundAt(hrp.Position.X, hrp.Position.Y, hrp.Position.Z, hrp.Position.Y - 3)
	local gyFig = groundAt(baseXZ.X, hrp.Position.Y, baseXZ.Z, gyChar)

	-- 다리 길이 비율 (세로 방향 스케일)
	local legChar, legFig = 0, 0
	for _, leg in ipairs(S.Legs) do
		if leg.limb == "LeftLeg" then
			local pd = pose.limbs.LeftLeg
			legChar = (pd.mid - pd.root).Magnitude + (pd.tip - pd.mid).Magnitude
			legFig = leg.up.long * 0.95 + leg.low.long * 0.95
		end
	end
	if legChar < 0.1 then return end
	local k = legFig / legChar

	local hipF = Vector3.new(baseXZ.X, gyFig + lift + (pose.hip.Y - gyChar) * k, baseXZ.Z)
	local spineDir = (pose.neck - pose.hip).Unit
	local spineLen = S.Body.long * 0.95
	local neckF = hipF + spineDir * spineLen

	-- 몸통
	local c = hipF + spineDir * spineLen / 2
	local bodyCF = CFrame.lookAt(c, c + spineDir, -pose.torsoCF.LookVector)
	applyRec(S.Body, bodyCF * S.Body.corr, alpha)

	-- 머리
	local headF = neckF + (pose.headPos - pose.neck) * k
	applyRec(S.Head, (CFrame.new(headF) * pose.headRot) * S.Head.corr, alpha)

	-- 사지 (뼈 방향을 그대로 복사)
	for _, leg in ipairs(S.Legs) do
		local pd = pose.limbs[leg.limb]
		if pd then
			local rootF
			if leg.kind == "arm" then
				rootF = neckF + (pd.root - pose.neck) * k
			else
				rootF = hipF + (pd.root - pose.hip) * k
			end
			local d1, d2 = pd.mid - pd.root, pd.tip - pd.mid
			local u1 = d1.Magnitude > 1e-3 and d1.Unit or Vector3.new(0, -1, 0)
			local u2 = d2.Magnitude > 1e-3 and d2.Unit or u1
			local len1, len2 = leg.up.long * 0.95, leg.low.long * 0.95
			local mid = rootF + u1 * len1
			local tip = mid + u2 * len2
			applyRec(leg.up, CFrame.lookAt((rootF + mid) / 2, mid) * leg.up.corr, alpha)
			applyRec(leg.low, CFrame.lookAt((mid + tip) / 2, tip) * leg.low.corr, alpha)
		end
	end
end

-- ===================== 프레임 =====================
local function frame(dt)
	local S = State
	if not S.Ready then return end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	S.Time += dt
	local speed = (Options.Speed and Options.Speed.Value) or 18
	local height = (Options.Height and Options.Height.Value) or 1.4
	local wave = (Options.Wave and Options.Wave.Value) or 2.0
	local stepH = (Options.StepHeight and Options.StepHeight.Value) or 2.0
	local lift = (Options.Lift and Options.Lift.Value) or 0
	if not isSpiderLike(S.Mode) then height = height + lift end

	if isMimic(S.Mode) then
		mimicFrame(dt)
		return
	end

	if S.PickingUp then
		S.PickupTimer += dt
		if not S.PickupTarget and hrp then S.PickupTarget = hrp.Position end
		local target = S.PickupTarget
		if not target then return end

		local flat = (S.Pos - target) * Vector3.new(1, 0, 1)
		local dist = flat.Magnitude

		if S.PickupPhase == 0 then
			if dist > 10 then
				local dir = flat.Unit
				S.Pos = S.Pos + dir * math.min(speed * 1.6 * dt, dist)
				S.Yaw = math.atan2(-dir.X, -dir.Z)
			else
				S.PickupPhase = 1
				S.PickupTimer = 0
			end
		elseif S.PickupPhase == 1 then
			if S.Mode == "Snake" then
				local up = target + Vector3.new(0, 18, 0)
				S.Pos = S.Pos:Lerp(up, math.min(1, dt * 4))
				if S.PickupTimer > 1.0 then
					S.PickupPhase = 2
					S.PickupTimer = 0
				end
			else
				local up = target + Vector3.new(0, 3.8, 0)
				S.Pos = S.Pos:Lerp(up, math.min(1, dt * 3.5))
				if S.PickupTimer > 1.15 then
					S.PickingUp = false
					S.PickupPhase = 0
					S.Riding = true
					notify("태웠습니다!")
				end
			end
		elseif S.PickupPhase == 2 and S.Mode == "Snake" then
			local dive = target + Vector3.new(0, 2.4, 0)
			S.Pos = S.Pos:Lerp(dive, math.min(1, dt * 5.5))
			if (S.Pos - dive).Magnitude < 2 or S.PickupTimer > 0.75 then
				S.PickingUp = false
				S.PickupPhase = 0
				S.Riding = true
				notify("삼켰습니다!")
			end
		end
	else
		local move = Vector3.zero
		if S.Riding and hum then
			local md = hum.MoveDirection
			move = Vector3.new(md.X, 0, md.Z)
			if move.Magnitude > 0.05 then move = move.Unit end
		end
		if move.Magnitude > 0 then
			S.Pos = S.Pos + move * speed * dt
			local targetYaw = math.atan2(-move.X, -move.Z)
			local diff = (targetYaw - S.Yaw + math.pi) % (2 * math.pi) - math.pi
			S.Yaw = S.Yaw + diff * math.min(1, dt * 8)
		end
	end

	if not (S.PickingUp and S.PickupPhase >= 1) then
		local gy = groundAt(S.Pos.X, S.Pos.Y, S.Pos.Z, S.Pos.Y - height)
		S.Pos = Vector3.new(S.Pos.X, S.Pos.Y + (gy + height - S.Pos.Y) * math.min(1, dt * 10), S.Pos.Z)
	end

	local bodyCF = CFrame.new(S.Pos) * CFrame.Angles(0, S.Yaw, 0)
	local alpha = 1
	if S.StartTime > 0 then
		local a = math.clamp((os.clock() - S.StartTime) / 0.8, 0, 1)
		alpha = 1 - (1 - a)^3
	end

	-- ========== 모드별 ==========
	if isSpiderLike(S.Mode) then
		if not S.Plank then return end
		local plankLift = math.min((Options.PlankHeight and Options.PlankHeight.Value) or 0, S.L * 1.35)
		bodyCF = bodyCF * CFrame.new(0, plankLift, 0)
		applyRec(S.Plank, bodyCF * S.Plank.corr, alpha)

		local L = S.L
		local hb = L * height
		local stepTime = math.clamp(L * 0.85 / math.max(speed, 1), 0.14, 0.38)

		for _, leg in ipairs(S.Legs) do
			if leg.claw then
				local o = math.sin(S.Time * 3) * 0.5
				leg.foot = bodyCF:PointToWorldSpace(Vector3.new(leg.side * (S.Plank.mid * 0.3 + L * 0.25 + o * L * 0.5), L * 0.2, -(S.Plank.long / 2 + L * 1.2)))
				continue
			end
			local restW = bodyCF:PointToWorldSpace(leg.restLocal)
			local rgy = groundAt(restW.X, restW.Y, restW.Z, restW.Y - hb)
			restW = Vector3.new(restW.X, rgy, restW.Z)
			if not leg.planted then leg.planted = restW; leg.foot = restW end

			if leg.stepping then
				leg.t = leg.t + dt / stepTime
				local k = math.min(leg.t, 1)
				leg.foot = leg.from:Lerp(leg.to, k) + Vector3.new(0, math.sin(k * math.pi) * stepH, 0)
				if leg.t >= 1 then
					leg.stepping = false
					leg.planted = leg.to
					leg.foot = leg.to
				end
			else
				leg.foot = leg.planted
				local d = (restW - leg.planted) * Vector3.new(1, 0, 1)
				if d.Magnitude > L * 0.65 and not groupMoving(S.Legs, leg.group) then
					leg.stepping = true
					leg.t = 0
					leg.from = leg.planted
					leg.to = restW + bodyCF.LookVector * L * 0.4
				end
			end
		end

		for _, leg in ipairs(S.Legs) do
			local hip = bodyCF:PointToWorldSpace(leg.hipLocal)
			local v = leg.foot - hip
			local D = math.min(v.Magnitude, L * 1.95)
			local u = v.Unit
			local half = D / 2
			local h = math.sqrt(math.max(L * L - half * half, 0))
			local n = Vector3.yAxis - u * Vector3.yAxis:Dot(u)
			if n.Magnitude < 1e-3 then n = bodyCF:VectorToWorldSpace(Vector3.new(leg.side, 0, 0)) end
			n = n.Unit
			local knee = hip + v / 2 + n * h
			local c1 = (hip + knee) / 2
			local c2 = (knee + leg.foot) / 2
			applyRec(leg.up, CFrame.lookAt(c1, knee) * leg.up.corr, alpha)
			applyRec(leg.low, CFrame.lookAt(c2, leg.foot) * leg.low.corr, alpha)
		end

		if S.Riding and hrp and hum and not S.PickingUp then
			local rideY = S.Plank.thin / 2 + hum.HipHeight + hrp.Size.Y / 2
			hum.AutoRotate = false
			hrp.CFrame = bodyCF * CFrame.new(0, rideY, 0)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end

	elseif S.Mode == "Bird" then
		if not S.Plank or not S.Head then return end
		local bob = math.sin(S.Time * 2) * 0.6
		local bCF = bodyCF * CFrame.new(0, bob, 0)
		applyRec(S.Plank, bCF * S.Plank.corr, alpha)
		applyRec(S.Head, bCF * CFrame.new(0, S.Plank.thin * 0.5 + 0.4, -(S.Plank.long * 0.5 + S.Head.long * 0.4)) * S.Head.corr, alpha)

		local flap = math.sin(S.Time * 5)
		for _, w in ipairs(S.Legs) do
			local a = flap * 0.7
			local b = flap * 0.7 * 1.3 - 0.35
			local root = bCF:PointToWorldSpace(Vector3.new(w.side * S.Plank.mid / 2, 0, 0))
			local d1 = bCF:VectorToWorldSpace(Vector3.new(w.side * math.cos(a), math.sin(a), 0))
			local d2 = bCF:VectorToWorldSpace(Vector3.new(w.side * math.cos(b), math.sin(b), 0))
			local l1, l2 = w.up.long * 0.95, w.low.long * 0.95
			local elbow = root + d1 * l1
			local tip = elbow + d2 * l2
			applyRec(w.up, CFrame.lookAt(root + d1 * l1 / 2, elbow) * w.up.corr, alpha)
			applyRec(w.low, CFrame.lookAt(elbow + d2 * l2 / 2, tip) * w.low.corr, alpha)
		end

		if S.Riding and hrp and hum and not S.PickingUp then
			local rideY = S.Plank.thin / 2 + hum.HipHeight + hrp.Size.Y / 2
			hum.AutoRotate = false
			hrp.CFrame = bCF * CFrame.new(0, rideY, 0)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end

	elseif S.Mode == "Snake" then
		if not S.Head or #S.Segments == 0 then return end
		applyRec(S.Head, bodyCF * S.Head.corr, alpha)

		S.SegmentPositions[0] = S.Pos
		local prevPos = S.Pos
		for i, seg in ipairs(S.Segments) do
			local desired = S.SegLen
			local current = S.SegmentPositions[i] or (prevPos - bodyCF.LookVector * desired)
			local toPrev = prevPos - current
			if toPrev.Magnitude < 0.1 then toPrev = -bodyCF.LookVector end
			local dir = toPrev.Unit
			local targetPos = prevPos - dir * desired
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local w = math.sin(S.Time * 2.4 - i * 0.55) * wave * (0.4 + i / #S.Segments * 0.6)
			targetPos = targetPos + side * w
			local gy = groundAt(targetPos.X, targetPos.Y, targetPos.Z, targetPos.Y - height)
			targetPos = Vector3.new(targetPos.X, gy + height * 0.9, targetPos.Z)
			current = current:Lerp(targetPos, math.min(1, dt * 12))
			S.SegmentPositions[i] = current
			local look = (prevPos - current)
			if look.Magnitude < 0.05 then look = dir end
			local segCF = CFrame.lookAt(current, current + look.Unit)
			applyRec(seg, segCF * seg.corr, alpha)
			if S.Ladders[i] then
				applyRec(S.Ladders[i], segCF * CFrame.new(0, seg.thin * 0.5 + 0.3, 0) * S.Ladders[i].corr, alpha)
			end
			prevPos = current
		end

		if S.Riding and hrp and hum and not S.PickingUp then
			local rideCF = bodyCF * CFrame.new(0, S.Head.thin * 0.5 + hum.HipHeight + hrp.Size.Y * 0.5, 1.0)
			hum.AutoRotate = false
			hrp.CFrame = rideCF
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end

	elseif S.Mode == "Centipede" then
		if #S.Planks < 2 then return end

		local prevCF = bodyCF
		for i, plank in ipairs(S.Planks) do
			local offset = CFrame.new(0, 0, (i - 1) * (plank.long * 0.9))
			local waveOff = math.sin(S.Time * 2.1 - i * 0.45) * wave * 0.55
			local side = prevCF.RightVector * waveOff
			local targetCF = prevCF * offset * CFrame.new(side.X, 0, side.Z)
			local gy = groundAt(targetCF.Position.X, targetCF.Position.Y, targetCF.Position.Z, targetCF.Position.Y - height)
			targetCF = CFrame.new(targetCF.Position.X, gy + height * 0.85, targetCF.Position.Z) * (targetCF - targetCF.Position)
			applyRec(plank, targetCF * plank.corr, alpha)
			prevCF = targetCF
		end

		local L = S.L
		local stepTime = 0.2
		for _, leg in ipairs(S.Legs) do
			local baseCF = bodyCF * CFrame.new(0, 0, (leg.segIndex - 1) * (S.Planks[1].long * 0.9))
			local restW = baseCF:PointToWorldSpace(leg.restLocal)
			local rgy = groundAt(restW.X, restW.Y, restW.Z, restW.Y - height)
			restW = Vector3.new(restW.X, rgy, restW.Z)
			if not leg.planted then leg.planted = restW; leg.foot = restW end

			if leg.stepping then
				leg.t = leg.t + dt / stepTime
				local k = math.min(leg.t, 1)
				leg.foot = leg.from:Lerp(leg.to, k) + Vector3.new(0, math.sin(k * math.pi) * stepH, 0)
				if leg.t >= 1 then
					leg.stepping = false
					leg.planted = leg.to
					leg.foot = leg.to
				end
			else
				leg.foot = leg.planted
				local d = (restW - leg.planted) * Vector3.new(1, 0, 1)
				if d.Magnitude > L * 0.55 and not groupMoving(S.Legs, leg.group) then
					leg.stepping = true
					leg.t = 0
					leg.from = leg.planted
					leg.to = restW + bodyCF.LookVector * L * 0.32
				end
			end

			local hip = baseCF:PointToWorldSpace(leg.hipLocal)
			local mid = (hip + leg.foot) / 2
			local dir = leg.foot - hip
			if dir.Magnitude > 0.1 and leg.up then
				applyRec(leg.up, CFrame.lookAt(mid, mid + dir.Unit) * leg.up.corr, alpha)
			end
		end

		if S.Riding and hrp and hum and not S.PickingUp then
			local rideY = S.Planks[1].thin / 2 + hum.HipHeight + hrp.Size.Y / 2
			hum.AutoRotate = false
			hrp.CFrame = bodyCF * CFrame.new(0, rideY, 0)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end

	elseif S.Mode == "Tank" then
		if not S.Body then return end
		applyRec(S.Body, bodyCF * S.Body.corr, alpha)

		-- 포탑
		if S.Turret then
			local turretCF = bodyCF * CFrame.new(0, S.Body.thin * 0.55 + 0.4, -0.3)
			applyRec(S.Turret, turretCF * S.Turret.corr, alpha)
		end

		-- 포신（전에늘리기）
		if S.Cannon then
			local cannonCF = bodyCF * CFrame.new(0, S.Body.thin * 0.55 + 0.5, -2.2) * CFrame.Angles(0, 0, math.rad(90))
			applyRec(S.Cannon, cannonCF * S.Cannon.corr, alpha)
		end

		-- 사이드 스커트
		for i, side in ipairs(S.Sides) do
			local sx = (i % 2 == 1) and -1.1 or 1.1
			local sideCF = bodyCF * CFrame.new(sx, -0.1, 0)
			applyRec(side, sideCF * side.corr, alpha)
		end

		if S.Riding and hrp and hum and not S.PickingUp then
			local rideY = S.Body.thin / 2 + hum.HipHeight + hrp.Size.Y / 2 + 0.4
			hum.AutoRotate = false
			hrp.CFrame = bodyCF * CFrame.new(0, rideY, 0.3)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end

	elseif S.Mode == "Car" then
		if not S.Body then return end
		applyRec(S.Body, bodyCF * S.Body.corr, alpha)

		-- 간이휠위치
		local wheelOffsets = {
			Vector3.new(-1.1, -0.6, 1.3),
			Vector3.new(1.1, -0.6, 1.3),
			Vector3.new(-1.1, -0.6, -1.3),
			Vector3.new(1.1, -0.6, -1.3),
		}
		for i, wheel in ipairs(S.Wheels) do
			local off = wheelOffsets[i] or Vector3.new(0, -0.6, 0)
			local wCF = bodyCF * CFrame.new(off)
			applyRec(wheel, wCF * wheel.corr, alpha)
		end

		if S.Riding and hrp and hum and not S.PickingUp then
			local rideY = S.Body.thin / 2 + hum.HipHeight + hrp.Size.Y / 2 + 0.2
			hum.AutoRotate = false
			hrp.CFrame = bodyCF * CFrame.new(0, rideY, 0)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
	end
end

-- ===================== 조립 =====================
local function buildInner()
	if State.Building then return end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		notify("캐릭터를 찾을 수 없습니다")
		return
	end

	State.Building = true
	cleanup(true)
	notify("조립 중… (" .. State.Mode .. ")")

	local spawnPos = hrp.Position + hrp.CFrame.LookVector * 12 + Vector3.new(0, 4, 0)
	local spawnCF = CFrame.new(spawnPos)
	local height = (Options.Height and Options.Height.Value) or 1.4
	local success = false

	if isSpiderLike(State.Mode) then
		local plankModel = spawnToy("PalletLightBrown", spawnCF)
		if not plankModel then notify("판을 꺼낼 수 없습니다") State.Building = false return end
		State.Plank = makeRec(plankModel)
		if not State.Plank then State.Building = false return end

		local rowsN = (State.Mode == "Spider8" and 4) or (State.Mode == "Crab" and 2) or 3
		local clawN = (State.Mode == "Crab") and 4 or 0
		local need = rowsN * 4 + clawN
		local ladders = {}
		for i = 1, need do
			local m = spawnToy("LadderLightBrown", spawnCF)
			if m then local rec = makeRec(m) if rec then table.insert(ladders, rec) end end
			task.wait(0.04)
		end
		if #ladders < need then notify("사다리가 부족합니다") cleanup(true) State.Building = false return end

		State.L = ladders[1].long
		local bodyLen = State.Plank.long
		local bodyWid = State.Plank.mid
		local rows = {}
		for i = 1, rowsN do
			rows[i] = (-0.35 + 0.7 * (i - 1) / (rowsN - 1)) * bodyLen
		end
		local idx = 1
		for sideIdx = 0, 1 do
			local sx = (sideIdx == 0) and -1 or 1
			for row = 1, rowsN do
				local zi = rows[row]
				table.insert(State.Legs, {
					up = ladders[idx], low = ladders[idx + 1],
					side = sx, group = (sideIdx + row) % 2,
					hipLocal = Vector3.new(sx * bodyWid / 2, 0, zi),
					restLocal = Vector3.new(sx * (bodyWid / 2 + State.L * 1.15), 0, zi),
					stepping = false, t = 0, planted = nil, foot = nil,
				})
				idx = idx + 2
			end
		end
		-- 게의 집게（2개씩）
		if clawN > 0 then
			for sideIdx = 0, 1 do
				local sx = (sideIdx == 0) and -1 or 1
				table.insert(State.Legs, {
					up = ladders[idx], low = ladders[idx + 1],
					side = sx, group = 0, claw = true,
					hipLocal = Vector3.new(sx * bodyWid / 2, 0, -bodyLen * 0.45),
					restLocal = Vector3.zero,
					stepping = false, t = 0, planted = nil, foot = nil,
				})
				idx = idx + 2
			end
		end
		success = true

	elseif State.Mode == "Snake" then
		local headModel = spawnToy("GlassBoxGray", spawnCF)
		if not headModel then notify("머리를 꺼낼 수 없습니다") State.Building = false return end
		State.Head = makeRec(headModel)
		for i = 1, 7 do
			local m = spawnToy("PalletLightBrown", spawnCF)
			if m then local rec = makeRec(m) if rec then table.insert(State.Segments, rec) end end
			local lm = spawnToy("LadderLightBrown", spawnCF)
			if lm then local lrec = makeRec(lm) if lrec then table.insert(State.Ladders, lrec) end end
			task.wait(0.04)
		end
		if #State.Segments < 4 then notify("판이 부족합니다") cleanup(true) State.Building = false return end
		State.SegLen = State.Segments[1].long * 0.95
		success = true

	elseif State.Mode == "Centipede" then
		-- 장난감 수를 줄여 집 밖에서도 꺼내기 쉽게
		for i = 1, 4 do
			local m = spawnToy("PalletLightBrown", spawnCF)
			if m then local rec = makeRec(m) if rec then table.insert(State.Planks, rec) end end
			task.wait(0.05)
		end
		if #State.Planks < 3 then notify("판이 부족합니다") cleanup(true) State.Building = false return end

		local legLadders = {}
		for i = 1, 12 do -- 이전 20에서 줄임
			local m = spawnToy("LadderLightBrown", spawnCF)
			if m then local rec = makeRec(m) if rec then table.insert(legLadders, rec) end end
			task.wait(0.03)
		end
		if #legLadders < 8 then notify("다리가 부족합니다") cleanup(true) State.Building = false return end

		State.L = legLadders[1].long
		local bodyWid = State.Planks[1].mid
		local idx = 1
		for seg = 1, #State.Planks do
			for sideIdx = 0, 1 do
				local sx = (sideIdx == 0) and -1 or 1
				if legLadders[idx] then
					table.insert(State.Legs, {
						up = legLadders[idx],
						side = sx,
						group = (seg + sideIdx) % 2,
						segIndex = seg,
						hipLocal = Vector3.new(sx * bodyWid / 2, 0, 0),
						restLocal = Vector3.new(sx * (bodyWid / 2 + State.L * 1.05), 0, 0),
						stepping = false, t = 0, planted = nil, foot = nil,
					})
					idx = idx + 1
				end
			end
		end
		success = true

	elseif State.Mode == "Tank" then
		-- 리얼한전차
		local bodyModel = spawnToy("PalletLightBrown", spawnCF)
		if not bodyModel then notify("차체를 꺼낼 수 없습니다") State.Building = false return end
		State.Body = makeRec(bodyModel)

		local turretModel = spawnToy("GlassBoxGray", spawnCF)
		if turretModel then State.Turret = makeRec(turretModel) end

		local cannonModel = spawnToy("LadderLightBrown", spawnCF)
		if cannonModel then State.Cannon = makeRec(cannonModel) end

		-- 사이드
		for i = 1, 2 do
			local m = spawnToy("PalletLightBrown", spawnCF)
			if m then local rec = makeRec(m) if rec then table.insert(State.Sides, rec) end end
			task.wait(0.05)
		end
		success = true

	elseif State.Mode == "Car" then
		local bodyModel = spawnToy("PalletLightBrown", spawnCF)
		if not bodyModel then notify("차체를 꺼낼 수 없습니다") State.Building = false return end
		State.Body = makeRec(bodyModel)

		-- 휠처럼4개
		for i = 1, 4 do
			local m = spawnToy("GlassBoxGray", spawnCF)
			if m then local rec = makeRec(m) if rec then table.insert(State.Wheels, rec) end end
			task.wait(0.05)
		end
		success = true

	elseif State.Mode == "Bird" then
		local bodyModel = spawnToy("PalletLightBrown", spawnCF)
		if not bodyModel then notify("몸을 꺼낼 수 없습니다") State.Building = false return end
		State.Plank = makeRec(bodyModel)
		if not State.Plank then State.Building = false return end
		local headModel = spawnToy("GlassBoxGray", spawnCF)
		if headModel then State.Head = makeRec(headModel) end
		if not State.Head then notify("머리를 꺼낼 수 없습니다") cleanup(true) State.Building = false return end
		for sideIdx = 0, 1 do
			local sx = (sideIdx == 0) and -1 or 1
			local up = spawnToy("PalletLightBrown", spawnCF)
			local low = spawnToy("PalletLightBrown", spawnCF)
			local ur = up and makeRec(up)
			local lr = low and makeRec(low)
			if not (ur and lr) then notify("날개가 부족합니다") cleanup(true) State.Building = false return end
			table.insert(State.Legs, {up = ur, low = lr, side = sx, wing = true})
			task.wait(0.04)
		end
		success = true

	elseif isMimic(State.Mode) then
		local giant = (State.Mode == M_GIANT)
		local partName = giant and "GlassBoxGray" or "LadderLightBrown"
		local function mk(name)
			local m = spawnToy(name, spawnCF)
			local rec = m and makeRec(m)
			task.wait(0.04)
			return rec
		end
		State.Head = mk("GlassBoxGray")
		State.Body = mk(partName) -- 막대인간: 척추의 사다리 / 거인V2: 몸통의 유리 박스
		if not (State.Head and State.Body) then
			notify("머리또는 몸통몸을 꺼낼 수 없습니다") cleanup(true) State.Building = false return
		end
		local limbs = {
			{"LeftArm", "arm"}, {"RightArm", "arm"}, {"LeftLeg", "leg"}, {"RightLeg", "leg"},
		}
		for _, l in ipairs(limbs) do
			local up, low = mk(partName), mk(partName) -- 사지는 2개씩
			if not (up and low) then
				notify("사지 파트가 부족합니다") cleanup(true) State.Building = false return
			end
			table.insert(State.Legs, {up = up, low = low, limb = l[1], kind = l[2]})
		end
		success = true
	end

	if not success then
		State.Building = false
		return
	end

	State.Pos = spawnPos
	State.Yaw = math.atan2(-hrp.CFrame.LookVector.X, -hrp.CFrame.LookVector.Z)
	local g0 = groundAt(spawnPos.X, spawnPos.Y, spawnPos.Z, spawnPos.Y - height)
	State.Pos = Vector3.new(spawnPos.X, g0 + height, spawnPos.Z)

	State.SegmentPositions = {}
	State.SegmentPositions[0] = State.Pos
	local dir = hrp.CFrame.LookVector
	for i = 1, #State.Segments do
		State.SegmentPositions[i] = State.Pos - dir * (State.SegLen * i)
	end

	if State.Head then State.Head.startCF = State.Head.part.CFrame end
	if State.Plank then State.Plank.startCF = State.Plank.part.CFrame end
	if State.Body then State.Body.startCF = State.Body.part.CFrame end
	if State.Turret then State.Turret.startCF = State.Turret.part.CFrame end
	if State.Cannon then State.Cannon.startCF = State.Cannon.part.CFrame end
	for _, p in ipairs(State.Planks) do p.startCF = p.part.CFrame end
	for _, s in ipairs(State.Segments) do s.startCF = s.part.CFrame end
	for _, l in ipairs(State.Ladders) do l.startCF = l.part.CFrame end
	for _, leg in ipairs(State.Legs) do
		if leg.up then leg.up.startCF = leg.up.part.CFrame end
		if leg.low then leg.low.startCF = leg.low.part.CFrame end
	end
	for _, s in ipairs(State.Sides) do s.startCF = s.part.CFrame end
	for _, w in ipairs(State.Wheels) do w.startCF = w.part.CFrame end

	State.StartTime = os.clock()
	State.Time = 0
	State.Ready = true
	State.Building = false
	State.PickingUp = false

	stopLoop()
	State.Conn = RunService.RenderStepped:Connect(frame)
	notify(State.Mode .. " 완성!")
end

local function startPickup()
	if not State.Ready or State.PickingUp then return end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	State.PickingUp = true
	State.PickupPhase = 0
	State.PickupTimer = 0
	State.PickupTarget = hrp.Position
	State.Riding = false
	notify("데리러 오는 중…")
end

local function ride()
	if isMimic(State.Mode) then notify("이 모드는 탈 수 없습니다 (움직임을 따라합니다)") return end
	if not State.Ready then
		notify("먼저 꺼내서 조립하세요")
		return
	end
	State.Riding = true
	State.PickingUp = false
	notify("탔습니다!")
end

local function dismount()
	if not State.Riding then return end
	State.Riding = false
	releaseCharacter()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0, 5, 0) end
	notify("내렸습니다")
end

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1.0)
	if State.Ready and not State.Building and not isMimic(State.Mode) then
		startPickup()
	end
end)



    -- ===== 조립（미터 포함） =====
    local function build()
        if State.Building then return end
        local info = MODE_INFO[State.Mode]
        if not info then return end
        spawnCounter = 0
        Progress.mode = State.Mode
        Progress.total = totalToys(info)
        Progress.done = 0
        Progress.active = true
        setMeter(0, string.format("🔨 %s 조립 시작…", info.jp))
        buildInner()
        Progress.active = false
        if State.Ready then
            setMeter(1, string.format("✅ %s 완성!", info.jp))
            hideMeterLater(2.5)
        else
            setMeter(Progress.done / math.max(Progress.total, 1), string.format("⚠ %s 실패 (장난감을 꺼낼 수 없음)", info.jp))
            hideMeterLater(4)
        end
    end

    -- ===== 사용 장난감 목록 패널 (사진 포함) =====
    local Panel = { gui = nil, box = nil, header = nil }
    local templateCache = {}

    local function findTemplate(name)
        if templateCache[name] then return templateCache[name] end
        local found
        pcall(function()
            for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
                if (d:IsA("Model") or d:IsA("BasePart")) and d.Name == name then found = d break end
            end
        end)
        if not found then
            local f = getToyFolder()
            local c = f and f:FindFirstChild(name)
            if c then found = c end
        end
        if found then templateCache[name] = found end
        return found
    end

    local function makePhoto(parent, name)
        local holder = Instance.new("Frame")
        holder.Size = UDim2.fromOffset(56, 56)
        holder.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
        holder.BorderSizePixel = 0
        holder.Parent = parent
        Instance.new("UICorner", holder).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke", holder)
        st.Color = Color3.fromRGB(255, 255, 255)
        st.Transparency = 0.6

        local ok = false
        local tpl = findTemplate(name)
        if tpl then
            ok = pcall(function()
                local vp = Instance.new("ViewportFrame")
                vp.Size = UDim2.fromScale(1, 1)
                vp.BackgroundTransparency = 1
                vp.Ambient = Color3.fromRGB(190, 190, 190)
                vp.LightColor = Color3.fromRGB(255, 255, 255)
                vp.Parent = holder
                Instance.new("UICorner", vp).CornerRadius = UDim.new(1, 0)
                local clone = tpl:Clone()
                local kill = {}
                for _, d in ipairs(clone:GetDescendants()) do
                    if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BodyMover") or d:IsA("ForceField") then
                        table.insert(kill, d)
                    elseif d:IsA("BasePart") then
                        d.Anchored = true
                    end
                end
                for _, d in ipairs(kill) do d:Destroy() end
                if clone:IsA("BasePart") then clone.Anchored = true end
                clone.Parent = vp
                local cf, size
                if clone:IsA("Model") then cf, size = clone:GetBoundingBox() else cf, size = clone.CFrame, clone.Size end
                local cam = Instance.new("Camera")
                cam.Parent = vp
                vp.CurrentCamera = cam
                local dist = math.max(size.X, size.Y, size.Z) * 1.9 + 2
                cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(1, 0.8, 1).Unit * dist, cf.Position)
            end)
        end
        if not ok then
            for _, c in ipairs(holder:GetChildren()) do
                if c:IsA("ViewportFrame") then c:Destroy() end
            end
            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Size = UDim2.fromScale(1, 1)
            lbl.Text = (TOY_INFO[name] and TOY_INFO[name].emoji) or "📦"
            lbl.TextSize = 28
            lbl.Font = Enum.Font.GothamBold
            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            lbl.Parent = holder
        end
        return holder
    end

    local function ensurePanel()
        if Panel.gui ~= nil and Panel.gui.Parent then return end
        local gui = Instance.new("ScreenGui")
        gui.Name = "TyonnPartsPanel"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 40
        gui.Enabled = false
        gui.Parent = getGuiParent()

        local box = Instance.new("Frame")
        box.Size = UDim2.fromOffset(270, 100)
        box.Position = UDim2.new(1, -290, 0.5, -170)
        box.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        box.BackgroundTransparency = 0.05
        box.BorderSizePixel = 0
        box.AutomaticSize = Enum.AutomaticSize.Y
        box.Parent = gui
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 28)
        local st = Instance.new("UIStroke", box)
        st.Color = Color3.fromRGB(255, 255, 255)
        st.Transparency = 0.4
        local pad = Instance.new("UIPadding", box)
        pad.PaddingTop = UDim.new(0, 14); pad.PaddingBottom = UDim.new(0, 16)
        pad.PaddingLeft = UDim.new(0, 14); pad.PaddingRight = UDim.new(0, 14)
        local list = Instance.new("UIListLayout", box)
        list.Padding = UDim.new(0, 8)
        list.SortOrder = Enum.SortOrder.LayoutOrder

        local header = Instance.new("TextButton")
        header.Name = "Header"
        header.LayoutOrder = 0
        header.Size = UDim2.new(1, 0, 0, 30)
        header.BackgroundTransparency = 1
        header.AutoButtonColor = false
        header.Font = Enum.Font.GothamBold
        header.TextSize = 15
        header.TextColor3 = Color3.fromRGB(255, 255, 255)
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.Text = ""
        header.Parent = box

        local close = Instance.new("TextButton")
        close.Size = UDim2.fromOffset(28, 28)
        close.Position = UDim2.new(1, -28, 0, 1)
        close.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
        close.Text = "✕"
        close.Font = Enum.Font.GothamBold
        close.TextSize = 14
        close.TextColor3 = Color3.fromRGB(255, 255, 255)
        close.Parent = header
        Instance.new("UICorner", close).CornerRadius = UDim.new(1, 0)
        close.MouseButton1Click:Connect(function() gui.Enabled = false end)

        -- 드래그 이동
        local dragging, startPos, startInput = false, nil, nil
        header.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, startPos, startInput = true, box.Position, i.Position
                i.Changed:Connect(function()
                    if i.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        UserInputService.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - startInput
                box.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)

        Panel.gui, Panel.box, Panel.header = gui, box, header
    end

    local function refreshPanel()
        ensurePanel()
        for _, c in ipairs(Panel.box:GetChildren()) do
            if c.Name == "Row" then c:Destroy() end
        end
        local info = MODE_INFO[State.Mode]
        if not info then return end
        Panel.header.Text = string.format("%s %s ／ 합계 %d개", info.icon, info.jp, totalToys(info))
        for i, t in ipairs(info.toys) do
            local row = Instance.new("Frame")
            row.Name = "Row"
            row.LayoutOrder = i
            row.Size = UDim2.new(1, 0, 0, 60)
            row.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
            row.BorderSizePixel = 0
            row.Parent = Panel.box
            Instance.new("UICorner", row).CornerRadius = UDim.new(1, 0)
            local photo = makePhoto(row, t[1])
            photo.Position = UDim2.fromOffset(2, 2)
            local txt = Instance.new("TextLabel")
            txt.BackgroundTransparency = 1
            txt.Position = UDim2.fromOffset(68, 4)
            txt.Size = UDim2.new(1, -76, 1, -8)
            txt.Font = Enum.Font.GothamBold
            txt.TextSize = 13
            txt.TextWrapped = true
            txt.RichText = true
            txt.TextColor3 = Color3.fromRGB(255, 255, 255)
            txt.TextXAlignment = Enum.TextXAlignment.Left
            txt.Text = string.format("%s  <b>×%d개</b>\n<font size=\"11\" color=\"rgb(170,170,185)\">%s</font>",
                (TOY_INFO[t[1]] and TOY_INFO[t[1]].jp) or t[1], t[2], t[3])
            txt.Parent = row
        end
    end

    local function togglePanel()
        ensurePanel()
        if Panel.gui and Panel.gui.Enabled then
            Panel.gui.Enabled = false
        else
            refreshPanel()
            Panel.gui.Enabled = true
        end
    end

    local function infoText(id)
        local info = MODE_INFO[id]
        local parts = {}
        for _, t in ipairs(info.toys) do
            table.insert(parts, string.format("%s ×%d", (TOY_INFO[t[1]] and TOY_INFO[t[1]].jp) or t[1], t[2]))
        end
        return string.format("사용장난감（계%d개）:\n%s", totalToys(info), table.concat(parts, "\n"))
    end

    -- ===== UI (전부 버튼식) =====
    local ModeGB = Tabs.Vehicle:AddLeftGroupbox("🕷 탈것을 선택")
    local selLabel = ModeGB:AddLabel("선택 중: 🕷 거미", true)
    local infoLabel = ModeGB:AddLabel(infoText("Spider"), true)

    local function selectMode(id)
        State.Mode = id
        local info = MODE_INFO[id]
        selLabel:SetText("선택 중: " .. info.icon .. " " .. info.jp)
        infoLabel:SetText(infoText(id))
        if Panel.gui ~= nil and Panel.gui.Enabled then refreshPanel() end
        notify(info.jp .. " 을 선택")
    end

    local function modeBtn(id)
        local info = MODE_INFO[id]
        return {Text = info.icon .. " " .. info.jp, Func = function() selectMode(id) end}
    end
    for i = 1, #MODE_ORDER, 2 do
        local b = ModeGB:AddButton(modeBtn(MODE_ORDER[i]))
        if MODE_ORDER[i + 1] then b:AddButton(modeBtn(MODE_ORDER[i + 1])) end
    end

    ModeGB:AddDivider()
    ModeGB:AddButton({Text = "🔨 조립하기", Func = function() task.spawn(build) end})
    progLabel = ModeGB:AddLabel("진행: ▱▱▱▱▱▱▱▱▱▱ 0%", true)
    ModeGB:AddButton({Text = "📋 사용 장난감 목록 (사진 포함)", Func = togglePanel})
    ModeGB:AddButton({Text = "🧗 타기", Func = ride}):AddButton({Text = "⬇ 내리기", Func = dismount})
    ModeGB:AddButton({
        Text = "🗑 청소 (장난감 삭제)",
        Func = function()
            cleanup(true)
            notify("청소했습니다")
        end,
        DoubleClick = true,
    })

    local AdjGB = Tabs.Vehicle:AddRightGroupbox("⚙ 조정")
    local function stepper(key, jp, minV, maxV, step, fmt)
        local lbl = AdjGB:AddLabel(string.format("%s: " .. fmt, jp, Options[key].Value), true)
        local function change(d)
            local v = math.clamp(Options[key].Value + d, minV, maxV)
            Options[key].Value = math.floor(v * 100 + 0.5) / 100
            lbl:SetText(string.format("%s: " .. fmt, jp, Options[key].Value))
        end
        AdjGB:AddButton({Text = "− " .. jp, Func = function() change(-step) end})
            :AddButton({Text = "＋ " .. jp, Func = function() change(step) end})
    end
    stepper("Speed",       "지상 속도",   6,   50,  4,   "%.0f")
    stepper("Height",      "높이",       0.6, 4,   0.2, "%.1f")
    stepper("Lift",        "전체 들어올리기", 0, 40, 2,  "%.0f")
    stepper("PlankHeight", "거미의 판의높이", 0, 14, 1,  "%.0f")
    stepper("Wave",        "물결",     0,   5,   0.5, "%.1f")
    stepper("StepHeight",  "발 드는 폭", 0.5, 5,   0.5, "%.1f")
    stepper("MimicOffset", "막대인간/거인 가로 위치", -40, 40, 5, "%.0f")
    AdjGB:AddDivider()
    AdjGB:AddLabel("조립 → 타기 → WASD이동\n막대인간·거인V2는 탈 수 없고, 자신의 움직임을 옆에서 복사합니다\n리스폰으로 자동 마중（탈것만）", true)

    Library:OnUnload(function()
        cleanup(true)
        pcall(function() if Meter.gui then Meter.gui:Destroy() end end)
        pcall(function() if Panel.gui then Panel.gui:Destroy() end end)
    end)
end


-- ============================================================
-- 음악탭（BGM재생）
-- ============================================================
do
    local MusicGB = Tabs.Music:AddLeftGroupbox("🎵 뮤직")
    local CustomGB = Tabs.Music:AddRightGroupbox("커스텀 ID")

    local MUSIC = {
        Selected = "Sound1",
        CustomId = "",
        UseCustom = false,
        Volume = 2,
        Instance = nil,
        List = {
            ["Sound1"] = "rbxassetid://117145376517208",
            ["Sound2"] = "rbxassetid://132474268151095",
            ["Sound3"] = "rbxassetid://122204207976563",
            ["Sound4"] = "rbxassetid://72594294649022",
            ["Sound5"] = "rbxassetid://128045261536587",
            ["Sound6"] = "rbxassetid://88753217611267",
            ["Sound7"] = "rbxassetid://102168970097249",
            ["Sound8"] = "rbxassetid://127456481028018",
            ["Sound9"] = "rbxassetid://122032053418092",
        },
    }

    local function stopMusic()
        if MUSIC.Instance then
            pcall(function()
                MUSIC.Instance:Stop()
                MUSIC.Instance:Destroy()
            end)
            MUSIC.Instance = nil
        end
    end

    local function playMusic(id)
        if not id or id == "" then return end
        stopMusic()
        local s = Instance.new("Sound")
        s.Name = "tyonnMusic"
        s.SoundId = id
        s.Volume = MUSIC.Volume
        s.Looped = false
        s.Parent = SoundService
        MUSIC.Instance = s
        pcall(function() s:Play() end)
        s.Ended:Connect(function()
            if MUSIC.Instance == s then MUSIC.Instance = nil end
            pcall(function() s:Destroy() end)
        end)
        Library:Notify({Title="음악", Description="재생 시작", Time=2})
    end

    local function playSelected()
        if MUSIC.UseCustom and MUSIC.CustomId ~= "" then
            playMusic("rbxassetid://" .. MUSIC.CustomId)
            return
        end
        local id = MUSIC.List[MUSIC.Selected]
        if id then playMusic(id) end
    end

    local names = {}
    for k in pairs(MUSIC.List) do table.insert(names, k) end
    table.sort(names)

    MusicGB:AddDropdown("MusicSelect", {
        Text = "곡 선택",
        Values = names,
        Default = 1,
        Callback = function(v) MUSIC.Selected = v end,
    })
    MusicGB:AddSlider("MusicVol", {
        Text = "음량",
        Default = 2, Min = 0, Max = 10, Rounding = 1,
        Callback = function(v)
            MUSIC.Volume = v
            if MUSIC.Instance then MUSIC.Instance.Volume = v end
        end,
    })
    MusicGB:AddButton({Text = "▶ 재생", Func = playSelected})
    MusicGB:AddButton({Text = "⏹ 정지", Func = function()
        stopMusic()
        Library:Notify({Title="음악", Description="정지", Time=2})
    end})
    MusicGB:AddToggle("MusicLoop", {
        Text = "루프 재생",
        Default = false,
        Callback = function(v)
            if MUSIC.Instance then MUSIC.Instance.Looped = v end
        end,
    })

    CustomGB:AddInput("MusicCustomId", {
        Text = "Sound ID (숫자만)",
        Default = "",
        Placeholder = "예: 117145376517208",
        Callback = function(v)
            MUSIC.CustomId = tostring(v or ""):gsub("%D", "")
        end,
    })
    CustomGB:AddToggle("MusicUseCustom", {
        Text = "커스텀 ID 사용",
        Default = false,
        Callback = function(v) MUSIC.UseCustom = v end,
    })
    CustomGB:AddButton({Text = "커스텀 ID로 재생", Func = function()
        if MUSIC.CustomId == "" then
            Library:Notify({Title="음악", Description="ID를 입력해주세요", Time=2})
            return
        end
        playMusic("rbxassetid://" .. MUSIC.CustomId)
    end})

    Library:OnUnload(stopMusic)
end

-- ============================================================
-- 블랙홀 이펙트（출현 시에외형교체＋음악）
-- ============================================================
do
    local BHGB = Tabs.BlackHole:AddLeftGroupbox("🕳 블랙홀")
    local BHOpt = Tabs.BlackHole:AddRightGroupbox("외형 선택")
    local BHSnd = Tabs.BlackHole:AddRightGroupbox("출현 시 사운드")

    local BH = {
        Enabled = false,
        Selected = "Black Hole 1",
        CustomId = "",
        UseCustom = false,
        PlaySound = false,
        SoundOnAppear = true,
        Active = {},
        Conn = nil,
        Options = {
            ["Black Hole 1"]  = "rbxassetid://15637811539",
            ["Black Hole 2"]  = "rbxassetid://15392628947",
            ["Black hole 3"]  = "rbxassetid://13043183238",
            ["Black hole 4"]  = "rbxassetid://2496257932",
            ["Black hole 5"]  = "rbxassetid://71413104239049",
            ["Black hole 6"]  = "rbxassetid://122669818565842",
            ["Black hole 7"]  = "rbxassetid://99340233207059",
            ["Black hole 8"]  = "rbxassetid://16081893047",
            ["Black hole 9"]  = "rbxassetid://127398726142567",
            ["Black hole 10"] = "rbxassetid://15292226073",
            ["Black hole 11"] = "rbxassetid://15601115261",
            ["Black hole 12"] = "rbxassetid://17343976989",
            ["Black hole 13"] = "rbxassetid://16797584940",
            ["Black hole 14"] = "rbxassetid://16213876427",
            ["Black hole 15"] = "rbxassetid://15286839449",
            ["Black hole 16"] = "rbxassetid://71198066100872",
        },
    }

    local function getAssetId()
        if BH.UseCustom and BH.CustomId ~= "" then
            return "rbxassetid://" .. BH.CustomId
        end
        return BH.Options[BH.Selected]
    end

    local function playBHSound()
        if not BH.PlaySound then return end
        -- 음악탭의선택에 의존하지 않고 간이재생
        local id = "rbxassetid://117145376517208"
        pcall(function()
            local s = Instance.new("Sound")
            s.SoundId = id
            s.Volume = 1.5
            s.Parent = SoundService
            s:Play()
            game:GetService("Debris"):AddItem(s, 8)
        end)
    end

    local function clearOne(bh)
        local data = BH.Active[bh]
        if not data then return end
        if data.Anim then pcall(function() data.Anim:Disconnect() end) end
        if data.Fx then pcall(function() data.Fx:Destroy() end) end
        -- 원본으로 되돌리기
        pcall(function()
            for _, d in ipairs(bh:GetDescendants()) do
                if d:IsA("BasePart") and d:GetAttribute("tyonnBHHidden") then
                    d.Transparency = d:GetAttribute("tyonnBHOldT") or 0
                    d:SetAttribute("tyonnBHHidden", nil)
                end
            end
            if bh:IsA("BasePart") and bh:GetAttribute("tyonnBHHidden") then
                bh.Transparency = bh:GetAttribute("tyonnBHOldT") or 0
                bh:SetAttribute("tyonnBHHidden", nil)
            end
        end)
        BH.Active[bh] = nil
    end

    local function clearAll()
        for bh in pairs(BH.Active) do clearOne(bh) end
    end

    local function buildFX(bh)
        if not bh or not bh.Parent or BH.Active[bh] then return end
        local hole = bh:FindFirstChild("Hole")
        if not hole then
            if bh:IsA("BasePart") then hole = bh
            else hole = bh:FindFirstChildWhichIsA("BasePart", true) end
        end
        if not hole then return end

        -- 원본 숨기기
        local function hide(p)
            if p:IsA("BasePart") then
                p:SetAttribute("tyonnBHOldT", p.Transparency)
                p:SetAttribute("tyonnBHHidden", true)
                p.Transparency = 1
            end
        end
        if bh:IsA("BasePart") then hide(bh)
        else for _, d in ipairs(bh:GetDescendants()) do hide(d) end end

        local assetId = getAssetId()
        local fx = Instance.new("Part")
        fx.Name = "tyonnBHFx"
        fx.Anchored = true
        fx.CanCollide = false
        fx.Material = Enum.Material.Neon
        fx.Color = Color3.new(0, 0, 0)
        fx.Size = Vector3.new(4, 4, 4)
        fx.CFrame = hole.CFrame
        fx.Parent = Workspace

        -- 메시 시도 (에셋이 메시라면)
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId = assetId
        mesh.TextureId = assetId
        mesh.Scale = Vector3.new(0.01, 0.01, 0.01)
        mesh.Parent = fx

        -- 안전을 위해 파티클
        local att = Instance.new("Attachment", fx)
        local pe = Instance.new("ParticleEmitter")
        pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
        pe.Rate = 40
        pe.Lifetime = NumberRange.new(0.8, 1.5)
        pe.Speed = NumberRange.new(0, 2)
        pe.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 6),
            NumberSequenceKeypoint.new(1, 0),
        })
        pe.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        pe.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromRGB(40, 0, 80))
        pe.Parent = att

        local data = { Fx = fx, Scale = 0, Time = 0, Hole = hole }
        data.Anim = RunService.RenderStepped:Connect(function(dt)
            if not fx.Parent or not bh.Parent then
                clearOne(bh)
                return
            end
            data.Time += dt
            data.Scale = math.min(1, data.Scale + dt * 1.5)
            local s = 0.2 + data.Scale * 8
            pcall(function()
                if mesh then mesh.Scale = Vector3.new(s, s, s) end
                fx.Size = Vector3.new(s * 0.5, s * 0.5, s * 0.5)
                fx.CFrame = hole.CFrame * CFrame.Angles(0, data.Time * 1.2, 0)
            end)
        end)
        BH.Active[bh] = data
        if BH.SoundOnAppear then playBHSound() end
    end

    local function startWatch()
        if BH.Conn then return end
        BH.Conn = Workspace.ChildAdded:Connect(function(obj)
            if not BH.Enabled then return end
            local n = string.lower(obj.Name or "")
            if n:find("blackhole") or n:find("black_hole") or n:find("bhole") then
                task.wait(0.15)
                buildFX(obj)
            end
        end)
        -- 기존
        for _, obj in ipairs(Workspace:GetChildren()) do
            local n = string.lower(obj.Name or "")
            if n:find("blackhole") or n:find("black_hole") or n:find("bhole") then
                buildFX(obj)
            end
        end
    end

    local function stopWatch()
        if BH.Conn then BH.Conn:Disconnect(); BH.Conn = nil end
        clearAll()
    end

    BHGB:AddToggle("BHEnable", {
        Text = "블랙홀 이펙트 ON",
        Default = false,
        Callback = function(v)
            BH.Enabled = v
            if v then startWatch() else stopWatch() end
            Library:Notify({Title="BH", Description=v and "ON" or "OFF", Time=2})
        end,
    })
    BHGB:AddToggle("BHSoundAppear", {
        Text = "출현 시 소리 내기",
        Default = true,
        Callback = function(v) BH.SoundOnAppear = v; BH.PlaySound = v end,
    })
    BHGB:AddButton({
        Text = "재스캔",
        Func = function()
            clearAll()
            if BH.Enabled then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    local n = string.lower(obj.Name or "")
                    if n:find("blackhole") or n:find("black_hole") then buildFX(obj) end
                end
            end
        end,
    })
    BHGB:AddButton({
        Text = "테스트 생성 (눈앞)",
        Func = function()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local cf = hrp and (hrp.CFrame * CFrame.new(0, 2, -12)) or CFrame.new(0, 10, 0)
            local m = Instance.new("Model")
            m.Name = "BlackHole_Test"
            local p = Instance.new("Part")
            p.Name = "Hole"
            p.Anchored = true
            p.Size = Vector3.new(4, 4, 4)
            p.CFrame = cf
            p.Parent = m
            m.Parent = Workspace
            if BH.Enabled then buildFX(m) end
            game:GetService("Debris"):AddItem(m, 12)
            Library:Notify({Title="BH", Description="테스트 BH를 생성했습니다", Time=2})
        end,
    })

    local bhNames = {}
    for k in pairs(BH.Options) do table.insert(bhNames, k) end
    table.sort(bhNames)
    BHOpt:AddDropdown("BHSelect", {
        Text = "외형",
        Values = bhNames,
        Default = 1,
        Callback = function(v)
            BH.Selected = v
            if BH.Enabled then
                clearAll()
                for _, obj in ipairs(Workspace:GetChildren()) do
                    local n = string.lower(obj.Name or "")
                    if n:find("blackhole") then buildFX(obj) end
                end
            end
        end,
    })
    BHOpt:AddInput("BHCustomId", {
        Text = "커스텀 Asset ID",
        Default = "",
        Placeholder = "예: 15637811539",
        Callback = function(v) BH.CustomId = tostring(v or ""):gsub("%D", "") end,
    })
    BHOpt:AddToggle("BHUseCustom", {
        Text = "커스텀 ID 사용",
        Default = false,
        Callback = function(v) BH.UseCustom = v end,
    })

    BHSnd:AddLabel("출현 시 사운드는 위 토글로ON")
    BHSnd:AddButton({
        Text = "사운드 테스트",
        Func = function()
            BH.PlaySound = true
            playBHSound()
        end,
    })

    Library:OnUnload(stopWatch)
end

-- 설정
do
    local MenuGroup = Tabs.Settings:AddLeftGroupbox("메뉴")
    MenuGroup:AddButton({
        Text = "Unload",
        Func = function() Library:Unload() end,
    })
    ThemeManager:SetLibrary(Library)
    SaveManager:SetLibrary(Library)
    SaveManager:IgnoreThemeSettings()
    ThemeManager:SetFolder("tyonnHUB")
    SaveManager:SetFolder("tyonnHUB")
    SaveManager:BuildConfigSection(Tabs.Settings)
    ThemeManager:ApplyToTab(Tabs.Settings)

    -- 맨 아래: 제작자 크레딧
    local CreditGB = Tabs.Settings:AddRightGroupbox("제작자")
    CreditGB:AddLabel("오너: 포저s")
    CreditGB:AddLabel("유저명: pozas12112")
    local ownerUserId = nil
    pcall(function()
        ownerUserId = Players:GetUserIdFromNameAsync("pozas12112")
    end)
    if ownerUserId then
        CreditGB:AddLabel("UserId: " .. tostring(ownerUserId))
        CreditGB:AddLabel("스킨 (헤드샷):")
        CreditGB:AddLabel("rbxthumb://type=AvatarHeadShot&id=" .. ownerUserId .. "&w=150&h=150")
    else
        CreditGB:AddLabel("스킨: pozas12112")
    end
    CreditGB:AddButton({
        Text = "오너의프로필 URL 복사",
        Func = function()
            pcall(function()
                local url
                if ownerUserId then
                    url = "https://www.roblox.com/users/" .. ownerUserId .. "/profile"
                else
                    url = "https://www.roblox.com/users/profile?username=pozas12112"
                end
                if setclipboard then
                    setclipboard(url)
                    Library:Notify({Title="제작자", Description="프로필 URL 복사했습니다", Time=2})
                end
            end)
        end,
    })
    CreditGB:AddLabel("────────────")
    CreditGB:AddLabel("협력자: 에무군")
    CreditGB:AddLabel("협력자: 냉소HUB")
end

Library:Notify({
    Title = "tyonn HUB",
    Description = "실행되었습니다. 모든 기능을 탭에 이식 완료했습니다.",
    Time = 5
})
print("[tyonn HUB] Loaded successfully")
pcall(function() SaveManager:LoadAutoloadConfig() end)

-- ============================================================
-- 부속: 촌 허브 인트로 + StatusHUD + 소용돌이 + Galaxy (키 인증 후 동시 실행)
-- ============================================================
task.spawn(function()
    local HttpService = game:GetService("HttpService")
    local Stats = game:GetService("Stats")
    local player = LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    -- ===== 인트로 (음성 + 자막) =====
    pcall(function()
        local GROUP_NAME_TEXT = "응가 대표 포저s"
        local GROUP_NAME_VOICE = "응가 대표 포저에스"
        local lines = {
            {
                text = "이번에는 촌 허브를 사용해 주셔서 감사합니다. 응가, 응가, 대박이이이이",
                voice = "이번에는 촌 허브를 사용해 주셔서 감사합니다. 응가, 응가, 대박이이이이",
            },
            {
                text = "오너、" .. GROUP_NAME_TEXT .. "。협력자、에무군、카파루아。너희는 우리를 숭배해라아아아아아",
                voice = "오너、" .. GROUP_NAME_VOICE .. "。협력자、에무군、카파루아。너희는 우리를 숭배해라아아아아아",
            },
        }
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        local getAsset = getcustomasset or getsynasset
        if not req or not getAsset or not writefile then return end

        local introGui = Instance.new("ScreenGui")
        introGui.Name = "ChonHubIntro"
        introGui.ResetOnSpawn = false
        introGui.Parent = (gethui and gethui()) or playerGui

        local introLabel = Instance.new("TextLabel")
        introLabel.Size = UDim2.new(1, 0, 0, 70)
        introLabel.Position = UDim2.new(0, 0, 0.8, 0)
        introLabel.BackgroundTransparency = 1
        introLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        introLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        introLabel.TextStrokeTransparency = 0
        introLabel.TextScaled = true
        introLabel.Font = Enum.Font.Creepster
        introLabel.Text = ""
        introLabel.Parent = introGui

        for i, line in ipairs(lines) do
            pcall(function()
                introLabel.Text = line.text
                local url = "https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&tl=ja&q="
                    .. HttpService:UrlEncode(line.voice)
                local res = req({Url = url, Method = "GET"})
                if res and res.Body then
                    local file = "chonhub_voice_" .. i .. ".mp3"
                    writefile(file, res.Body)
                    local sound = Instance.new("Sound")
                    sound.SoundId = getAsset(file)
                    sound.Volume = 5
                    sound.Parent = SoundService
                    sound:Play()
                    sound.Ended:Wait()
                    sound:Destroy()
                end
            end)
            task.wait(0.3)
        end
        introLabel.Text = ""
        introGui:Destroy()
    end)

    -- ===== Status HUD =====
    local statusGui = Instance.new("ScreenGui")
    statusGui.Name = "StatusHUD"
    statusGui.ResetOnSpawn = false
    statusGui.IgnoreGuiInset = true
    statusGui.Parent = playerGui

    local pill = Instance.new("Frame")
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 8)
    pill.Size = UDim2.new(0, 360, 0, 34)
    pill.BackgroundColor3 = Color3.new(1, 1, 1)
    pill.BackgroundTransparency = 0.35
    pill.BorderSizePixel = 0
    pill.Parent = statusGui
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
    local hudStroke = Instance.new("UIStroke", pill)
    hudStroke.Color = Color3.new(0, 0, 0)
    hudStroke.Thickness = 1.5
    hudStroke.Transparency = 0.2

    local hudLabel = Instance.new("TextLabel")
    hudLabel.BackgroundTransparency = 1
    hudLabel.Size = UDim2.fromScale(1, 1)
    hudLabel.Font = Enum.Font.GothamBold
    hudLabel.TextScaled = true
    hudLabel.TextColor3 = Color3.new(0, 0, 0)
    hudLabel.Text = "..."
    hudLabel.Parent = pill
    local pad = Instance.new("UIPadding", hudLabel)
    pad.PaddingLeft = UDim.new(0, 14)
    pad.PaddingRight = UDim.new(0, 14)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)

    local function getPing()
        local ok, v = pcall(function()
            return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        return ok and math.floor(v + 0.5) or 0
    end

    -- ===== 리스폰 검은 소용돌이 =====
    local spawns, spinImages = {}, {}
    local function setupSpawn(sp)
        if sp:GetAttribute("BlackSwirl") then return end
        sp:SetAttribute("BlackSwirl", true)
        table.insert(spawns, sp)
        local tex = "rbxasset://textures/SpawnLocation.png"
        for _, d in ipairs(sp:GetChildren()) do
            if d:IsA("Decal") then
                if d.Texture ~= "" then tex = d.Texture end
                d.Transparency = 1
            end
        end
        sp.Color = Color3.fromRGB(235, 235, 235)
        local sg = Instance.new("SurfaceGui")
        sg.Name = "BlackSwirlGui"
        sg.Face = Enum.NormalId.Top
        sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        sg.PixelsPerStud = 50
        sg.LightInfluence = 0
        sg.Brightness = 1
        sg.Parent = sp
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.fromScale(0.5, 0.5)
        img.Size = UDim2.fromScale(1, 1)
        img.Image = tex
        img.ImageColor3 = Color3.new(0, 0, 0)
        img.ScaleType = Enum.ScaleType.Fit
        img.Parent = sg
        local ar = Instance.new("UIAspectRatioConstraint", img)
        ar.AspectRatio = 1
        ar.DominantAxis = Enum.DominantAxis.Height
        table.insert(spinImages, img)
    end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("SpawnLocation") then setupSpawn(d) end
    end
    Workspace.DescendantAdded:Connect(function(d)
        if d:IsA("SpawnLocation") then task.wait(); setupSpawn(d) end
    end)

    local function nearestSpawn(pos)
        local rl = player.RespawnLocation
        if rl and rl.Parent then return rl end
        local best, bd
        for _, sp in ipairs(spawns) do
            if sp.Parent then
                local dist = (sp.Position - pos).Magnitude
                if not bd or dist < bd then best, bd = sp, dist end
            end
        end
        return best
    end

    -- ===== Galaxy + 흑백 번개 (강화판) =====
    local GALAXY = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(10, 5, 40)),
        ColorSequenceKeypoint.new(0.25, Color3.fromRGB(80, 30, 160)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(30, 80, 200)),
        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(190, 60, 220)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(10, 5, 40)),
    })
    local BWSeq = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
    })
    local spinning, bolts = {}, {}
    local function isYellow2(c)
        local h, s, v = c:ToHSV()
        return s > 0.3 and v > 0.5 and h > 0.08 and h < 0.22
    end
    local function classify(c)
        if isYellow2(c) then return "yellow" end
        local _, s, v = c:ToHSV()
        if s < 0.15 then
            if v > 0.75 then return "white" end
            if v > 0.2 then return "gray" end
        end
        return nil
    end
    local function setGradient(obj, seq, name)
        for _, g in ipairs(obj:GetChildren()) do
            if g:IsA("UIGradient") and not g.Name:find("Grad$") then g:Destroy() end
        end
        if obj:FindFirstChild(name) then return end
        local g = Instance.new("UIGradient")
        g.Name = name
        g.Color = seq
        g.Parent = obj
        table.insert(spinning, g)
    end
    local function makeBolt2(parent)
        local old = parent:FindFirstChild("AnimeBolt")
        if old then old:Destroy() end
        local holder = Instance.new("Frame")
        holder.Name = "AnimeBolt"
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.AnchorPoint = Vector2.new(0.5, 0.5)
        holder.Position = UDim2.fromScale(0.5, 0.5)
        holder.Size = UDim2.fromOffset(28, 28)
        holder.ZIndex = 200
        holder.Parent = parent
        -- 흰색십자가
        local vbar = Instance.new("Frame")
        vbar.BorderSizePixel = 0
        vbar.BackgroundColor3 = Color3.new(1, 1, 1)
        vbar.AnchorPoint = Vector2.new(0.5, 0.5)
        vbar.Position = UDim2.fromScale(0.5, 0.5)
        vbar.Size = UDim2.fromOffset(7, 26)
        vbar.ZIndex = 201
        vbar.Parent = holder
        local hbar = Instance.new("Frame")
        hbar.BorderSizePixel = 0
        hbar.BackgroundColor3 = Color3.new(1, 1, 1)
        hbar.AnchorPoint = Vector2.new(0.5, 0.5)
        hbar.Position = UDim2.fromScale(0.5, 0.35)
        hbar.Size = UDim2.fromOffset(22, 7)
        hbar.ZIndex = 201
        hbar.Parent = holder
        table.insert(bolts, holder)
        return holder
    end

    local function processGalaxy(obj)
        if obj:GetAttribute("GalaxyDone") then return end
        if obj.Name == "AnimeBolt" or obj:FindFirstAncestor("AnimeBolt") then return end
        if obj:IsA("UIGradient") then return end
        if obj:IsDescendantOf(statusGui) or obj == statusGui then return end
        pcall(function()
            if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) then
                local n = obj.Name:lower()
                if n:find("coin") or n:find("코인") then
                    obj:SetAttribute("GalaxyDone", true)
                    obj.ImageTransparency = 1
                    makeBolt2(obj)
                    return
                end
            end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                for _, e in ipairs({"🪙", "💰"}) do
                    if obj.Text:find(e, 1, true) then
                        obj:SetAttribute("GalaxyDone", true)
                        obj.Text = obj.Text:gsub(e, ""):gsub("^%s+", "")
                        makeBolt2(obj)
                        return
                    end
                end
            end
            if obj:IsA("UIStroke") and isYellow2(obj.Color) then
                obj.Color = Color3.new(1, 1, 1)
            end
            if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and isYellow2(obj.ImageColor3) then
                obj.ImageColor3 = Color3.new(1, 1, 1)
                setGradient(obj, BWSeq, "BWGrad")
            end
            if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("TextLabel")
                or obj:IsA("ImageLabel") or obj:IsA("ImageButton") or obj:IsA("ScrollingFrame") then
                if obj.BackgroundTransparency < 1 then
                    local k = classify(obj.BackgroundColor3)
                    if k then
                        obj:SetAttribute("GalaxyDone", true)
                        obj.BackgroundColor3 = Color3.new(1, 1, 1)
                        if k == "yellow" then
                            setGradient(obj, BWSeq, "BWGrad")
                        else
                            setGradient(obj, GALAXY, "GalaxyGrad")
                        end
                    end
                end
            end
        end)
    end
    do
        local n = 0
        for _, d in ipairs(playerGui:GetDescendants()) do
            processGalaxy(d)
            n += 1
            if n >= 400 then break end
        end
        local debounce = false
        playerGui.DescendantAdded:Connect(function(d)
            if debounce then return end
            debounce = true
            task.delay(0.5, function()
                debounce = false
                processGalaxy(d)
            end)
        end)
    end

    -- 매프레임
    local t, acc = 0, 0
    RunService.RenderStepped:Connect(function(dt)
        t += dt
        acc += dt
        for _, img in ipairs(spinImages) do
            if img.Parent then img.Rotation = (t * 90) % 360 end
        end
        for _, g in ipairs(spinning) do
            if g.Parent then g.Rotation = (t * 40) % 360 end
        end
        for _, b in ipairs(bolts) do
            if b.Parent then b.Rotation = (t * 180) % 360 end
        end
        if acc < 0.1 then return end
        acc = 0
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (root and hum) then return end
        local speed = root.AssemblyLinearVelocity.Magnitude
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char}
        local hit = Workspace:Raycast(root.Position, Vector3.new(0, -2000, 0), params)
        local groundText = "---"
        if hit then
            local d = root.Position.Y - hit.Position.Y - (hum.HipHeight + root.Size.Y / 2)
            groundText = string.format("%.1f", math.max(d, 0))
        end
        local spText = "---"
        local sp = nearestSpawn(root.Position)
        if sp then
            spText = string.format("%.1f", (sp.Position - root.Position).Magnitude)
        end
        hudLabel.Text = string.format("%dms | 속도 %.1f | 지면 %s | 리스폰 %s",
            getPing(), speed, groundText, spText)
    end)
end)
