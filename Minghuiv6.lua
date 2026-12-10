--[[
    ============================================
    BLOX FRUITS MENU GUI - Luau Script (BẢN FULL TÍNH NĂNG)
    - Giao diện gốc: 614 dòng (giữ nguyên thiết kế)
    - Đã tích hợp: ESP, Aimbot, Boss, Anti Admin, Raid, Dual Flip...
    ============================================
]]

-- ===== Services =====
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== Xóa GUI cũ nếu tồn tại =====
local oldGui = playerGui:FindFirstChild("BloxFruitsMenu")
if oldGui then oldGui:Destroy() end

-- ===== Tạo ScreenGui chính =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BloxFruitsMenu"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

-- ===== Bảng màu tối (Dark Theme) =====
local COLORS = {
    Background    = Color3.fromRGB(25, 25, 30),   
    Secondary     = Color3.fromRGB(35, 35, 42),   
    Tertiary      = Color3.fromRGB(45, 45, 55),   
    Accent        = Color3.fromRGB(0, 170, 255),  
    AccentHover   = Color3.fromRGB(0, 200, 255),
    Text          = Color3.fromRGB(240, 240, 240),
    TextDim       = Color3.fromRGB(160, 160, 170),
    Border        = Color3.fromRGB(60, 60, 75),
    Success       = Color3.fromRGB(0, 200, 100),
    Danger        = Color3.fromRGB(220, 60, 60),
}

-- ===== Hàm tiện ích tạo instance =====
local function create(className, props)
    local obj = Instance.new(className)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

-- ===== Hàm tạo Corner =====
local function corner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 6),
        Parent = parent,
    })
end

-- ===== Hàm tạo Stroke =====
local function stroke(parent, color, thickness)
    return create("UIStroke", {
        Color = color or COLORS.Border,
        Thickness = thickness or 1,
        Parent = parent,
    })
end

-- ============================================================
-- KHUNG MENU CHÍNH
-- ============================================================
local mainFrame = create("Frame", {
    Name = "MainFrame",
    Size = UDim2.new(0, 340, 0, 420), -- Tăng nhẹ kích thước để chứa nhiều nút
    Position = UDim2.new(0, 20, 0.5, -210),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    Parent = screenGui,
})
corner(mainFrame, 10)
stroke(mainFrame, COLORS.Border, 1)

-- ===== Thanh tiêu đề (kéo thả) =====
local titleBar = create("Frame", {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = COLORS.Secondary,
    BorderSizePixel = 0,
    Parent = mainFrame,
})
corner(titleBar, 10)
create("Frame", {
    Size = UDim2.new(1, 0, 0, 10),
    Position = UDim2.new(0, 0, 1, -10),
    BackgroundColor3 = COLORS.Secondary,
    BorderSizePixel = 0,
    Parent = titleBar,
})

local titleLabel = create("TextLabel", {
    Size = UDim2.new(1, -80, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "🍊 BLOX FRUITS HUB",
    TextColor3 = COLORS.Text,
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = titleBar,
})

-- ===== Nút thu gọn / mở rộng =====
local minimizeBtn = create("TextButton", {
    Name = "MinimizeBtn",
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -32, 0, 5),
    BackgroundColor3 = COLORS.Tertiary,
    Text = "−",
    TextColor3 = COLORS.Text,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Parent = titleBar,
})
corner(minimizeBtn, 6)

-- ===== Nút đóng =====
local closeBtn = create("TextButton", {
    Name = "CloseBtn",
    Size = UDim2.new(0, 26, 0, 26),
    Position = UDim2.new(1, -62, 0, 5),
    BackgroundColor3 = COLORS.Danger,
    Text = "×",
    TextColor3 = COLORS.Text,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Parent = titleBar,
})
corner(closeBtn, 6)

-- ============================================================
-- KHU VỰC TAB (bên trái)
-- ============================================================
local tabBar = create("Frame", {
    Name = "TabBar",
    Size = UDim2.new(0, 100, 1, -44),
    Position = UDim2.new(0, 8, 0, 40),
    BackgroundColor3 = COLORS.Secondary,
    BorderSizePixel = 0,
    Parent = mainFrame,
})
corner(tabBar, 8)
create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 4),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Parent = tabBar,
})
create("UIPadding", {
    PaddingTop = UDim.new(0, 6),
    Parent = tabBar,
})

