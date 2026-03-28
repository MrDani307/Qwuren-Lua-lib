-- [[ ASTRA UI: ELITE EDITION (MOBILE OPTIMIZED) ]] --
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Astra = {
    Accent = Color3.fromRGB(0, 255, 255),
    Secondary = Color3.fromRGB(15, 15, 15),
    Font = Enum.Font.GothamMedium,
    FPSLimit = 120 -- Оптимизация под твой экран
}

local function CreateTween(obj, info, goal)
    local tween = TweenService:Create(obj, TweenInfo.new(unpack(info)), goal)
    tween:Play()
    return tween
end

function Astra:CreateWindow(name)
    local Screen = Instance.new("ScreenGui", CoreGui)
    Screen.Name = "AstraElite_" .. math.random(100, 999)
    
    -- Плавающая кнопка вызова
    local FAB = Instance.new("TextButton", Screen)
    FAB.Size = UDim2.fromOffset(50, 50)
    FAB.Position = UDim2.new(0, 20, 0.4, 0)
    FAB.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    FAB.Text = "A"
    FAB.TextColor3 = self.Accent
    FAB.TextSize = 22
    FAB.Font = Enum.Font.GothamBold
    Instance.new("UICorner", FAB).CornerRadius = UDim.new(1, 0)
    local FABStroke = Instance.new("UIStroke", FAB)
    FABStroke.Color = self.Accent
    FABStroke.Thickness = 2

    -- Умное перетаскивание
    local dragData = {dragging = false, startPos = nil, inputStart = nil}
    FAB.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragData.dragging = true
            dragData.inputStart = i.Position
            dragData.startPos = FAB.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragData.dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = i.Position - dragData.inputStart
            FAB.Position = UDim2.new(dragData.startPos.X.Scale, dragData.startPos.X.Offset + delta.X, dragData.startPos.Y.Scale, dragData.startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragData.dragging = false
            -- Прилипание к ближайшему краю
            local xPos = (FAB.AbsolutePosition.X > mouse.ViewSizeX / 2) and 0.9 or 0.05
            CreateTween(FAB, {0.3, Enum.EasingStyle.Quart}, {Position = UDim2.new(xPos, 0, FAB.Position.Y.Scale, FAB.Position.Y.Offset)})
        end
    end)

    -- Главный холст (CanvasGroup для мягкого появления)
    local MainCanvas = Instance.new("CanvasGroup", Screen)
    MainCanvas.Size = UDim2.fromOffset(450, 300)
    MainCanvas.Position = UDim2.new(0.5, -225, 0.5, -150)
    MainCanvas.BackgroundColor3 = self.Secondary
    MainCanvas.GroupTransparency = 1
    MainCanvas.Visible = false
    Instance.new("UICorner", MainCanvas).CornerRadius = UDim.new(0, 16)
    local MainStroke = Instance.new("UIStroke", MainCanvas)
    MainStroke.Color = Color3.fromRGB(45, 45, 45)
    MainStroke.Thickness = 1.5

    -- Сайдбар
    local Sidebar = Instance.new("Frame", MainCanvas)
    Sidebar.Size = UDim2.new(0, 140, 1, 0)
    Sidebar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 16)

    local TabContainer = Instance.new("ScrollingFrame", Sidebar)
    TabContainer.Size = UDim2.new(1, 0, 1, -50)
    TabContainer.Position = UDim2.new(0, 0, 0, 45)
    TabContainer.BackgroundTransparency = 1
    TabContainer.ScrollBarThickness = 0
    local TabList = Instance.new("UIListLayout", TabContainer)
    TabList.Padding = UDim.new(0, 5)
    TabList.HorizontalAlignment = Enum.HorizontalAlignment.Center

    -- Контейнер страниц
    local PageContainer = Instance.new("Frame", MainCanvas)
    PageContainer.Size = UDim2.new(1, -155, 1, -20)
    PageContainer.Position = UDim2.new(0, 150, 0, 10)
    PageContainer.BackgroundTransparency = 1

    -- Логика Открытия
    FAB.MouseButton1Click:Connect(function()
        if not MainCanvas.Visible then
            MainCanvas.Visible = true
            CreateTween(MainCanvas, {0.4, Enum.EasingStyle.Quart}, {GroupTransparency = 0})
        else
            local tw = CreateTween(MainCanvas, {0.3, Enum.EasingStyle.Quart}, {GroupTransparency = 1})
            tw.Completed:Connect(function() MainCanvas.Visible = false end)
        end
    end)

    local Tabs = {}

    function Tabs:CreateTab(name, icon)
        local TabBtn = Instance.new("TextButton", TabContainer)
        TabBtn.Size = UDim2.new(0.9, 0, 0, 38)
        TabBtn.BackgroundColor3 = Astra.Accent
        TabBtn.BackgroundTransparency = 1
        TabBtn.Text = name
        TabBtn.Font = Astra.Font
        TabBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
        TabBtn.TextSize = 14
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 8)

        local Page = Instance.new("ScrollingFrame", PageContainer)
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.BackgroundTransparency = 1
        Page.Visible = false
        Page.ScrollBarThickness = 2
        Page.CanvasSize = UDim2.new(0,0,0,0)
        local PageLayout = Instance.new("UIListLayout", Page)
        PageLayout.Padding = UDim.new(0, 10)
        PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Page.CanvasSize = UDim2.new(0,0,0,PageLayout.AbsoluteContentSize.Y + 20)
        end)

        TabBtn.MouseButton1Click:Connect(function()
            for _, p in pairs(PageContainer:GetChildren()) do p.Visible = false end
            for _, t in pairs(TabContainer:GetChildren()) do 
                if t:IsA("TextButton") then CreateTween(t, {0.2}, {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(180, 180, 180)}) end
            end
            Page.Visible = true
            CreateTween(TabBtn, {0.2}, {BackgroundTransparency = 0.9, TextColor3 = Astra.Accent})
        end)

        local Elements = {}

        function Elements:CreateToggle(text, callback)
            local TFrame = Instance.new("TextButton", Page)
            TFrame.Size = UDim2.new(1, -5, 0, 45)
            TFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            TFrame.Text = "  " .. text
            TFrame.Font = Astra.Font
            TFrame.TextColor3 = Color3.fromRGB(220, 220, 220)
            TFrame.TextSize = 14
            TFrame.TextXAlignment = Enum.TextXAlignment.Left
            Instance.new("UICorner", TFrame)
            
            local Indicator = Instance.new("Frame", TFrame)
            Indicator.Size = UDim2.new(0, 34, 0, 18)
            Indicator.Position = UDim2.new(1, -45, 0.5, -9)
            Indicator.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)
            
            local Dot = Instance.new("Frame", Indicator)
            Dot.Size = UDim2.new(0, 14, 0, 14)
            Dot.Position = UDim2.new(0, 2, 0.5, -7)
            Dot.BackgroundColor3 = Color3.new(1, 1, 1)
            Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

            local state = false
            TFrame.MouseButton1Click:Connect(function()
                state = not state
                CreateTween(Dot, {0.2}, {Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)})
                CreateTween(Indicator, {0.2}, {BackgroundColor3 = state and Astra.Accent or Color3.fromRGB(45, 45, 45)})
                callback(state)
            end)
        end

        function Elements:CreateSlider(text, min, max, default, callback)
            local SFrame = Instance.new("Frame", Page)
            SFrame.Size = UDim2.new(1, -5, 0, 60)
            SFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            Instance.new("UICorner", SFrame)

            local Title = Instance.new("TextLabel", SFrame)
            Title.Size = UDim2.new(1, -10, 0, 30)
            Title.Position = UDim2.new(0, 10, 0, 0)
            Title.BackgroundTransparency = 1
            Title.Text = text .. ": " .. default
            Title.TextColor3 = Color3.new(1,1,1)
            Title.Font = Astra.Font
            Title.TextXAlignment = Enum.TextXAlignment.Left

            local Bar = Instance.new("Frame", SFrame)
            Bar.Size = UDim2.new(0.9, 0, 0, 4)
            Bar.Position = UDim2.new(0.05, 0, 0.75, 0)
            Bar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            Instance.new("UICorner", Bar)

            local Fill = Instance.new("Frame", Bar)
            Fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
            Fill.BackgroundColor3 = Astra.Accent
            Instance.new("UICorner", Fill)

            local function Update(input)
                local ratio = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
                Fill.Size = UDim2.new(ratio, 0, 1, 0)
                local val = math.floor(min + (max-min) * ratio)
                Title.Text = text .. ": " .. val
                callback(val)
            end

            Bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then Update(i) end end)
        end

        return Elements
    end

    -- АВТОМАТИЧЕСКАЯ ВКЛАДКА НАСТРОЕК
    local SettingsPage = Tabs:CreateTab("Settings")
    
    SettingsPage:CreateToggle("FPS Monitor", function(s)
        if s then
            local fpsLabel = Instance.new("TextLabel", Screen)
            fpsLabel.Position = UDim2.new(0.5, -50, 0, 10)
            fpsLabel.Size = UDim2.new(0, 100, 0, 25)
            fpsLabel.BackgroundColor3 = Color3.new(0,0,0)
            fpsLabel.BackgroundTransparency = 0.5
            fpsLabel.TextColor3 = Astra.Accent
            fpsLabel.Font = Astra.Font
            Instance.new("UICorner", fpsLabel)
            
            spawn(function()
                while fpsLabel.Parent do
                    local dt = wait(1)
                    fpsLabel.Text = "FPS: " .. math.floor(1/dt)
                end
            end)
        end
    end)

    SettingsPage:CreateToggle("Rainbow Accent", function(s)
        _G.Rainbow = s
        spawn(function()
            while _G.Rainbow do
                local hue = tick() % 5 / 5
                Astra.Accent = Color3.fromHSV(hue, 0.8, 1)
                FABStroke.Color = Astra.Accent
                FAB.TextColor3 = Astra.Accent
                wait()
            end
        end)
    end)

    SettingsPage:CreateToggle("Destroy UI", function(s)
        if s then Screen:Destroy() end
    end)

    return Tabs
end

return Astra
