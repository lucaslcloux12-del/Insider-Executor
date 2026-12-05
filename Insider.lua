--[[
    INSIDER EXECUTOR v4.6
    Xeno-inspired in-game Luau workbench
    Made by @tiktoklucas._.01
    Creator: LucaslcGamer12

    This is a client-side interface. It does not inject into Roblox.
    ScriptBlox results are loaded from its public search API. Always inspect
    third-party code before running it. ScriptBlox availability/rate limits
    are controlled by that service and may change.
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local ENV = (getgenv and getgenv()) or _G
local function getGlobal(name)
    local ok, value = pcall(function() return ENV[name] end)
    if ok and value ~= nil then return value end
    return nil
end

local COLORS = {
    bg = Color3.fromRGB(8, 8, 9),
    sidebar = Color3.fromRGB(10, 10, 11),
    panel = Color3.fromRGB(15, 15, 16),
    panel2 = Color3.fromRGB(25, 25, 26),
    panel3 = Color3.fromRGB(32, 32, 33),
    line = Color3.fromRGB(48, 48, 49),
    text = Color3.fromRGB(239, 239, 240),
    muted = Color3.fromRGB(151, 151, 153),
    dim = Color3.fromRGB(100, 100, 102),
    accent = Color3.fromRGB(232, 168, 43),
    accentSoft = Color3.fromRGB(255, 205, 93),
    green = Color3.fromRGB(49, 190, 126),
    red = Color3.fromRGB(225, 83, 83),
    blue = Color3.fromRGB(91, 151, 230),
}

local THEMES = {
    {name = "Xeno Gold", accent = Color3.fromRGB(232, 168, 43), soft = Color3.fromRGB(255, 205, 93)},
    {name = "Purple", accent = Color3.fromRGB(153, 112, 232), soft = Color3.fromRGB(194, 167, 255)},
    {name = "Cyan", accent = Color3.fromRGB(66, 178, 199), soft = Color3.fromRGB(140, 225, 236)},
    {name = "Red", accent = Color3.fromRGB(211, 76, 82), soft = Color3.fromRGB(255, 145, 150)},
}
local themeIndex = 1

local function make(className, parent, props)
    local obj = Instance.new(className)
    for key, value in pairs(props or {}) do
        local ok = pcall(function() obj[key] = value end)
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0, radius or 7)})
end

local function outline(obj, color, transparency)
    make("UIStroke", obj, {
        Color = color or COLORS.line,
        Transparency = transparency or 0,
        Thickness = 1,
    })
end

local function addPadding(obj, l, r, t, b)
    make("UIPadding", obj, {
        PaddingLeft = UDim.new(0, l or 8),
        PaddingRight = UDim.new(0, r or 8),
        PaddingTop = UDim.new(0, t or 6),
        PaddingBottom = UDim.new(0, b or 6),
    })
end

local function label(parent, text, size, color, props)
    props = props or {}
    props.BackgroundTransparency = 1
    props.Text = text or ""
    props.Font = props.Font or Enum.Font.Gotham
    props.TextSize = size or 12
    props.TextColor3 = color or COLORS.text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    props.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
    return make("TextLabel", parent, props)
end

local function button(parent, text, callback, style, size)
    local isAccent = style == "accent"
    local isDanger = style == "danger"
    local b = make("TextButton", parent, {
        AutoButtonColor = false,
        BackgroundColor3 = isAccent and COLORS.accent or (isDanger and Color3.fromRGB(50, 23, 24) or COLORS.panel2),
        BorderSizePixel = 0,
        Size = size or UDim2.fromOffset(92, 34),
        Font = Enum.Font.GothamSemibold,
        Text = text,
        TextColor3 = isAccent and Color3.fromRGB(20, 16, 10) or (isDanger and Color3.fromRGB(255, 151, 151) or COLORS.text),
        TextSize = 12,
    })
    round(b, 7)
    outline(b, isAccent and COLORS.accentSoft or (isDanger and COLORS.red or COLORS.line), 0.25)
    b.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
    local hoverScale = make("UIScale", b, {Scale = 1})
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0.06}):Play()
        TweenService:Create(hoverScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.025}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
        TweenService:Create(hoverScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
    end)
    b.MouseButton1Down:Connect(function()
        TweenService:Create(hoverScale, TweenInfo.new(0.07), {Scale = 0.97}):Play()
    end)
    b.MouseButton1Up:Connect(function()
        TweenService:Create(hoverScale, TweenInfo.new(0.10), {Scale = 1.025}):Play()
    end)
    return b
end

local function textBox(parent, placeholder, props)
    props = props or {}
    props.BackgroundColor3 = props.BackgroundColor3 or COLORS.bg
    props.BorderSizePixel = 0
    props.TextColor3 = props.TextColor3 or COLORS.text
    props.PlaceholderColor3 = props.PlaceholderColor3 or COLORS.dim
    props.PlaceholderText = placeholder or ""
    props.Font = props.Font or Enum.Font.Gotham
    props.TextSize = props.TextSize or 12
    props.ClearTextOnFocus = false
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    props.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
    local box = make("TextBox", parent, props)
    round(box, 7)
    outline(box, COLORS.line, 0.1)
    return box
end

local old = nil
pcall(function()
    old = (gethui and gethui():FindFirstChild("InsiderExecutor")) or CoreGui:FindFirstChild("InsiderExecutor")
end)
if old then old:Destroy() end

local gui = make("ScreenGui", (gethui and gethui()) or CoreGui, {
    Name = "InsiderExecutor",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local winW = math.clamp(viewport.X * 0.96, 760, 1500)
local winH = math.clamp(viewport.Y * 0.92, 500, 950)

local main = make("Frame", gui, {
    Name = "MainWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(winW, winH),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
round(main, 8)
outline(main, Color3.fromRGB(74, 74, 76), 0.05)

local brandMark
local sideBrandMark
local reopenIcon
local INSIDER_LOGO_BASE64 = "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"

local titlebar = make("Frame", main, {
    Size = UDim2.new(1, 0, 0, 29),
    BackgroundColor3 = Color3.fromRGB(12, 12, 13),
    BorderSizePixel = 0,
})
brandMark = make("ImageLabel", titlebar, {
    Position = UDim2.fromOffset(7, 1),
    Size = UDim2.fromOffset(29, 27),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Fit,
    ImageColor3 = Color3.new(1, 1, 1),
})
label(titlebar, "INSIDER", 16, COLORS.text, {
    Position = UDim2.fromOffset(39, 0),
    Size = UDim2.fromOffset(102, 29),
    Font = Enum.Font.GothamBlack,
})
label(titlebar, "v4.6", 9, COLORS.muted, {
    Position = UDim2.fromOffset(143, 1),
    Size = UDim2.fromOffset(32, 27),
})
local titleActions = make("Frame", titlebar, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -5, 0, 2),
    Size = UDim2.fromOffset(112, 25),
    BackgroundTransparency = 1,
})
make("UIListLayout", titleActions, {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Padding = UDim.new(0, 4),
})
local minimizedButton = button(titleActions, "MIN", nil, nil, UDim2.fromOffset(38, 24))
local expandButton = button(titleActions, "MAX", nil, nil, UDim2.fromOffset(40, 24))
local closeButton = button(titleActions, "X", nil, "danger", UDim2.fromOffset(26, 24))

local body = make("Frame", main, {
    Position = UDim2.fromOffset(0, 29),
    Size = UDim2.new(1, 0, 1, -29),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
})

local sidebar = make("Frame", body, {
    Size = UDim2.new(0, 280, 1, 0),
    BackgroundColor3 = COLORS.sidebar,
    BorderSizePixel = 0,
})
make("Frame", sidebar, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.line,
    BorderSizePixel = 0,
})
local sideBrand = make("Frame", sidebar, {
    Size = UDim2.new(1, 0, 0, 80),
    BackgroundTransparency = 1,
})
sideBrandMark = make("ImageLabel", sideBrand, {
    Position = UDim2.fromOffset(15, 16),
    Size = UDim2.fromOffset(38, 38),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Fit,
    ImageColor3 = Color3.new(1, 1, 1),
})
label(sideBrand, "Insider", 23, COLORS.text, {
    Position = UDim2.fromOffset(59, 14),
    Size = UDim2.fromOffset(170, 48),
    Font = Enum.Font.GothamBlack,
})
make("Frame", sidebar, {
    Position = UDim2.fromOffset(0, 79),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = COLORS.line,
    BorderSizePixel = 0,
})

local nav = make("Frame", sidebar, {
    Position = UDim2.fromOffset(0, 96),
    Size = UDim2.new(1, 0, 0, 270),
    BackgroundTransparency = 1,
})
make("UIListLayout", nav, {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder})

local navButtons = {}
local switchPage
local pageFrames = {}
local currentPage = "Executor"
local function createNav(id, icon, name)
    local b = make("TextButton", nav, {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = COLORS.sidebar,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    })
    local activeBar = make("Frame", b, {
        Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = COLORS.accent,
        BorderSizePixel = 0,
        Visible = false,
    })
    label(b, icon, 17, COLORS.muted, {
        Position = UDim2.fromOffset(23, 0),
        Size = UDim2.fromOffset(30, 44),
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    label(b, name, 13, COLORS.text, {
        Position = UDim2.fromOffset(56, 0),
        Size = UDim2.new(1, -66, 1, 0),
        Font = Enum.Font.GothamSemibold,
    })
    navButtons[id] = {button = b, bar = activeBar}
    b.MouseButton1Click:Connect(function()
        if pageFrames[id] and switchPage then switchPage(id) end
    end)
end

createNav("Dashboard", "DB", "Dashboard")
createNav("Executor", "EX", "Executor")
createNav("ScriptHub", "SH", "Scripthub")
createNav("ClientManager", "CM", "Client Manager")
createNav("Settings", "ST", "Settings")

local sideFooter = make("Frame", sidebar, {
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(1, 0, 1, 0),
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundTransparency = 1,
})
make("Frame", sideFooter, {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = COLORS.line,
    BorderSizePixel = 0,
})
label(sideFooter, "ONLINE", 8, COLORS.green, {
    Position = UDim2.fromOffset(22, 10),
    Size = UDim2.fromOffset(14, 28),
})
label(sideFooter, "LUCASLCGAMER12", 10, COLORS.text, {
    Position = UDim2.fromOffset(43, 10),
    Size = UDim2.new(1, -55, 0, 28),
    Font = Enum.Font.GothamBold,
})
label(sideFooter, "Made by @tiktoklucas._.01", 9, COLORS.muted, {
    Position = UDim2.fromOffset(43, 31),
    Size = UDim2.new(1, -55, 0, 17),
})

local content = make("Frame", body, {
    Position = UDim2.fromOffset(281, 0),
    Size = UDim2.new(1, -281, 1, 0),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
})

local function createPage(id)
    local p = make("Frame", content, {
        Name = id,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    })
    pageFrames[id] = p
    return p
end

local dashboardPage = createPage("Dashboard")
local editorPage = createPage("Executor")
local hubPage = createPage("ScriptHub")
local clientPage = createPage("ClientManager")
local settingsPage = createPage("Settings")

local function pageHeader(parent, title, subtitle)
    label(parent, title, 20, COLORS.text, {
        Position = UDim2.fromOffset(22, 16),
        Size = UDim2.new(1, -44, 0, 29),
        Font = Enum.Font.GothamBold,
    })
    label(parent, subtitle, 11, COLORS.muted, {
        Position = UDim2.fromOffset(23, 45),
        Size = UDim2.new(1, -46, 0, 24),
    })
end

-- Notifications and console
local notification
local function notify(message, color)
    if notification then notification:Destroy() end
    local current = make("TextLabel", gui, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 14, 0, 42),
        Size = UDim2.fromOffset(330, 38),
        BackgroundColor3 = COLORS.panel2,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = tostring(message),
        TextColor3 = color or COLORS.text,
        TextTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextWrapped = true,
        ZIndex = 50,
    })
    notification = current
    round(current, 8)
    outline(current, COLORS.line)
    TweenService:Create(current, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(1, -18, 0, 42),
        BackgroundTransparency = 0,
        TextTransparency = 0,
    }):Play()
    task.delay(3.2, function()
        if notification ~= current or not current.Parent then return end
        local tween = TweenService:Create(current, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 14, 0, 42),
            BackgroundTransparency = 1,
            TextTransparency = 1,
        })
        tween:Play()
        tween.Completed:Connect(function()
            if notification == current then
                current:Destroy()
                notification = nil
            end
        end)
    end)
