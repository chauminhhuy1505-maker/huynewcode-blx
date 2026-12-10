--[[
    ============================================
    BLOX FRUITS MENU GUI - Luau Script
    Tác giả: Demo Template
    Mô tả: Giao diện menu nhỏ gọn với các tab chức năng
    Lưu ý: Chỉ là GUI demo, chưa có logic auto thực tế
    ============================================
]]

-- ===== Services =====
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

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
    Background    = Color3.fromRGB(25, 25, 30),   -- nền chính
    Secondary     = Color3.fromRGB(35, 35, 42),   -- nền tab
    Tertiary      = Color3.fromRGB(45, 45, 55),   -- nút / ô input
    Accent        = Color3.fromRGB(0, 170, 255),  -- màu nhấn (xanh)
    AccentHover   = Color3.fromRGB(0, 200, 255),
    Text          = Color3.fromRGB(240, 240, 240),-- chữ chính
    TextDim       = Color3.fromRGB(160, 160, 170),-- chữ mờ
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
    Size = UDim2.new(0, 320, 0, 380),
    Position = UDim2.new(0, 20, 0.5, -190),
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
-- Bo góc dưới phẳng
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
    Text = "🍊 BLOX FRUITS MENU",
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
    Size = UDim2.new(0, 95, 1, -44),
    Position = UDim2.new(0, 8, 0, 40),
    BackgroundColor3 = COLORS.Secondary,
    BorderSizePixel = 0,
    Parent = mainFrame,
})
corner(tabBar, 8)

local tabList = create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 4),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Parent = tabBar,
})
create("UIPadding", {
    PaddingTop = UDim.new(0, 6),
    Parent = tabBar,
})

-- Danh sách tab
local TABS = {
    { Name = "Farm",        Icon = "🌾" },
    { Name = "Teleport",    Icon = "📍" },
    { Name = "Up Race V4",  Icon = "⚡" },
    { Name = "Auto Bounty", Icon = "💰" },
    { Name = "Sea Event",   Icon = "🌊" },
}

-- Lưu trữ: tab button, content frame
local tabButtons = {}
local tabContents = {}

-- Container chứa nội dung tab (bên phải)
local contentContainer = create("Frame", {
    Name = "ContentContainer",
    Size = UDim2.new(1, -111, 1, -44),
    Position = UDim2.new(0, 103, 0, 40),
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
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = COLORS.Tertiary,
        BorderSizePixel = 0,
        Parent = parent,
    })
    corner(row, 6)

    local label = create("TextLabel", {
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

    return { Row = row, SetState = function(v)
        state = v
        toggleBtn.BackgroundColor3 = v and COLORS.Success or Color3.fromRGB(60, 60, 70)
        knob.Position = v and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    end }
end

-- ============================================================
-- HÀM TẠO NÚT BUTTON
-- ============================================================
local function createButton(parent, text, color, callback)
    local btn = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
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
    return btn
end

-- ============================================================
-- TẠO CÁC TAB
-- ============================================================
for i, tab in ipairs(TABS) do
    -- Nút tab
    local btn = create("TextButton", {
        Name = tab.Name .. "Tab",
        Size = UDim2.new(1, -8, 0, 32),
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

    -- Frame nội dung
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
    -- Ẩn tất cả
    for tabName, content in pairs(tabContents) do
        content.Visible = false
        local btn = tabButtons[tabName]
        TweenService:Create(btn, TweenInfo.new(0.1), {
            BackgroundColor3 = COLORS.Tertiary,
            TextColor3 = COLORS.TextDim,
        }):Play()
    end
    -- Hiện tab được chọn
    tabContents[name].Visible = true
    local btn = tabButtons[name]
    TweenService:Create(btn, TweenInfo.new(0.1), {
        BackgroundColor3 = COLORS.Accent,
        TextColor3 = COLORS.Text,
    }):Play()
    activeTab = name
end

-- Gắn sự kiện click cho các tab
for name, btn in pairs(tabButtons) do
    btn.MouseButton1Click:Connect(function()
        switchTab(name)
    end)
end

-- Mặc định mở tab Farm
switchTab("Farm")

-- ============================================================
-- NỘI DUNG TAB: FARM
-- ============================================================
local farmContent = tabContents["Farm"]
create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "⚙️ FARM SETTINGS",
    TextColor3 = COLORS.Accent,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = farmContent,
})

createToggle(farmContent, "Auto Farm Level", function(state)
    print("[Farm] Auto Farm Level:", state)
    -- TODO: Thêm logic auto farm level tại đây
end)

createToggle(farmContent, "Auto Farm Chest", function(state)
    print("[Farm] Auto Farm Chest:", state)
    -- TODO: Thêm logic auto farm chest
end)

createToggle(farmContent, "Auto Farm Fruit", function(state)
    print("[Farm] Auto Farm Fruit:", state)
    -- TODO: Thêm logic auto farm fruit
end)

createToggle(farmContent, "Auto Haki", function(state)
    print("[Farm] Auto Haki:", state)
end)

createButton(farmContent, "🚀 Bắt đầu Farm", COLORS.Accent, function()
    print("[Farm] Bắt đầu farm")
end)

-- ============================================================
-- NỘI DUNG TAB: TELEPORT
-- ============================================================
local tpContent = tabContents["Teleport"]
create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "📍 TELEPORT ĐẢO",
    TextColor3 = COLORS.Accent,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = tpContent,
})

