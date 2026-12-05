--[[
    INSIDER EXECUTOR — Authorized Local Toolkit
    Made by @tiktoklucas._.01
    Creator: LucaslcGamer12

    Instalação:
    Roblox Studio > StarterPlayer > StarterPlayerScripts > LocalScript.
    Cole este arquivo no LocalScript e teste em uma experiência sua
    ou em uma experiência na qual você tenha autorização para testar.

    Usa somente APIs padrão do Roblox.
    Não contém carregadores remotos, APIs privadas de executor,
    injeção de código ou execução arbitrária de scripts externos.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    warn("[Insider] Este LocalScript precisa ser executado no cliente.")
    return
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = PlayerGui:FindFirstChild("InsiderToolkit")
if oldGui then oldGui:Destroy() end

local COLORS = {
    background = Color3.fromRGB(10, 10, 15),
    panel = Color3.fromRGB(19, 19, 27),
    panel2 = Color3.fromRGB(25, 24, 34),
    line = Color3.fromRGB(56, 51, 66),
    text = Color3.fromRGB(244, 240, 231),
    muted = Color3.fromRGB(157, 151, 166),
    gold = Color3.fromRGB(216, 182, 107),
    goldLight = Color3.fromRGB(243, 220, 160),
    purple = Color3.fromRGB(139, 109, 202),
    green = Color3.fromRGB(104, 214, 164),
    red = Color3.fromRGB(225, 119, 128),
}

local function make(className, parent, properties)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(parent, radius)
    return make("UICorner", parent, {CornerRadius = UDim.new(0, radius or 10)})
end

local function addStroke(parent, color, transparency)
    return make("UIStroke", parent, {
        Color = color or COLORS.line,
        Transparency = transparency or 0,
        Thickness = 1,
    })
end

local function addPadding(parent, left, right, top, bottom)
    return make("UIPadding", parent, {
        PaddingLeft = UDim.new(0, left or 12),
        PaddingRight = UDim.new(0, right or 12),
        PaddingTop = UDim.new(0, top or 10),
        PaddingBottom = UDim.new(0, bottom or 10),
    })
end

local function label(parent, text, size, color, font, height)
    return make("TextLabel", parent, {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height or 24),
        Font = font or Enum.Font.Gotham,
        Text = text or "",
        TextColor3 = color or COLORS.text,
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    })
end

local function button(parent, text, callback, secondary)
    local control = make("TextButton", parent, {
        AutoButtonColor = false,
        BackgroundColor3 = secondary and COLORS.panel2 or COLORS.gold,
        Size = UDim2.new(0, 132, 0, 34),
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = secondary and COLORS.text or Color3.fromRGB(24, 19, 12),
        TextSize = 11,
    })
    addCorner(control, 8)
    addStroke(control, secondary and COLORS.line or COLORS.goldLight, 0.25)
    control.MouseButton1Click:Connect(callback)
    control.MouseEnter:Connect(function()
        TweenService:Create(control, TweenInfo.new(0.12), {
            BackgroundColor3 = secondary and Color3.fromRGB(37, 35, 48) or COLORS.goldLight,
        }):Play()
    end)
    control.MouseLeave:Connect(function()
        TweenService:Create(control, TweenInfo.new(0.12), {
            BackgroundColor3 = secondary and COLORS.panel2 or COLORS.gold,
        }):Play()
    end)
    return control
end

local gui = make("ScreenGui", PlayerGui, {
    Name = "InsiderToolkit",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 80,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local main = make("Frame", gui, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
addCorner(main, 15)
addStroke(main, COLORS.gold, 0.42)

local topbar = make("Frame", main, {
    Name = "Topbar",
    Size = UDim2.new(1, 0, 0, 51),
    BackgroundColor3 = Color3.fromRGB(16, 15, 22),
    BorderSizePixel = 0,
})
make("Frame", topbar, {
    Position = UDim2.new(0, 0, 1, -1),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = COLORS.line,
    BorderSizePixel = 0,
})

local brandMark = make("Frame", topbar, {
    Position = UDim2.new(0, 13, 0, 9),
    Size = UDim2.fromOffset(32, 32),
    BackgroundColor3 = COLORS.gold,
    BorderSizePixel = 0,
})
addCorner(brandMark, 9)
label(brandMark, "I", 19, Color3.fromRGB(25, 19, 10), Enum.Font.GothamBlack, 32).TextXAlignment = Enum.TextXAlignment.Center

local title = label(topbar, "INSIDER", 14, COLORS.text, Enum.Font.GothamBlack, 22)
title.Position = UDim2.new(0, 54, 0, 7)
title.Size = UDim2.new(0, 170, 0, 20)
local subtitle = label(topbar, "AUTHORIZED TOOLKIT  •  v1.0", 8, COLORS.gold, Enum.Font.GothamBold, 13)
subtitle.Position = UDim2.new(0, 55, 0, 27)
subtitle.Size = UDim2.new(0, 230, 0, 13)

local pageTitle = label(topbar, "VISÃO GERAL", 10, COLORS.muted, Enum.Font.GothamBold, 30)
pageTitle.AnchorPoint = Vector2.new(0.5, 0)
pageTitle.Position = UDim2.new(0.55, 0, 0, 10)
pageTitle.Size = UDim2.new(0.35, 0, 0, 30)
pageTitle.TextXAlignment = Enum.TextXAlignment.Center

local minimize = make("TextButton", topbar, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -48, 0, 10),
    Size = UDim2.fromOffset(29, 29),
    BackgroundColor3 = COLORS.panel2,
    Text = "—",
    TextColor3 = COLORS.goldLight,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    AutoButtonColor = false,
})
addCorner(minimize, 8)

local close = make("TextButton", topbar, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -11, 0, 10),
    Size = UDim2.fromOffset(29, 29),
    BackgroundColor3 = Color3.fromRGB(52, 29, 35),
    Text = "×",
    TextColor3 = COLORS.red,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    AutoButtonColor = false,
})
addCorner(close, 8)

