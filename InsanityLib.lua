--[[
    InsanityLib.lua
    Custom UI Library for Insanity Scripts
    Inspired by Mercury / Serika theme
]]

local InsanityLib = {}
InsanityLib.__index = InsanityLib

local Players          = game:GetService("Players")
local LocalPlayer      = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")

local Theme = {
    Background     = Color3.fromRGB(30,  30,  30),
    BackgroundDark = Color3.fromRGB(24,  24,  24),
    Surface        = Color3.fromRGB(37,  37,  37),
    SurfaceAlt     = Color3.fromRGB(42,  42,  42),
    Border         = Color3.fromRGB(55,  55,  55),
    Accent         = Color3.fromRGB(240, 192, 64),
    TextPrimary    = Color3.fromRGB(220, 220, 220),
    TextSecondary  = Color3.fromRGB(140, 140, 140),
    TextMuted      = Color3.fromRGB(100, 100, 100),
    ToggleOff      = Color3.fromRGB(55,  55,  55),
    ToggleOn       = Color3.fromRGB(240, 192, 64),
    ButtonDanger   = Color3.fromRGB(180, 50,  50),
    White          = Color3.fromRGB(255, 255, 255),
    Black          = Color3.fromRGB(0,   0,   0),
}

-- Roblox spritesheet icons (rbxassetid://3926305904)
-- Each icon is a 36x36 crop from the sheet
local Icons = {
    -- General UI
    bolt       = {964, 404},  -- lightning / auto
    person     = {804, 764},  -- player
    eye        = {884, 884},  -- esp / visual
    gear       = {924, 764},  -- settings
    info       = {764, 764},  -- info
    chat       = {764, 844},  -- discord
    shield     = {964, 764},  -- parry / defense
    sword      = {844, 844},  -- combat
    run        = {804, 844},  -- speed
    heart      = {844, 764},  -- health / safe
    lock       = {764, 884},  -- lock / key
    trash      = {924, 844},  -- delete / unload
    copy       = {884, 764},  -- copy / clipboard
    play       = {764, 924},  -- auto / start
    stop       = {804, 924},  -- stop
    check      = {764, 804},  -- confirm
    warning    = {924, 884},  -- warning / experiment
    crosshair  = {884, 924},  -- hitbox / aim
    map        = {844, 924},  -- map / location
    zap        = {924, 924},  -- instant / fast
    generator  = {964, 844},  -- generator
    box        = {964, 884},  -- fuse box / crate
    target     = {884, 804},  -- esp target
    battery    = {804, 804},  -- battery
    wifi       = {844, 804},  -- wire / network
    trap       = {764, 964},  -- trap
    stamina    = {804, 884},  -- stamina
    teleport   = {844, 884},  -- teleport / escape
    barricade  = {924, 804},  -- barricade
    noeye      = {964, 804},  -- no blindness
    shake      = {804, 964},  -- shake
    distance   = {844, 964},  -- distance
    slider     = {884, 964},  -- slider/range
    walk       = {924, 964},  -- walk speed
}

local ICON_SHEET = "rbxassetid://3926305904"

local function Tween(obj, props, duration, style, direction)
    style     = style     or Enum.EasingStyle.Quad
    direction = direction or Enum.EasingDirection.Out
    TweenService:Create(obj, TweenInfo.new(duration or 0.15, style, direction), props):Play()
end

local function MakeFrame(props)
    local f = Instance.new("Frame")
    for k,v in pairs(props) do f[k]=v end
    return f
end

local function MakeLabel(props)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.TextXAlignment = Enum.TextXAlignment.Left
    for k,v in pairs(props) do l[k]=v end
    return l
end

local function MakeButton(props)
    local b = Instance.new("TextButton")
    b.AutoButtonColor = false
    b.Font = Enum.Font.Gotham
    for k,v in pairs(props) do b[k]=v end
    return b
end

local function MakeImage(props)
    local i = Instance.new("ImageLabel")
    i.BackgroundTransparency = 1
    for k,v in pairs(props) do i[k]=v end
    return i
end

local function Corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
end

local function Stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = thickness or 1
    s.Parent = parent
    return s
end

local function Padding(parent, all, top, bottom, left, right)
    local p = Instance.new("UIPadding")
    if all then
        p.PaddingTop=UDim.new(0,all) p.PaddingBottom=UDim.new(0,all)
        p.PaddingLeft=UDim.new(0,all) p.PaddingRight=UDim.new(0,all)
    else
        if top    then p.PaddingTop    = UDim.new(0,top)    end
        if bottom then p.PaddingBottom = UDim.new(0,bottom) end
        if left   then p.PaddingLeft   = UDim.new(0,left)   end
        if right  then p.PaddingRight  = UDim.new(0,right)  end
    end
    p.Parent = parent
end

local function ListLayout(parent, direction, padding)
    local l = Instance.new("UIListLayout")
    l.FillDirection = direction or Enum.FillDirection.Vertical
    l.Padding = UDim.new(0, padding or 0)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = parent
    return l
end

-- Draws a small icon from the spritesheet inside a parent frame
local function AddIcon(parent, iconKey, size, x, y, color)
    size = size or 16
    x    = x    or 0
    y    = y    or 0
    local coords = Icons[iconKey]
    if not coords then return end
    local img = MakeImage({
        Size             = UDim2.new(0, size, 0, size),
        Position         = UDim2.new(0, x, 0.5, -size/2 + y),
        Image            = ICON_SHEET,
        ImageRectOffset  = Vector2.new(coords[1], coords[2]),
        ImageRectSize    = Vector2.new(36, 36),
        ImageColor3      = color or Theme.TextMuted,
        Parent           = parent,
    })
    return img
end

local function MakeDraggable(frame, handle)
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = input.Position
            startPos  = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+delta.X, startPos.Y.Scale, startPos.Y.Offset+delta.Y)
        end
    end)