end

local outputLines = {}
local outputFrame = make("Frame", editorPage, {
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 15, 1, -12),
    Size = UDim2.new(1, -30, 0, 104),
    BackgroundColor3 = Color3.fromRGB(11, 11, 12),
    BorderSizePixel = 0,
})
round(outputFrame, 7)
outline(outputFrame, COLORS.line, 0.2)
label(outputFrame, "OUTPUT", 9, COLORS.muted, {
    Position = UDim2.fromOffset(10, 4),
    Size = UDim2.fromOffset(100, 17),
    Font = Enum.Font.GothamBold,
})
local outputBox = make("TextBox", outputFrame, {
    Position = UDim2.fromOffset(10, 22),
    Size = UDim2.new(1, -20, 1, -27),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Text = "[16:00:00] [LOG] Insider ready.",
    TextColor3 = COLORS.muted,
    Font = Enum.Font.Code,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextEditable = false,
})
local function log(message, kind)
    local prefix = kind == "error" and "[ERROR]" or (kind == "ok" and "[OK]" or "[LOG]")
    table.insert(outputLines, os.date("[%H:%M:%S] ") .. prefix .. " " .. tostring(message))
    while #outputLines > 100 do table.remove(outputLines, 1) end
    outputBox.Text = table.concat(outputLines, "\n")
    outputBox.CursorPosition = -1
end

-- Editor tabs and toolbar
local tabs = {}
local activeTabId = 1
local nextTabId = 2
local function newTab(name, source)
    local id = nextTabId
    nextTabId += 1
    table.insert(tabs, {id = id, name = name or "Untitled", source = source or ""})
    activeTabId = id
end
table.insert(tabs, {id = 1, name = "Welcome", source = "-- Welcome to Insider Executor\nprint('Hello from Insider')"})
local tabStrip = make("ScrollingFrame", editorPage, {
    Position = UDim2.fromOffset(20, 13),
    Size = UDim2.new(1, -40, 0, 44),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COLORS.dim,
    CanvasSize = UDim2.fromOffset(0, 0),
})
local tabLayout = make("UIListLayout", tabStrip, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
local editorToolbar = make("Frame", editorPage, {
    Position = UDim2.fromOffset(20, 64),
    Size = UDim2.new(1, -40, 0, 43),
    BackgroundTransparency = 1,
})
make("UIListLayout", editorToolbar, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 9),
    VerticalAlignment = Enum.VerticalAlignment.Center,
})
local editorShell = make("Frame", editorPage, {
    Position = UDim2.fromOffset(20, 115),
    Size = UDim2.new(1, -40, 1, -245),
    BackgroundColor3 = Color3.fromRGB(7, 7, 8),
    BorderSizePixel = 0,
})
outline(editorShell, COLORS.line, 0.18)
local lineNumbers = label(editorShell, "1\n2\n3\n4\n5\n6\n7\n8\n9\n10", 12, COLORS.muted, {
    Position = UDim2.fromOffset(0, 5),
    Size = UDim2.new(0, 40, 1, -10),
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Top,
})
local codeBox = make("TextBox", editorShell, {
    Position = UDim2.fromOffset(44, 5),
    Size = UDim2.new(1, -50, 1, -10),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Text = tabs[1].source,
    TextColor3 = Color3.fromRGB(224, 224, 226),
    PlaceholderColor3 = COLORS.dim,
    PlaceholderText = "-- Write your Luau script here",
    Font = Enum.Font.Code,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    MultiLine = true,
    ClearTextOnFocus = false,
})
codeBox.FocusLost:Connect(function()
    for _, tab in ipairs(tabs) do
        if tab.id == activeTabId then tab.source = codeBox.Text end
    end
end)
codeBox:GetPropertyChangedSignal("Text"):Connect(function()
    local count = 1
    for _ in codeBox.Text:gmatch("\n") do count += 1 end
    local lines = {}
    for i = 1, math.max(count, 18) do lines[i] = tostring(i) end
    lineNumbers.Text = table.concat(lines, "\n")
    for _, tab in ipairs(tabs) do
        if tab.id == activeTabId then tab.source = codeBox.Text end
    end
end)

local function getActiveTab()
    for _, tab in ipairs(tabs) do if tab.id == activeTabId then return tab end end
    return tabs[1]
end

local function syncEditor(animate)
    local tab = getActiveTab()
    if not tab then return end

    if animate then
        local tabId = tab.id
        local fadeOut = TweenService:Create(codeBox, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            TextTransparency = 0.62,
        })
        fadeOut:Play()
        fadeOut.Completed:Connect(function()
            if not codeBox.Parent or activeTabId ~= tabId then return end
            codeBox.Text = tab.source
            local fadeIn = TweenService:Create(codeBox, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                TextTransparency = 0,
            })
            fadeIn:Play()
        end)
    else
        codeBox.Text = tab.source
        codeBox.TextTransparency = 0
    end
end

local renderTabs
local function promptRenameTab(tab)
    if not tab then return end
    local overlay = make("Frame", main, {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.42,
        BorderSizePixel = 0,
        ZIndex = 60,
    })
    local panel = make("Frame", overlay, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(390, 174),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        ZIndex = 61,
    })
    round(panel, 9)
    outline(panel, COLORS.accent, 0.15)
    label(panel, "RENAME SCRIPT", 13, COLORS.text, {
        Position = UDim2.fromOffset(18, 12),
        Size = UDim2.new(1, -36, 0, 25),
        Font = Enum.Font.GothamBold,
        ZIndex = 62,
    })
    label(panel, "Choose a clear name for this editor tab.", 10, COLORS.muted, {
        Position = UDim2.fromOffset(18, 39),
        Size = UDim2.new(1, -36, 0, 20),
        ZIndex = 62,
    })
    local nameInput = textBox(panel, "Script name...", {
        Position = UDim2.fromOffset(18, 68),
        Size = UDim2.new(1, -36, 0, 37),
        Text = tab.name,
        TextSize = 12,
        ZIndex = 63,
        MaxLength = 56,
    })
    local closed = false
    local function finishRename(save)
        if closed then return end
        closed = true
        if save then
            local newName = nameInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
            if newName == "" then
                closed = false
                notify("A tab name cannot be empty.", COLORS.red)
                return
            end
            tab.name = newName
            renderTabs()
            notify("Tab renamed to " .. newName, COLORS.green)
        end
        overlay:Destroy()
    end
    local cancel = button(panel, "Cancel", function() finishRename(false) end, nil, UDim2.fromOffset(88, 31))
    cancel.Position = UDim2.new(1, -204, 1, -45)
    cancel.ZIndex = 63
    local save = button(panel, "Save name", function() finishRename(true) end, "accent", UDim2.fromOffset(100, 31))
    save.Position = UDim2.new(1, -112, 1, -45)
    save.ZIndex = 63
    nameInput.FocusLost:Connect(function(enterPressed)
        if enterPressed then finishRename(true) end
    end)
    TweenService:Create(panel, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(410, 184),
    }):Play()
    task.defer(function()
        if nameInput.Parent then nameInput:CaptureFocus() end
    end)
end