-- Danh sách tab (Đã cập nhật thêm tab mới)
local TABS = {
    { Name = "Farm",        Icon = "🌾" },
    { Name = "Teleport",    Icon = "📍" },
    { Name = "PVP / ESP",   Icon = "🎯" },
    { Name = "Boss / Raid", Icon = "👑" },
    { Name = "Sea Event",   Icon = "🌊" },
    { Name = "Khác",        Icon = "⚙️" },
}

local tabButtons = {}
local tabContents = {}

-- Container chứa nội dung tab (bên phải)
local contentContainer = create("Frame", {
    Name = "ContentContainer",
    Size = UDim2.new(1, -116, 1, -44),
    Position = UDim2.new(0, 108, 0, 40),
    BackgroundColor3 = COLORS.Secondary,
    BorderSizePixel = 0,
    Parent = mainFrame,
})
corner(contentContainer, 8)
create("UIPadding", {
    PaddingTop = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 8),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
    Parent = contentContainer,
})

-- ============================================================
-- HÀM TẠO NÚT TOGGLE
-- ============================================================
local function createToggle(parent, name, callback)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = COLORS.Tertiary,
        BorderSizePixel = 0,
        Parent = parent,
    })
    corner(row, 6)
    
    create("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = COLORS.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    
    local toggleBtn = create("TextButton", {
        Size = UDim2.new(0, 36, 0, 20),
        Position = UDim2.new(1, -42, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(60, 60, 70),
        Text = "",
        AutoButtonColor = false,
        Parent = row,
    })
    corner(toggleBtn, 10)
    
    local knob = create("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = COLORS.Text,
        Parent = toggleBtn,
    })
    corner(knob, 8)
    
    local state = false
    toggleBtn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(toggleBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = state and COLORS.Success or Color3.fromRGB(60, 60, 70),
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
        }):Play()
        if callback then callback(state) end
    end)
end

-- ============================================================
-- HÀM TẠO NÚT BUTTON
-- ============================================================
local function createButton(parent, text, color, callback)
    local btn = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = color or COLORS.Tertiary,
        Text = text,
        TextColor3 = COLORS.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        Parent = parent,
    })
    corner(btn, 6)
    
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {
            BackgroundColor3 = color == COLORS.Accent and COLORS.AccentHover or Color3.fromRGB(60, 60, 70),
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {
            BackgroundColor3 = color or COLORS.Tertiary,
        }):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
end

-- ============================================================
-- TẠO CÁC TAB
-- ============================================================
for i, tab in ipairs(TABS) do
    local btn = create("TextButton", {
        Name = tab.Name .. "Tab",
        Size = UDim2.new(1, -8, 0, 34),
        BackgroundColor3 = COLORS.Tertiary,
        Text = tab.Icon .. " " .. tab.Name,
        TextColor3 = COLORS.TextDim,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        LayoutOrder = i,
        Parent = tabBar,
    })
    corner(btn, 6)
    tabButtons[tab.Name] = btn
    
    local content = create("ScrollingFrame", {
        Name = tab.Name .. "Content",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = COLORS.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        Parent = contentContainer,
    })
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = content,
    })
    tabContents[tab.Name] = content
end

-- ============================================================
-- CHUYỂN TAB
-- ============================================================
local activeTab = nil
local function switchTab(name)
    if activeTab == name then return end
    for tabName, content in pairs(tabContents) do
        content.Visible = false
        TweenService:Create(tabButtons[tabName], TweenInfo.new(0.1), {
            BackgroundColor3 = COLORS.Tertiary, TextColor3 = COLORS.TextDim,
        }):Play()
    end
    tabContents[name].Visible = true
    TweenService:Create(tabButtons[name], TweenInfo.new(0.1), {
        BackgroundColor3 = COLORS.Accent, TextColor3 = COLORS.Text,
    }):Play()
    activeTab = name
end

for name, btn in pairs(tabButtons) do
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
end
switchTab("Farm")

-- ============================================================
-- BIẾN LƯU TRẠNG THÁI TÍNH NĂNG
-- ============================================================
local AntiAdmin_On = false
local isTeleporting = false

local ESP_On = false
local ESP_HP_On = false
local ESP_Drawings = {}

local Aimbot_Gun_On = false
local Aimbot_Skill_On = false
local Aimfox_On = false

local DualFlip_On = false
local AutoBB_On = false
local AutoChalice_On = false
local AutoSeaBeast_On = false
local AutoKatakuri_On = false
local AutoRaid_On = false
local NoStun_On = false
local FastSkill_On = false

