--[[
    INSIDER EXECUTOR v2 — In-game Script Workbench
    Made by @tiktoklucas._.01
    Creator: LucaslcGamer12

    Install as a LocalScript in StarterPlayerScripts in your own experience.
    This is an in-game editor/workbench, not an injected executor.
    The editor runs only the small, documented command set below; it does not
    evaluate arbitrary source text or download external code.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("InsiderExecutor")
if old then old:Destroy() end

local COLORS = {
    background = Color3.fromRGB(14, 14, 18),
    sidebar = Color3.fromRGB(18, 18, 24),
    panel = Color3.fromRGB(22, 22, 29),
    panel2 = Color3.fromRGB(29, 29, 38),
    border = Color3.fromRGB(53, 52, 64),
    text = Color3.fromRGB(239, 239, 244),
    muted = Color3.fromRGB(148, 148, 163),
    accent = Color3.fromRGB(216, 180, 104),
    accentSoft = Color3.fromRGB(245, 218, 157),
    green = Color3.fromRGB(100, 211, 155),
    red = Color3.fromRGB(232, 116, 125),
    blue = Color3.fromRGB(120, 164, 228),
}

local themeIndex = 1
local themes = {
    {accent = Color3.fromRGB(216, 180, 104), soft = Color3.fromRGB(245, 218, 157)},
    {accent = Color3.fromRGB(145, 117, 224), soft = Color3.fromRGB(190, 172, 255)},
    {accent = Color3.fromRGB(80, 174, 190), soft = Color3.fromRGB(139, 224, 230)},
}

local function create(className, parent, props)
    local item = Instance.new(className)
    for key, value in pairs(props or {}) do item[key] = value end
    item.Parent = parent
    return item
end

local function corner(item, radius)
    create("UICorner", item, {CornerRadius = UDim.new(0, radius or 8)})
end

local function stroke(item, color, transparency)
    create("UIStroke", item, {
        Color = color or COLORS.border,
        Transparency = transparency or 0,
        Thickness = 1,
    })
end

local function padding(item, left, right, top, bottom)
    create("UIPadding", item, {
        PaddingLeft = UDim.new(0, left or 10),
        PaddingRight = UDim.new(0, right or 10),
        PaddingTop = UDim.new(0, top or 8),
        PaddingBottom = UDim.new(0, bottom or 8),
    })
end

local function textLabel(parent, text, size, color, font, props)
    props = props or {}
    props.BackgroundTransparency = props.BackgroundTransparency or 1
    props.Text = text or ""
    props.Font = font or Enum.Font.Gotham
    props.TextSize = size or 12
    props.TextColor3 = color or COLORS.text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    props.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
    props.Parent = parent
    return create("TextLabel", parent, props)
end

local function textButton(parent, text, callback, secondary, size)
    local b = create("TextButton", parent, {
        AutoButtonColor = false,
        BackgroundColor3 = secondary and COLORS.panel2 or COLORS.accent,
        Size = size or UDim2.fromOffset(104, 31),
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = secondary and COLORS.text or Color3.fromRGB(28, 23, 15),
        TextSize = 10,
    })
    corner(b, 7)
    stroke(b, secondary and COLORS.border or COLORS.accentSoft, 0.3)
    b.MouseButton1Click:Connect(callback)
    return b
end

local gui = create("ScreenGui", playerGui, {
    Name = "InsiderExecutor",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 90,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local main = create("Frame", gui, {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(860, 560),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(main, 12)
stroke(main, COLORS.border, 0.05)

local topbar = create("Frame", main, {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, 43),
    BackgroundColor3 = COLORS.sidebar,
    BorderSizePixel = 0,
})
local logo = create("Frame", topbar, {
    Position = UDim2.fromOffset(11, 8),
    Size = UDim2.fromOffset(27, 27),
    BackgroundColor3 = COLORS.accent,
    BorderSizePixel = 0,
})
corner(logo, 7)
textLabel(logo, "I", 17, Color3.fromRGB(25, 20, 12), Enum.Font.GothamBlack, {
    Size = UDim2.fromScale(1, 1),
    TextXAlignment = Enum.TextXAlignment.Center,
})
textLabel(topbar, "INSIDER", 13, COLORS.text, Enum.Font.GothamBlack, {
    Position = UDim2.fromOffset(46, 5),
    Size = UDim2.fromOffset(100, 17),
})
textLabel(topbar, "LUA WORKBENCH  •  MADE BY @TIKTOKLUCAS._.01", 8, COLORS.muted, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(47, 22),
    Size = UDim2.fromOffset(280, 13),
})

local version = textLabel(topbar, "IN-GAME EDITION", 8, COLORS.accent, Enum.Font.GothamBold, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.57, 0, 0.5, 0),
    Size = UDim2.fromOffset(140, 18),
    TextXAlignment = Enum.TextXAlignment.Center,
})

local minimize = textButton(topbar, "—", function()
    main.Visible = false
    reopen.Visible = true
end, true, UDim2.fromOffset(27, 25))
minimize.AnchorPoint = Vector2.new(1, 0.5)
minimize.Position = UDim2.new(1, -43, 0.5, 0)

local close = textButton(topbar, "×", function()
    gui:Destroy()
end, true, UDim2.fromOffset(27, 25))
close.AnchorPoint = Vector2.new(1, 0.5)
close.Position = UDim2.new(1, -10, 0.5, 0)
close.TextColor3 = COLORS.red

local sidebar = create("Frame", main, {
    Name = "Sidebar",
    Position = UDim2.fromOffset(0, 43),
    Size = UDim2.new(0, 148, 1, -43),
    BackgroundColor3 = COLORS.sidebar,
    BorderSizePixel = 0,
})
create("Frame", sidebar, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.border,
    BorderSizePixel = 0,
})

textLabel(sidebar, "WORKSPACE", 8, COLORS.muted, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(12, 15),
    Size = UDim2.new(1, -20, 0, 18),
})