-- Danh sách đảo (rút gọn - demo)
local ISLANDS = {
    "Starter Island", "Marine Ford", "Sky Island",
    "Prison", "Colosseum", "Snow Island",
    "Cursed Ship", "Sea Beast", "Hydra Island",
}

for _, island in ipairs(ISLANDS) do
    createButton(tpContent, "➤ " .. island, COLORS.Tertiary, function()
        print("[Teleport] Đến:", island)
        -- TODO: Thêm logic teleport CFrame tới đảo
    end)
end

-- ============================================================
-- NỘI DUNG TAB: UP RACE V4
-- ============================================================
local raceContent = tabContents["Up Race V4"]
create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "⚡ UP RACE V4",
    TextColor3 = COLORS.Accent,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = raceContent,
})

createToggle(raceContent, "Auto Farm Race", function(state)
    print("[RaceV4] Auto Farm Race:", state)
    -- TODO: logic farm race
end)

createToggle(raceContent, "Auto Trial V4", function(state)
    print("[RaceV4] Auto Trial:", state)
    -- TODO: logic trial V4
end)

createToggle(raceContent, "Auto tìm Đảo Trial", function(state)
    print("[RaceV4] Auto tìm đảo:", state)
end)

createButton(raceContent, "🔥 Bắt đầu up V4", COLORS.Accent, function()
    print("[RaceV4] Bắt đầu up race V4")
end)

-- ============================================================
-- NỘI DUNG TAB: AUTO BOUNTY
-- ============================================================
local bountyContent = tabContents["Auto Bounty"]
create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "💰 AUTO BOUNTY",
    TextColor3 = COLORS.Accent,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = bountyContent,
})

createToggle(bountyContent, "Auto Bounty (Player)", function(state)
    print("[Bounty] Auto Bounty:", state)
    -- TODO: logic tìm và tấn công player
end)

createToggle(bountyContent, "Auto Hop Server", function(state)
    print("[Bounty] Auto Hop:", state)
end)

createToggle(bountyContent, "Ưu tiên người bounty cao", function(state)
    print("[Bounty] Ưu tiên bounty cao:", state)
end)

createButton(bountyContent, "🎯 Tìm mục tiêu", COLORS.Accent, function()
    print("[Bounty] Đang tìm mục tiêu...")
end)

-- ============================================================
-- NỘI DUNG TAB: SEA EVENT
-- ============================================================
local seaContent = tabContents["Sea Event"]
create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
    Text = "🌊 SEA EVENT",
    TextColor3 = COLORS.Accent,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = seaContent,
})

createToggle(seaContent, "Auto Sea Beast", function(state)
    print("[SeaEvent] Auto Sea Beast:", state)
    -- TODO: logic đánh sea beast
end)

createToggle(seaContent, "Auto Terror Shark", function(state)
    print("[SeaEvent] Auto Terror Shark:", state)
end)

createToggle(seaContent, "Auto Rùa (Turtle)", function(state)
    print("[SeaEvent] Auto Rùa:", state)
end)

createToggle(seaContent, "Auto Piranha", function(state)
    print("[SeaEvent] Auto Piranha:", state)
end)

createButton(seaContent, "🌊 Bắt đầu event", COLORS.Accent, function()
    print("[SeaEvent] Bắt đầu farm sea event")
end)

-- ============================================================
-- XỬ LÝ KÉO THẢ MENU
-- ============================================================
local dragging = false
local dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ============================================================
-- THU GỌN / MỞ RỘNG MENU
-- ============================================================
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        -- Thu gọn: chỉ giữ title bar
        TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 320, 0, 36),
        }):Play()
        tabBar.Visible = false
        contentContainer.Visible = false
        minimizeBtn.Text = "+"
    else
        -- Mở rộng
        TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 320, 0, 380),
        }):Play()
        tabBar.Visible = true
        contentContainer.Visible = true
        minimizeBtn.Text = "−"
    end
end)

-- ============================================================
-- NÚT ĐÓNG
-- ============================================================
closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- ============================================================
-- PHÍM TẮT: ẨN/HIỆN MENU (Right Ctrl)
-- ============================================================
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

-- ============================================================
-- LOG
-- ============================================================
print("[BloxFruitsMenu] GUI đã khởi tạo thành công!")
print("[BloxFruitsMenu] Nhấn RightCtrl để ẩn/hiện menu.")
print("[BloxFruitsMenu] Kéo thanh tiêu đề để di chuyển menu.")