-- ============================================================
-- LOGIC: ANTI ADMIN & HOP SERVER
-- ============================================================
local function HopServer()
    if isTeleporting then return end
    isTeleporting = true
    
    local noti = create("TextLabel", {Size = UDim2.new(0, 300, 0, 50), Position = UDim2.new(0.5, -150, 0.1, 0), BackgroundColor3 = COLORS.Danger, TextColor3 = COLORS.Text, Text = "⚠️ PHÁT HIỆN ADMIN - ĐANG ĐỔI SERVER!", TextSize = 14, Font = Enum.Font.GothamBold, Parent = screenGui})
    corner(noti, 8)
    
    task.wait(1.5)
    
    local success, err = pcall(function()
        local code = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, srv in pairs(code.data) do
            if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, player)
                break
            end
        end
    end)
    if not success then pcall(function() TeleportService:Teleport(game.PlaceId, player) end) end
end

task.spawn(function()
    while true do
        task.wait(3)
        if AntiAdmin_On and not isTeleporting then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player then
                    local nameLower = string.lower(p.Name)
                    local displayLower = string.lower(p.DisplayName)
                    local keywords = {"admin", "mod", "owner", "dev", "staff", "youtuber", "creator"}
                    for _, kw in ipairs(keywords) do
                        if string.find(nameLower, kw) or string.find(displayLower, kw) then
                            print("[AntiAdmin] Phát hiện Admin:", p.Name)
                            HopServer()
                            break
                        end
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- LOGIC: ESP & AIMBOT
-- ============================================================
local camera = workspace.CurrentCamera

local function CreateESP(targetPlayer)
    if targetPlayer == player then return end
    if ESP_Drawings[targetPlayer] then return end
    
    local box = Drawing.new("Square") box.Thickness = 1 box.Color = Color3.fromRGB(255, 0, 0) box.Filled = false box.Visible = false
    local name = Drawing.new("Text") name.Size = 16 name.Center = true name.Outline = true name.Color = Color3.fromRGB(255, 255, 255) name.Visible = false
    local hpBar = Drawing.new("Square") hpBar.Thickness = 1 hpBar.Color = Color3.fromRGB(0, 255, 0) hpBar.Filled = true hpBar.Visible = false
    
    ESP_Drawings[targetPlayer] = {Box = box, Name = name, HP = hpBar}
end

RunService.RenderStepped:Connect(function()
    -- Vẽ ESP
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
            if not ESP_Drawings[p] then CreateESP(p) end
            local draw = ESP_Drawings[p]
            local hrp = p.Character.HumanoidRootPart
            local hum = p.Character.Humanoid
            local head = p.Character:FindFirstChild("Head")
            
            if ESP_On and head then
                local pos, onScreen = camera:WorldToViewportPoint(hrp.Position)
                local headPos = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                
                if onScreen then
                    local height = math.abs(headPos.Y - pos.Y) * 2
                    local width = height / 2
                    draw.Box.Size = Vector2.new(width, height)
                    draw.Box.Position = Vector2.new(pos.X - width/2, pos.Y - height/2)
                    draw.Box.Visible = true
                    
                    draw.Name.Text = p.Name
                    draw.Name.Position = Vector2.new(pos.X, pos.Y - height/2 - 20)
                    draw.Name.Visible = true
                    
                    if ESP_HP_On then
                        local hpPerc = hum.Health / hum.MaxHealth
                        draw.HP.Size = Vector2.new(4, height * hpPerc)
                        draw.HP.Position = Vector2.new(pos.X - width/2 - 8, pos.Y - height/2 + (height * (1 - hpPerc)))
                        draw.HP.Visible = true
                    else draw.HP.Visible = false end
                else
                    draw.Box.Visible = false draw.Name.Visible = false draw.HP.Visible = false
                end
            else
                draw.Box.Visible = false draw.Name.Visible = false draw.HP.Visible = false
            end
        end
    end

    -- Xử lý Aimbot
    if Aimbot_Gun_On or Aimbot_Skill_On or Aimfox_On then
        local nearest = nil local dist = math.huge
        local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
        
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                local pos, onScreen = camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
                if onScreen then
                    local mag = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if mag < dist then dist = mag nearest = p.Character.HumanoidRootPart end
                end
            end
        end
        if nearest then
            local newCFrame = CFrame.new(camera.CFrame.Position, nearest.Position)
            if Aimfox_On then camera.CFrame = camera.CFrame:Lerp(newCFrame, 0.2)
            else camera.CFrame = newCFrame end
        end
    end
end)

-- ============================================================
-- LOGIC: AUTO BOSS, CHALICE, RAID & UTILITY
-- ============================================================
local function AutoFarmMob(mobName, distLimit)
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local target = nil local shortest = distLimit or 2000

    for _, v in pairs(workspace:GetChildren()) do
        if v.Name:find(mobName) and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            local d = (v.HumanoidRootPart.Position - hrp.Position).Magnitude
            if d < shortest then shortest = d target = v end
        end
    end

    if target then
        hrp.CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5)
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then pcall(function() tool:Activate() end) end
    end