local sidebar = make("Frame", main, {
    Name = "Sidebar",
    Position = UDim2.new(0, 0, 0, 51),
    Size = UDim2.new(0, 166, 1, -51),
    BackgroundColor3 = Color3.fromRGB(13, 13, 19),
    BorderSizePixel = 0,
})
make("Frame", sidebar, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, 0, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.line,
    BorderSizePixel = 0,
})

local navHolder = make("Frame", sidebar, {
    Position = UDim2.new(0, 8, 0, 15),
    Size = UDim2.new(1, -16, 1, -70),
    BackgroundTransparency = 1,
})
make("UIListLayout", navHolder, {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local creator = label(sidebar, "MADE BY @TIKTOKLUCAS._.01", 7, COLORS.gold, Enum.Font.GothamBold, 24)
creator.Position = UDim2.new(0, 10, 1, -32)
creator.Size = UDim2.new(1, -18, 0, 17)
creator.TextXAlignment = Enum.TextXAlignment.Center

local content = make("ScrollingFrame", main, {
    Name = "Content",
    Position = UDim2.new(0, 180, 0, 63),
    Size = UDim2.new(1, -194, 1, -77),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.gold,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
addPadding(content, 2, 8, 3, 15)
local contentLayout = make("UIListLayout", content, {
    Padding = UDim.new(0, 11),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local reopen = make("TextButton", gui, {
    Name = "Reopen",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 18, 1, -18),
    Size = UDim2.fromOffset(48, 48),
    BackgroundColor3 = COLORS.gold,
    Text = "I",
    TextColor3 = Color3.fromRGB(24, 19, 12),
    Font = Enum.Font.GothamBlack,
    TextSize = 22,
    Visible = false,
    AutoButtonColor = false,
})
addCorner(reopen, 14)
addStroke(reopen, COLORS.goldLight, 0.1)

local function resize()
    local camera = Workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(900, 650)
    local width = math.min(780, math.max(300, viewport.X - 24))
    local height = math.min(540, math.max(360, viewport.Y - 30))
    main.Size = UDim2.fromOffset(width, height)
    local sideWidth = viewport.X < 520 and 112 or 166
    sidebar.Size = UDim2.new(0, sideWidth, 1, -51)
    content.Position = UDim2.new(0, sideWidth + 13, 0, 63)
    content.Size = UDim2.new(1, -(sideWidth + 26), 1, -77)
end
resize()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

local function showToast(message, isError)
    local previous = gui:FindFirstChild("InsiderToast")
    if previous then previous:Destroy() end

    local toast = make("Frame", gui, {
        Name = "InsiderToast",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, 20),
        Size = UDim2.new(0, 320, 0, 58),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        ZIndex = 20,
    })
    addCorner(toast, 11)
    addStroke(toast, isError and COLORS.red or COLORS.gold, 0.2)
    local heading = label(toast, isError and "INSIDER • AVISO" or "INSIDER • CONCLUÍDO", 9, isError and COLORS.red or COLORS.gold, Enum.Font.GothamBold, 16)
    heading.Position = UDim2.new(0, 12, 0, 7)
    heading.Size = UDim2.new(1, -24, 0, 16)
    local body = label(toast, tostring(message), 10, COLORS.text, Enum.Font.Gotham, 25)
    body.Position = UDim2.new(0, 12, 0, 25)
    body.Size = UDim2.new(1, -24, 0, 25)
    body.TextYAlignment = Enum.TextYAlignment.Top
    TweenService:Create(toast, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 1, -18),
    }):Play()
    task.delay(3.8, function()
        if toast and toast.Parent then
            local tween = TweenService:Create(toast, TweenInfo.new(0.18), {
                Position = UDim2.new(0.5, 0, 1, 20),
            })
            tween:Play()
            tween.Completed:Wait()
            if toast.Parent then toast:Destroy() end
        end
    end)
end

local frameCount = 0
local frameElapsed = 0
local currentFPS = 0
local renderConnection = RunService.RenderStepped:Connect(function(dt)
    frameCount += 1
    frameElapsed += dt
    if frameElapsed >= 1 then
        currentFPS = math.floor(frameCount / frameElapsed + 0.5)
        frameCount = 0
        frameElapsed = 0
    end
end)

local function getPing()
    local ok, value = pcall(function()
        local item = Stats.Network.ServerStatsItem["Data Ping"]
        return item:GetValueString()
    end)
    return ok and tostring(value) or "indisponível"
end

-- Biblioteca local: somente funções definidas neste arquivo.
local modules = {
    {
        id = "server",
        name = "Server Diagnostics",
        category = "DIAGNÓSTICO",
        description = "Resumo do PlaceId, servidor, jogadores e latência.",
        run = function()
            local jobId = game.JobId
            if jobId == "" then jobId = "Sessão de teste do Studio" end
            return table.concat({
                "PlaceId: " .. tostring(game.PlaceId),
                "UniverseId: " .. tostring(game.GameId),
                "Servidor: " .. tostring(jobId),
                "Jogadores: " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers),
                "Ping: " .. getPing(),
            }, "\n")
        end,
    },
    {
        id = "client",
        name = "Client Status",
        category = "CLIENTE",
        description = "Mostra dados básicos do cliente local e FPS estimado.",
        run = function()
            return table.concat({
                "Jogador local: " .. LocalPlayer.Name,
                "Display name: " .. LocalPlayer.DisplayName,
                "UserId: " .. tostring(LocalPlayer.UserId),
                "FPS estimado: " .. tostring(currentFPS),
                "Ping: " .. getPing(),
            }, "\n")
        end,
    },
    {
        id = "scene",
        name = "Scene Overview",
        category = "AMBIENTE",
        description = "Conta objetos da Workspace para ajudar a revisar a cena.",
        run = function()
            local descendants = Workspace:GetDescendants()
            local parts = 0
            local models = 0
            for _, item in ipairs(descendants) do
                if item:IsA("BasePart") then
                    parts += 1
                elseif item:IsA("Model") then
                    models += 1
                end
            end
            return table.concat({
                "Objetos na Workspace: " .. tostring(#descendants),
                "BaseParts: " .. tostring(parts),
                "Models: " .. tostring(models),
                "Dica: revise objetos desnecessários no Roblox Studio.",
            }, "\n")
        end,
    },
    {
        id = "ui",
        name = "UI Preview",
        category = "INTERFACE",
        description = "Testa o sistema de notificações visuais do Insider.",
        run = function()
            showToast("O módulo de interface está funcionando.")
            return "UI Preview executado com sucesso."
        end,
    },
}

local selectedModules = {}
local navButtons = {}

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child ~= contentLayout and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
    content.CanvasPosition = Vector2.new(0, 0)
end

local function sectionTitle(text, description)
    local block = make("Frame", content, {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -3, 0, description and 47 or 27),
    })
    local heading = label(block, text, 15, COLORS.text, Enum.Font.GothamBold, 24)
    heading.Position = UDim2.new(0, 0, 0, 0)
    if description then
        local sub = label(block, description, 9, COLORS.muted, Enum.Font.Gotham, 19)
        sub.Position = UDim2.new(0, 0, 0, 25)
    end
end

local function paragraph(text)
    local item = label(content, text, 10, COLORS.muted, Enum.Font.Gotham, 40)
    item.Size = UDim2.new(1, -5, 0, 40)
    item.TextYAlignment = Enum.TextYAlignment.Top
    return item
end

local function infoCard(heading, description, accent)
    local card = make("Frame", content, {
        BackgroundColor3 = COLORS.panel,
        Size = UDim2.new(1, -4, 0, 82),
        BorderSizePixel = 0,
    })
    addCorner(card, 10)
    addStroke(card, COLORS.line, 0.25)
    addPadding(card, 12, 12, 10, 9)
    local name = label(card, heading, 11, accent or COLORS.goldLight, Enum.Font.GothamBold, 19)
    name.Size = UDim2.new(1, 0, 0, 19)
    local detail = label(card, description, 9, COLORS.muted, Enum.Font.Gotham, 38)
    detail.Position = UDim2.new(0, 0, 0, 23)
    detail.Size = UDim2.new(1, 0, 0, 38)
    detail.TextYAlignment = Enum.TextYAlignment.Top
    return card
end

local renderTab
local function moduleCard(module, showSelect)
    local card = make("Frame", content, {
        BackgroundColor3 = COLORS.panel,
        Size = UDim2.new(1, -4, 0, showSelect and 112 or 105),
        BorderSizePixel = 0,
    })
    addCorner(card, 10)
    addStroke(card, COLORS.line, 0.25)
    addPadding(card, 11, 11, 8, 8)

    local category = label(card, module.category, 8, COLORS.gold, Enum.Font.GothamBold, 14)
    category.Size = UDim2.new(1, 0, 0, 14)
    local name = label(card, module.name, 11, COLORS.text, Enum.Font.GothamBold, 18)
    name.Position = UDim2.new(0, 0, 0, 15)
    name.Size = UDim2.new(1, 0, 0, 18)
    local description = label(card, module.description, 9, COLORS.muted, Enum.Font.Gotham, 28)
    description.Position = UDim2.new(0, 0, 0, 35)
    description.Size = UDim2.new(1, 0, 0, 28)
    description.TextYAlignment = Enum.TextYAlignment.Top

    local runButton = button(card, "EXECUTAR", function()
        local ok, result = pcall(module.run)
        if ok then
            showToast(module.name .. " concluído.")
            print("[Insider][" .. module.id .. "]\n" .. tostring(result))
        else
            showToast("Falha em " .. module.name .. ": " .. tostring(result), true)
            warn("[Insider] " .. tostring(result))
        end
    end, false)
    runButton.Position = UDim2.new(0, 0, 1, -38)

    if showSelect then
        local selectButton = button(card, selectedModules[module.id] and "✓ SELECIONADO" or "＋ ONECLICK", function()
            selectedModules[module.id] = not selectedModules[module.id]
            renderTab("oneclick")
        end, true)
        selectButton.Position = UDim2.new(1, -142, 1, -38)
        runButton.Size = UDim2.new(0, 112, 0, 34)
    else
        runButton.Size = UDim2.new(0, 132, 0, 34)
    end
end

local function renderHome()
    sectionTitle("BEM-VINDO AO INSIDER", "Seu conjunto de ferramentas locais para desenvolvimento.")
    infoCard("INSIDER TOOLKIT", "Biblioteca própria, análise do ambiente e execução OneClick de módulos locais.", COLORS.goldLight)
    sectionTitle("SESSÃO ATUAL")
    infoCard("PlaceId  •  " .. tostring(game.PlaceId), "UniverseId: " .. tostring(game.GameId) .. "   |   Jogadores: " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers), COLORS.green)
    sectionTitle("MÓDULOS DISPONÍVEIS", "Escolha uma ferramenta para executar.")
    for _, module in ipairs(modules) do
        moduleCard(module, false)
    end
    paragraph("Use o Insider somente em experiências próprias ou em testes autorizados. Os módulos são locais e estão definidos neste arquivo.")
