-- [[ ASTRA UI LIBRARY | MOBILE PREVIEW ]] --
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Astra = {
    Tabs = {},
    ActiveTab = nil,
    Accent = Color3.fromRGB(0, 170, 255)
}

-- Вспомогательная функция для анимаций
local function Ripple(obj)
    spawn(function()
        local ripple = Instance.new("Frame", obj)
        ripple.BackgroundColor3 = Color3.new(1, 1, 1)
        ripple.BackgroundTransparency = 0.6
        ripple.Size = UDim2.new(0, 0, 0, 0)
        ripple.Position = UDim2.new(0.5, 0, 0.5, 0)
        Instance.new("UICorner", ripple).CornerRadius = UDim.new(1, 0)
        
        TweenService:Create(ripple, TweenInfo.new(0.4, Enum.EasingStyle.Quart), {
            Size = UDim2.new(1, 20, 1, 20),
            Position = UDim2.new(-0.1, 0, -0.1, 0),
            BackgroundTransparency = 1
        }):Play()
        wait(0.5)
        ripple:Destroy()
    end)
end

function Astra:CreateWindow(title)
    local Screen = Instance.new("ScreenGui", CoreGui)
    Screen.Name = "AstraUI_" .. math.random(100, 999)
    Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    -- Плавающая кнопка (FAB)
    local FAB = Instance.new("TextButton", Screen)
    FAB.Size = UDim2.fromOffset(50, 50)
    FAB.Position = UDim2.new(0, 20, 0.5, 0)
    FAB.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    FAB.Text = "A"
    FAB.TextColor3 = self.Accent
    FAB.Font = Enum.Font.GothamBold
    FAB.TextSize = 24
    Instance.new("UICorner", FAB).CornerRadius = UDim.new(1, 0)
    local FABStroke = Instance.new("UIStroke", FAB)
    FABStroke.Color = self.Accent
    FABStroke.Thickness = 2
    FABStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    -- Перетаскивание кнопки
    local dragging, dragStart, startPos
    FAB.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; dragStart = i.Position; startPos = FAB.Position end end)
    UserInputService.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = i.Position - dragStart
        FAB.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)

    -- Главное Окно
    local Main = Instance.new("Frame", Screen)
    Main.Size = UDim2.fromOffset(400, 280)
    Main.Position = UDim2.new(0.5, -200, 0.5, -140)
    Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    Main.BackgroundTransparency = 0.1
    Main.Visible = false
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)
    
    local MainStroke = Instance.new("UIStroke", Main)
    MainStroke.Color = Color3.fromRGB(40, 40, 40)
    MainStroke.Thickness = 1

    -- Заголовок
    local Header = Instance.new("Frame", Main)
    Header.Size = UDim2.new(1, 0, 0, 45)
    Header.BackgroundTransparency = 1
    
    local Title = Instance.new("TextLabel", Header)
    Title.Text = "  " .. title
    Title.Size = UDim2.new(1, 0, 1, 0)
    Title.TextColor3 = Color3.new(1, 1, 1)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 18
    Title.TextXAlignment = Enum.TextXAlignment.Left

    -- Сайдбар (Вкладки)
    local Sidebar = Instance.new("ScrollingFrame", Main)
    Sidebar.Size = UDim2.new(0, 120, 1, -55)
    Sidebar.Position = UDim2.new(0, 10, 0, 45)
    Sidebar.BackgroundTransparency = 1
    Sidebar.CanvasSize = UDim2.new(0,0,2,0)
    Sidebar.ScrollBarThickness = 0
    local SidebarLayout = Instance.new("UIListLayout", Sidebar)
    SidebarLayout.Padding = UDim.new(0, 5)

    -- Контейнер для контента
    local Container = Instance.new("Frame", Main)
    Container.Size = UDim2.new(1, -145, 1, -55)
    Container.Position = UDim2.new(0, 135, 0, 45)
    Container.BackgroundTransparency = 1

    FAB.MouseButton1Click:Connect(function()
        Main.Visible = not Main.Visible
        Ripple(FAB)
    end)

    local Tabs = {}

    function Tabs:CreateTab(name)
        local TabBtn = Instance.new("TextButton", Sidebar)
        TabBtn.Size = UDim2.new(1, 0, 0, 35)
        TabBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        TabBtn.BackgroundTransparency = 1
        TabBtn.Text = name
        TabBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
        TabBtn.Font = Enum.Font.GothamSemibold
        TabBtn.TextSize = 14
        Instance.new("UICorner", TabBtn)

        local Page = Instance.new("ScrollingFrame", Container)
        Page.Size = UDim2.new(1, 0, 1, 0)
        Page.BackgroundTransparency = 1
        Page.Visible = false
        Page.CanvasSize = UDim2.new(0,0,5,0)
        Page.ScrollBarThickness = 2
        local PageLayout = Instance.new("UIListLayout", Page)
        PageLayout.Padding = UDim.new(0, 8)

        TabBtn.MouseButton1Click:Connect(function()
            for _, v in pairs(Container:GetChildren()) do v.Visible = false end
            for _, v in pairs(Sidebar:GetChildren()) do 
                if v:IsA("TextButton") then TweenService:Create(v, TweenInfo.new(0.3), {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150)}):Play() end 
            end
            Page.Visible = true
            TweenService:Create(TabBtn, TweenInfo.new(0.3), {BackgroundTransparency = 0.8, TextColor3 = Astra.Accent}):Play()
        end)

        local Elements = {}

        -- Кнопка
        function Elements:CreateButton(text, callback)
            local B = Instance.new("TextButton", Page)
            B.Size = UDim2.new(1, -10, 0, 40)
            B.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            B.Text = text
            B.TextColor3 = Color3.new(1, 1, 1)
            B.Font = Enum.Font.Gotham
            B.AutoButtonColor = false
            Instance.new("UICorner", B)
            
            B.MouseButton1Click:Connect(function()
                Ripple(B)
                callback()
            end)
        end

        -- Переключатель (Toggle)
        function Elements:CreateToggle(text, callback)
            local T = Instance.new("TextButton", Page)
            T.Size = UDim2.new(1, -10, 0, 40)
            T.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
            T.Text = "  " .. text
            T.TextColor3 = Color3.fromRGB(200, 200, 200)
            T.Font = Enum.Font.Gotham
            T.TextXAlignment = Enum.TextXAlignment.Left
            Instance.new("UICorner", T)
            
            local Indicator = Instance.new("Frame", T)
            Indicator.Size = UDim2.new(0, 30, 0, 16)
            Indicator.Position = UDim2.new(1, -40, 0.5, -8)
            Indicator.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            Instance.new("UICorner", Indicator).CornerRadius = UDim.new(1, 0)
            
            local Dot = Instance.new("Frame", Indicator)
            Dot.Size = UDim2.new(0, 12, 0, 12)
            Dot.Position = UDim2.new(0, 2, 0.5, -6)
            Dot.BackgroundColor3 = Color3.new(1, 1, 1)
            Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

            local state = false
            T.MouseButton1Click:Connect(function()
                state = not state
                local targetPos = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
                local targetColor = state and Astra.Accent or Color3.fromRGB(60, 60, 60)
                TweenService:Create(Dot, TweenInfo.new(0.2), {Position = targetPos}):Play()
                TweenService:Create(Indicator, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
                callback(state)
            end)
        end

        -- Слайдер
        function Elements:CreateSlider(text, min, max, default, callback)
            local SFrame = Instance.new("Frame", Page)
            SFrame.Size = UDim2.new(1, -10, 0, 50)
            SFrame.BackgroundTransparency = 1
            
            local Label = Instance.new("TextLabel", SFrame)
            Label.Text = text .. ": " .. default
            Label.Size = UDim2.new(1, 0, 0, 20)
            Label.TextColor3 = Color3.new(1,1,1)
            Label.Font = Enum.Font.Gotham
            Label.BackgroundTransparency = 1
            
            local Bar = Instance.new("Frame", SFrame)
            Bar.Size = UDim2.new(1, 0, 0, 6)
            Bar.Position = UDim2.new(0, 0, 0.7, 0)
            Bar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            Instance.new("UICorner", Bar)
            
            local Fill = Instance.new("Frame", Bar)
            Fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0)
            Fill.BackgroundColor3 = Astra.Accent
            Instance.new("UICorner", Fill)

            local function Update(input)
                local pos = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
                Fill.Size = UDim2.new(pos, 0, 1, 0)
                local val = math.floor(min + (max - min) * pos)
                Label.Text = text .. ": " .. val
                callback(val)
            end

            Bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then Update(i) end end)
        end

        return Elements
    end
    
    return Tabs
end

-- Пример инициализации:
local UI = Astra:CreateWindow("ASTRA UI")
local Main = UI:CreateTab("Main")

Main:CreateToggle("Enable Cheat", function(s) print("Status:", s) end)
Main:CreateSlider("Walkspeed", 16, 100, 16, function(v) print("Speed:", v) end)
Main:CreateButton("Destroy UI", function() CoreGui:FindFirstChildOfClass("ScreenGui"):Destroy() end)