local navArea = create("Frame", sidebar, {
    Position = UDim2.fromOffset(8, 39),
    Size = UDim2.new(1, -16, 0, 190),
    BackgroundTransparency = 1,
})
create("UIListLayout", navArea, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local content = create("Frame", main, {
    Name = "Content",
    Position = UDim2.fromOffset(149, 43),
    Size = UDim2.new(1, -149, 1, -43),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
})

local reopen
reopen = textButton(gui, "I", function()
    main.Visible = true
    reopen.Visible = false
end, false, UDim2.fromOffset(48, 46))
reopen.AnchorPoint = Vector2.new(0, 1)
reopen.Position = UDim2.new(0, 16, 1, -16)
reopen.Visible = false
reopen.TextSize = 20

local tabs = {
    {id = 1, name = "Script 1", source = "-- Insider script\nhelp()"},
}
local activeTab = 1
local nextTabId = 2
local editorFontSize = 13
local outputLines = {}
local selectedPage = "Editor"
local queuedScripts = {}
local navButtons = {}
local pageFrames = {}
local lineNumberLabel
local editorBox
local tabStrip
local outputBox
local fullConsole
local outputPanel
local showPage
local renderTabs
local buildQueue
local currentFPS = 0
local frameTotal, frameTime = 0, 0
local minimized = false

RunService.RenderStepped:Connect(function(dt)
    frameTotal += 1
    frameTime += dt
    if frameTime >= 1 then
        currentFPS = math.floor(frameTotal / frameTime + 0.5)
        frameTotal = 0
        frameTime = 0
    end
end)

local function pushOutput(message, kind)
    local stamp = os.date("%H:%M:%S")
    local prefix = kind == "error" and "[ERROR]" or (kind == "success" and "[OK]" or "[LOG]")
    table.insert(outputLines, stamp .. " " .. prefix .. " " .. tostring(message))
    while #outputLines > 120 do table.remove(outputLines, 1) end
    local combined = table.concat(outputLines, "\n")
    if outputBox then
        outputBox.Text = combined
        outputBox.CursorPosition = -1
        outputBox.SelectionStart = -1
    end
    if fullConsole then
        fullConsole.Text = combined
        fullConsole.CursorPosition = -1
        fullConsole.SelectionStart = -1
    end
end

local function clearOutput()
    table.clear(outputLines)
    if outputBox then outputBox.Text = "" end
    if fullConsole then fullConsole.Text = "" end
end

local function getPing()
    local ok, value = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
    end)
    return ok and tostring(value) or "Unavailable"