end

local function renderLibrary()
    sectionTitle("INSIDER LIBRARY", "Catálogo integrado de módulos próprios.")
    paragraph("Todos os módulos abaixo estão incluídos neste arquivo. Nenhum código externo é baixado ou executado.")
    for _, module in ipairs(modules) do
        moduleCard(module, true)
    end
end

local function renderAnalyzer()
    sectionTitle("GAME ANALYZER", "Leitura local das informações disponíveis nesta sessão.")
    infoCard("PLACE ID", tostring(game.PlaceId), COLORS.goldLight)
    infoCard("UNIVERSE ID", tostring(game.GameId), COLORS.goldLight)
    local jobId = game.JobId
    if jobId == "" then jobId = "Sessão de teste do Studio" end
    infoCard("SERVER SESSION", jobId, COLORS.goldLight)
    infoCard("PLAYERS", tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers), COLORS.green)
    infoCard("PING", getPing(), COLORS.green)
    sectionTitle("RECOMENDAÇÕES")
    infoCard("Server Diagnostics", "Útil para conferir identificadores, quantidade de jogadores e latência.", COLORS.purple)
    infoCard("Client Status", "Útil para observar dados básicos do cliente local e FPS estimado.", COLORS.purple)
    infoCard("Scene Overview", "Útil para revisar a quantidade de objetos da Workspace durante o desenvolvimento.", COLORS.purple)
    paragraph("O analisador não consulta bases de dados externas, não identifica scripts de terceiros e não consegue inspecionar código privado de outros jogadores.")