end

local function AutoChalice()
    local chalices = {"God's Chalice", "Chocolate Chalice"}
    for _, itemName in ipairs(chalices) do
        local hasItem = false
        for _, v in pairs(player.Backpack:GetChildren()) do
            if v.Name == itemName then hasItem = true break end
        end
        for _, v in pairs(player.Character:GetChildren()) do
            if v.Name == itemName then hasItem = true break end
        end
        
        if hasItem then
            local npc = workspace:FindFirstChild("Dr. T") or workspace:FindFirstChild("Doctor")
            if npc and npc:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = npc.HumanoidRootPart.CFrame
                task.wait(0.5)
                local args = {[1] = "CursedShip", [2] = "GetChalice"}
                pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer(unpack(args)) end)
            end
        end
    end
end

local function AntiStun()
    local char = player.Character
    if char then
        for _, v in pairs(char:GetChildren()) do
            if v:IsA("BoolValue") and (v.Name == "Stunned" or v.Name == "Stun" or v.Name:find("Stun")) then
                v:Destroy()
            end
        end
    end
end

local function SpeedUpSkills()
    local char = player.Character
    if char then
        for _, tool in pairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                for _, v in pairs(tool:GetChildren()) do
                    if v:IsA("NumberValue") and v.Name:lower():find("cool") then v.Value = 0 end
                end
            end
        end
    end
end

local function AutoRaid()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local hasChip = false
    for _, v in pairs(player.Backpack:GetChildren()) do
        if v.Name:find("Fruit") or v.Name:find("Chip") then hasChip = true break end
    end
    
    if hasChip then
        local npc = workspace:FindFirstChild("Law")
        if npc and npc:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = npc.HumanoidRootPart.CFrame
            task.wait(0.5)
            local args = {[1] = "Raids", [2] = "StartRaid"}
            pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer(unpack(args)) end)
        end
    end
    AutoFarmMob("Raid", 5000)
end

-- Vòng lặp chạy Auto
task.spawn(function()
    while true do
        task.wait(0.1)
        
        if DualFlip_On then
            local char = player.Character
            if char then
                local tool = char:FindFirstChildOfClass("Tool")
                if tool and string.find(string.lower(tool.Name), "dual") then pcall(function() tool:Activate() end) end
            end
        end
        
        if AutoBB_On then AutoFarmMob("Blackbeard", 5000) end
        if AutoKatakuri_On then AutoFarmMob("Katakuri", 5000) end
        if AutoSeaBeast_On then AutoFarmMob("Sea Beast", 10000) end
        if AutoChalice_On then AutoChalice() end
        if NoStun_On then AntiStun() end
        if FastSkill_On then SpeedUpSkills() end
        if AutoRaid_On then AutoRaid() end
    end
end)