local lastTabTitleClick = 0
local lastTabTitleClickId = nil
renderTabs = function()
    for _, child in ipairs(tabStrip:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextButton") then child:Destroy() end
    end

    for index, tab in ipairs(tabs) do
        local holder = make("Frame", tabStrip, {
            Size = UDim2.fromOffset(168, 38),
            BackgroundColor3 = tab.id == activeTabId and Color3.fromRGB(32, 32, 33) or Color3.fromRGB(22, 22, 23),
            BorderSizePixel = 0,
            LayoutOrder = index,
        })
        round(holder, 8)
        local holderScale = make("UIScale", holder, {Scale = 0.94})
        TweenService:Create(holderScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Scale = 1,
        }):Play()
        if tab.id == activeTabId then outline(holder, COLORS.accent, 0) end

        local selectBtn = make("TextButton", holder, {
            Position = UDim2.fromOffset(3, 0),
            Size = UDim2.new(1, -58, 1, 0),
            BackgroundTransparency = 1,
            Text = tab.name,
            TextColor3 = tab.id == activeTabId and COLORS.text or COLORS.muted,
            Font = Enum.Font.GothamSemibold,
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        selectBtn.MouseButton1Click:Connect(function()
            local now = os.clock()
            local isDoubleClick = lastTabTitleClickId == tab.id and now - lastTabTitleClick < 0.34
            lastTabTitleClick = now
            lastTabTitleClickId = tab.id
            if isDoubleClick then
                promptRenameTab(tab)
            else
                activeTabId = tab.id
                syncEditor(true)
                renderTabs()
            end
        end)

        local renameTab = make("TextButton", holder, {
            Position = UDim2.new(1, -53, 0, 7),
            Size = UDim2.fromOffset(22, 24),
            BackgroundColor3 = Color3.fromRGB(44, 44, 45),
            BorderSizePixel = 0,
            Text = "RENAME",
            TextColor3 = COLORS.muted,
            Font = Enum.Font.Gotham,
            TextSize = 12,
        })
        round(renameTab, 5)
        renameTab.MouseButton1Click:Connect(function()
            promptRenameTab(tab)
        end)
        renameTab.MouseEnter:Connect(function()
            TweenService:Create(renameTab, TweenInfo.new(0.1), {
                BackgroundColor3 = Color3.fromRGB(65, 54, 34),
                TextColor3 = COLORS.accentSoft,
            }):Play()
        end)
        renameTab.MouseLeave:Connect(function()
            TweenService:Create(renameTab, TweenInfo.new(0.1), {
                BackgroundColor3 = Color3.fromRGB(44, 44, 45),
                TextColor3 = COLORS.muted,
            }):Play()
        end)

        local closeTab = make("TextButton", holder, {
            Position = UDim2.new(1, -27, 0, 7),
            Size = UDim2.fromOffset(21, 24),
            BackgroundColor3 = Color3.fromRGB(44, 44, 45),
            BorderSizePixel = 0,
            Text = "x",
            TextColor3 = COLORS.muted,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
        })
        round(closeTab, 5)
        closeTab.MouseButton1Click:Connect(function()
            for i, entry in ipairs(tabs) do
                if entry.id == tab.id then
                    if #tabs == 1 then
                        entry.name = "Untitled"
                        entry.source = ""
                        activeTabId = entry.id
                    else
                        table.remove(tabs, i)
                        if activeTabId == tab.id then
                            local nextTab = tabs[math.min(i, #tabs)]
                            activeTabId = nextTab.id
                        end
                    end
                    break
                end
            end
            syncEditor(true)
            renderTabs()
        end)
        closeTab.MouseEnter:Connect(function()
            TweenService:Create(closeTab, TweenInfo.new(0.1), {
                BackgroundColor3 = Color3.fromRGB(74, 36, 38),
                TextColor3 = COLORS.red,
            }):Play()
        end)
        closeTab.MouseLeave:Connect(function()
            TweenService:Create(closeTab, TweenInfo.new(0.1), {
                BackgroundColor3 = Color3.fromRGB(44, 44, 45),
                TextColor3 = COLORS.muted,
            }):Play()
        end)

        holder.MouseEnter:Connect(function()
            if tab.id ~= activeTabId then
                TweenService:Create(holder, TweenInfo.new(0.12), {
                    BackgroundColor3 = Color3.fromRGB(36, 36, 37),
                }):Play()
            end
        end)
        holder.MouseLeave:Connect(function()
            if tab.id ~= activeTabId then
                TweenService:Create(holder, TweenInfo.new(0.12), {
                    BackgroundColor3 = Color3.fromRGB(22, 22, 23),
                }):Play()
            end
        end)
    end

    tabStrip.CanvasSize = UDim2.fromOffset(#tabs * 174 + 50, 0)
    local add = make("TextButton", tabStrip, {
        Size = UDim2.fromOffset(39, 38),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
        Text = "+",
        TextColor3 = COLORS.muted,
        Font = Enum.Font.Gotham,
        TextSize = 20,
        LayoutOrder = #tabs + 1,
    })
    round(add, 8)
    add.MouseButton1Click:Connect(function()
        newTab("Untitled", "")
        syncEditor(true)
        renderTabs()
    end)
    add.MouseEnter:Connect(function()
        TweenService:Create(add, TweenInfo.new(0.12), {
            BackgroundColor3 = Color3.fromRGB(62, 50, 31),
            TextColor3 = COLORS.accentSoft,
        }):Play()
    end)
    add.MouseLeave:Connect(function()
        TweenService:Create(add, TweenInfo.new(0.12), {
            BackgroundColor3 = COLORS.panel2,
            TextColor3 = COLORS.muted,
        }):Play()
    end)
end

local function encodeName(name)
    local safe = tostring(name or "Script"):gsub("[^%w%-_]", "_")
    return safe:sub(1, 48)
end
local function saveCurrent()
    local writefile = getGlobal("writefile")
    if type(writefile) ~= "function" then
        log("File API writefile não disponível neste executor.", "error")
        notify("Este executor não oferece writefile.", COLORS.red)
        return
    end
    local folder = "Insider"
    pcall(function()
        local makefolder = getGlobal("makefolder")
        local isfolder = getGlobal("isfolder")
        if type(makefolder) == "function" and (type(isfolder) ~= "function" or not isfolder(folder)) then
            makefolder(folder)
        end
    end)
    local tab = getActiveTab()
    local path = folder .. "/" .. encodeName(tab.name) .. ".lua"
    local ok, err = pcall(writefile, path, codeBox.Text)
    if ok then log("Saved: " .. path, "ok"); notify("Script salvo: " .. path, COLORS.green)
    else log("Save failed: " .. tostring(err), "error") end
end

local function openSaved()
    local listfiles = getGlobal("listfiles")
    local readfile = getGlobal("readfile")
    if type(listfiles) ~= "function" or type(readfile) ~= "function" then
        notify("Este executor não oferece listfiles/readfile.", COLORS.red)
        log("Open requires listfiles and readfile.", "error")
        return
    end
    local ok, files = pcall(listfiles, "Insider")
    if not ok or type(files) ~= "table" or #files == 0 then
        notify("Nenhum script salvo na pasta Insider.", COLORS.muted)
        return
    end
    local popup = make("Frame", main, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(420, 360),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        ZIndex = 30,
    })
    round(popup, 9); outline(popup, COLORS.line)
    label(popup, "OPEN SCRIPT", 14, COLORS.text, {
        Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -55, 0, 28),
        Font = Enum.Font.GothamBold, ZIndex = 31,
    })
    local close = button(popup, "X", function() popup:Destroy() end, "danger", UDim2.fromOffset(28, 27))
    close.Position = UDim2.new(1, -40, 0, 10); close.ZIndex = 32
    local list = make("ScrollingFrame", popup, {
        Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 1, -60),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
        CanvasSize = UDim2.fromOffset(0, #files * 41),
    })
    make("UIListLayout", list, {Padding = UDim.new(0, 5)})
    for _, path in ipairs(files) do
        local fileName = tostring(path):match("([^/\\]+)$") or tostring(path)
        local openBtn = button(list, fileName, function()
            local readOk, source = pcall(readfile, path)
            if readOk and type(source) == "string" then
                newTab(fileName:gsub("%.lua$", ""), source)
                syncEditor(); renderTabs(); popup:Destroy(); log("Opened " .. fileName, "ok")
            else
                notify("Não foi possível abrir esse arquivo.", COLORS.red)
            end
        end, nil, UDim2.new(1, -8, 0, 36))
        openBtn.TextXAlignment = Enum.TextXAlignment.Left
        openBtn.Position = UDim2.fromOffset(4, 0)
    end
end

local function executeCurrent()
    local source = codeBox.Text
    if source:gsub("%s", "") == "" then notify("O editor está vazio.", COLORS.muted); return end
    local compiler = getGlobal("loadstring")
    if type(compiler) ~= "function" then
        compiler = loadstring
    end
    if type(compiler) ~= "function" then
        log("loadstring não está disponível neste ambiente.", "error")
        notify("Este executor não oferece loadstring.", COLORS.red)
        return
    end
    log("Executing " .. tostring(#source) .. " characters...")
    local okCompile, fn, compileErr = pcall(compiler, source)
    if not okCompile or type(fn) ~= "function" then
        log("Compile error: " .. tostring(compileErr or fn), "error")
        notify("Erro ao compilar o script. Veja o Output.", COLORS.red)
        return
    end
    local okRun, runErr = pcall(fn)
    if okRun then log("Execution finished.", "ok")
    else log("Runtime error: " .. tostring(runErr), "error"); notify("Erro durante a execução.", COLORS.red) end
end

button(editorToolbar, "Execute", executeCurrent, "accent", UDim2.fromOffset(110, 35))
button(editorToolbar, "Clear", function()
    codeBox.Text = ""
    log("Editor cleared.")
end, nil, UDim2.fromOffset(90, 35))
button(editorToolbar, "Kill Roblox", function()
    log("O encerramento do processo Roblox não é permitido por um LocalScript.", "error")
    notify("Kill Roblox não está disponível dentro do cliente.", COLORS.red)
end, nil, UDim2.fromOffset(126, 35))
button(editorToolbar, "Save", saveCurrent, nil, UDim2.fromOffset(86, 35))
button(editorToolbar, "Open", openSaved, nil, UDim2.fromOffset(86, 35))
button(editorToolbar, "Attach", function()
    local identify = getGlobal("identifyexecutor") or getGlobal("getexecutorname")
    local name = "Executor desconhecido"
    if type(identify) == "function" then
        local ok, result = pcall(identify)
        if ok and result then name = tostring(result) end
    end
    log("Insider já está rodando no cliente atual. Runtime: " .. name, "ok")
    notify("Client session active | " .. name, COLORS.green)
end, nil, UDim2.fromOffset(92, 35))

-- DASHBOARD
local dashboardScroll = make("ScrollingFrame", dashboardPage, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = COLORS.dim,
    CanvasSize = UDim2.fromOffset(0, 780),
})
local function openExternal(url)
    local fn = getGlobal("openbrowser") or getGlobal("open_url") or getGlobal("openurl")
    if type(fn) == "function" then
        local ok = pcall(fn, url)
        if ok then return true end
    end
    local clip = getGlobal("setclipboard") or getGlobal("toclipboard")
    if type(clip) == "function" then
        local ok = pcall(clip, url)
        if ok then notify("Link copied to clipboard.", COLORS.green); return true end
    end
    notify(url, COLORS.muted)
    return false
end

local GITHUB_URL = "https://github.com/lucaslcloux12-del/Insider-Executor"
local RAW_URL = "https://raw.githubusercontent.com/lucaslcloux12-del/Insider-Executor/main/Insider.lua"
local LOADSTRING_TEXT = 'loadstring(game:HttpGet("' .. RAW_URL .. '"))()'

local dashTop = make("Frame", dashboardScroll, {
    Position = UDim2.fromOffset(22, 20),
    Size = UDim2.new(1, -44, 0, 170),
    BackgroundColor3 = Color3.fromRGB(27, 27, 28),
    BorderSizePixel = 0,
})
round(dashTop, 8); outline(dashTop, COLORS.line, 0.1)
local dashGrid = make("Frame", dashTop, {
    Position = UDim2.fromOffset(10, 9),
    Size = UDim2.new(1, -20, 1, -18),
    BackgroundTransparency = 1,
})
make("UIGridLayout", dashGrid, {
    CellSize = UDim2.new(1/3, -9, 1, 0),
    CellPadding = UDim2.fromOffset(12, 0),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
local function dashboardTile(icon, title, subtitle, actionText, callback, order)
    local tile = make("Frame", dashGrid, {
        BackgroundTransparency = 1,
        LayoutOrder = order or 1,
    })
    label(tile, icon, 23, COLORS.text, {
        Position = UDim2.new(0.5, -18, 0, 13),
        Size = UDim2.fromOffset(36, 32),
        TextXAlignment = Enum.TextXAlignment.Center,
        Font = Enum.Font.GothamBold,
    })
    label(tile, title, 15, COLORS.text, {
        Position = UDim2.new(0, 4, 0, 51),
        Size = UDim2.new(1, -8, 0, 30),
        TextXAlignment = Enum.TextXAlignment.Center,
        Font = Enum.Font.GothamBold,
    })
    label(tile, subtitle, 10, COLORS.muted, {
        Position = UDim2.new(0, 4, 0, 80),
        Size = UDim2.new(1, -8, 0, 20),
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local action = button(tile, actionText, callback, nil, UDim2.new(0.78, 0, 0, 37))
    action.AnchorPoint = Vector2.new(0.5, 1)
    action.Position = UDim2.new(0.5, 0, 1, -5)
end
dashboardTile("WEB", "Visit Our Website", "Insider project on GitHub", "Open Website", function()
    openExternal(GITHUB_URL)
end, 1)
dashboardTile("4.2", "Version: v4.6", "Xeno-inspired in-game edition", "Copy Loadstring", function()
    local clip = getGlobal("setclipboard") or getGlobal("toclipboard")
    if type(clip) == "function" and pcall(clip, LOADSTRING_TEXT) then
        notify("Insider loadstring copied.", COLORS.green)
    else
        notify("Clipboard API unavailable. Loadstring is in README.", COLORS.muted)
    end
end, 2)
dashboardTile("COMMUNITY", "Join Our Community", "Feedback, updates and issues", "Open GitHub", function()
    openExternal(GITHUB_URL .. "/issues")
end, 3)

local updatesCard = make("Frame", dashboardScroll, {
    Position = UDim2.fromOffset(22, 205),
    Size = UDim2.new(1, -44, 0, 310),
    BackgroundColor3 = Color3.fromRGB(27, 27, 28),
    BorderSizePixel = 0,
})
round(updatesCard, 8); outline(updatesCard, COLORS.line, 0.1)
label(updatesCard, "LATEST UPDATES", 10, COLORS.accent, {
    Position = UDim2.new(0.5, -20, 0, 10),
    Size = UDim2.fromOffset(40, 28),
    TextXAlignment = Enum.TextXAlignment.Center,
})
label(updatesCard, "Latest Updates", 16, COLORS.text, {
    Position = UDim2.new(0, 10, 0, 39),
    Size = UDim2.new(1, -20, 0, 27),
    TextXAlignment = Enum.TextXAlignment.Center,
    Font = Enum.Font.GothamBold,
})
label(updatesCard, "A closer Xeno-inspired workspace with an expanded ScriptBlox hub", 10, COLORS.muted, {
    Position = UDim2.new(0, 12, 0, 67),
    Size = UDim2.new(1, -24, 0, 24),
    TextXAlignment = Enum.TextXAlignment.Center,
})
local updateList = make("Frame", updatesCard, {
    Position = UDim2.fromOffset(16, 99),
    Size = UDim2.new(1, -32, 1, -108),
    BackgroundTransparency = 1,
})
make("UIListLayout", updateList, {Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder})
local updateItems = {
    "Rebuilt Dashboard with release links and credits",
    "Script Hub now uses ScriptBlox fetch/search endpoints",
    "Added Verified, Universal, Patched and Key filters",
    "Added owner, game PlaceId, script type and sort filters",
    "Added script thumbnails, metadata, paging and quick actions",
    "Client Manager search opens Script Hub for the current PlaceId",
}
for i, text in ipairs(updateItems) do
    local line = make("Frame", updateList, {
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundTransparency = 1,
        LayoutOrder = i,
    })
    label(line, text, 10, COLORS.text, {
        Position = UDim2.fromOffset(2, 0),
        Size = UDim2.new(1, -4, 1, 0),
    })
    make("Frame", line, {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = COLORS.line,
        BorderSizePixel = 0,
    })
end

local creditsCard = make("Frame", dashboardScroll, {
    Position = UDim2.fromOffset(22, 530),
    Size = UDim2.new(1, -44, 0, 166),
    BackgroundColor3 = Color3.fromRGB(27, 27, 28),
    BorderSizePixel = 0,
})
round(creditsCard, 8); outline(creditsCard, COLORS.line, 0.1)
label(creditsCard, "CREDITS", 10, COLORS.accent, {
    Position = UDim2.new(0.5, -20, 0, 8),
    Size = UDim2.fromOffset(40, 29),
    TextXAlignment = Enum.TextXAlignment.Center,
})
label(creditsCard, "Credits", 16, COLORS.text, {
    Position = UDim2.new(0, 12, 0, 34),
    Size = UDim2.new(1, -24, 0, 26),
    TextXAlignment = Enum.TextXAlignment.Center,
    Font = Enum.Font.GothamBold,
})
label(creditsCard, "Thanks for using Insider", 10, COLORS.muted, {
    Position = UDim2.new(0, 12, 0, 59),
    Size = UDim2.new(1, -24, 0, 19),
    TextXAlignment = Enum.TextXAlignment.Center,
})
label(creditsCard, "LucaslcGamer12  |  Creator & Developer", 11, COLORS.text, {
    Position = UDim2.fromOffset(17, 88),
    Size = UDim2.new(1, -34, 0, 27),
    Font = Enum.Font.GothamSemibold,
})
label(creditsCard, "@tiktoklucas._.01  |  Made by", 11, COLORS.muted, {
    Position = UDim2.fromOffset(17, 117),
    Size = UDim2.new(1, -34, 0, 25),
})
local sessionInfo = label(dashboardScroll, "PlaceId: " .. tostring(game.PlaceId), 9, COLORS.muted, {
    Position = UDim2.fromOffset(23, 704),
    Size = UDim2.new(1, -170, 0, 18),
})
local fpsStat = label(dashboardScroll, "FPS: --", 9, COLORS.muted, {
    Position = UDim2.new(1, -100, 0, 704),
    Size = UDim2.fromOffset(75, 18),
    TextXAlignment = Enum.TextXAlignment.Right,
})

-- SCRIPTBLOX HUB
local settingState = {
    restoreLastPage = true,
    scriptBloxIntegration = true,
    showConsole = true,
    compactMode = false,
    rightShiftToggle = true,
    draggableWindow = true,
    alwaysOnTop = false,
    sound = false,
    sidebarClientCount = true,
    debugConsole = false,
}

local hubHeader = label(hubPage, "Script Hub", 18, COLORS.text, {
    Position = UDim2.fromOffset(22, 12), Size = UDim2.fromOffset(180, 28),
    Font = Enum.Font.GothamBold,
})
local searchBar = make("Frame", hubPage, {
    Position = UDim2.fromOffset(20, 48),
    Size = UDim2.new(1, -40, 0, 43),
    BackgroundColor3 = Color3.fromRGB(17, 17, 18),
    BorderSizePixel = 0,
})
round(searchBar, 7); outline(searchBar, COLORS.line, 0.15)
local searchInput = textBox(searchBar, "Search scripts...", {
    Position = UDim2.fromOffset(11, 2),
    Size = UDim2.new(1, -355, 1, -4),
    BackgroundTransparency = 1,
    TextSize = 12,
})
label(searchBar, "POWERED BY SCRIPTBLOX", 8, COLORS.dim, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -235, 0.5, 0),
    Size = UDim2.fromOffset(150, 23),
    TextXAlignment = Enum.TextXAlignment.Right,
    Font = Enum.Font.GothamBold,
})
local filterButton = button(searchBar, "Filter", nil, nil, UDim2.fromOffset(91, 39))
filterButton.AnchorPoint = Vector2.new(1, 0.5)
filterButton.Position = UDim2.new(1, -109, 0.5, 0)
local searchButton = button(searchBar, "Search", nil, "accent", UDim2.fromOffset(104, 39))
searchButton.AnchorPoint = Vector2.new(1, 0.5)
searchButton.Position = UDim2.new(1, -3, 0.5, 0)

local resultsInfo = label(hubPage, "Browse the ScriptBlox catalog or search for a game/script.", 10, COLORS.muted, {
    Position = UDim2.fromOffset(22, 96),
    Size = UDim2.new(1, -44, 0, 20),
})
local resultsFrame = make("ScrollingFrame", hubPage, {
    Position = UDim2.fromOffset(20, 120),
    Size = UDim2.new(1, -40, 1, -130),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = COLORS.dim,
    CanvasSize = UDim2.fromOffset(0, 0),
})
local resultsGrid = make("UIGridLayout", resultsFrame, {
    CellSize = UDim2.new(0.5, -8, 0, 365),
    CellPadding = UDim2.fromOffset(12, 12),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
resultsGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    resultsFrame.CanvasSize = UDim2.fromOffset(0, resultsGrid.AbsoluteContentSize.Y + 15)
end)

local nextPageButton = button(hubPage, "Load more scripts", nil, nil, UDim2.fromOffset(156, 30))
nextPageButton.AnchorPoint = Vector2.new(1, 1)
nextPageButton.Position = UDim2.new(1, -24, 1, -12)
nextPageButton.Visible = false

local filterOverlay = make("Frame", hubPage, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -22, 0, 100),
    Size = UDim2.fromOffset(430, 460),
    BackgroundColor3 = Color3.fromRGB(17, 17, 18),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 40,
})
round(filterOverlay, 9); outline(filterOverlay, COLORS.line, 0)
label(filterOverlay, "FILTER", 12, COLORS.text, {
    Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 22),
    Font = Enum.Font.GothamBold, ZIndex = 41,
})
local filterControls = {}
local function makeFilterToggle(key, text, y)
    local row = make("Frame", filterOverlay, {
        Position = UDim2.fromOffset(14, y), Size = UDim2.new(1, -28, 0, 30),
        BackgroundTransparency = 1, ZIndex = 41,
    })
    label(row, text, 11, COLORS.text, {
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -45, 1, 0), ZIndex = 42,
    })
    local check = make("TextButton", row, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -2, 0.5, 0),
        Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = COLORS.bg,
        BorderSizePixel = 0,
        Text = "",
        ZIndex = 42,
    })
    round(check, 4); outline(check, COLORS.line)
    filterControls[key] = false
    check.MouseButton1Click:Connect(function()
        filterControls[key] = not filterControls[key]
        check.Text = ""
        check.TextColor3 = COLORS.accentSoft
        check.BackgroundColor3 = filterControls[key] and Color3.fromRGB(54, 43, 25) or COLORS.bg
    end)
end
makeFilterToggle("verified", "Verified", 40)
makeFilterToggle("universal", "Universal", 72)
makeFilterToggle("patched", "Patched", 104)
makeFilterToggle("key", "Key system", 136)

label(filterOverlay, "SCRIPT TYPE", 10, COLORS.muted, {
    Position = UDim2.fromOffset(14, 175), Size = UDim2.fromOffset(120, 20),
    Font = Enum.Font.GothamBold, ZIndex = 41,
})
local modeValues = {"Any", "Free", "Paid"}
local modeIndex = 1
local modeButton = button(filterOverlay, "Any ", nil, nil, UDim2.fromOffset(155, 29))
modeButton.Position = UDim2.new(1, -170, 0, 170); modeButton.ZIndex = 42
modeButton.MouseButton1Click:Connect(function()
    modeIndex = modeIndex % #modeValues + 1
    modeButton.Text = modeValues[modeIndex] .. "  "
end)

label(filterOverlay, "GAME / PLACE ID", 10, COLORS.muted, {
    Position = UDim2.fromOffset(14, 211), Size = UDim2.fromOffset(150, 18),
    Font = Enum.Font.GothamBold, ZIndex = 41,
})
local gameFilterInput = textBox(filterOverlay, "Search game name or enter PlaceId", {
    Position = UDim2.fromOffset(14, 232), Size = UDim2.new(1, -28, 0, 31), TextSize = 10, ZIndex = 42,
})
label(filterOverlay, "OWNER", 10, COLORS.muted, {
    Position = UDim2.fromOffset(14, 270), Size = UDim2.fromOffset(150, 18),
    Font = Enum.Font.GothamBold, ZIndex = 41,
})
local ownerFilterInput = textBox(filterOverlay, "Search by owner", {
    Position = UDim2.fromOffset(14, 291), Size = UDim2.new(1, -28, 0, 31), TextSize = 10, ZIndex = 42,
})
label(filterOverlay, "SORT", 10, COLORS.text, {
    Position = UDim2.fromOffset(14, 330), Size = UDim2.fromOffset(150, 18),
    Font = Enum.Font.GothamBold, ZIndex = 41,
})
local sortModes = {
    {label = "Update date", value = "updatedAt"},
    {label = "Created date", value = "createdAt"},
    {label = "Views", value = "views"},
    {label = "Likes", value = "likeCount"},
}
local sortIndex = 1
local orderValue = "desc"
local sortFieldButton = button(filterOverlay, "Update date ", nil, nil, UDim2.new(1, -28, 0, 31))
sortFieldButton.Position = UDim2.fromOffset(14, 351); sortFieldButton.ZIndex = 42
sortFieldButton.MouseButton1Click:Connect(function()
    sortIndex = sortIndex % #sortModes + 1
    sortFieldButton.Text = sortModes[sortIndex].label .. "  "
end)
local orderButton = button(filterOverlay, "Descending ", nil, nil, UDim2.new(1, -28, 0, 31))
orderButton.Position = UDim2.fromOffset(14, 388); orderButton.ZIndex = 42
orderButton.MouseButton1Click:Connect(function()
    orderValue = orderValue == "desc" and "asc" or "desc"
    orderButton.Text = (orderValue == "desc" and "Descending" or "Ascending") .. "  "
end)
local resetFilterButton = button(filterOverlay, "Reset all", nil, nil, UDim2.fromOffset(91, 28))
resetFilterButton.Position = UDim2.new(1, -113, 1, -39); resetFilterButton.ZIndex = 42
local applyFilterButton = button(filterOverlay, "Apply filters", nil, "accent", UDim2.fromOffset(112, 28))
applyFilterButton.Position = UDim2.new(1, -232, 1, -39); applyFilterButton.ZIndex = 42

local filterAnimating = false
local function setFilterVisible(show)
    if filterAnimating then return end
    if show then
        filterOverlay.Visible = true
        filterOverlay.Position = UDim2.new(1, -22, 0, 88)
        filterOverlay.BackgroundTransparency = 1
        filterAnimating = true
        local tween = TweenService:Create(filterOverlay, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = UDim2.new(1, -22, 0, 100),
            BackgroundTransparency = 0,
        })
        tween:Play()
        tween.Completed:Connect(function() filterAnimating = false end)
    else
        if not filterOverlay.Visible then return end
        filterAnimating = true
        local tween = TweenService:Create(filterOverlay, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(1, -22, 0, 88),
            BackgroundTransparency = 1,
        })
        tween:Play()
        tween.Completed:Connect(function()
            filterOverlay.Visible = false
            filterAnimating = false
        end)
    end
