-- [[ ASTRA PREMIUM V2 | ELITE MOBILE FRAMEWORK ]] --
-- Оптимизировано под 120 FPS и Snapdragon 732G

local Astra = {
    Themes = {
        ["Aqua"] = Color3.fromRGB(0, 255, 255),
        ["Crimson"] = Color3.fromRGB(255, 70, 70),
        ["Tokyo"] = Color3.fromRGB(190, 100, 255),
    },
    Accent = Color3.fromRGB(0, 255, 255),
    Notifications = {}
}

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

-- [ Вспомогательные функции анимации ] --
local function Tween(obj, time, goal)
    local info = TweenInfo.new(time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local tween = TweenService:Create(obj, info, goal)
    tween:Play()
    return tween
end

-- [ Система Уведомлений ] --
function Astra:Notify(title, text, duration)
    local NotifGui = CoreGui:FindFirstChild("AstraNotifications") or Instance.new("ScreenGui", CoreGui)
    NotifGui.Name = "AstraNotifications"
    
    local Frame = Instance.new("Frame", NotifGui)
    Frame.Size = UDim2.new(0, 250, 0, 60)
    Frame.Position = UDim2.new(1, 10, 0.9, -(#NotifGui:GetChildren() * 70))
    Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Frame.BackgroundTransparency = 0.2
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)
    local Stroke = Instance.new("UIStroke", Frame)
    Stroke.Color = self.Accent
    Stroke.Transparency = 0.5

    local T = Instance.new("TextLabel", Frame)
    T.Text = "  " .. title
    T.Size = UDim2.new(1, 0, 0, 25)
    T.TextColor3 = self.Accent
    T.Font = Enum.Font.GothamBold
    T.TextXAlignment = Enum.TextXAlignment.Left
    T.BackgroundTransparency = 1

    local D = Instance.new("TextLabel", Frame)
    D.Text = "  " .. text
    D.Position = UDim2.new(0, 0, 0, 25)
    D.Size = UDim2.new(1, 0, 0, 30)
    D.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    D.Font = Enum.Font.Gotham
    D.TextXAlignment = Enum.TextXAlignment.Left
    D.BackgroundTransparency = 1

    Tween(Frame, 0.5, {Position = UDim2.new(1, -260, 0.9, -(#NotifGui:GetChildren() * 70))})
    delay(duration or 3, function()
        Tween(Frame, 0.5, {Position = UDim2.new(1, 10, 0.9, Frame.Position.Y.Offset)}):Completed:Connect(function() Frame:Destroy() end)
    end)
end

-- [ Главное окно ] --
function Astra:CreateWindow(hubName)
    local Screen = Instance.new("ScreenGui", CoreGui)
    Screen.Name = "AstraV2_" .. math.random(1000)
    
    -- Плавающая кнопка (FAB) с эффектом размытия
    local FAB = Instance.new("TextButton", Screen)
    FAB.Size = UDim2.fromOffset(55, 55)
    FAB.Position = UDim2.new(0.05, 0, 0.15, 0)
    FAB.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    FAB.Text = ""
    Instance.new("UICorner", FAB).CornerRadius = UDim.new(1, 0)
    
    local FABIcon = Instance.new("ImageLabel", FAB)
    FABIcon.Size = UDim2.fromOffset(30, 30)
    FABIcon.Position = UDim2.fromOffset(12, 12)
    FABIcon.Image = "rbxassetid://6031280882" -- Красивая иконка
    FABIcon.ImageColor3 = self.Accent
    FABIcon.BackgroundTransparency = 1

    local FABStroke = Instance.new("UIStroke", FAB)
    FABStroke.Color = self.Accent
    FABStroke.Thickness = 2

    -- Основной контейнер (CanvasGroup для Glass эффекта)
    local Main = Instance.new("CanvasGroup", Screen)
    Main.Size = UDim2.fromOffset(500, 320)
    Main.Position = UDim2.new(0.5, -250, 0.5, -160)
    Main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    Main.BackgroundTransparency = 0.1
    Main.Visible = false
    Main.GroupTransparency = 1
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)
    
    local MainStroke = Instance.new("UIStroke", Main)
    MainStroke.Color = Color3.fromRGB(40, 40, 40)
    MainStroke.Thickness = 1.2

    -- Сайдбар
    local Sidebar = Instance.new("Frame", Main)
    Sidebar.Size = UDim2.new(0, 150, 1, 0)
    Sidebar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    Sidebar.BorderSizePixel = 0
    
    local HubTitle = Instance.new("TextLabel", Sidebar)
    HubTitle.Size = UDim2.new(1, 0, 0, 50)
    HubTitle.Text = hubName
    HubTitle.TextColor3 = Color3.new(1,1,1)
    HubTitle.Font = Enum.Font.GothamBold
    HubTitle.TextSize = 18
    HubTitle.BackgroundTransparency = 1

    local TabHolder = Instance.new("ScrollingFrame", Sidebar)
    TabHolder.Size = UDim2.new(1, 0, 1, -60)
    TabHolder.Position = UDim2.new(0, 0, 0, 55)
    TabHolder.BackgroundTransparency = 1
    TabHolder.ScrollBarThickness = 0
    local TabList = Instance.new("UIListLayout", TabHolder)
    TabList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    TabList.Padding = UDim.new(0, 6)

    -- Контент
    local ContentHolder = Instance.new("Frame", Main)
    ContentHolder.Size = UDim2.new(1, -160, 1, -10)
    ContentHolder.Position = UDim2.new(0, 155, 0, 5)
    ContentHolder.BackgroundTransparency = 1

    -- Логика кнопки (Touch-friendly)
    FAB.MouseButton1Click:Connect(function()
        if not Main.Visible then
            Main.Visible = true
            Tween(Main, 0.4, {GroupTransparency = 0, Size = UDim2.fromOffset(500, 320)})
        else
            Tween(Main, 0.3, {GroupTransparency = 1}):Completed:Connect(function() Main.Visible = false end)
        end
    end)

    local TabAPI = {}

    function TabAPI:CreateTab(name, iconId)
        local TabBtn = Instance.new("TextButton", TabHolder)
        TabBtn.Size = UDim2.new(0.9, 0, 0, 40)
        TabBtn.BackgroundColor3 = Astra.Accent
        TabBtn.BackgroundTransparency = 1
        TabBtn.Text = "   " .. name
        TabBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
        TabBtn.Font = Enum.Font.GothamSemibold
        TabBtn.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 10)
        
        local Page = Instance.new("ScrollingFrame", ContentHolder)
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.BackgroundTransparency = 1
        Page.Visible = false
        Page.ScrollBarThickness = 2
        local PageLayout = Instance.new("UIListLayout", Page)
        PageLayout.Padding = UDim.new(0, 8)

        TabBtn.MouseButton1Click:Connect(function()
            for _, v in pairs(ContentHolder:GetChildren()) do v.Visible = false end
            for _, v in pairs(TabHolder:GetChildren()) do 
                if v:IsA("TextButton") then Tween(v, 0.2, {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150)}) end
            end
            Page.Visible = true
            Tween(TabBtn, 0.2, {BackgroundTransparency = 0.9, TextColor3 = Astra.Accent})
        end)

        local Elements = {}

        -- [[ Красивый Toggle ]] --
        function Elements:AddToggle(title, callback)
            local TFrame = Instance.new("TextButton", Page)
            TFrame.Size = UDim2.new(1, -10, 0, 45)
            TFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            TFrame.Text = "  " .. title
            TFrame.TextColor3 = Color3.fromRGB(200, 200, 200)
            TFrame.Font = Enum.Font.Gotham
            TFrame.TextXAlignment = Enum.TextXAlignment.Left
            Instance.new("UICorner", TFrame)
            
            local Switch = Instance.new("Frame", TFrame)
            Switch.Size = UDim2.new(0, 36, 0, 20)
            Switch.Position = UDim2.new(1, -45, 0.5, -10)
            Switch.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            Instance.new("UICorner", Switch).CornerRadius = UDim.new(1, 0)
            
            local Circle = Instance.new("Frame", Switch)
            Circle.Size = UDim2.new(0, 14, 0, 14)
            Circle.Position = UDim2.new(0, 3, 0.5, -7)
            Circle.BackgroundColor3 = Color3.new(1,1,1)
            Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

            local enabled = false
            TFrame.MouseButton1Click:Connect(function()
                enabled = not enabled
                Tween(Circle, 0.2, {Position = enabled and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)})
                Tween(Switch, 0.2, {BackgroundColor3 = enabled and Astra.Accent or Color3.fromRGB(40, 40, 40)})
                callback(enabled)
            end)
        end

        -- [[ Плавный Slider ]] --
        function Elements:AddSlider(title, min, max, default, callback)
            local SFrame = Instance.new("Frame", Page)
            SFrame.Size = UDim2.new(1, -10, 0, 65)
            SFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            Instance.new("UICorner", SFrame)

            local Label = Instance.new("TextLabel", SFrame)
            Label.Size = UDim2.new(1, -10, 0, 30)
            Label.Position = UDim2.new(0, 10, 0, 5)
            Label.Text = title .. ": " .. default
            Label.TextColor3 = Color3.new(1,1,1)
            Label.Font = Enum.Font.Gotham
            Label.BackgroundTransparency = 1
            Label.TextXAlignment = Enum.TextXAlignment.Left

            local SliderBar = Instance.new("Frame", SFrame)
            SliderBar.Size = UDim2.new(0.9, 0, 0, 5)
            SliderBar.Position = UDim2.new(0.05, 0, 0.7, 0)
            SliderBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            Instance.new("UICorner", SliderBar)

            local Fill = Instance.new("Frame", SliderBar)
            Fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
            Fill.BackgroundColor3 = Astra.Accent
            Instance.new("UICorner", Fill)

            local function Update(input)
                local move = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
                Fill.Size = UDim2.new(move, 0, 1, 0)
                local val = math.floor(min + (max-min) * move)
                Label.Text = title .. ": " .. val
                callback(val)
            end

            SliderBar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then Update(i) end end)
        end

        return Elements
    end

    -- [ СТАНДАРТНАЯ ВКЛАДКА НАСТРОЕК ] --
    local Settings = TabAPI:CreateTab("Settings", "")
    
    Settings:AddToggle("Rainbow UI", function(v)
        _G.AstraRainbow = v
        task.spawn(function()
            while _G.AstraRainbow do
                local hue = tick() % 5 / 5
                Astra.Accent = Color3.fromHSV(hue, 0.8, 1)
                FABStroke.Color = Astra.Accent
                FABIcon.ImageColor3 = Astra.Accent
                task.wait()
            end
        end)
    end)

    Settings:AddToggle("FPS Overlay", function(v)
        local label = Screen:FindFirstChild("FPSOverlay") or Instance.new("TextLabel", Screen)
        label.Name = "FPSOverlay"
        label.Visible = v
        label.Size = UDim2.new(0, 100, 0, 30)
        label.Position = UDim2.new(0.5, -50, 0, 5)
        label.BackgroundColor3 = Color3.new(0,0,0)
        label.BackgroundTransparency = 0.5
        label.TextColor3 = Astra.Accent
        label.Font = Enum.Font.GothamBold
        Instance.new("UICorner", label)
        
        task.spawn(function()
            while label.Visible do
                local dt = task.wait(1)
                label.Text = "FPS: " .. math.floor(1/dt)
            end
        end)
    end)

    Settings:AddToggle("Destroy Interface", function(v)
        if v then Screen:Destroy() end
    end)

    return TabAPI
end

return Astra