end

-- ========================
-- CreateWindow
-- ========================
function InsanityLib:CreateWindow(config)
    config = config or {}
    local title   = config.Title   or "Insanity Scripts"
    local version = config.Version or "V.0.1"
    local key     = config.Key     or Enum.KeyCode.K

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name           = "InsanityScripts"
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.ResetOnSpawn   = false
    screenGui.IgnoreGuiInset = true
    pcall(function() screenGui.Parent = CoreGui end)
    if not screenGui.Parent then screenGui.Parent = LocalPlayer.PlayerGui end

    local mainFrame = MakeFrame({
        Name             = "MainFrame",
        Size             = UDim2.new(0, 600, 0, 500),
        Position         = UDim2.new(0.5,-300,0.5,-250),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel  = 0,
        Parent           = screenGui,
    })
    Corner(mainFrame, 10)
    Stroke(mainFrame, Theme.Border, 1)

    -- Shadow
    MakeImage({
        Size             = UDim2.new(1,30,1,30),
        Position         = UDim2.new(0,-15,0,-15),
        Image            = "rbxassetid://6014261993",
        ImageColor3      = Theme.Black,
        ImageTransparency = 0.5,
        ScaleType        = Enum.ScaleType.Slice,
        SliceCenter      = Rect.new(49,49,450,450),
        ZIndex           = 0,
        Parent           = mainFrame,
    })

    -- Title bar
    local titleBar = MakeFrame({
        Size             = UDim2.new(1,0,0,38),
        BackgroundColor3 = Theme.BackgroundDark,
        BorderSizePixel  = 0,
        Parent           = mainFrame,
    })
    Corner(titleBar, 10)
    MakeFrame({ Size=UDim2.new(1,0,0,10), Position=UDim2.new(0,0,1,-10), BackgroundColor3=Theme.BackgroundDark, BorderSizePixel=0, Parent=titleBar })

    -- Moon icon
    local moon = MakeFrame({ Size=UDim2.new(0,16,0,16), Position=UDim2.new(0,12,0.5,-8), BackgroundColor3=Theme.Accent, BorderSizePixel=0, Parent=titleBar })
    Corner(moon, 8)
    local moonCut = MakeFrame({ Size=UDim2.new(0,12,0,12), Position=UDim2.new(0,5,0,-2), BackgroundColor3=Theme.BackgroundDark, BorderSizePixel=0, Parent=moon })
    Corner(moonCut, 6)

    MakeLabel({ Size=UDim2.new(1,-80,1,0), Position=UDim2.new(0,36,0,0), Text=title, TextColor3=Theme.TextSecondary, TextSize=13, Parent=titleBar })

    local closeBtn = MakeButton({ Size=UDim2.new(0,20,0,20), Position=UDim2.new(1,-28,0.5,-10), BackgroundColor3=Theme.SurfaceAlt, Text="✕", TextColor3=Theme.TextMuted, TextSize=11, Parent=titleBar })
    Corner(closeBtn, 10)
    closeBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end)
    closeBtn.MouseEnter:Connect(function() Tween(closeBtn,{BackgroundColor3=Theme.ButtonDanger,TextColor3=Theme.White},0.1) end)
    closeBtn.MouseLeave:Connect(function() Tween(closeBtn,{BackgroundColor3=Theme.SurfaceAlt,TextColor3=Theme.TextMuted},0.1) end)
    MakeDraggable(mainFrame, titleBar)

    -- URL bar
    local urlBar = MakeFrame({ Size=UDim2.new(1,-20,0,28), Position=UDim2.new(0,10,0,44), BackgroundColor3=Theme.Surface, BorderSizePixel=0, Parent=mainFrame })
    Corner(urlBar, 6)
    Stroke(urlBar, Theme.Border, 1)
    AddIcon(urlBar, "target", 12, 10)
    MakeLabel({ Size=UDim2.new(1,-30,1,0), Position=UDim2.new(0,28,0,0), Text="https://insanity-scripts.gg/home", TextColor3=Theme.TextMuted, TextSize=11, Parent=urlBar })

    -- Profile card
    local profileCard = MakeFrame({ Size=UDim2.new(1,-20,0,72), Position=UDim2.new(0,10,0,80), BackgroundColor3=Theme.Surface, BorderSizePixel=0, Parent=mainFrame })
    Corner(profileCard, 8)
    Stroke(profileCard, Theme.Border, 1)

    local avatar = MakeFrame({ Size=UDim2.new(0,50,0,50), Position=UDim2.new(0,12,0.5,-25), BackgroundColor3=Theme.SurfaceAlt, BorderSizePixel=0, Parent=profileCard })
    Corner(avatar, 25)
    Stroke(avatar, Theme.Border, 1)
    pcall(function()
        local img = Instance.new("ImageLabel")
        img.Size=UDim2.new(1,0,1,0) img.BackgroundTransparency=1
        img.Image="https://www.roblox.com/headshot-thumbnail/image?userId="..LocalPlayer.UserId.."&width=150&height=150&format=png"
        Corner(img,25) img.Parent=avatar
    end)

    local welcome = MakeLabel({ Size=UDim2.new(0,300,0,22), Position=UDim2.new(0,74,0,8), Text="Welcome,  <font color=\"#F0C040\"><b>"..LocalPlayer.DisplayName.."</b></font>", TextColor3=Theme.TextPrimary, TextSize=18, Font=Enum.Font.GothamBold, RichText=true, Parent=profileCard })
    MakeLabel({ Size=UDim2.new(0,200,0,16), Position=UDim2.new(0,74,0,30), Text="@"..LocalPlayer.Name, TextColor3=Theme.Accent, TextSize=12, Parent=profileCard })
    local clockLabel = MakeLabel({ Size=UDim2.new(0,80,0,16), Position=UDim2.new(0,74,0,48), Text="00:00", TextColor3=Theme.TextMuted, TextSize=11, Parent=profileCard })

    local profileIcons = MakeFrame({ Size=UDim2.new(0,74,0,30), Position=UDim2.new(1,-86,0.5,-15), BackgroundTransparency=1, Parent=profileCard })
    ListLayout(profileIcons, Enum.FillDirection.Horizontal, 6)
    for _, ico in ipairs({"info","gear"}) do
        local btn = MakeFrame({ Size=UDim2.new(0,34,0,30), BackgroundColor3=Theme.SurfaceAlt, BorderSizePixel=0, Parent=profileIcons })
        Corner(btn, 6) Stroke(btn, Theme.Border, 1)
        AddIcon(btn, ico, 14, 10)
    end

    task.spawn(function()
        while task.wait(1) do
            local t = os.date("*t")
            clockLabel.Text = string.format("%02d:%02d", t.hour, t.min)
        end
    end)

    -- Tabs row
    local tabsScroll = Instance.new("ScrollingFrame")
    tabsScroll.Size=UDim2.new(1,-20,0,82) tabsScroll.Position=UDim2.new(0,10,0,160)
    tabsScroll.BackgroundTransparency=1 tabsScroll.BorderSizePixel=0
    tabsScroll.ScrollBarThickness=0 tabsScroll.CanvasSize=UDim2.new(0,0,0,0)
    tabsScroll.AutomaticCanvasSize=Enum.AutomaticSize.X
    tabsScroll.ScrollingDirection=Enum.ScrollingDirection.X
    tabsScroll.Parent=mainFrame

    local tabsList = MakeFrame({ Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Parent=tabsScroll })
    ListLayout(tabsList, Enum.FillDirection.Horizontal, 8)

    -- Content area
    local contentArea = Instance.new("ScrollingFrame")
    contentArea.Name="ContentArea"
    contentArea.Size=UDim2.new(1,-20,0,202)
    contentArea.Position=UDim2.new(0,10,0,250)
    contentArea.BackgroundColor3=Theme.Background
    contentArea.BorderSizePixel=0
    contentArea.ScrollBarThickness=3
    contentArea.ScrollBarImageColor3=Theme.Border
    contentArea.CanvasSize=UDim2.new(0,0,0,0)
    contentArea.AutomaticCanvasSize=Enum.AutomaticSize.Y
    contentArea.Parent=mainFrame

    MakeFrame({ Size=UDim2.new(1,-20,0,1), Position=UDim2.new(0,10,0,248), BackgroundColor3=Theme.Border, BorderSizePixel=0, Parent=mainFrame })

    -- Status bar
    local statusBar = MakeFrame({ Size=UDim2.new(1,0,0,26), Position=UDim2.new(0,0,1,-26), BackgroundColor3=Theme.BackgroundDark, BorderSizePixel=0, Parent=mainFrame })
    MakeFrame({ Size=UDim2.new(1,0,0,10), BackgroundColor3=Theme.BackgroundDark, BorderSizePixel=0, Parent=statusBar })
    Corner(statusBar, 10)
    AddIcon(statusBar, "bolt", 12, 10)
    local statusLabel = MakeLabel({ Size=UDim2.new(0.7,0,1,0), Position=UDim2.new(0,28,0,0), Text=title.." "..version.." — Ready", TextColor3=Theme.TextMuted, TextSize=11, Parent=statusBar })
    local fpsLabel = MakeLabel({ Size=UDim2.new(0,80,1,0), Position=UDim2.new(1,-90,0,0), Text="-- FPS", TextColor3=Theme.TextMuted, TextSize=11, TextXAlignment=Enum.TextXAlignment.Right, Parent=statusBar })

    local fpsTimer, frameCount = 0, 0
    RunService.RenderStepped:Connect(function(dt)
        frameCount=frameCount+1 fpsTimer=fpsTimer+dt
        if fpsTimer>=1 then fpsLabel.Text=frameCount.." FPS" frameCount=0 fpsTimer=0 end
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode==key then mainFrame.Visible=not mainFrame.Visible end
    end)

    -- ========================
    -- Window object
    -- ========================
    local Window = {}
    Window._tabs      = {}
    Window._mainFrame = mainFrame
    Window._screenGui = screenGui

    function Window:SetStatus(text) statusLabel.Text = tostring(text) end

    function Window:Notify(config)
        config = config or {}
        local notif = MakeFrame({ Size=UDim2.new(0,270,0,64), Position=UDim2.new(1,10,1,-74), BackgroundColor3=Theme.Surface, BorderSizePixel=0, Parent=screenGui })
        Corner(notif,8) Stroke(notif,Theme.Accent,1)
        AddIcon(notif, "bolt", 14, 10, -4, Theme.Accent)
        MakeLabel({ Size=UDim2.new(1,-50,0,22), Position=UDim2.new(0,32,0,6), Text=config.Title or "Notification", TextColor3=Theme.Accent, TextSize=13, Font=Enum.Font.GothamBold, Parent=notif })
        MakeLabel({ Size=UDim2.new(1,-20,0,18), Position=UDim2.new(0,32,0,30), Text=config.Message or "", TextColor3=Theme.TextSecondary, TextSize=11, Parent=notif })
        Tween(notif,{Position=UDim2.new(1,-280,1,-74)},0.3,Enum.EasingStyle.Back)
        task.delay(config.Duration or 5, function()
            Tween(notif,{Position=UDim2.new(1,10,1,-74)},0.3)
            task.wait(0.35) notif:Destroy()
        end)
    end

    function Window:Destroy() screenGui:Destroy() end

    -- ========================
    -- Tab
    -- ========================
    function Window:Tab(config)
        config = config or {}
        local tabName = config.Name or "Tab"
        local tabIcon = config.Icon or ""

        local tabBtn = MakeButton({ Size=UDim2.new(0,76,0,76), BackgroundColor3=Theme.Surface, Text="", BorderSizePixel=0, Parent=tabsList })
        Corner(tabBtn, 8)
        local tabStroke = Stroke(tabBtn, Theme.Border, 1)

        -- Tab icon image
        local iconImg = MakeImage({ Size=UDim2.new(0,24,0,24), Position=UDim2.new(0.5,-12,0,12), Image=tabIcon, ImageColor3=Theme.TextMuted, Parent=tabBtn })

        -- Tab name label
        local nameLabel = MakeLabel({ Size=UDim2.new(1,-4,0,14), Position=UDim2.new(0,2,1,-18), Text=tabName, TextColor3=Theme.TextMuted, TextSize=10, TextXAlignment=Enum.TextXAlignment.Center, Parent=tabBtn })

        -- Content frame
        local tabContent = MakeFrame({ Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false, Parent=contentArea })
        ListLayout(tabContent, Enum.FillDirection.Vertical, 5)
        Padding(tabContent, nil, 4, 8, 0, 0)

        local function Activate()
            for _, t in ipairs(Window._tabs) do
                t._content.Visible = false
                Tween(t._btn,{BackgroundColor3=Theme.Surface},0.15)
                t._stroke.Color=Theme.Border
                t._nameLabel.TextColor3=Theme.TextMuted
                if t._iconImg then t._iconImg.ImageColor3=Theme.TextMuted end
            end
            tabContent.Visible=true
            Tween(tabBtn,{BackgroundColor3=Theme.SurfaceAlt},0.15)
            tabStroke.Color=Theme.Accent
            nameLabel.TextColor3=Theme.Accent
            iconImg.ImageColor3=Theme.Accent
        end

        tabBtn.MouseButton1Click:Connect(Activate)
        tabBtn.MouseEnter:Connect(function() if not tabContent.Visible then Tween(tabBtn,{BackgroundColor3=Theme.SurfaceAlt},0.1) end end)
        tabBtn.MouseLeave:Connect(function() if not tabContent.Visible then Tween(tabBtn,{BackgroundColor3=Theme.Surface},0.1) end end)

        local Tab = {}
        Tab._btn=tabBtn Tab._content=tabContent Tab._stroke=tabStroke
        Tab._nameLabel=nameLabel Tab._iconImg=iconImg Tab._activate=Activate
        table.insert(Window._tabs, Tab)
        if #Window._tabs==1 then Activate() end

        -- ========================
        -- Section
        -- ========================
        function Tab:Section(name, iconKey)
            local sec = MakeLabel({ Size=UDim2.new(1,-10,0,22), Text=(iconKey and "  " or "")..name, TextColor3=Theme.TextMuted, TextSize=10, Font=Enum.Font.GothamBold, Parent=tabContent })
            if iconKey then AddIcon(sec, iconKey, 12, 2, 0, Theme.Accent) end
            MakeFrame({ Size=UDim2.new(1,-10,0,1), Position=UDim2.new(0,0,1,-1), BackgroundColor3=Theme.Border, BorderSizePixel=0, Parent=sec })
        end

        -- ========================
        -- Toggle
        -- ========================
        function Tab:Toggle(config)
            config = config or {}
            local name     = config.Name     or "Toggle"
            local default  = config.Default  or false
            local callback = config.Callback or function() end
            local iconKey  = config.Icon     or "check"
            local state    = default

            local row = MakeFrame({ Size=UDim2.new(1,-10,0,38), BackgroundColor3=Theme.Surface, BorderSizePixel=0, Parent=tabContent })
            Corner(row,6) Stroke(row,Theme.Border,1)

            -- Left accent bar (lights up when on)
            local accent = MakeFrame({ Size=UDim2.new(0,3,0.6,0), Position=UDim2.new(0,0,0.2,0), BackgroundColor3=state and Theme.Accent or Theme.Border, BorderSizePixel=0, Parent=row })
            Corner(accent,2)

            -- Icon
            local ico = AddIcon(row, iconKey, 16, 14, 0, state and Theme.Accent or Theme.TextMuted)

            -- Label
            MakeLabel({ Size=UDim2.new(1,-80,1,0), Position=UDim2.new(0,38,0,0), Text=name, TextColor3=Theme.TextPrimary, TextSize=13, Parent=row })

            -- Switch
            local track = MakeFrame({ Size=UDim2.new(0,36,0,20), Position=UDim2.new(1,-48,0.5,-10), BackgroundColor3=state and Theme.ToggleOn or Theme.ToggleOff, BorderSizePixel=0, Parent=row })
            Corner(track,10)
            local thumb = MakeFrame({ Size=UDim2.new(0,16,0,16), Position=UDim2.new(0,state and 18 or 2,0.5,-8), BackgroundColor3=Theme.White, BorderSizePixel=0, Parent=track })
            Corner(thumb,8)

            local function UpdateVisual()
                Tween(track,{BackgroundColor3=state and Theme.ToggleOn or Theme.ToggleOff},0.15)
                Tween(thumb,{Position=UDim2.new(0,state and 18 or 2,0.5,-8)},0.15)
                Tween(accent,{BackgroundColor3=state and Theme.Accent or Theme.Border},0.15)
                if ico then Tween(ico,{ImageColor3=state and Theme.Accent or Theme.TextMuted},0.15) end
            end

            local clickBtn = MakeButton({ Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="", Parent=row })
            clickBtn.MouseButton1Click:Connect(function() state=not state UpdateVisual() pcall(callback,state) end)
            clickBtn.MouseEnter:Connect(function() Tween(row,{BackgroundColor3=Theme.SurfaceAlt},0.1) end)
            clickBtn.MouseLeave:Connect(function() Tween(row,{BackgroundColor3=Theme.Surface},0.1) end)
            UpdateVisual()

            local Obj={}
            function Obj:Set(v) state=v UpdateVisual() pcall(callback,state) end
            function Obj:Get() return state end
            return Obj
        end

        -- ========================
        -- Slider
        -- ========================
        function Tab:Slider(config)
            config = config or {}
            local name     = config.Name     or "Slider"
            local min      = config.Min      or 0
            local max      = config.Max      or 100
            local default  = config.Default  or min
            local callback = config.Callback or function() end
            local iconKey  = config.Icon     or "slider"
            local value    = math.clamp(default,min,max)

            local row = MakeFrame({ Size=UDim2.new(1,-10,0,56), BackgroundColor3=Theme.Surface, BorderSizePixel=0, Parent=tabContent })
            Corner(row,6) Stroke(row,Theme.Border,1)
            Padding(row,nil,8,8,12,12)

            local topRow = MakeFrame({ Size=UDim2.new(1,0,0,18), BackgroundTransparency=1, Parent=row })
            AddIcon(topRow, iconKey, 14, 0, 0, Theme.Accent)
            MakeLabel({ Size=UDim2.new(0.7,-20,1,0), Position=UDim2.new(0,20,0,0), Text=name, TextColor3=Theme.TextPrimary, TextSize=13, Parent=topRow })
            local valLabel = MakeLabel({ Size=UDim2.new(0.3,0,1,0), Position=UDim2.new(0.7,0,0,0), Text=tostring(math.round(value)), TextColor3=Theme.Accent, TextSize=13, TextXAlignment=Enum.TextXAlignment.Right, Parent=topRow })

            local trackBg = MakeFrame({ Size=UDim2.new(1,0,0,4), Position=UDim2.new(0,0,0,30), BackgroundColor3=Theme.Border, BorderSizePixel=0, Parent=row })
            Corner(trackBg,2)
            local fill = MakeFrame({ Size=UDim2.new((value-min)/(max-min),0,1,0), BackgroundColor3=Theme.Accent, BorderSizePixel=0, Parent=trackBg })
            Corner(fill,2)
            local thumb = MakeFrame({ Size=UDim2.new(0,14,0,14), Position=UDim2.new((value-min)/(max-min),-7,0.5,-7), BackgroundColor3=Theme.Accent, BorderSizePixel=0, Parent=trackBg })
            Corner(thumb,7) Stroke(thumb,Theme.BackgroundDark,2)

            local dragging=false
            local function Update(inputX)
                local pct=math.clamp((inputX-trackBg.AbsolutePosition.X)/trackBg.AbsoluteSize.X,0,1)
                value=math.round(min+(max-min)*pct)
                valLabel.Text=tostring(value)
                Tween(fill,{Size=UDim2.new(pct,0,1,0)},0.05)
                Tween(thumb,{Position=UDim2.new(pct,-7,0.5,-7)},0.05)
                pcall(callback,value)
            end
            trackBg.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true Update(i.Position.X) end end)
            UserInputService.InputChanged:Connect(function(i) if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then Update(i.Position.X) end end)
            UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)

            local Obj={}
            function Obj:Set(v) value=math.clamp(math.round(v),min,max) local pct=(value-min)/(max-min) valLabel.Text=tostring(value) fill.Size=UDim2.new(pct,0,1,0) thumb.Position=UDim2.new(pct,-7,0.5,-7) pcall(callback,value) end
            function Obj:Get() return value end
            return Obj
        end

        -- ========================
        -- Button
        -- ========================
        function Tab:Button(config)
            config = config or {}
            local name     = config.Name     or "Button"
            local callback = config.Callback or function() end
            local danger   = config.Danger   or false
            local iconKey  = config.Icon     or (danger and "trash" or "play")

            local row = MakeButton({ Size=UDim2.new(1,-10,0,38), BackgroundColor3=danger and Theme.ButtonDanger or Theme.Surface, Text="", BorderSizePixel=0, Parent=tabContent })
            Corner(row,6) Stroke(row,danger and Theme.ButtonDanger or Theme.Border,1)

            local accent = MakeFrame({ Size=UDim2.new(0,3,0.6,0), Position=UDim2.new(0,0,0.2,0), BackgroundColor3=danger and Color3.fromRGB(220,80,80) or Theme.Accent, BorderSizePixel=0, Parent=row })
            Corner(accent,2)

            AddIcon(row, iconKey, 16, 14, 0, danger and Theme.White or Theme.Accent)
            MakeLabel({ Size=UDim2.new(1,-60,1,0), Position=UDim2.new(0,38,0,0), Text=name, TextColor3=danger and Theme.White or Theme.TextPrimary, TextSize=13, Parent=row })
            MakeLabel({ Size=UDim2.new(0,20,1,0), Position=UDim2.new(1,-24,0,0), Text="›", TextColor3=danger and Theme.White or Theme.TextMuted, TextSize=16, TextXAlignment=Enum.TextXAlignment.Center, Parent=row })

            row.MouseButton1Click:Connect(function()
                Tween(row,{BackgroundColor3=danger and Color3.fromRGB(140,30,30) or Theme.SurfaceAlt},0.05)
                task.delay(0.12,function() Tween(row,{BackgroundColor3=danger and Theme.ButtonDanger or Theme.Surface},0.1) end)
                pcall(callback)
            end)
            row.MouseEnter:Connect(function() Tween(row,{BackgroundColor3=danger and Color3.fromRGB(200,60,60) or Theme.SurfaceAlt},0.1) end)
            row.MouseLeave:Connect(function() Tween(row,{BackgroundColor3=danger and Theme.ButtonDanger or Theme.Surface},0.1) end)
        end

        -- ========================
        -- Dropdown
        -- ========================
        function Tab:Dropdown(config)
            config = config or {}
            local name     = config.Name     or "Dropdown"
            local items    = config.Items    or {}
            local default  = config.Default  or (items[1] or "Select...")
            local callback = config.Callback or function() end
            local iconKey  = config.Icon     or "box"
            local selected = default
            local open     = false

            local wrapper = MakeFrame({ Size=UDim2.new(1,-10,0,38), BackgroundColor3=Theme.Surface, BorderSizePixel=0, ClipsDescendants=false, Parent=tabContent })
            Corner(wrapper,6) Stroke(wrapper,Theme.Border,1)

            local accent = MakeFrame({ Size=UDim2.new(0,3,0.6,0), Position=UDim2.new(0,0,0.2,0), BackgroundColor3=Theme.Accent, BorderSizePixel=0, Parent=wrapper })
            Corner(accent,2)

            local header = MakeButton({ Size=UDim2.new(1,0,0,38), BackgroundTransparency=1, Text="", Parent=wrapper })
            AddIcon(header, iconKey, 16, 14, 0, Theme.Accent)
            MakeLabel({ Size=UDim2.new(0.45,-20,1,0), Position=UDim2.new(0,38,0,0), Text=name, TextColor3=Theme.TextPrimary, TextSize=13, Parent=header })
            local selLabel = MakeLabel({ Size=UDim2.new(0.4,0,1,0), Position=UDim2.new(0.5,0,0,0), Text=tostring(selected), TextColor3=Theme.Accent, TextSize=12, TextXAlignment=Enum.TextXAlignment.Right, Parent=header })
            local arrow = MakeLabel({ Size=UDim2.new(0,20,1,0), Position=UDim2.new(1,-24,0,0), Text="▾", TextColor3=Theme.TextMuted, TextSize=12, TextXAlignment=Enum.TextXAlignment.Center, Parent=header })

            local dropList = MakeFrame({ Size=UDim2.new(1,0,0,0), Position=UDim2.new(0,0,1,4), BackgroundColor3=Theme.Surface, BorderSizePixel=0, ClipsDescendants=true, ZIndex=10, Parent=wrapper })
            Corner(dropList,6) Stroke(dropList,Theme.Border,1)
            ListLayout(dropList)

            for _, item in ipairs(items) do
                local label = type(item)=="table" and item[1] or tostring(item)
                local val   = type(item)=="table" and item[2] or item
                local opt = MakeButton({ Size=UDim2.new(1,0,0,30), BackgroundColor3=Theme.Surface, Text="", BorderSizePixel=0, ZIndex=10, Parent=dropList })
                MakeLabel({ Size=UDim2.new(1,-20,1,0), Position=UDim2.new(0,10,0,0), Text=label, TextColor3=Theme.TextSecondary, TextSize=12, ZIndex=10, Parent=opt })
                opt.MouseButton1Click:Connect(function()
                    selected=val selLabel.Text=label open=false
                    Tween(dropList,{Size=UDim2.new(1,0,0,0)},0.15) pcall(callback,val)
                    arrow.Text="▾"
                end)
                opt.MouseEnter:Connect(function() Tween(opt,{BackgroundColor3=Theme.SurfaceAlt},0.1) end)
                opt.MouseLeave:Connect(function() Tween(opt,{BackgroundColor3=Theme.Surface},0.1) end)
            end

            header.MouseButton1Click:Connect(function()
                open=not open
                Tween(dropList,{Size=UDim2.new(1,0,0,open and #items*30 or 0)},0.2)
                arrow.Text=open and "▴" or "▾"
            end)

            local Obj={}
            function Obj:Set(v) selected=v selLabel.Text=tostring(v) pcall(callback,v) end
            function Obj:Get() return selected end
            return Obj
        end

        -- ========================
        -- Label
        -- ========================
        function Tab:Label(config)
            config = config or {}
            local lbl = MakeLabel({ Size=UDim2.new(1,-10,0,28), Position=UDim2.new(0,12,0,0), Text=config.Text or "", TextColor3=config.Color or Theme.TextSecondary, TextSize=12, Parent=tabContent })
            local Obj={}
            function Obj:Set(t) lbl.Text=tostring(t) end
            function Obj:Get() return lbl.Text end
            return Obj
        end

        return Tab
    end

    function Window:ActivateTab(name)
        for _,t in ipairs(self._tabs) do
            if t._nameLabel.Text==name then t._activate() return end
        end
    end

    return Window
end

return InsanityLib