end

local hubFilters = {
    verified = false, universal = false, patched = false, key = false,
    mode = nil, owner = "", placeId = nil, gameQuery = "",
}
local pageNumber = 1
local totalPages = 1
local isLoading = false
local currentResults = {}
local lastQuery = ""

local function escapeParam(value)
    return HttpService:UrlEncode(tostring(value or ""))
end

local function httpGet(url)
    if settingState.scriptBloxIntegration == false then
        return nil, "ScriptBlox integration is disabled in Settings"
    end
    local requestFn = getGlobal("request") or getGlobal("http_request")
    local synTable = getGlobal("syn")
    if type(requestFn) ~= "function" and type(synTable) == "table" then
        requestFn = synTable.request
    end
    local httpTable = getGlobal("http")
    if type(requestFn) ~= "function" and type(httpTable) == "table" then
        requestFn = httpTable.request
    end
    if type(requestFn) == "function" then
        local ok, response = pcall(requestFn, {
            Url = url,
            Method = "GET",
            Headers = {["User-Agent"] = "Mozilla/5.0 InsiderExecutor/4.0"},
        })
        if ok and type(response) == "table" then
            local status = tonumber(response.StatusCode or response.Status)
            if status and status >= 400 then return nil, "HTTP " .. tostring(status) end
            if type(response.Body) == "string" then return response.Body end
        end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" then return body end
    return nil, "HTTP request unavailable or blocked"