end

-- Only these built-in commands can be executed by the in-game workbench.
local commandHelp = {
    "help()       - lists available commands",
    "print('text') - writes a message to the console",
    "placeid()    - displays the current PlaceId",
    "players()    - lists players in this server",
    "ping()       - displays the ping value available to the client",
    "fps()        - displays the local FPS estimate",
    "about()      - displays Insider information",
    "clear()      - clears the console",
}

local function runCommand(line)
    line = line:match("^%s*(.-)%s*$")
    if line == "" or line:sub(1, 2) == "--" then return true end

    if line == "help()" then
        for _, item in ipairs(commandHelp) do pushOutput(item) end
        return true
    elseif line == "placeid()" then
        pushOutput("PlaceId: " .. tostring(game.PlaceId), "success")
        return true
    elseif line == "players()" then
        local names = {}
        for _, other in ipairs(Players:GetPlayers()) do
            table.insert(names, other.Name .. " (" .. other.DisplayName .. ")")
        end
        pushOutput("Players (" .. #names .. "): " .. table.concat(names, ", "))
        return true
    elseif line == "ping()" then
        pushOutput("Ping: " .. getPing(), "success")
        return true
    elseif line == "fps()" then
        pushOutput("FPS estimate: " .. tostring(currentFPS), "success")
        return true
    elseif line == "about()" then
        pushOutput("Insider In-Game Workbench | Creator: LucaslcGamer12")
        pushOutput("Made by @tiktoklucas._.01")
        return true
    elseif line == "clear()" then
        clearOutput()
        return true
    end

    local message = line:match("^print%(['\"](.*)['\"]%)$")
    if message then
        pushOutput(message)
        return true
    end
    local warnMessage = line:match("^warn%(['\"](.*)['\"]%)$")
    if warnMessage then
        pushOutput(warnMessage, "error")
        return true
    end

    pushOutput("Unsupported statement: " .. line, "error")
    pushOutput("This workbench runs the built-in commands shown by help().")
    return false
end

local function executeSource(source)
    pushOutput("────────────────────────────────")
    pushOutput("Executing editor command set…")
    local successCount, errorCount = 0, 0
    for line in (source .. "\n"):gmatch("(.-)\n") do
        local ok = runCommand(line)
        if ok then
            successCount += 1
        else
            errorCount += 1
        end
        task.wait()
    end
    if errorCount == 0 then
        pushOutput("Finished. " .. tostring(successCount) .. " line(s).", "success")
    else
        pushOutput("Finished with " .. tostring(errorCount) .. " unsupported line(s).", "error")
    end
end

local function getActiveTab()
    for _, item in ipairs(tabs) do
        if item.id == activeTab then return item end
    end
    return tabs[1]
end

local function updateEditor()
    if not editorBox then return end
    local item = getActiveTab()
    editorBox.Text = item.source
    editorBox.TextSize = editorFontSize
    local lines = 1
    for _ in item.source:gmatch("\n") do lines += 1 end
    local numbers = {}
    for i = 1, math.max(lines, 18) do numbers[i] = tostring(i) end
    if lineNumberLabel then lineNumberLabel.Text = table.concat(numbers, "\n") end
end

local function saveEditorToTab()
    if editorBox then getActiveTab().source = editorBox.Text end
end

local function setTheme()
    local theme = themes[themeIndex]
    COLORS.accent = theme.accent
    COLORS.accentSoft = theme.soft
    logo.BackgroundColor3 = COLORS.accent
    version.TextColor3 = COLORS.accent
    reopen.BackgroundColor3 = COLORS.accent
    for _, buttonObject in pairs(navButtons) do
        if buttonObject:GetAttribute("Active") then
            buttonObject.TextColor3 = COLORS.accentSoft
        end
    end
    pushOutput("Theme changed.")
end

local function makePage(name)
    local frame = create("Frame", content, {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    })
    pageFrames[name] = frame
    return frame
end

-- Editor page
local editorPage = makePage("Editor")
local editorTop = create("Frame", editorPage, {
    Position = UDim2.fromOffset(12, 10),
    Size = UDim2.new(1, -24, 0, 35),
    BackgroundTransparency = 1,
})
local pageHeading = textLabel(editorTop, "EDITOR", 10, COLORS.muted, Enum.Font.GothamBold, {
    Size = UDim2.new(0.4, 0, 1, 0),
})
local runButton = textButton(editorTop, "▶  EXECUTE", function()
    saveEditorToTab()
    executeSource(getActiveTab().source)
end, false, UDim2.fromOffset(112, 30))
runButton.AnchorPoint = Vector2.new(1, 0.5)
runButton.Position = UDim2.new(1, 0, 0.5, 0)

local tabsFrame = create("Frame", editorPage, {
    Position = UDim2.fromOffset(12, 49),
    Size = UDim2.new(1, -24, 0, 32),
    BackgroundColor3 = COLORS.sidebar,
    BorderSizePixel = 0,
})
corner(tabsFrame, 7)
tabStrip = create("ScrollingFrame", tabsFrame, {
    Position = UDim2.fromOffset(5, 3),
    Size = UDim2.new(1, -10, 1, -6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
})
create("UIListLayout", tabStrip, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local addTabButton = textButton(tabStrip, "+", function()
    saveEditorToTab()
    local id = nextTabId
    nextTabId += 1
    table.insert(tabs, {id = id, name = "Script " .. id, source = ""})
    activeTab = id
    renderTabs()
end, true, UDim2.fromOffset(29, 25))
addTabButton.LayoutOrder = 9999

local editorSurface = create("Frame", editorPage, {
    Position = UDim2.fromOffset(12, 89),
    Size = UDim2.new(1, -24, 1, -205),
    BackgroundColor3 = Color3.fromRGB(12, 12, 16),
    BorderSizePixel = 0,
})
corner(editorSurface, 8)
stroke(editorSurface, COLORS.border, 0.25)

lineNumberLabel = textLabel(editorSurface, "", 11, Color3.fromRGB(91, 91, 105), Enum.Font.Code, {
    Position = UDim2.fromOffset(8, 9),
    Size = UDim2.new(0, 28, 1, -18),
    TextYAlignment = Enum.TextYAlignment.Top,
})
editorBox = create("TextBox", editorSurface, {
    Name = "CodeEditor",
    Position = UDim2.fromOffset(42, 7),
    Size = UDim2.new(1, -50, 1, -14),
    BackgroundTransparency = 1,
    ClearTextOnFocus = false,
    MultiLine = true,
    TextWrapped = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Code,
    TextSize = editorFontSize,
    TextColor3 = Color3.fromRGB(222, 224, 232),
    PlaceholderColor3 = COLORS.muted,
    PlaceholderText = "-- Type Insider commands here\nhelp()",
    Text = "",
})
editorBox:GetPropertyChangedSignal("Text"):Connect(function()
    if activeTab then
        getActiveTab().source = editorBox.Text
        updateEditor()
    end
end)

local quickBar = create("Frame", editorPage, {
    Position = UDim2.new(0, 12, 1, -106),
    Size = UDim2.new(1, -24, 0, 32),
    BackgroundTransparency = 1,
})
local clearEditorButton = textButton(quickBar, "CLEAR", function()
    editorBox.Text = ""
    saveEditorToTab()
end, true, UDim2.fromOffset(75, 28))
local helpButton = textButton(quickBar, "COMMANDS", function()
    local item = getActiveTab()
    item.source = "help()"
    updateEditor()
end, true, UDim2.fromOffset(88, 28))
helpButton.Position = UDim2.fromOffset(82, 0)
local addToQueueButton = textButton(quickBar, "＋  ADD TO ONECLICK", function()
    saveEditorToTab()
    local item = getActiveTab()
    table.insert(queuedScripts, {name = item.name, source = item.source})
    pushOutput("Added " .. item.name .. " to OneClick queue.", "success")
end, true, UDim2.fromOffset(138, 28))
addToQueueButton.Position = UDim2.fromOffset(177, 0)

local outputPanel = create("Frame", editorPage, {
    Position = UDim2.new(0, 12, 1, -68),
    Size = UDim2.new(1, -24, 0, 58),
    BackgroundColor3 = COLORS.sidebar,
    BorderSizePixel = 0,
})
corner(outputPanel, 7)
local outputHeader = textLabel(outputPanel, "OUTPUT  •  CONSOLE", 8, COLORS.accent, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(9, 3),
    Size = UDim2.new(1, -18, 0, 14),
})
outputBox = create("TextBox", outputPanel, {
    Position = UDim2.fromOffset(9, 18),
    Size = UDim2.new(1, -18, 1, -21),
    BackgroundTransparency = 1,
    ClearTextOnFocus = false,
    MultiLine = true,
    TextEditable = false,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Code,
    TextSize = 9,
    TextColor3 = COLORS.muted,
    Text = "",
})

renderTabs = function()
    if not tabStrip then return end
    for _, child in ipairs(tabStrip:GetChildren()) do
        if child ~= addTabButton and not child:IsA("UIListLayout") then child:Destroy() end
    end
    for index, item in ipairs(tabs) do
        local tabButton = textButton(tabStrip, item.name .. (item.id == activeTab and "  •" or ""), function()
            saveEditorToTab()
            activeTab = item.id
            renderTabs()
        end, item.id ~= activeTab, UDim2.fromOffset(104, 25))
        tabButton.LayoutOrder = index
        local closeTab = create("TextButton", tabButton, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -3, 0.5, 0),
            Size = UDim2.fromOffset(16, 18),
            BackgroundTransparency = 1,
            Text = "×",
            TextColor3 = COLORS.muted,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
        })
        closeTab.MouseButton1Click:Connect(function()
            saveEditorToTab()
            if #tabs == 1 then
                tabs[1].source = ""
                tabs[1].name = "Script 1"
                activeTab = tabs[1].id
            else
                local removeIndex
                for i, candidate in ipairs(tabs) do
                    if candidate.id == item.id then removeIndex = i break end
                end
                if removeIndex then table.remove(tabs, removeIndex) end
                if activeTab == item.id then
                    activeTab = tabs[math.max(1, (removeIndex or 1) - 1)].id
                end
            end
            renderTabs()
        end)
    end
    addTabButton.LayoutOrder = #tabs + 1
    updateEditor()