end

local function renderOneClick()
    sectionTitle("ONECLICK STUDIO", "Selecione módulos próprios e execute o conjunto com um único botão.")
    local count = 0
    for _, module in ipairs(modules) do
        if selectedModules[module.id] then count += 1 end
    end
    infoCard("MÓDULOS SELECIONADOS", tostring(count) .. " módulo(s) nesta sessão.", COLORS.goldLight)
    local runAll = button(content, "EXECUTAR SELECIONADOS", function()
        local ran = 0
        for _, module in ipairs(modules) do
            if selectedModules[module.id] then
                local ok, result = pcall(module.run)
                if ok then
                    ran += 1
                    print("[Insider OneClick][" .. module.id .. "]\n" .. tostring(result))
                else
                    warn("[Insider OneClick] " .. module.id .. ": " .. tostring(result))
                end
                task.wait(0.1)
            end
        end
        if ran > 0 then
            showToast(tostring(ran) .. " módulo(s) executado(s).")
        else
            showToast("Selecione ao menos um módulo.", true)
        end
    end, false)
    runAll.Size = UDim2.new(1, -4, 0, 38)
    local clear = button(content, "LIMPAR SELEÇÃO", function()
        table.clear(selectedModules)
        renderTab("oneclick")
    end, true)
    clear.Size = UDim2.new(1, -4, 0, 34)
    sectionTitle("ESCOLHER MÓDULOS")
    for _, module in ipairs(modules) do
        moduleCard(module, true)
    end