end

local function decodeLogoBase64(data)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup = {}
    for index = 1, #alphabet do
        lookup[alphabet:sub(index, index)] = index - 1
    end

    local output = {}
    local buffer = 0
    local bits = 0
    for index = 1, #data do
        local character = data:sub(index, index)
        if character == "=" then break end

        local value = lookup[character]
        if value ~= nil then
            buffer = buffer * 64 + value
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                local byte = math.floor(buffer / (2 ^ bits)) % 256
                output[#output + 1] = string.char(byte)
                buffer = buffer % (2 ^ bits)
            end
        end
    end
    return table.concat(output)
end

local function resolveExecutorFunction(name)
    local value = getGlobal(name)
    if type(value) == "function" then return value, "getgenv" end

    local ok, environment = pcall(function()
        return getfenv(1)
    end)
    if ok and type(environment) == "table" then
        value = environment[name]
        if type(value) == "function" then return value, "script environment" end
    end

    local globalOK, globalValue = pcall(function()
        return _G[name]
    end)
    if globalOK and type(globalValue) == "function" then
        return globalValue, "_G"
    end
    return nil, "not found"
end

local function installInsiderLogo()
    local writeFile, writeSource = resolveExecutorFunction("writefile")
    local getAsset, assetSource = resolveExecutorFunction("getcustomasset")
    if type(getAsset) ~= "function" then
        getAsset, assetSource = resolveExecutorFunction("getsynasset")
    end

    if type(writeFile) ~= "function" then
        local message = "LOGO ERROR: writefile() not found; checked getgenv, script environment and _G."
        log(message, "error")
        notify("Logo unavailable: writefile() missing.", COLORS.red)
        warn("[Insider] " .. message)
        return
    end
    if type(getAsset) ~= "function" then
        local message = "LOGO ERROR: getcustomasset()/getsynasset() not found."
        log(message, "error")
        notify("Logo unavailable: custom asset function missing.", COLORS.red)
        warn("[Insider] " .. message)
        return
    end

    local pngBytes = decodeLogoBase64(INSIDER_LOGO_BASE64)
    if type(pngBytes) ~= "string" or #pngBytes < 1000
        or pngBytes:sub(1, 8) ~= string.char(137, 80, 78, 71, 13, 10, 26, 10) then
        local message = "LOGO ERROR: embedded PNG failed its signature check."
        log(message, "error")
        notify("Logo unavailable: embedded PNG is invalid.", COLORS.red)
        warn("[Insider] " .. message)
        return
    end

    local path = "InsiderLogo.png"
    local writeOK, writeResult = pcall(writeFile, path, pngBytes)
    if not writeOK then
        local message = "LOGO ERROR: writefile failed: " .. tostring(writeResult)
        log(message, "error")
        notify("Logo unavailable: PNG could not be saved.", COLORS.red)
        warn("[Insider] " .. message)
        return
    end

    local assetOK, asset = pcall(getAsset, path)
    if not assetOK or type(asset) ~= "string" or asset == "" then
        local message = "LOGO ERROR: asset registration failed: " .. tostring(asset)
        log(message, "error")
        notify("Logo unavailable: executor rejected the PNG.", COLORS.red)
        warn("[Insider] " .. message)
        return
    end

    local applied, failed = 0, 0
    for _, imageObject in ipairs({brandMark, sideBrandMark, reopenIcon}) do
        if imageObject and imageObject.Parent then
            local ok, err = pcall(function()
                imageObject.Image = asset
                imageObject.ImageTransparency = 0
            end)
            if ok then
                applied = applied + 1
            else
                failed = failed + 1
                log("Logo ImageLabel error: " .. tostring(err), "error")
            end
        end
    end

    pcall(function()
        game:GetService("ContentProvider"):PreloadAsync({brandMark, sideBrandMark, reopenIcon})
    end)

    if applied == 3 and failed == 0 then
        local message = "Original PNG applied to all 3 positions using " .. tostring(assetSource) .. "."
        log(message, "ok")
        notify("Insider PNG logo loaded.", COLORS.green)
        warn("[Insider] " .. message)
    else
        local message = "LOGO WARNING: applied to " .. tostring(applied) .. " of 3 ImageLabels."
        log(message, "error")
        notify(message, COLORS.red)
        warn("[Insider] " .. message)
    end
end

local function formatCount(value)
    local n = tonumber(value) or 0
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
    if n >= 1000 then return string.format("%.1fK", n / 1000) end
    return tostring(math.floor(n))
end

local function imageUrl(value)
    if type(value) ~= "string" or value == "" then return "" end
    if value:match("^https?://") or value:match("^rbxasset") then return value end
    if value:sub(1, 1) == "/" then return "https://scriptblox.com" .. value end
    return "https://scriptblox.com/" .. value
end

local function resolveScriptSource(item)
    if type(item) ~= "table" then return nil, "Invalid script item" end
    local direct = item.script or item.code or item.source or item.scriptCode or item.content
    if type(direct) == "string" and #direct > 0 then return direct end
    local id = item._id or item.slug or item.id
    if not id then return nil, "Script source is not included in search result" end
    local rawBody, err = httpGet("https://scriptblox.com/api/script/raw/" .. escapeParam(id))
    if not rawBody then return nil, err end
    local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(rawBody) end)
    if decodedOk and type(decoded) == "table" then
        local sourceText = decoded.script or decoded.source or decoded.code
        if type(sourceText) == "table" then sourceText = sourceText.script or sourceText.source or sourceText.code end
        if type(sourceText) == "string" and #sourceText > 0 then return sourceText end
    end
    if #rawBody > 0 then return rawBody end
    return nil, "ScriptBlox returned an empty source"
end

local function loadScriptThumbnail(imageObject, item)
    local rawImage = item.image
        or (type(item.game) == "table" and item.game.imageUrl)
        or ""
    local url = imageUrl(rawImage)
    if url == "" then return end

    -- Try the remote URL first; use executor custom assets as a fallback.
    pcall(function() imageObject.Image = url end)

    task.spawn(function()
        local write = getGlobal("writefile")
        local customAsset = getGlobal("getcustomasset") or getGlobal("getsynasset")
        if type(write) ~= "function" or type(customAsset) ~= "function" then return end

        local folder = "Insider"
        local cacheFolder = "Insider/cache"
        pcall(function()
            local makefolder = getGlobal("makefolder")
            local isfolder = getGlobal("isfolder")
            if type(makefolder) == "function" then
                if type(isfolder) ~= "function" or not isfolder(folder) then makefolder(folder) end
                if type(isfolder) ~= "function" or not isfolder(cacheFolder) then makefolder(cacheFolder) end
            end
        end)

        local id = tostring(item._id or item.slug or item.id or "script")
        id = id:gsub("[^%w%-_]", "_")
        local ext = url:match("%.([%w]+)[%?]?.*$") or "jpg"
        ext = string.lower(ext)
        if ext ~= "png" and ext ~= "jpg" and ext ~= "jpeg" then ext = "jpg" end
        local path = cacheFolder .. "/" .. id .. "." .. ext
        local isfile = getGlobal("isfile")
        local fileExists = false
        if type(isfile) == "function" then
            local ok, exists = pcall(isfile, path)
            fileExists = ok and exists == true
        end

        if not fileExists then
            local body, err = httpGet(url)
            if not body or #body == 0 then return end
            local saved = pcall(write, path, body)
            if not saved then return end
        end

        local ok, asset = pcall(customAsset, path)
        if ok and type(asset) == "string" and imageObject.Parent then
            pcall(function() imageObject.Image = asset end)
        end
    end)
end

local function formatDate(value)
    if type(value) ~= "string" or value == "" then return "Date unavailable" end
    return value:sub(1, 10)
end