-- ============================================================
-- NỘI DUNG TAB: FARM
-- ============================================================
local farmContent = tabContents["Farm"]
create("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "⚙️ FARM SETTINGS", TextColor3 = COLORS.Accent, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = farmContent})
createToggle(farmContent, "Auto Farm Level", function(state) print("[Farm] Level:", state) end)
createToggle(farmContent, "Auto Farm Chest", function(state) print("[Farm] Chest:", state) end)
createToggle(farmContent, "Auto Farm Fruit", function(state) print("[Farm] Fruit:", state) end)
createButton(farmContent, "🚀 Bắt đầu Farm", COLORS.Accent, function() print("[Farm] Bắt đầu") end)

-- ============================================================
-- NỘI DUNG TAB: TELEPORT
-- ============================================================
local tpContent = tabContents["Teleport"]
create("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "📍 TELEPORT ĐẢO", TextColor3 = COLORS.Accent, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = tpContent})
local ISLANDS = {"Starter Island", "Marine Ford", "Sky Island", "Prison", "Colosseum", "Snow Island", "Cursed Ship", "Sea Beast", "Hydra Island"}
for _, island in ipairs(ISLANDS) do
    createButton(tpContent, "➤ " .. island, COLORS.Tertiary, function() print("[TP] Đến:", island) end)
end

-- ============================================================
-- NỘI DUNG TAB: PVP / ESP
-- ============================================================
local pvpContent = tabContents["PVP / ESP"]
create("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "🎯 PVP & ESP", TextColor3 = COLORS.Accent, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = pvpContent})
createToggle(pvpContent, "ESP Người Chơi", function(s) ESP_On = s end)
createToggle(pvpContent, "ESP Thanh Máu (HP)", function(s) ESP_HP_On = s end)
createToggle(pvpContent, "Aimbot Súng (Gun)", function(s) Aimbot_Gun_On = s end)
createToggle(pvpContent, "Aimbot Chiêu (Skill)", function(s) Aimbot_Skill_On = s end)
createToggle(pvpContent, "Aimfox (Hỗ trợ ngắm)", function(s) Aimfox_On = s end)
createToggle(pvpContent, "Fast Súng Dual Flip", function(s) DualFlip_On = s end)
createToggle(pvpContent, "No Stun (Kháng Choáng)", function(s) NoStun_On = s end)
createToggle(pvpContent, "Fast Skill (Hồi Chiêu Nhanh)", function(s) FastSkill_On = s end)

-- ============================================================
-- NỘI DUNG TAB: BOSS / RAID
-- ============================================================
local bossContent = tabContents["Boss / Raid"]
create("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "👑 BOSS & RAID", TextColor3 = COLORS.Accent, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = bossContent})
createToggle(bossContent, "Auto Râu Đen (Blackbeard)", function(s) AutoBB_On = s end)
createToggle(bossContent, "Auto Katakuri", function(s) AutoKatakuri_On = s end)
createToggle(bossContent, "Auto Nộp Chalice", function(s) AutoChalice_On = s end)
createToggle(bossContent, "Auto Raid (Tự vào & Đánh)", function(s) AutoRaid_On = s end)
createButton(bossContent, "🎁 Nhận God's Chalice Ngay", COLORS.Accent, function()
    pcall(function() local args = {[1] = "CursedShip", [2] = "GetChalice"} ReplicatedStorage.Remotes.CommF_:InvokeServer(unpack(args)) end)
end)

-- ============================================================
-- NỘI DUNG TAB: SEA EVENT
-- ============================================================
local seaContent = tabContents["Sea Event"]
create("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "🌊 SEA EVENT", TextColor3 = COLORS.Accent, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = seaContent})
createToggle(seaContent, "Auto Sea Beast", function(s) AutoSeaBeast_On = s end)
createToggle(seaContent, "Auto Terror Shark", function(s) print("Terror Shark:", s) end)
createToggle(seaContent, "Auto Rùa (Turtle)", function(s) print("Turtle:", s) end)
createButton(seaContent, "🌊 Bắt đầu event", COLORS.Accent, function() print("[SeaEvent] Bắt đầu") end)

-- ============================================================
-- NỘI DUNG TAB: KHÁC (ANTI ADMIN)
-- ============================================================
local khacContent = tabContents["Khác"]
create("TextLabel", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "⚙️ CÀI ĐẶT KHÁC", TextColor3 = COLORS.Accent, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = khacContent})
createToggle(khacContent, "Tự động đổi Server khi gặp Admin", function(s) AntiAdmin_On = s end)
createButton(khacContent, "🔄 Đổi Server Ngay (Hop)", COLORS.Accent, function() HopServer() end)

-- ============================================================
-- XỬ LÝ KÉO THẢ MENU
-- ============================================================
local dragging = false
local dragStart, startPos
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ============================================================
-- THU GỌN / MỞ RỘNG MENU
-- ============================================================
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {Size = UDim2.new(0, 340, 0, 36)}):Play()
        tabBar.Visible = false
        contentContainer.Visible = false
        minimizeBtn.Text = "+"
    else
        TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {Size = UDim2.new(0, 340, 0, 420)}):Play()
        tabBar.Visible = true
        contentContainer.Visible = true
        minimizeBtn.Text = "−"
    end
end)

-- ============================================================
-- NÚT ĐÓNG
-- ===========================================================