end

local function renderAbout()
    sectionTitle("SOBRE O PROJETO", "Insider Executor • Authorized Local Toolkit")
    infoCard("CREATOR", "LucaslcGamer12", COLORS.goldLight)
    infoCard("CREDIT", "Made by @tiktoklucas._.01", COLORS.goldLight)
    infoCard("COMPATIBILIDADE", "LocalScript com APIs padrão do Roblox. Instale em StarterPlayerScripts na sua experiência.", COLORS.green)
    infoCard("PRIVACIDADE", "Sem HTTP, sem loaders remotos, sem captura de credenciais e sem armazenamento externo.", COLORS.green)
    paragraph("O Insider não incorpora o Infinite Yield nem executa comandos ou scripts de terceiros. Para administração, configure permissões e ferramentas próprias no Roblox Studio.")
end

renderTab = function(tab)
    clearContent()
    local names = {
        home = "VISÃO GERAL",
        library = "INSIDER LIBRARY",
        analyzer = "GAME ANALYZER",
        oneclick = "ONECLICK STUDIO",
        about = "SOBRE O INSIDER",
    }
    pageTitle.Text = names[tab] or "INSIDER"
    if tab == "home" then
        renderHome()
    elseif tab == "library" then
        renderLibrary()
    elseif tab == "analyzer" then
        renderAnalyzer()
    elseif tab == "oneclick" then
        renderOneClick()
    elseif tab == "about" then
        renderAbout()
    end
    for key, navButton in pairs(navButtons) do
        local active = key == tab
        navButton.BackgroundColor3 = active and Color3.fromRGB(43, 35, 49) or Color3.fromRGB(13, 13, 19)
        navButton.TextColor3 = active and COLORS.goldLight or COLORS.muted
    end
end

local navItems = {
    {id = "home", text = "◈  VISÃO GERAL"},
    {id = "library", text = "▦  BIBLIOTECA"},
    {id = "analyzer", text = "⌕  ANALISADOR"},
    {id = "oneclick", text = "▣  ONECLICK"},
    {id = "about", text = "ⓘ  SOBRE"},
}

for index, item in ipairs(navItems) do
    local navButton = make("TextButton", navHolder, {
        LayoutOrder = index,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = item.text,
        TextColor3 = COLORS.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    addCorner(navButton, 8)
    addPadding(navButton, 9, 5, 0, 0)
    navButton.MouseButton1Click:Connect(function()
        renderTab(item.id)
    end)
    navButtons[item.id] = navButton
end

local function hideWindow()
    main.Visible = false
    reopen.Visible = true
end

minimize.MouseButton1Click:Connect(hideWindow)
close.MouseButton1Click:Connect(hideWindow)

reopen.MouseButton1Click:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

-- Arrastar a janela pelo topo.
local dragging = false
local dragStart
local startPosition
topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

renderTab("home")
print("[Insider] Authorized Local Toolkit carregado.")
showToast("Insider iniciado. Bem-vindo, " .. LocalPlayer.DisplayName .. ".")