local function clearHubResults()
    for _, child in ipairs(resultsFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    currentResults = {}
    resultsFrame.CanvasPosition = Vector2.new(0, 0)
end

switchPage = function(pageId)
    if not pageFrames[pageId] then return end
    local target = pageFrames[pageId]
    currentPage = pageId

    for id, page in pairs(pageFrames) do
        if id == pageId then
            page.Visible = true
            page.Position = UDim2.fromOffset(16, 0)
            TweenService:Create(page, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.fromOffset(0, 0),
            }):Play()
        else
            page.Visible = false
            page.Position = UDim2.fromOffset(0, 0)
        end
    end

    for id, item in pairs(navButtons) do
        local active = id == pageId
        item.bar.Visible = active
        if active then
            item.bar.Size = UDim2.new(0, 0, 1, 0)
            TweenService:Create(item.bar, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 3, 1, 0),
            }):Play()
        else
            item.bar.Size = UDim2.new(0, 3, 1, 0)
        end
        TweenService:Create(item.button, TweenInfo.new(0.16), {
            BackgroundColor3 = active and Color3.fromRGB(28, 28, 29) or COLORS.sidebar,
        }):Play()
    end
end

local function compactBadge(parent, text, x, y, width, accent)
    local chip = make("Frame", parent, {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, 19),
        BackgroundColor3 = accent and Color3.fromRGB(244, 244, 244) or Color3.fromRGB(67, 67, 68),
        BorderSizePixel = 0,
    })
    round(chip, 9)
    label(chip, text, 8, accent and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(245, 245, 245), {
        Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center,
        Font = Enum.Font.GothamBold,
    })
end

local function executeScriptSource(scriptSource, title)
    if type(scriptSource) ~= "string" or scriptSource == "" then
        notify("Script source is empty.", COLORS.red)
        return
    end
    local compiler = getGlobal("loadstring") or loadstring
    if type(compiler) ~= "function" then
        notify("This executor does not expose loadstring.", COLORS.red)
        log("loadstring is unavailable in this executor.", "error")
        return
    end
    log("Executing ScriptBlox script: " .. tostring(title))
    local compileOK, fn, compileErr = pcall(compiler, scriptSource)
    if not compileOK or type(fn) ~= "function" then
        log("Compile error: " .. tostring(compileErr or fn), "error")
        notify("Could not compile script. Check Output.", COLORS.red)
        return
    end
    local runOK, runErr = pcall(fn)
    if runOK then
        log("Script started: " .. tostring(title), "ok")
    else
        log("Runtime error: " .. tostring(runErr), "error")
        notify("Script execution error. Check Output.", COLORS.red)
    end
end

local function openScriptInTab(item, autoExecute)
    local title = tostring(item.title or item.name or "ScriptBlox Script")
    notify("Fetching source from ScriptBlox...", COLORS.accent)
    task.spawn(function()
        local scriptSource, err = resolveScriptSource(item)
        if type(scriptSource) ~= "string" then
            log("Could not load " .. title .. ": " .. tostring(err), "error")
            notify("Script source unavailable. Check Output.", COLORS.red)
            return
        end
        if autoExecute then
            executeScriptSource(scriptSource, title)
        else
            newTab(title, scriptSource)
            syncEditor()
            renderTabs()
            switchPage("Executor")
            log("Opened ScriptBlox source in editor: " .. title, "ok")
            notify("Script opened in a new tab.", COLORS.green)
        end
    end)
end

