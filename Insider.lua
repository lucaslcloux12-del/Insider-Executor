--[[
    INSIDER EXECUTOR v3.0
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
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundTransparency = 0.08}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundTransparency = 0}):Play()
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

local titlebar = make("Frame", main, {
    Size = UDim2.new(1, 0, 0, 29),
    BackgroundColor3 = Color3.fromRGB(12, 12, 13),
    BorderSizePixel = 0,
})
local brandMark = label(titlebar, "◉", 17, COLORS.accent, {
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.fromOffset(24, 29),
    Font = Enum.Font.GothamBlack,
})
label(titlebar, "INSIDER", 16, COLORS.text, {
    Position = UDim2.fromOffset(38, 0),
    Size = UDim2.fromOffset(105, 29),
    Font = Enum.Font.GothamBlack,
})
label(titlebar, "v3.0", 9, COLORS.muted, {
    Position = UDim2.fromOffset(142, 1),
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
local minimizedButton = button(titleActions, "—", nil, nil, UDim2.fromOffset(30, 24))
local expandButton = button(titleActions, "□", nil, nil, UDim2.fromOffset(30, 24))
local closeButton = button(titleActions, "×", nil, "danger", UDim2.fromOffset(30, 24))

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
label(sideBrand, "◉", 24, COLORS.text, {
    Position = UDim2.fromOffset(22, 14),
    Size = UDim2.fromOffset(31, 48),
    Font = Enum.Font.GothamBlack,
})
label(sideBrand, "Insider", 23, COLORS.text, {
    Position = UDim2.fromOffset(57, 14),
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
        if pageFrames[id] then
            currentPage = id
            for key, item in pairs(pageFrames) do item.Visible = key == id end
            for key, item in pairs(navButtons) do
                item.bar.Visible = key == id
                item.button.BackgroundColor3 = key == id and Color3.fromRGB(28, 28, 29) or COLORS.sidebar
            end
        end
    end)
end

createNav("Dashboard", "▦", "Dashboard")
createNav("Executor", "‹ ›", "Executor")
createNav("ScriptHub", "▣", "Scripthub")
createNav("ClientManager", "♙", "Client Manager")
createNav("Settings", "⚙", "Settings")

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
label(sideFooter, "●", 10, COLORS.green, {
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
    notification = make("TextLabel", gui, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 42),
        Size = UDim2.fromOffset(330, 38),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
        Text = tostring(message),
        TextColor3 = color or COLORS.text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextWrapped = true,
        ZIndex = 50,
    })
    round(notification, 8)
    outline(notification, COLORS.line)
    task.delay(3.2, function()
        if notification then notification:Destroy(); notification = nil end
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
    table.insert(tabs, {id = id, name = name or ("Script " .. tostring(id)), source = source or ""})
    activeTabId = id
end
table.insert(tabs, {id = 1, name = "Script 1", source = "-- Welcome to Insider Executor\nprint('Hello from Insider')"})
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

local function syncEditor()
    local tab = getActiveTab()
    if tab then
        codeBox.Text = tab.source
    end
end

local function renderTabs()
    for _, child in ipairs(tabStrip:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextButton") then child:Destroy() end
    end
    for _, tab in ipairs(tabs) do
        local holder = make("Frame", tabStrip, {
            Size = UDim2.fromOffset(128, 38),
            BackgroundColor3 = tab.id == activeTabId and Color3.fromRGB(32, 32, 33) or Color3.fromRGB(22, 22, 23),
            BorderSizePixel = 0,
        })
        round(holder, 8)
        if tab.id == activeTabId then outline(holder, COLORS.accent, 0) end
        local selectBtn = make("TextButton", holder, {
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(1, -30, 1, 0),
            BackgroundTransparency = 1,
            Text = tab.name,
            TextColor3 = COLORS.text,
            Font = Enum.Font.GothamSemibold,
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        selectBtn.MouseButton1Click:Connect(function()
            activeTabId = tab.id
            syncEditor()
            renderTabs()
        end)
        local closeTab = make("TextButton", holder, {
            Position = UDim2.new(1, -28, 0, 7),
            Size = UDim2.fromOffset(21, 23),
            BackgroundColor3 = Color3.fromRGB(48, 48, 49),
            BorderSizePixel = 0,
            Text = "×",
            TextColor3 = COLORS.muted,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
        })
        round(closeTab, 5)
        closeTab.MouseButton1Click:Connect(function()
            if #tabs <= 1 then
                tab.source = ""
                activeTabId = tab.id
            else
                for i, entry in ipairs(tabs) do
                    if entry.id == tab.id then
                        table.remove(tabs, i)
                        break
                    end
                end
                if activeTabId == tab.id then activeTabId = tabs[math.max(1, #tabs)].id end
            end
            syncEditor()
            renderTabs()
        end)
    end
    tabStrip.CanvasSize = UDim2.fromOffset(#tabs * 134 + 50, 0)
    local add = make("TextButton", tabStrip, {
        Size = UDim2.fromOffset(39, 38),
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
        Text = "+",
        TextColor3 = COLORS.muted,
        Font = Enum.Font.Gotham,
        TextSize = 20,
    })
    round(add, 8)
    add.MouseButton1Click:Connect(function()
        newTab("Script " .. tostring(nextTabId), "")
        syncEditor()
        renderTabs()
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
    local close = button(popup, "×", function() popup:Destroy() end, "danger", UDim2.fromOffset(28, 27))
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
    log("Executing " .. tostring(#source) .. " characters…")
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

button(editorToolbar, "▷  Execute", executeCurrent, "accent", UDim2.fromOffset(110, 35))
button(editorToolbar, "▤  Clear", function()
    codeBox.Text = ""
    log("Editor cleared.")
end, nil, UDim2.fromOffset(90, 35))
button(editorToolbar, "⏻  Kill Roblox", function()
    log("O encerramento do processo Roblox não é permitido por um LocalScript.", "error")
    notify("Kill Roblox não está disponível dentro do cliente.", COLORS.red)
end, nil, UDim2.fromOffset(126, 35))
button(editorToolbar, "▣  Save", saveCurrent, nil, UDim2.fromOffset(86, 35))
button(editorToolbar, "▱  Open", openSaved, nil, UDim2.fromOffset(86, 35))
button(editorToolbar, "↗  Attach", function()
    local identify = getGlobal("identifyexecutor") or getGlobal("getexecutorname")
    local name = "Executor desconhecido"
    if type(identify) == "function" then
        local ok, result = pcall(identify)
        if ok and result then name = tostring(result) end
    end
    log("Insider já está rodando no cliente atual. Runtime: " .. name, "ok")
    notify("Client session active • " .. name, COLORS.green)
end, nil, UDim2.fromOffset(92, 35))

-- DASHBOARD
pageHeader(dashboardPage, "Dashboard", "Insider overview • client session information")
local dashboardStats = make("Frame", dashboardPage, {
    Position = UDim2.fromOffset(22, 88),
    Size = UDim2.new(1, -44, 0, 116),
    BackgroundTransparency = 1,
})
make("UIGridLayout", dashboardStats, {
    CellSize = UDim2.new(0.32, 0, 1, 0),
    CellPadding = UDim2.new(0, 12, 0, 0),
})
local function statCard(title, value)
    local card = make("Frame", dashboardStats, {BackgroundColor3 = COLORS.panel, BorderSizePixel = 0})
    round(card, 8); outline(card, COLORS.line, 0.2)
    label(card, title, 10, COLORS.muted, {Position = UDim2.fromOffset(13, 12), Size = UDim2.new(1, -26, 0, 22)})
    local v = label(card, value, 22, COLORS.text, {
        Position = UDim2.fromOffset(13, 39), Size = UDim2.new(1, -26, 0, 42),
        Font = Enum.Font.GothamBold,
    })
    return v
end
local placeStat = statCard("PLACE ID", tostring(game.PlaceId))
local playersStat = statCard("PLAYERS", tostring(#Players:GetPlayers()))
local fpsStat = statCard("FPS", "—")
local infoPanel = make("Frame", dashboardPage, {
    Position = UDim2.fromOffset(22, 220),
    Size = UDim2.new(1, -44, 0, 170),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
})
round(infoPanel, 8); outline(infoPanel, COLORS.line, 0.2)
label(infoPanel, "SESSION INFORMATION", 11, COLORS.text, {
    Position = UDim2.fromOffset(15, 10), Size = UDim2.new(1, -30, 0, 25),
    Font = Enum.Font.GothamBold,
})
local sessionInfo = label(infoPanel, "", 11, COLORS.muted, {
    Position = UDim2.fromOffset(15, 42), Size = UDim2.new(1, -30, 1, -50),
    TextYAlignment = Enum.TextYAlignment.Top,
})
local function getPing()
    local ok, value = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
    end)
    return ok and tostring(value) or "Unavailable"
end
local function refreshDashboard()
    placeStat.Text = tostring(game.PlaceId)
    playersStat.Text = tostring(#Players:GetPlayers())
    local identify = getGlobal("identifyexecutor") or getGlobal("getexecutorname")
    local executor = "Not identified"
    if type(identify) == "function" then
        local ok, value = pcall(identify)
        if ok and value then executor = tostring(value) end
    end
    local gameName = "Roblox experience"
    pcall(function()
        if game:GetService("MarketplaceService") then
            gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
        end
    end)
    sessionInfo.Text = "Experience: " .. gameName .. "\nPlaceId: " .. tostring(game.PlaceId)
        .. "\nUniverseId: " .. tostring(game.GameId)
        .. "\nJobId: " .. tostring(game.JobId)
        .. "\nPing: " .. getPing()
        .. "\nExecutor: " .. executor
end
refreshDashboard()
local goEditor = button(dashboardPage, "Open Executor", function()
    currentPage = "Executor"; editorPage.Visible = true
    for id, p in pairs(pageFrames) do if id ~= "Executor" then p.Visible = false end end
    for id, item in pairs(navButtons) do item.bar.Visible = id == "Executor"; item.button.BackgroundColor3 = id == "Executor" and Color3.fromRGB(28,28,29) or COLORS.sidebar end
end, "accent", UDim2.fromOffset(140, 36))
goEditor.Position = UDim2.fromOffset(22, 410)

-- SCRIPTBLOX HUB
pageHeader(hubPage, "Script Hub", "Live public catalog search • powered by ScriptBlox")
local searchBar = make("Frame", hubPage, {
    Position = UDim2.fromOffset(20, 78),
    Size = UDim2.new(1, -40, 0, 45),
    BackgroundTransparency = 1,
})
local searchInput = textBox(searchBar, "Search scripts, games or keywords...", {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, -230, 1, 0),
    TextSize = 12,
})
local sortButton = button(searchBar, "Newest ▾", nil, nil, UDim2.fromOffset(98, 40))
sortButton.Position = UDim2.new(1, -220, 0, 2)
local searchButton = button(searchBar, "Search", nil, "accent", UDim2.fromOffset(108, 40))
searchButton.Position = UDim2.new(1, -110, 0, 2)

local resultsInfo = label(hubPage, "Search ScriptBlox to load public results.", 10, COLORS.muted, {
    Position = UDim2.fromOffset(22, 128),
    Size = UDim2.new(1, -44, 0, 22),
})
local resultsFrame = make("ScrollingFrame", hubPage, {
    Position = UDim2.fromOffset(20, 155),
    Size = UDim2.new(1, -40, 1, -215),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = COLORS.dim,
    CanvasSize = UDim2.fromOffset(0, 0),
})
local resultsLayout = make("UIListLayout", resultsFrame, {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
local moreButton = button(hubPage, "Load more results", nil, nil, UDim2.fromOffset(180, 34))
moreButton.AnchorPoint = Vector2.new(0.5, 1)
moreButton.Position = UDim2.new(0.5, 0, 1, -13)

local sortModes = {"updatedAt", "views", "likes"}
local sortIndex = 1
local hubPageNumber = 1
local lastQuery = ""
local loading = false
local currentResults = {}

local function httpGet(url)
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
            Headers = {["User-Agent"] = "Mozilla/5.0 InsiderExecutor/3.0"},
        })
        if ok and type(response) == "table" then
            if response.StatusCode and tonumber(response.StatusCode) and tonumber(response.StatusCode) >= 400 then
                return nil, "HTTP " .. tostring(response.StatusCode)
            end
            if type(response.Body) == "string" then return response.Body end
        end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" then return body end
    return nil, "HTTP request unavailable or blocked"
end

local function unwrapScripts(decoded)
    if type(decoded) ~= "table" then return {} end
    local result = decoded.result or decoded.data or decoded
    if type(result) ~= "table" then return {} end
    local list = result.scripts or result.items or result.results or result
    if type(list) ~= "table" then return {} end
    if #list > 0 then return list end
    local arr = {}
    for _, item in pairs(list) do
        if type(item) == "table" then table.insert(arr, item) end
    end
    return arr
end

local function clearResults()
    for _, child in ipairs(resultsFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    currentResults = {}
    resultsFrame.CanvasPosition = Vector2.new(0, 0)
end

local function findScriptSource(item)
    if type(item) ~= "table" then return nil end
    local candidates = {item.script, item.code, item.source, item.scriptCode, item.content}
    for _, value in ipairs(candidates) do
        if type(value) == "string" and #value > 0 then return value end
    end
    local slug = item.slug or item._id or item.id
    if slug then
        local body, err = httpGet("https://scriptblox.com/api/script/" .. HttpService:UrlEncode(tostring(slug)))
        if body then
            local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
            if ok and type(decoded) == "table" then
                local result = decoded.result or decoded.data or decoded
                if type(result) == "table" then
                    local source = result.script or result.code or result.source or result.scriptCode
                    if type(source) == "string" and #source > 0 then return source end
                end
            end
        end
    end
    return nil
end

local function addResult(item, index)
    local title = tostring(item.title or item.name or "Untitled script")
    local gameName = "Universal / unspecified game"
    if type(item.game) == "table" then
        gameName = tostring(item.game.name or item.game.title or gameName)
    elseif type(item.game) == "string" then
        gameName = item.game
    end
    local likes = tostring(item.like or item.likes or 0)
    local views = tostring(item.views or 0)
    local card = make("Frame", resultsFrame, {
        Size = UDim2.new(1, -8, 0, 82),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        LayoutOrder = index,
    })
    round(card, 8); outline(card, COLORS.line, 0.28)
    label(card, title, 12, COLORS.text, {
        Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -245, 0, 23),
        Font = Enum.Font.GothamSemibold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    label(card, gameName .. "   •   ♡ " .. likes .. "   •   ◉ " .. views, 9, COLORS.muted, {
        Position = UDim2.fromOffset(13, 34), Size = UDim2.new(1, -245, 0, 18),
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local load = button(card, "Load to editor", function()
        notify("Fetching script source…", COLORS.accent)
        task.spawn(function()
            local source = findScriptSource(item)
            if type(source) ~= "string" then
                notify("Script source not available in this API response.", COLORS.red)
                log("ScriptBlox did not return source for: " .. title, "error")
                return
            end
            newTab(title, source)
            currentPage = "Executor"
            for id, p in pairs(pageFrames) do p.Visible = id == "Executor" end
            for id, entry in pairs(navButtons) do
                entry.bar.Visible = id == "Executor"
                entry.button.BackgroundColor3 = id == "Executor" and Color3.fromRGB(28,28,29) or COLORS.sidebar
            end
            syncEditor(); renderTabs()
            log("Loaded from ScriptBlox for review: " .. title, "ok")
            notify("Loaded into editor. Review the code before Execute.", COLORS.green)
        end)
    end, "accent", UDim2.fromOffset(112, 30))
    load.AnchorPoint = Vector2.new(1, 0.5)
    load.Position = UDim2.new(1, -12, 0.5, 0)
    local copyLink = button(card, "Copy link", function()
        local slug = item.slug or item._id or item.id
        local url = slug and ("https://scriptblox.com/script/" .. tostring(slug)) or "https://scriptblox.com"
        local setclipboard = getGlobal("setclipboard") or getGlobal("toclipboard")
        if type(setclipboard) == "function" then
            local ok = pcall(setclipboard, url)
            if ok then notify("ScriptBlox link copied.", COLORS.green) else notify(url, COLORS.muted) end
        else
            notify(url, COLORS.muted)
        end
    end, nil, UDim2.fromOffset(112, 28))
    copyLink.AnchorPoint = Vector2.new(1, 0.5)
    copyLink.Position = UDim2.new(1, -132, 0.5, 0)
end

local function searchScriptBlox(append)
    if loading then return end
    loading = true
    local query = searchInput.Text or ""
    if not append then
        hubPageNumber = 1
        lastQuery = query
        clearResults()
    end
    resultsInfo.Text = "Loading ScriptBlox page " .. tostring(hubPageNumber) .. "…"
    task.spawn(function()
        local sortBy = sortModes[sortIndex]
        local url = "https://scriptblox.com/api/script/search?q=" .. HttpService:UrlEncode(lastQuery)
            .. "&max=20&page=" .. tostring(hubPageNumber)
            .. "&sortBy=" .. sortBy .. "&order=desc"
        local body, err = httpGet(url)
        if not body then
            resultsInfo.Text = "Could not connect to ScriptBlox: " .. tostring(err)
            log("ScriptBlox request failed: " .. tostring(err), "error")
            loading = false
            return
        end
        local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok then
            resultsInfo.Text = "ScriptBlox returned invalid JSON."
            log("ScriptBlox JSON decode failed.", "error")
            loading = false
            return
        end
        local scripts = unwrapScripts(decoded)
        if not append then clearResults() end
        local startIndex = #currentResults
        for i, item in ipairs(scripts) do
            if type(item) == "table" then
                table.insert(currentResults, item)
                addResult(item, startIndex + i)
            end
        end
        resultsFrame.CanvasSize = UDim2.fromOffset(0, #currentResults * 90)
        if #scripts == 0 then
            resultsInfo.Text = "No results on this page. Try another search."
        else
            resultsInfo.Text = tostring(#currentResults) .. " result(s) loaded • page " .. tostring(hubPageNumber)
                .. " • public ScriptBlox catalog"
        end
        log("ScriptBlox search loaded " .. tostring(#scripts) .. " result(s).", "ok")
        loading = false
    end)
end

searchButton.MouseButton1Click:Connect(function() searchScriptBlox(false) end)
searchInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then searchScriptBlox(false) end
end)
sortButton.MouseButton1Click:Connect(function()
    sortIndex = sortIndex % #sortModes + 1
    local names = {updatedAt = "Newest", views = "Most viewed", likes = "Most liked"}
    sortButton.Text = names[sortModes[sortIndex]] .. " ▾"
    searchScriptBlox(false)
end)
moreButton.MouseButton1Click:Connect(function()
    if loading then return end
    hubPageNumber += 1
    searchScriptBlox(true)
end)
task.delay(1, function()
    if gui.Parent then searchScriptBlox(false) end
end)

-- CLIENT MANAGER
pageHeader(clientPage, "Client Manager", "Players visible in the current client session")
local refreshPlayers = button(clientPage, "Refresh", nil, "accent", UDim2.fromOffset(105, 34))
refreshPlayers.Position = UDim2.new(1, -126, 0, 18)
local playerList = make("ScrollingFrame", clientPage, {
    Position = UDim2.fromOffset(20, 82),
    Size = UDim2.new(1, -40, 1, -105),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    CanvasSize = UDim2.fromOffset(0, 0),
})
make("UIListLayout", playerList, {Padding = UDim.new(0, 7)})
local function refreshPlayerList()
    for _, child in ipairs(playerList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    local playerArray = Players:GetPlayers()
    for index, plr in ipairs(playerArray) do
        local row = make("Frame", playerList, {
            Size = UDim2.new(1, -8, 0, 62),
            BackgroundColor3 = COLORS.panel,
            BorderSizePixel = 0,
            LayoutOrder = index,
        })
        round(row, 8); outline(row, COLORS.line, 0.3)
        local initial = label(row, string.sub(plr.DisplayName or plr.Name, 1, 1):upper(), 18, COLORS.accent, {
            Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(40, 40),
            BackgroundTransparency = 0, BackgroundColor3 = COLORS.panel3, TextXAlignment = Enum.TextXAlignment.Center,
            Font = Enum.Font.GothamBold,
        })
        round(initial, 20)
        label(row, plr.DisplayName .. "  @" .. plr.Name, 11, COLORS.text, {
            Position = UDim2.fromOffset(60, 8), Size = UDim2.new(1, -185, 0, 22),
            Font = Enum.Font.GothamSemibold,
        })
        label(row, "UserId: " .. tostring(plr.UserId) .. (plr == LocalPlayer and "  •  YOU" or ""), 9, COLORS.muted, {
            Position = UDim2.fromOffset(60, 31), Size = UDim2.new(1, -185, 0, 17),
        })
        local copy = button(row, "Copy name", function()
            local clip = getGlobal("setclipboard") or getGlobal("toclipboard")
            if type(clip) == "function" then pcall(clip, plr.Name); notify("Username copied.", COLORS.green)
            else notify(plr.Name, COLORS.muted) end
        end, nil, UDim2.fromOffset(95, 29))
        copy.AnchorPoint = Vector2.new(1, 0.5)
        copy.Position = UDim2.new(1, -10, 0.5, 0)
    end
    playerList.CanvasSize = UDim2.fromOffset(0, #playerArray * 69)
end
refreshPlayers.MouseButton1Click:Connect(refreshPlayerList)
refreshPlayerList()
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(refreshPlayerList)

-- SETTINGS
pageHeader(settingsPage, "Settings", "Customize your Insider client interface")
local settingsPanel = make("Frame", settingsPage, {
    Position = UDim2.fromOffset(22, 86),
    Size = UDim2.new(1, -44, 0, 290),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
})
round(settingsPanel, 8); outline(settingsPanel, COLORS.line, 0.2)
label(settingsPanel, "ACCENT THEME", 10, COLORS.muted, {
    Position = UDim2.fromOffset(15, 12), Size = UDim2.new(1, -30, 0, 22),
    Font = Enum.Font.GothamBold,
})
local themeBtn = button(settingsPanel, "Theme: Xeno Gold  ▾", nil, nil, UDim2.fromOffset(210, 36))
themeBtn.Position = UDim2.fromOffset(15, 42)
themeBtn.MouseButton1Click:Connect(function()
    themeIndex = themeIndex % #THEMES + 1
    COLORS.accent = THEMES[themeIndex].accent
    COLORS.accentSoft = THEMES[themeIndex].soft
    themeBtn.Text = "Theme: " .. THEMES[themeIndex].name .. "  ▾"
    brandMark.TextColor3 = COLORS.accent
    log("Theme changed to " .. THEMES[themeIndex].name, "ok")
    notify("Theme updated: " .. THEMES[themeIndex].name, COLORS.green)
end)
label(settingsPanel, "TOGGLE KEY", 10, COLORS.muted, {
    Position = UDim2.fromOffset(15, 100), Size = UDim2.new(1, -30, 0, 22),
    Font = Enum.Font.GothamBold,
})
label(settingsPanel, "RightShift shows or hides the Insider window.", 11, COLORS.text, {
    Position = UDim2.fromOffset(15, 128), Size = UDim2.new(1, -30, 0, 24),
})
label(settingsPanel, "SCRIPT HUB SOURCE", 10, COLORS.muted, {
    Position = UDim2.fromOffset(15, 171), Size = UDim2.new(1, -30, 0, 22),
    Font = Enum.Font.GothamBold,
})
label(settingsPanel, "ScriptBlox public search API • paginated results • source preview in editor", 11, COLORS.text, {
    Position = UDim2.fromOffset(15, 199), Size = UDim2.new(1, -30, 0, 24),
})
label(settingsPanel, "FILE STORAGE", 10, COLORS.muted, {
    Position = UDim2.fromOffset(15, 237), Size = UDim2.new(1, -30, 0, 22),
    Font = Enum.Font.GothamBold,
})
label(settingsPanel, "Uses the executor's writefile / readfile APIs when available.", 11, COLORS.text, {
    Position = UDim2.fromOffset(15, 264), Size = UDim2.new(1, -30, 0, 20),
})

-- Window controls and dragging
local dragging, dragInput, dragStart, startPos
titlebar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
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
reopenButton = button(gui, "I", function()
    main.Visible = true
    reopenButton.Visible = false
end, "accent", UDim2.fromOffset(48, 45))
reopenButton.AnchorPoint = Vector2.new(0, 1)
reopenButton.Position = UDim2.new(0, 15, 1, -15)
reopenButton.Visible = false
reopenButton.TextSize = 19

minimizedButton.MouseButton1Click:Connect(function()
    main.Visible = false
    reopenButton.Visible = true
end)
expandButton.MouseButton1Click:Connect(function()
    if main.Size.X.Offset > viewport.X * 0.9 then
        main.Size = UDim2.fromOffset(math.clamp(viewport.X * 0.82, 760, 1500), math.clamp(viewport.Y * 0.82, 500, 950))
    else
        main.Size = UDim2.fromOffset(winW, winH)
    end
end)
closeButton.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        reopenButton.Visible = not main.Visible
    end
end)

-- Initial page + editor
for id, p in pairs(pageFrames) do p.Visible = id == "Executor" end
for id, item in pairs(navButtons) do
    item.bar.Visible = id == "Executor"
    item.button.BackgroundColor3 = id == "Executor" and Color3.fromRGB(28, 28, 29) or COLORS.sidebar
end
renderTabs()
log("Insider Executor v3.0 initialized.", "ok")
log("Script Hub connects to ScriptBlox public search. Inspect source before running.")
RunService.RenderStepped:Connect(function(dt)
    if not gui.Parent then return end
    fpsStat.Text = tostring(math.floor(1 / math.max(dt, 0.001)))
end)

notify("Insider Executor v3.0 loaded.", COLORS.green)