end

-- Script Hub page
local hubPage = makePage("Script Hub")
local hubTitle = textLabel(hubPage, "INSIDER SCRIPT HUB", 13, COLORS.text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.new(1, -28, 0, 22),
})
textLabel(hubPage, "Built-in snippets and diagnostics for your own experience.", 9, COLORS.muted, Enum.Font.Gotham, {
    Position = UDim2.fromOffset(14, 36),
    Size = UDim2.new(1, -28, 0, 18),
})

local hubSearch = create("TextBox", hubPage, {
    Position = UDim2.fromOffset(14, 62),
    Size = UDim2.new(1, -28, 0, 32),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    Text = "",
    PlaceholderText = "Search snippets...",
    PlaceholderColor3 = COLORS.muted,
    TextColor3 = COLORS.text,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
})
corner(hubSearch, 7)
padding(hubSearch, 10, 10, 0, 0)

local hubList = create("ScrollingFrame", hubPage, {
    Position = UDim2.fromOffset(14, 104),
    Size = UDim2.new(1, -28, 1, -118),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
create("UIListLayout", hubList, {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local snippets = {
    {name = "Command Reference", category = "GETTING STARTED", description = "Show all supported Insider commands.", source = "help()"},
    {name = "Place Information", category = "DIAGNOSTICS", description = "Read the current experience PlaceId.", source = "placeid()"},
    {name = "Player List", category = "DIAGNOSTICS", description = "List players visible in this server.", source = "players()"},
    {name = "Network Ping", category = "DIAGNOSTICS", description = "Display the ping value available to the client.", source = "ping()"},
    {name = "FPS Monitor", category = "DIAGNOSTICS", description = "Display a local FPS estimate.", source = "fps()"},
    {name = "Creator Info", category = "ABOUT", description = "Display Insider author credits.", source = "about()"},
    {name = "Welcome Message", category = "EXAMPLE", description = "Print a custom message in the output panel.", source = "print('Welcome to Insider!')"},
}

local function openSnippet(snippet)
    saveEditorToTab()
    local id = nextTabId
    nextTabId += 1
    table.insert(tabs, {id = id, name = snippet.name, source = snippet.source})
    activeTab = id
    renderTabs()
    showPage("Editor")
    pushOutput("Opened snippet: " .. snippet.name, "success")
end

local function buildHub()
    for _, child in ipairs(hubList:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    local query = string.lower(hubSearch.Text)
    for index, snippet in ipairs(snippets) do
        if query == "" or string.find(string.lower(snippet.name .. " " .. snippet.category .. " " .. snippet.description), query, 1, true) then
            local card = create("Frame", hubList, {
                LayoutOrder = index,
                Size = UDim2.new(1, -5, 0, 84),
                BackgroundColor3 = COLORS.panel,
                BorderSizePixel = 0,
            })
            corner(card, 8)
            stroke(card, COLORS.border, 0.3)
            textLabel(card, snippet.category, 8, COLORS.accent, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(10, 6),
                Size = UDim2.new(1, -20, 0, 13),
            })
            textLabel(card, snippet.name, 11, COLORS.text, Enum.Font.GothamBold, {
                Position = UDim2.fromOffset(10, 20),
                Size = UDim2.new(1, -130, 0, 19),
            })
            textLabel(card, snippet.description, 8, COLORS.muted, Enum.Font.Gotham, {
                Position = UDim2.fromOffset(10, 42),
                Size = UDim2.new(1, -125, 0, 30),
                TextYAlignment = Enum.TextYAlignment.Top,
            })
            local open = textButton(card, "OPEN", function() openSnippet(snippet) end, false, UDim2.fromOffset(72, 27))
            open.AnchorPoint = Vector2.new(1, 0.5)
            open.Position = UDim2.new(1, -9, 0.5, 0)
            local queue = textButton(card, "+ QUEUE", function()
                table.insert(queuedScripts, {name = snippet.name, source = snippet.source})
                pushOutput("Added " .. snippet.name .. " to OneClick queue.", "success")
            end, true, UDim2.fromOffset(72, 25))
            queue.AnchorPoint = Vector2.new(1, 0.5)
            queue.Position = UDim2.new(1, -9, 0.5, 21)
        end
    end
end
hubSearch:GetPropertyChangedSignal("Text"):Connect(buildHub)

-- OneClick page
local oneClickPage = makePage("OneClick")
textLabel(oneClickPage, "ONECLICK RUNNER", 13, COLORS.text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.new(1, -28, 0, 22),
})
textLabel(oneClickPage, "Run your selected built-in command snippets in sequence.", 9, COLORS.muted, Enum.Font.Gotham, {
    Position = UDim2.fromOffset(14, 36),
    Size = UDim2.new(1, -28, 0, 18),
})
local queueCount = textLabel(oneClickPage, "0 queued item(s)", 10, COLORS.accent, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(14, 62),
    Size = UDim2.new(1, -28, 0, 20),
})
local queueList = create("ScrollingFrame", oneClickPage, {
    Position = UDim2.fromOffset(14, 91),
    Size = UDim2.new(1, -28, 1, -150),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
create("UIListLayout", queueList, {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
local runQueueButton = textButton(oneClickPage, "▶  RUN QUEUE", function()
    if #queuedScripts == 0 then
        pushOutput("The OneClick queue is empty.", "error")
        return
    end
    showPage("Console")
    for _, item in ipairs(queuedScripts) do
        pushOutput("OneClick: " .. item.name)
        executeSource(item.source)
        task.wait(0.15)
    end
    pushOutput("OneClick queue completed.", "success")
end, false, UDim2.new(0.5, -20, 0, 32))
runQueueButton.Position = UDim2.new(0, 14, 1, -45)

local clearQueueButton = textButton(oneClickPage, "CLEAR QUEUE", function()
    table.clear(queuedScripts)
    buildQueue()
end, true, UDim2.new(0.5, -20, 0, 32))
clearQueueButton.Position = UDim2.new(0.5, 6, 1, -45)

buildQueue = function()
    for _, child in ipairs(queueList:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    queueCount.Text = tostring(#queuedScripts) .. " queued item(s)"
    for index, item in ipairs(queuedScripts) do
        local row = create("Frame", queueList, {
            LayoutOrder = index,
            Size = UDim2.new(1, -5, 0, 42),
            BackgroundColor3 = COLORS.panel,
            BorderSizePixel = 0,
        })
        corner(row, 7)
        textLabel(row, tostring(index) .. ".  " .. item.name, 9, COLORS.text, Enum.Font.GothamBold, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -50, 1, 0),
        })
        local remove = textButton(row, "×", function()
            table.remove(queuedScripts, index)
            buildQueue()
        end, true, UDim2.fromOffset(27, 25))
        remove.AnchorPoint = Vector2.new(1, 0.5)
        remove.Position = UDim2.new(1, -7, 0.5, 0)
        remove.TextColor3 = COLORS.red
    end
end

-- Console page
local consolePage = makePage("Console")
textLabel(consolePage, "CONSOLE", 13, COLORS.text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.new(1, -28, 0, 22),
})
local consoleClear = textButton(consolePage, "CLEAR LOG", clearOutput, true, UDim2.fromOffset(85, 28))
consoleClear.AnchorPoint = Vector2.new(1, 0)
consoleClear.Position = UDim2.new(1, -14, 0, 9)
fullConsole = create("TextBox", consolePage, {
    Position = UDim2.fromOffset(14, 48),
    Size = UDim2.new(1, -28, 1, -62),
    BackgroundColor3 = Color3.fromRGB(10, 10, 14),
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
    MultiLine = true,
    TextEditable = false,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Font = Enum.Font.Code,
    TextSize = 10,
    TextColor3 = COLORS.muted,
    Text = "",
})
corner(fullConsole, 8)

-- Settings page
local settingsPage = makePage("Settings")
textLabel(settingsPage, "SETTINGS", 13, COLORS.text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.new(1, -28, 0, 22),
})
textLabel(settingsPage, "Customize the Insider workbench.", 9, COLORS.muted, Enum.Font.Gotham, {
    Position = UDim2.fromOffset(14, 36),
    Size = UDim2.new(1, -28, 0, 18),
})
local fontInfo = textLabel(settingsPage, "Editor font size: " .. editorFontSize, 10, COLORS.text, Enum.Font.Gotham, {
    Position = UDim2.fromOffset(14, 73),
    Size = UDim2.new(1, -28, 0, 24),
})
local smaller = textButton(settingsPage, "A−", function()
    editorFontSize = math.max(10, editorFontSize - 1)
    fontInfo.Text = "Editor font size: " .. editorFontSize
    if editorBox then editorBox.TextSize = editorFontSize end
end, true, UDim2.fromOffset(60, 29))
smaller.Position = UDim2.fromOffset(14, 105)
local larger = textButton(settingsPage, "A+", function()
    editorFontSize = math.min(20, editorFontSize + 1)
    fontInfo.Text = "Editor font size: " .. editorFontSize
    if editorBox then editorBox.TextSize = editorFontSize end
end, true, UDim2.fromOffset(60, 29))
larger.Position = UDim2.fromOffset(82, 105)
local themeButton = textButton(settingsPage, "CHANGE ACCENT THEME", function()
    themeIndex = themeIndex % #themes + 1
    setTheme()
end, false, UDim2.fromOffset(180, 30))
themeButton.Position = UDim2.fromOffset(14, 151)
textLabel(settingsPage, "Hotkey: RightShift toggles the window. Ctrl + Enter runs the active editor tab.", 9, COLORS.muted, Enum.Font.Gotham, {
    Position = UDim2.fromOffset(14, 194),
    Size = UDim2.new(1, -28, 0, 38),
    TextYAlignment = Enum.TextYAlignment.Top,
})
textLabel(settingsPage, "Scripts and tabs are kept in memory for this session. This client UI cannot write files to your device.", 9, COLORS.muted, Enum.Font.Gotham, {
    Position = UDim2.fromOffset(14, 237),
    Size = UDim2.new(1, -28, 0, 42),
    TextYAlignment = Enum.TextYAlignment.Top,
})

-- About page
local aboutPage = makePage("About")
textLabel(aboutPage, "ABOUT INSIDER", 13, COLORS.text, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.new(1, -28, 0, 22),
})
textLabel(aboutPage, "Insider Executor • In-game workbench", 10, COLORS.accent, Enum.Font.GothamBold, {
    Position = UDim2.fromOffset(14, 44),
    Size = UDim2.new(1, -28, 0, 22),
})
textLabel(aboutPage, "Creator: LucaslcGamer12\nMade by @tiktoklucas._.01\n\nThis is a LocalScript workbench for experiences you own or are authorized to test. It has an editor, tabs, a snippet hub, console, OneClick queue and settings.\n\nThe command runner is intentionally limited to the built-in commands. Roblox LocalScripts cannot evaluate arbitrary Luau text like an external executor.", 10, COLORS.muted, Enum.Font.Gotham, {
    Position = UDim2.fromOffset(14, 77),
    Size = UDim2.new(1, -28, 0, 190),
    TextYAlignment = Enum.TextYAlignment.Top,
})

local function refreshConsole()
    local combined = table.concat(outputLines, "\n")
    if outputBox then outputBox.Text = combined end
    if fullConsole then
        fullConsole.Text = combined
        fullConsole.CursorPosition = -1
        fullConsole.SelectionStart = -1
    end
end

showPage = function(name)
    selectedPage = name
    for pageName, frame in pairs(pageFrames) do
        frame.Visible = pageName == name
    end
    for pageName, nav in pairs(navButtons) do
        local active = pageName == name
        nav.BackgroundColor3 = active and COLORS.panel2 or COLORS.sidebar
        nav.TextColor3 = active and COLORS.accentSoft or COLORS.muted
        nav:SetAttribute("Active", active)
    end
    if name == "Console" then refreshConsole() end
    if name == "OneClick" then buildQueue() end
end

local navItems = {
    {name = "Editor", icon = "⌘"},
    {name = "Script Hub", icon = "▦"},
    {name = "OneClick", icon = "⚡"},
    {name = "Console", icon = "▤"},
    {name = "Settings", icon = "⚙"},
    {name = "About", icon = "ⓘ"},
}

for index, item in ipairs(navItems) do
    local nav = textButton(navArea, item.icon .. "   " .. string.upper(item.name), function()
        saveEditorToTab()
        showPage(item.name)
    end, true, UDim2.new(1, 0, 0, 33))
    nav.LayoutOrder = index
    nav.TextXAlignment = Enum.TextXAlignment.Left
    nav.TextSize = 9
    padding(nav, 9, 4, 0, 0)
    navButtons[item.name] = nav
end

-- Drag the window from the title bar.
local dragging = false
local dragInput, dragStart, startPosition
topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
topbar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        reopen.Visible = not main.Visible
    elseif input.KeyCode == Enum.KeyCode.Return and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        if main.Visible and selectedPage == "Editor" then
            saveEditorToTab()
            executeSource(getActiveTab().source)
        end
    end
end)

-- Keep the code editor's line rail synchronized without modifying user text.
editorBox:GetPropertyChangedSignal("Text"):Connect(function()
    local count = 1
    for _ in editorBox.Text:gmatch("\n") do count += 1 end
    local numberRows = {}
    for i = 1, math.max(count, 18) do numberRows[i] = tostring(i) end
    lineNumberLabel.Text = table.concat(numberRows, "\n")
end)

renderTabs()
buildHub()
buildQueue()
showPage("Editor")
pushOutput("Insider Workbench ready.", "success")
pushOutput("Type help() in the editor to see supported commands.")
print("[Insider] In-game workbench loaded.")