local function addScriptCard(item, index)
    local title = tostring(item.title or item.name or "Untitled script")
    local gameName = "Universal"
    if type(item.game) == "table" then
        gameName = tostring(item.game.name or gameName)
    elseif type(item.game) == "string" then
        gameName = item.game
    end
    local ownerName = type(item.owner) == "table" and tostring(item.owner.username or "Unknown")
        or tostring(item.owner or "Unknown")
    local viewCount = formatCount(item.views)
    local likeCount = formatCount(item.likeCount or item.likes or item.like)
    local isVerified = item.verified == true
    local isKey = item.key == true
    local universal = item.isUniversal == true
    local card = make("Frame", resultsFrame, {
        BackgroundColor3 = Color3.fromRGB(18, 18, 19),
        BorderSizePixel = 0,
        LayoutOrder = index,
    })
    round(card, 8); outline(card, COLORS.line, 0.12)

    local image = make("ImageLabel", card, {
        Position = UDim2.fromOffset(14, 13),
        Size = UDim2.new(1, -28, 0, 130),
        BackgroundColor3 = Color3.fromRGB(31, 31, 32),
        BorderSizePixel = 0,
        Image = imageUrl(item.image or (type(item.game) == "table" and item.game.imageUrl or "")),
        ScaleType = Enum.ScaleType.Crop,
    })
    round(image, 6)
    loadScriptThumbnail(image, item)
    label(card, title, 13, COLORS.text, {
        Position = UDim2.fromOffset(14, 151),
        Size = UDim2.new(1, -28, 0, 39),
        Font = Enum.Font.GothamBold,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local badgeX = 14
    if isVerified then compactBadge(card, "VERIFIED", badgeX, 194, 65, true); badgeX += 70 end
    if isKey then compactBadge(card, "KEY", badgeX, 194, 43, false); badgeX += 48 end
    if universal then compactBadge(card, "UNIVERSAL", badgeX, 194, 68, false); badgeX += 73 end
    if item.isPatched == true then compactBadge(card, "PATCHED", badgeX, 194, 54, false) end

    local tags = type(item.tags) == "table" and table.concat(item.tags, ", ") or tostring(item.scriptType or "Script")
    label(card, tags, 9, COLORS.muted, {
        Position = UDim2.fromOffset(14, 219),
        Size = UDim2.new(1, -28, 0, 25),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    label(card, gameName .. "  |  by " .. ownerName, 9, COLORS.muted, {
        Position = UDim2.fromOffset(14, 247),
        Size = UDim2.new(1, -28, 0, 19),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    label(card, "Views: " .. viewCount .. "  |  Likes: " .. likeCount .. "  |  " .. tostring(item.scriptType or "free"), 9, COLORS.muted, {
        Position = UDim2.fromOffset(14, 272),
        Size = UDim2.new(1, -28, 0, 20),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    make("Frame", card, {
        Position = UDim2.fromOffset(14, 298),
        Size = UDim2.new(1, -28, 0, 1),
        BackgroundColor3 = COLORS.line,
        BorderSizePixel = 0,
    })
    label(card, formatDate(item.updatedAt or item.createdAt), 9, COLORS.muted, {
        Position = UDim2.fromOffset(14, 304),
        Size = UDim2.fromOffset(83, 27),
    })
    local copyButton = button(card, "COPY", function()
        task.spawn(function()
            local scriptSource, err = resolveScriptSource(item)
            if not scriptSource then
                notify("Could not copy script source: " .. tostring(err), COLORS.red)
                return
            end
            local clip = getGlobal("setclipboard") or getGlobal("toclipboard")
            if type(clip) == "function" and pcall(clip, scriptSource) then
                notify("Script source copied.", COLORS.green)
            else
                newTab(title, scriptSource); syncEditor(); renderTabs(); switchPage("Executor")
                notify("Clipboard unavailable; source opened in editor.", COLORS.muted)
            end
        end)
    end, nil, UDim2.fromOffset(37, 31))
    copyButton.Position = UDim2.new(1, -275, 1, -14)
    copyButton.AnchorPoint = Vector2.new(0, 1)
    local openButton = button(card, "Open in Tab", function()
        openScriptInTab(item, false)
    end, nil, UDim2.fromOffset(95, 31))
    openButton.Position = UDim2.new(1, -229, 1, -14)
    openButton.AnchorPoint = Vector2.new(0, 1)
    local runButton = button(card, "Execute Script", function()
        openScriptInTab(item, true)
    end, "accent", UDim2.fromOffset(114, 31))
    runButton.Position = UDim2.new(1, -126, 1, -14)
    runButton.AnchorPoint = Vector2.new(0, 1)
end

local searchScriptBlox
local function applyFilterState()
    hubFilters.verified = filterControls.verified
    hubFilters.universal = filterControls.universal
    hubFilters.patched = filterControls.patched
    hubFilters.key = filterControls.key
    hubFilters.mode = modeValues[modeIndex] ~= "Any" and string.lower(modeValues[modeIndex]) or nil
    hubFilters.owner = ownerFilterInput.Text
    hubFilters.gameQuery = gameFilterInput.Text
    local numericId = tonumber(hubFilters.gameQuery)
    hubFilters.placeId = numericId
    if hubFilters.gameQuery ~= "" and not numericId and searchInput.Text == "" then
        searchInput.Text = hubFilters.gameQuery
    end
    setFilterVisible(false)
    searchScriptBlox(false)
end

local function resetFilterState()
    hubFilters = {
        verified = false, universal = false, patched = false, key = false,
        mode = nil, owner = "", placeId = nil, gameQuery = "",
    }
    for key in pairs(filterControls) do
        filterControls[key] = false
    end
    for _, child in ipairs(filterOverlay:GetDescendants()) do
        if child:IsA("TextButton") and (child.Text == "") then
            child.Text = ""
            child.BackgroundColor3 = COLORS.bg
        end
    end
    modeIndex = 1; modeButton.Text = "Any "
    ownerFilterInput.Text = ""; gameFilterInput.Text = ""
    sortIndex = 1
    sortFieldButton.Text = "Update date "
    orderValue = "desc"; orderButton.Text = "Descending "
    searchInput.Text = ""
end

local function buildHubUrl(query)
    local params = {}
    local function add(key, value)
        table.insert(params, escapeParam(key) .. "=" .. escapeParam(value))
    end
    add("page", pageNumber)
    add("max", 20)
    add("sortBy", sortModes[sortIndex].value)
    add("order", orderValue)
    if hubFilters.mode then add("mode", hubFilters.mode) end
    if hubFilters.verified then add("verified", 1) end
    if hubFilters.universal then add("universal", 1) end
    if hubFilters.patched then add("patched", 1) end
    if hubFilters.key then add("key", 1) end
    if hubFilters.owner ~= "" then add("owner", hubFilters.owner) end
    if hubFilters.placeId then add("placeId", hubFilters.placeId) end
    if query ~= "" then
        add("q", query)
        add("strict", "false")
        return "https://scriptblox.com/api/script/search?" .. table.concat(params, "&")
    end
    return "https://scriptblox.com/api/script/fetch?" .. table.concat(params, "&")
end

searchScriptBlox = function(append)
    if isLoading then return end
    isLoading = true
    if not append then
        pageNumber = 1
        lastQuery = searchInput.Text or ""
        clearHubResults()
    end
    resultsInfo.Text = "Loading ScriptBlox catalog | page " .. tostring(pageNumber) .. "..."
    task.spawn(function()
        local requestUrl = buildHubUrl(lastQuery)
        local body, err = httpGet(requestUrl)
        if not body then
            resultsInfo.Text = "ScriptBlox request failed: " .. tostring(err)
            log("ScriptBlox request failed: " .. tostring(err), "error")
            isLoading = false
            nextPageButton.Visible = false
            return
        end
        local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or type(decoded) ~= "table" then
            resultsInfo.Text = "ScriptBlox returned invalid JSON."
            log("ScriptBlox response could not be parsed.", "error")
            isLoading = false
            return
        end
        if decoded.message then
            resultsInfo.Text = tostring(decoded.message)
            log("ScriptBlox: " .. tostring(decoded.message), "error")
            isLoading = false
            return
        end
        local result = decoded.result or decoded.data or decoded
        local scripts = type(result) == "table" and result.scripts or {}
        if type(scripts) ~= "table" then scripts = {} end
        totalPages = tonumber(result.totalPages) or pageNumber
        local countBefore = #currentResults
        for _, item in ipairs(scripts) do
            if type(item) == "table" then
                table.insert(currentResults, item)
                addScriptCard(item, #currentResults)
            end
        end
        resultsInfo.Text = tostring(#currentResults) .. " script(s) | Page " .. tostring(pageNumber)
            .. " of " .. tostring(math.max(totalPages, 1)) .. " | ScriptBlox public catalog"
        nextPageButton.Visible = pageNumber < totalPages and #scripts > 0
        if #scripts == 0 and countBefore == 0 then
            resultsInfo.Text = "No scripts found. Try another search or reset filters."
        end
        log("ScriptBlox: loaded " .. tostring(#scripts) .. " result(s), page " .. tostring(pageNumber) .. ".", "ok")
        isLoading = false
    end)
end

searchButton.MouseButton1Click:Connect(function()
    setFilterVisible(false)
    searchScriptBlox(false)
end)
searchInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then searchScriptBlox(false) end
end)
filterButton.MouseButton1Click:Connect(function()
    setFilterVisible(not filterOverlay.Visible)
end)
applyFilterButton.MouseButton1Click:Connect(applyFilterState)
resetFilterButton.MouseButton1Click:Connect(function()
    resetFilterState()
    searchScriptBlox(false)
end)
nextPageButton.MouseButton1Click:Connect(function()
    if isLoading or pageNumber >= totalPages then return end
    pageNumber += 1
    searchScriptBlox(true)
end)
task.delay(1, function()
    if gui.Parent then searchScriptBlox(false) end
end)

-- CLIENT MANAGER
pageHeader(clientPage, "Client Manager", "Players in the current Roblox server | current game PlaceId is shared by this session")
local clientToolbar = make("Frame", clientPage, {
    Position = UDim2.fromOffset(20, 76),
    Size = UDim2.new(1, -40, 0, 61),
    BackgroundColor3 = Color3.fromRGB(27, 27, 28),
    BorderSizePixel = 0,
})
round(clientToolbar, 8); outline(clientToolbar, COLORS.line, 0.1)
local selectAllButton = button(clientToolbar, "Select All", nil, nil, UDim2.fromOffset(88, 29))
selectAllButton.Position = UDim2.fromOffset(14, 16)
local deselectAllButton = button(clientToolbar, "Deselect All", nil, nil, UDim2.fromOffset(100, 29))
deselectAllButton.Position = UDim2.fromOffset(111, 16)
local selectedCountLabel = label(clientToolbar, "0 of 0 selected", 10, COLORS.muted, {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -15, 0.5, 0),
    Size = UDim2.fromOffset(150, 25),
    TextXAlignment = Enum.TextXAlignment.Right,
})
local playerList = make("ScrollingFrame", clientPage, {
    Position = UDim2.fromOffset(20, 151),
    Size = UDim2.new(1, -40, 1, -165),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = COLORS.dim,
    CanvasSize = UDim2.fromOffset(0, 0),
})
local playerLayout = make("UIListLayout", playerList, {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder})
playerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    playerList.CanvasSize = UDim2.fromOffset(0, playerLayout.AbsoluteContentSize.Y + 10)
end)
local selectedPlayers = {}

local function openHubForPlayer(plr)
    -- Players in one Roblox server share the same experience PlaceId.
    -- The client cannot inspect another player's private scripts or client memory.
    local placeId = game.PlaceId
    hubFilters.placeId = placeId
    hubFilters.owner = ""
    hubFilters.gameQuery = tostring(placeId)
    gameFilterInput.Text = tostring(placeId)
    ownerFilterInput.Text = ""
    searchInput.Text = ""
    switchPage("ScriptHub")
    setFilterVisible(false)
    resultsInfo.Text = "Searching ScriptBlox for " .. tostring(plr.DisplayName) .. "'s current game (PlaceId " .. tostring(placeId) .. ")..."
    searchScriptBlox(false)
end

local function updateSelectedCount()
    local count = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if selectedPlayers[plr.UserId] then count += 1 end
    end
    selectedCountLabel.Text = tostring(count) .. " of " .. tostring(#Players:GetPlayers()) .. " selected"
end

local currentExperienceName = "Current experience"
pcall(function()
    currentExperienceName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
end)

local function refreshPlayerList()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    local playerArray = Players:GetPlayers()
    for index, plr in ipairs(playerArray) do
        if selectedPlayers[plr.UserId] == nil then selectedPlayers[plr.UserId] = true end
        local row = make("Frame", playerList, {
            Size = UDim2.new(1, -8, 0, 73),
            BackgroundColor3 = Color3.fromRGB(26, 26, 27),
            BorderSizePixel = 0,
            LayoutOrder = index,
        })
        round(row, 8); outline(row, COLORS.line, 0)
        local headshot = make("ImageLabel", row, {
            Position = UDim2.fromOffset(13, 12),
            Size = UDim2.fromOffset(46, 46),
            BackgroundColor3 = COLORS.panel2,
            BorderSizePixel = 0,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(plr.UserId) .. "&w=100&h=100",
        })
        round(headshot, 24)
        local selection = make("TextButton", row, {
            Position = UDim2.fromOffset(68, 14),
            Size = UDim2.fromOffset(20, 20),
            BackgroundColor3 = selectedPlayers[plr.UserId] and COLORS.accent or COLORS.bg,
            BorderSizePixel = 0,
            Text = "",
            TextColor3 = Color3.fromRGB(18, 16, 12),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
        })
        round(selection, 5); outline(selection, COLORS.line)
        selection.MouseButton1Click:Connect(function()
            selectedPlayers[plr.UserId] = not selectedPlayers[plr.UserId]
            refreshPlayerList()
        end)
        label(row, "Username:", 10, COLORS.muted, {
            Position = UDim2.fromOffset(98, 8), Size = UDim2.fromOffset(70, 22),
        })
        label(row, plr.DisplayName .. " (@" .. plr.Name .. ")", 11, COLORS.text, {
            Position = UDim2.fromOffset(168, 8), Size = UDim2.new(1, -500, 0, 22),
            Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        local gameThumb = make("ImageLabel", row, {
            Position = UDim2.new(1, -390, 0, 13),
            Size = UDim2.fromOffset(46, 46),
            BackgroundColor3 = COLORS.panel2,
            BorderSizePixel = 0,
            Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=100&h=100",
            ScaleType = Enum.ScaleType.Crop,
        })
        round(gameThumb, 6)
        label(row, currentExperienceName, 9, COLORS.muted, {
            Position = UDim2.new(1, -337, 0, 12),
            Size = UDim2.fromOffset(125, 18),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        label(row, tostring(game.PlaceId), 10, COLORS.text, {
            Position = UDim2.new(1, -337, 0, 32),
            Size = UDim2.fromOffset(125, 19),
            Font = Enum.Font.Code,
        })
        local searchForGame = button(row, "Search", function()
            openHubForPlayer(plr)
        end, nil, UDim2.fromOffset(32, 32))
        searchForGame.Position = UDim2.new(1, -199, 0.5, -16)
        searchForGame.TextSize = 18
        local placeLabel = label(row, "PLACE ID: " .. tostring(game.PlaceId), 10, COLORS.text, {
            Position = UDim2.new(1, -162, 0, 0),
            Size = UDim2.fromOffset(105, 73),
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Center,
        })
        local status = label(row, "IN SESSION", 9, Color3.fromRGB(255, 255, 255), {
            Position = UDim2.new(1, -55, 0, 0),
            Size = UDim2.fromOffset(49, 73),
            TextXAlignment = Enum.TextXAlignment.Center,
            Font = Enum.Font.GothamBold,
        })
        status.TextColor3 = COLORS.green
    end
    updateSelectedCount()
end

selectAllButton.MouseButton1Click:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do selectedPlayers[plr.UserId] = true end
    refreshPlayerList()
end)
deselectAllButton.MouseButton1Click:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do selectedPlayers[plr.UserId] = false end
    refreshPlayerList()
end)
refreshPlayerList()
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(function(plr)
    selectedPlayers[plr.UserId] = nil
    refreshPlayerList()
end)

-- SETTINGS
pageHeader(settingsPage, "Settings", "Configure the Insider client experience")
local settingsTabBar = make("Frame", settingsPage, {
    Position = UDim2.fromOffset(22, 76),
    Size = UDim2.new(1, -44, 0, 52),
    BackgroundColor3 = Color3.fromRGB(27, 27, 28),
    BorderSizePixel = 0,
})
round(settingsTabBar, 8); outline(settingsTabBar, COLORS.line, 0.1)
local settingsTabs = {"General", "Integrations", "Startup", "Appearance", "Window"}
local activeSettingsTab = "General"
local settingsBody = make("ScrollingFrame", settingsPage, {
    Position = UDim2.fromOffset(22, 140),
    Size = UDim2.new(1, -44, 1, -155),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = COLORS.dim,
    CanvasSize = UDim2.fromOffset(0, 0),
})
local settingsBodyLayout = make("UIListLayout", settingsBody, {
    Padding = UDim.new(0, 12),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
settingsBodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    settingsBody.CanvasSize = UDim2.fromOffset(0, settingsBodyLayout.AbsoluteContentSize.Y + 15)
end)

local defaultPage = "Dashboard"

local function clearSettingsBody()
    for _, child in ipairs(settingsBody:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
end

local function settingsSection(title, subtitle, order)
    local section = make("Frame", settingsBody, {
        Size = UDim2.new(1, -8, 0, 42),
        BackgroundTransparency = 1,
        LayoutOrder = order or 1,
    })
    label(section, string.upper(title), 11, COLORS.text, {
        Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 0, 20),
        Font = Enum.Font.GothamBold,
    })
    label(section, subtitle or "", 10, COLORS.muted, {
        Position = UDim2.fromOffset(8, 20), Size = UDim2.new(1, -16, 0, 17),
    })
end

local function settingCard(title, description, height, order)
    local card = make("Frame", settingsBody, {
        Size = UDim2.new(1, -8, 0, height or 82),
        BackgroundColor3 = Color3.fromRGB(27, 27, 28),
        BorderSizePixel = 0,
        LayoutOrder = order or 1,
    })
    round(card, 8); outline(card, COLORS.line, 0.1)
    label(card, title, 12, COLORS.text, {
        Position = UDim2.fromOffset(16, 11), Size = UDim2.new(1, -190, 0, 23),
        Font = Enum.Font.GothamBold,
    })
    label(card, description, 10, COLORS.muted, {
        Position = UDim2.fromOffset(16, 35), Size = UDim2.new(1, -190, 0, 30),
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
    })
    return card
end

local function settingToggle(parent, key, y)
    local toggle = make("TextButton", parent, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0, y or 41),
        Size = UDim2.fromOffset(49, 25),
        BackgroundColor3 = settingState[key] and Color3.fromRGB(105, 105, 108) or Color3.fromRGB(54, 54, 55),
        BorderSizePixel = 0,
        Text = "",
    })
    round(toggle, 15)
    local knob = make("Frame", toggle, {
        Position = settingState[key] and UDim2.new(1, -21, 0, 4) or UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = Color3.fromRGB(245, 245, 245),
        BorderSizePixel = 0,
    })
    round(knob, 10)
    toggle.MouseButton1Click:Connect(function()
        settingState[key] = not settingState[key]
        if key == "showConsole" and outputFrame then
            outputFrame.Visible = settingState[key]
        elseif key == "compactMode" and resultsGrid then
            resultsGrid.CellSize = settingState[key]
                and UDim2.new(0.5, -8, 0, 320)
                or UDim2.new(0.5, -8, 0, 365)
        end
        TweenService:Create(knob, TweenInfo.new(0.14), {
            Position = settingState[key] and UDim2.new(1, -21, 0, 4) or UDim2.fromOffset(4, 4),
        }):Play()
        toggle.BackgroundColor3 = settingState[key] and Color3.fromRGB(105, 105, 108) or Color3.fromRGB(54, 54, 55)
    end)
end

local function renderSettingsTab(tabName)
    activeSettingsTab = tabName
    clearSettingsBody()
    if tabName == "General" then
        settingsSection("General", "Core app behavior", 1)
        local folders = settingCard("Folders", "Quickly open the Insider workspace or view saved scripts.", 88, 2)
        local workspaceButton = button(folders, "Open Workspace", function()
            openSaved()
        end, nil, UDim2.fromOffset(110, 30))
        workspaceButton.Position = UDim2.new(1, -245, 0.5, -15)
        local repoButton = button(folders, "Project Page", function()
            openExternal(GITHUB_URL)
        end, nil, UDim2.fromOffset(105, 30))
        repoButton.Position = UDim2.new(1, -125, 0.5, -15)
        local output = settingCard("Debug Console", "Show or hide the editor output panel.", 82, 3)
        settingToggle(output, "showConsole", 41)
        local restart = settingCard("Restart UI", "Rebuild the current window by re-running the Insider loadstring.", 82, 4)
        local restartButton = button(restart, "Copy Loadstring", function()
            local clip = getGlobal("setclipboard") or getGlobal("toclipboard")
            if type(clip) == "function" then pcall(clip, LOADSTRING_TEXT); notify("Loadstring copied.", COLORS.green)
            else notify("Clipboard API unavailable.", COLORS.muted) end
        end, nil, UDim2.fromOffset(125, 31))
        restartButton.Position = UDim2.new(1, -143, 0.5, -15)
    elseif tabName == "Integrations" then
        settingsSection("Integrations", "Connections and diagnostics", 1)
        local api = settingCard("ScriptBlox", "Connect to ScriptBlox public search, fetch, filters and script details.", 82, 2)
        settingToggle(api, "scriptBloxIntegration", 41)
        local community = settingCard("GitHub Project", "Open project releases, report issues or read the current source.", 82, 3)
        local open = button(community, "Open GitHub", function() openExternal(GITHUB_URL) end, nil, UDim2.fromOffset(112, 31))
        open.Position = UDim2.new(1, -130, 0.5, -15)
        local diag = settingCard("Connection Diagnostics", "Run a small ScriptBlox API connectivity test.", 82, 4)
        local test = button(diag, "Test API", function()
            task.spawn(function()
                local body, err = httpGet("https://scriptblox.com/api/script/fetch?page=1&max=1")
                if body then
                    log("ScriptBlox API connectivity test passed.", "ok")
                    notify("ScriptBlox API reachable.", COLORS.green)
                else
                    log("ScriptBlox API test failed: " .. tostring(err), "error")
                    notify("ScriptBlox API unreachable.", COLORS.red)
                end
            end)
        end, "accent", UDim2.fromOffset(100, 31))
        test.Position = UDim2.new(1, -118, 0.5, -15)
    elseif tabName == "Startup" then
        settingsSection("Startup", "How Insider opens", 1)
        local restore = settingCard("Restore Last Page", "Remember the current page during this client session.", 82, 2)
        settingToggle(restore, "restoreLastPage", 41)
        local default = settingCard("Default Page on Start", "Choose the page displayed when Insider is launched.", 112, 3)
        local pageButtons = {"Dashboard", "Executor", "ScriptHub", "ClientManager", "Settings"}
        for i, page in ipairs(pageButtons) do
            local b = button(default, page, function()
                defaultPage = page
                for _, other in ipairs(default:GetChildren()) do
                    if other:IsA("TextButton") then
                        other.BackgroundColor3 = other.Text == page and COLORS.accent or COLORS.panel2
                        other.TextColor3 = other.Text == page and Color3.fromRGB(18,16,10) or COLORS.text
                    end
                end
            end, page == defaultPage and "accent" or nil, UDim2.fromOffset(94, 29))
            b.Position = UDim2.fromOffset(14 + ((i - 1) * 101), 69)
        end
    elseif tabName == "Appearance" then
        settingsSection("Appearance", "Theme and visual preferences", 1)
        local themeCard = settingCard("Accent Theme", "Switch the highlight color used by Insider.", 92, 2)
        local theme = button(themeCard, "Next Theme", function()
            themeIndex = themeIndex % #THEMES + 1
            COLORS.accent = THEMES[themeIndex].accent
            COLORS.accentSoft = THEMES[themeIndex].soft
            notify("Theme: " .. THEMES[themeIndex].name, COLORS.green)
        end, nil, UDim2.fromOffset(110, 31))
        theme.Position = UDim2.new(1, -128, 0.5, -15)
        local compact = settingCard("Compact Layout", "Keep content denser when using a smaller window.", 82, 3)
        settingToggle(compact, "compactMode", 41)
    elseif tabName == "Window" then
        settingsSection("Window", "Window behavior and shortcuts", 1)
        local draggable = settingCard("Draggable Window", "Allow dragging the Insider window by its title bar.", 82, 2)
        settingToggle(draggable, "draggableWindow", 41)
        local hotkey = settingCard("RightShift Toggle", "Show or hide Insider using the RightShift key.", 82, 3)
        settingToggle(hotkey, "rightShiftToggle", 41)
        settingCard("Always on Top", "Desktop-level always-on-top is controlled by the executor window, not by an in-game ScreenGui.", 82, 4)
    end
end

local settingsTabButtons = {}
for i, tabName in ipairs(settingsTabs) do
    local b = button(settingsTabBar, tabName, function()
        renderSettingsTab(tabName)
        for name, tabButton in pairs(settingsTabButtons) do
            tabButton.BackgroundColor3 = name == tabName and COLORS.accent or COLORS.panel2
            tabButton.TextColor3 = name == tabName and Color3.fromRGB(18, 16, 10) or COLORS.text
        end
    end, tabName == activeSettingsTab and "accent" or nil, UDim2.fromOffset(94, 32))
    b.Position = UDim2.fromOffset(10 + ((i - 1) * 101), 10)
    settingsTabButtons[tabName] = b
end
renderSettingsTab("General")

local function getPing()
    local ok, value = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
    end)
    return ok and tostring(value) or "Unavailable"
end

local function refreshDashboard()
    local info = sessionInfo
    if info then
        info.Text = "PlaceId: " .. tostring(game.PlaceId)
            .. "\nUniverseId: " .. tostring(game.GameId)
            .. "\nPlayers in this server: " .. tostring(#Players:GetPlayers())
            .. "\nPing: " .. getPing()
    end
end
task.spawn(function()
    while gui.Parent do
        refreshDashboard()
        task.wait(3)
    end
end)


-- Window controls and dragging
local dragging, dragInput, dragStart, startPos
titlebar.InputBegan:Connect(function(input)
    if settingState.draggableWindow and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
titlebar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local reopenButton
local minimizeWindow
local openWindow
reopenButton = button(gui, "", function()
    if openWindow then openWindow() end
end, nil, UDim2.fromOffset(52, 52))
reopenButton.BackgroundColor3 = Color3.fromRGB(14, 13, 12)
reopenButton.AnchorPoint = Vector2.new(0, 1)
reopenButton.Position = UDim2.new(0, 15, 1, -15)
reopenButton.Visible = false
reopenIcon = make("ImageLabel", reopenButton, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(44, 44),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Fit,
    ImageColor3 = Color3.new(1, 1, 1),
    ZIndex = reopenButton.ZIndex + 1,
})

local normalWindowSize = main.Size
local normalWindowPosition = main.Position
local windowAnimating = false

minimizeWindow = function()
    if windowAnimating or not main.Visible then return end
    windowAnimating = true
    normalWindowSize = main.Size
    normalWindowPosition = main.Position
    local tween = TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
        Size = UDim2.fromOffset(54, 48),
        Position = UDim2.fromScale(0.5, 0.5),
    })
    tween:Play()
    tween.Completed:Connect(function()
        if not gui.Parent then return end
        main.Visible = false
        main.Size = normalWindowSize
        main.Position = normalWindowPosition
        reopenButton.Visible = true
        windowAnimating = false
    end)
end

openWindow = function()
    if windowAnimating or main.Visible then return end
    windowAnimating = true
    main.Visible = true
    main.Size = UDim2.fromOffset(54, 48)
    main.Position = UDim2.fromScale(0.5, 0.5)
    reopenButton.Visible = false
    local tween = TweenService:Create(main, TweenInfo.new(0.27, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = normalWindowSize,
        Position = normalWindowPosition,
    })
    tween:Play()
    tween.Completed:Connect(function()
        windowAnimating = false
    end)
end

minimizedButton.MouseButton1Click:Connect(function()
    minimizeWindow()
end)
expandButton.MouseButton1Click:Connect(function()
    local expanded
    if main.Size.X.Offset > viewport.X * 0.9 then
        expanded = UDim2.fromOffset(math.clamp(viewport.X * 0.82, 760, 1500), math.clamp(viewport.Y * 0.82, 500, 950))
    else
        expanded = UDim2.fromOffset(winW, winH)
    end
    normalWindowSize = expanded
    TweenService:Create(main, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = expanded,
    }):Play()
end)
closeButton.MouseButton1Click:Connect(function()
    if windowAnimating then return end
    windowAnimating = true
    local tween = TweenService:Create(main, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
        Size = UDim2.fromOffset(40, 35),
        Position = UDim2.fromScale(0.5, 0.5),
    })
    tween:Play()
    tween.Completed:Connect(function()
        gui:Destroy()
    end)
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and settingState.rightShiftToggle and input.KeyCode == Enum.KeyCode.RightShift then
        if main.Visible then
            minimizeWindow()
        else
            openWindow()
        end
    elseif not processed and input.KeyCode == Enum.KeyCode.F2 then
        promptRenameTab(getActiveTab())
    end
end)

-- Initial page + editor
currentPage = defaultPage
for id, p in pairs(pageFrames) do p.Visible = id == defaultPage end
for id, item in pairs(navButtons) do
    item.bar.Visible = id == defaultPage
    item.button.BackgroundColor3 = id == defaultPage and Color3.fromRGB(28, 28, 29) or COLORS.sidebar
end
renderTabs()
log("Insider Executor v4.6 initialized.", "ok")
log("Script Hub connects to ScriptBlox public search. Inspect source before running.")
RunService.RenderStepped:Connect(function(dt)
    if not gui.Parent then return end
    fpsStat.Text = tostring(math.floor(1 / math.max(dt, 0.001)))
end)

notify("Insider Executor v4.6 loaded.", COLORS.green)
task.delay(0.65, function()
    if gui.Parent then installInsiderLogo() end
end)
