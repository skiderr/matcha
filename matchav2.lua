--[[
    Matcha - Fully rebranded
    UI: Matcha UI Library (by zen)
    Features: Silent Aim, Glitches, Movement, ESP, etc.
]]

--[[
    Matcha UI Library
    Author: zen
    Theme: Matcha External Pro
]]

print("[Matcha] Starting library...")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
	local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait()

-- Safe Parent helper (gethui, syn.protect_gui, CoreGui, PlayerGui)
local function SafeParentGui(gui)
    local parented = false
    local gethui_fn = (getgenv and rawget(getgenv(), "gethui")) or rawget(getfenv(), "gethui")
    if gethui_fn then
        local s = pcall(function() gui.Parent = gethui_fn(); parented = true end)
        if s and parented then return end
    end
    local syn_obj = (getgenv and rawget(getgenv(), "syn")) or rawget(getfenv(), "syn")
    if syn_obj and syn_obj.protect_gui then
        pcall(function() syn_obj.protect_gui(gui) end)
    end
    local s = pcall(function() gui.Parent = CoreGui; parented = true end)
    if s and parented then return end
    pcall(function()
        local playerGui = LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 3))
        if playerGui then
            gui.Parent = playerGui
        end
    end)
end

-- Tween utility
local function Tween(instance, properties, duration, style, direction)
    style = style or Enum.EasingStyle.Quad
    direction = direction or Enum.EasingDirection.Out
    duration = duration or 0.15
    local tweenInfo = TweenInfo.new(duration, style, direction)
    local tween = TweenService:Create(instance, tweenInfo, properties)
    tween:Play()
    return tween
end

-- KeyCode display name resolver
local KeyNames = {
    [Enum.KeyCode.LeftControl] = "LCTRL",
    [Enum.KeyCode.RightControl] = "RCTRL",
    [Enum.KeyCode.LeftShift] = "LSHIFT",
    [Enum.KeyCode.RightShift] = "RSHIFT",
    [Enum.KeyCode.LeftAlt] = "LALT",
    [Enum.KeyCode.RightAlt] = "RALT",
    [Enum.KeyCode.CapsLock] = "CAPS",
    [Enum.KeyCode.Return] = "ENTER",
    [Enum.KeyCode.Escape] = "ESC",
    [Enum.KeyCode.Delete] = "DEL",
    [Enum.KeyCode.Insert] = "INS",
    [Enum.KeyCode.PageUp] = "PGUP",
    [Enum.KeyCode.PageDown] = "PGDN",
    [Enum.KeyCode.Backspace] = "BSPC",
    [Enum.KeyCode.Space] = "SPACE",
    [Enum.KeyCode.Tab] = "TAB",
    [Enum.UserInputType.MouseButton1] = "LMB",
    [Enum.UserInputType.MouseButton2] = "RMB",
    [Enum.UserInputType.MouseButton3] = "MMB"
}

local function ParseKeyCode(input)
    if typeof(input) == "EnumItem" then return input end
    if type(input) == "string" then
        local lower = string.lower(input)
        if lower == "rmb" or lower == "mouse2" then return Enum.UserInputType.MouseButton2 end
        if lower == "lmb" or lower == "mouse1" then return Enum.UserInputType.MouseButton1 end
        if lower == "mmb" or lower == "mouse3" then return Enum.UserInputType.MouseButton3 end
        for _, code in ipairs(Enum.KeyCode:GetEnumItems()) do
            if string.lower(code.Name) == lower then
                return code
            end
        end
    end
    return nil
end

local function FormatKey(key)
    if typeof(key) == "EnumItem" then
        if KeyNames[key] then return KeyNames[key] end
        return string.upper(tostring(key.Name))
    elseif type(key) == "string" then
        local parsed = ParseKeyCode(key)
        if parsed then return FormatKey(parsed) end
        return string.upper(key)
    end
    return "NONE"
end

-- ============================================================================
-- MATCHA THEME PALETTE
-- ============================================================================
local MatchaUI = {
    Theme = {
        Main = Color3.fromRGB(11, 11, 14),         -- Main dark background
        Card = Color3.fromRGB(15, 15, 19),         -- Cards / Sections background
        CardHeader = Color3.fromRGB(18, 18, 23),
        NavBar = Color3.fromRGB(11, 11, 14),
        TabActive = Color3.fromRGB(18, 18, 23),
        Element = Color3.fromRGB(12, 12, 16),
        ElementHover = Color3.fromRGB(20, 20, 26),
        Border = Color3.fromRGB(24, 25, 31),
        BorderActive = Color3.fromRGB(38, 39, 48),
        BorderPill = Color3.fromRGB(32, 33, 40),
        Accent = Color3.fromRGB(255, 60, 140),     -- Matcha Pink (#FF3C8C)
        AccentDark = Color3.fromRGB(180, 40, 95),
        Text = Color3.fromRGB(235, 235, 240),
        TextDark = Color3.fromRGB(140, 142, 155),
        TextMuted = Color3.fromRGB(85, 87, 98),
        CheckboxOff = Color3.fromRGB(14, 14, 18),
        Success = Color3.fromRGB(60, 220, 130),
        Warning = Color3.fromRGB(255, 180, 50),
        Error = Color3.fromRGB(255, 75, 75)
    },
    Themes = {
        ["Matcha Pink"] = {
            Accent = Color3.fromRGB(255, 60, 140),
            AccentDark = Color3.fromRGB(190, 35, 95),
            Main = Color3.fromRGB(22, 18, 28),
            Card = Color3.fromRGB(30, 24, 38),
            CardHeader = Color3.fromRGB(38, 30, 48),
            NavBar = Color3.fromRGB(22, 18, 28),
            Element = Color3.fromRGB(26, 20, 33),
            Border = Color3.fromRGB(58, 42, 74),
            BorderActive = Color3.fromRGB(90, 60, 115),
            Text = Color3.fromRGB(245, 235, 245),
            TextDark = Color3.fromRGB(165, 145, 175),
            TextMuted = Color3.fromRGB(115, 95, 125)
        },
        ["Matcha Green"] = {
            Accent = Color3.fromRGB(75, 235, 135),
            AccentDark = Color3.fromRGB(45, 180, 95),
            Main = Color3.fromRGB(18, 30, 22),
            Card = Color3.fromRGB(25, 42, 31),
            CardHeader = Color3.fromRGB(32, 54, 40),
            NavBar = Color3.fromRGB(18, 30, 22),
            Element = Color3.fromRGB(22, 36, 27),
            Border = Color3.fromRGB(48, 80, 60),
            BorderActive = Color3.fromRGB(75, 125, 95),
            Text = Color3.fromRGB(240, 255, 245),
            TextDark = Color3.fromRGB(145, 185, 160),
            TextMuted = Color3.fromRGB(95, 130, 108)
        },
        ["Mint Emerald"] = {
            Accent = Color3.fromRGB(0, 245, 175),
            AccentDark = Color3.fromRGB(0, 190, 135),
            Main = Color3.fromRGB(16, 32, 30),
            Card = Color3.fromRGB(22, 45, 42),
            CardHeader = Color3.fromRGB(28, 58, 54),
            NavBar = Color3.fromRGB(16, 32, 30),
            Element = Color3.fromRGB(19, 39, 36),
            Border = Color3.fromRGB(40, 85, 80),
            BorderActive = Color3.fromRGB(65, 135, 125),
            Text = Color3.fromRGB(235, 255, 250),
            TextDark = Color3.fromRGB(140, 190, 180),
            TextMuted = Color3.fromRGB(90, 135, 125)
        },
        ["Electric Cyan"] = {
            Accent = Color3.fromRGB(0, 215, 255),
            AccentDark = Color3.fromRGB(0, 160, 205),
            Main = Color3.fromRGB(16, 28, 42),
            Card = Color3.fromRGB(22, 38, 58),
            CardHeader = Color3.fromRGB(28, 48, 74),
            NavBar = Color3.fromRGB(16, 28, 42),
            Element = Color3.fromRGB(19, 33, 50),
            Border = Color3.fromRGB(44, 76, 115),
            BorderActive = Color3.fromRGB(70, 120, 180),
            Text = Color3.fromRGB(240, 250, 255),
            TextDark = Color3.fromRGB(145, 175, 205),
            TextMuted = Color3.fromRGB(95, 120, 145)
        },
        ["Sakura Blossom"] = {
            Accent = Color3.fromRGB(255, 165, 200),
            AccentDark = Color3.fromRGB(215, 120, 160),
            Main = Color3.fromRGB(32, 22, 29),
            Card = Color3.fromRGB(44, 30, 40),
            CardHeader = Color3.fromRGB(54, 38, 50),
            NavBar = Color3.fromRGB(32, 22, 29),
            Element = Color3.fromRGB(38, 26, 34),
            Border = Color3.fromRGB(78, 52, 70),
            BorderActive = Color3.fromRGB(120, 80, 110),
            Text = Color3.fromRGB(255, 245, 250),
            TextDark = Color3.fromRGB(195, 165, 180),
            TextMuted = Color3.fromRGB(135, 110, 125)
        },
        ["Crimson Blood"] = {
            Accent = Color3.fromRGB(255, 55, 75),
            AccentDark = Color3.fromRGB(195, 25, 45),
            Main = Color3.fromRGB(30, 16, 20),
            Card = Color3.fromRGB(42, 22, 28),
            CardHeader = Color3.fromRGB(52, 28, 35),
            NavBar = Color3.fromRGB(30, 16, 20),
            Element = Color3.fromRGB(36, 19, 24),
            Border = Color3.fromRGB(75, 36, 46),
            BorderActive = Color3.fromRGB(120, 55, 70),
            Text = Color3.fromRGB(255, 242, 244),
            TextDark = Color3.fromRGB(190, 150, 158),
            TextMuted = Color3.fromRGB(130, 95, 102)
        },
        ["Cyberpunk Violet"] = {
            Accent = Color3.fromRGB(175, 90, 255),
            AccentDark = Color3.fromRGB(135, 60, 205),
            Main = Color3.fromRGB(26, 18, 38),
            Card = Color3.fromRGB(36, 25, 52),
            CardHeader = Color3.fromRGB(45, 32, 65),
            NavBar = Color3.fromRGB(26, 18, 38),
            Element = Color3.fromRGB(31, 22, 45),
            Border = Color3.fromRGB(65, 45, 95),
            BorderActive = Color3.fromRGB(105, 72, 150),
            Text = Color3.fromRGB(250, 245, 255),
            TextDark = Color3.fromRGB(175, 155, 200),
            TextMuted = Color3.fromRGB(120, 100, 140)
        },
        ["Midnight Purple"] = {
            Accent = Color3.fromRGB(145, 95, 240),
            AccentDark = Color3.fromRGB(105, 60, 190),
            Main = Color3.fromRGB(22, 17, 34),
            Card = Color3.fromRGB(30, 23, 46),
            CardHeader = Color3.fromRGB(38, 29, 58),
            NavBar = Color3.fromRGB(22, 17, 34),
            Element = Color3.fromRGB(26, 20, 40),
            Border = Color3.fromRGB(56, 42, 85),
            BorderActive = Color3.fromRGB(90, 68, 135),
            Text = Color3.fromRGB(245, 242, 255),
            TextDark = Color3.fromRGB(165, 155, 190),
            TextMuted = Color3.fromRGB(110, 100, 130)
        },
        ["Sunset Amber"] = {
            Accent = Color3.fromRGB(255, 135, 45),
            AccentDark = Color3.fromRGB(205, 95, 20),
            Main = Color3.fromRGB(30, 20, 14),
            Card = Color3.fromRGB(42, 28, 20),
            CardHeader = Color3.fromRGB(52, 35, 25),
            NavBar = Color3.fromRGB(30, 20, 14),
            Element = Color3.fromRGB(36, 24, 17),
            Border = Color3.fromRGB(75, 50, 35),
            BorderActive = Color3.fromRGB(120, 80, 55),
            Text = Color3.fromRGB(255, 248, 242),
            TextDark = Color3.fromRGB(190, 165, 150),
            TextMuted = Color3.fromRGB(130, 105, 95)
        },
        ["Pure Gold"] = {
            Accent = Color3.fromRGB(255, 205, 50),
            AccentDark = Color3.fromRGB(205, 155, 25),
            Main = Color3.fromRGB(28, 25, 14),
            Card = Color3.fromRGB(38, 34, 19),
            CardHeader = Color3.fromRGB(48, 43, 24),
            NavBar = Color3.fromRGB(28, 25, 14),
            Element = Color3.fromRGB(33, 30, 17),
            Border = Color3.fromRGB(70, 62, 35),
            BorderActive = Color3.fromRGB(110, 98, 55),
            Text = Color3.fromRGB(255, 252, 240),
            TextDark = Color3.fromRGB(185, 175, 145),
            TextMuted = Color3.fromRGB(125, 118, 95)
        },
        ["Nord Arctic"] = {
            Accent = Color3.fromRGB(135, 215, 255),
            AccentDark = Color3.fromRGB(90, 175, 225),
            Main = Color3.fromRGB(24, 32, 42),
            Card = Color3.fromRGB(32, 43, 56),
            CardHeader = Color3.fromRGB(40, 54, 70),
            NavBar = Color3.fromRGB(24, 32, 42),
            Element = Color3.fromRGB(28, 38, 49),
            Border = Color3.fromRGB(58, 78, 102),
            BorderActive = Color3.fromRGB(90, 122, 160),
            Text = Color3.fromRGB(245, 250, 255),
            TextDark = Color3.fromRGB(160, 180, 200),
            TextMuted = Color3.fromRGB(105, 125, 140)
        },
        ["Obsidian Mono"] = {
            Accent = Color3.fromRGB(226, 232, 240),
            AccentDark = Color3.fromRGB(160, 168, 180),
            Main = Color3.fromRGB(20, 20, 23),
            Card = Color3.fromRGB(28, 28, 33),
            CardHeader = Color3.fromRGB(36, 36, 42),
            NavBar = Color3.fromRGB(20, 20, 23),
            Element = Color3.fromRGB(24, 24, 28),
            Border = Color3.fromRGB(50, 50, 60),
            BorderActive = Color3.fromRGB(80, 80, 95),
            Text = Color3.fromRGB(250, 250, 250),
            TextDark = Color3.fromRGB(165, 165, 170),
            TextMuted = Color3.fromRGB(110, 110, 115)
        },
        ["Tokyo Night"] = {
            Accent = Color3.fromRGB(122, 162, 247),
            AccentDark = Color3.fromRGB(85, 125, 210),
            Main = Color3.fromRGB(22, 24, 36),
            Card = Color3.fromRGB(30, 33, 49),
            CardHeader = Color3.fromRGB(38, 42, 62),
            NavBar = Color3.fromRGB(22, 24, 36),
            Element = Color3.fromRGB(26, 28, 43),
            Border = Color3.fromRGB(52, 57, 85),
            BorderActive = Color3.fromRGB(82, 90, 135),
            Text = Color3.fromRGB(240, 245, 255),
            TextDark = Color3.fromRGB(155, 170, 205),
            TextMuted = Color3.fromRGB(105, 115, 145)
        },
        ["Dracula"] = {
            Accent = Color3.fromRGB(255, 121, 198),
            AccentDark = Color3.fromRGB(189, 147, 249),
            Main = Color3.fromRGB(28, 26, 38),
            Card = Color3.fromRGB(38, 35, 52),
            CardHeader = Color3.fromRGB(48, 44, 65),
            NavBar = Color3.fromRGB(28, 26, 38),
            Element = Color3.fromRGB(33, 30, 45),
            Border = Color3.fromRGB(65, 60, 90),
            BorderActive = Color3.fromRGB(105, 95, 145),
            Text = Color3.fromRGB(248, 248, 242),
            TextDark = Color3.fromRGB(175, 170, 205),
            TextMuted = Color3.fromRGB(120, 115, 145)
        }
    },
    ThemeNames = {
        "Matcha Pink", "Matcha Green", "Mint Emerald", "Electric Cyan",
        "Sakura Blossom", "Crimson Blood", "Cyberpunk Violet", "Midnight Purple",
        "Sunset Amber", "Pure Gold", "Nord Arctic", "Obsidian Mono",
        "Tokyo Night", "Dracula"
    },
    Fonts = {
        ["Gotham"] = Enum.Font.Gotham,
        ["GothamBold"] = Enum.Font.GothamBold,
        ["GothamMedium"] = Enum.Font.GothamMedium,
        ["SourceSans"] = Enum.Font.SourceSans,
        ["SourceSansBold"] = Enum.Font.SourceSansBold,
        ["Ubuntu"] = Enum.Font.Ubuntu,
        ["Roboto"] = Enum.Font.Roboto,
        ["RobotoMono"] = Enum.Font.RobotoMono,
        ["Code / JetBrains"] = Enum.Font.Code,
        ["Highway"] = Enum.Font.Highway,
        ["BuilderSans"] = Enum.Font.BuilderSans,
        ["BuilderSansBold"] = Enum.Font.BuilderSansBold,
        ["Arcade"] = Enum.Font.Arcade
    },
    FontNames = {
        "Gotham", "GothamMedium", "GothamBold", "SourceSans", "SourceSansBold",
        "Ubuntu", "Roboto", "RobotoMono", "Code / JetBrains", "BuilderSans", "BuilderSansBold",
        "Highway", "Arcade"
    },
    CurrentFont = Enum.Font.Gotham,
    Flags = {},
    Options = {},
    Windows = {},
    ActiveWindow = nil
}

-- Global Notify
local NotifyScreenGui = nil
local NotifyContainer = nil

local function EnsureNotifyGui()
    if not NotifyScreenGui or not NotifyScreenGui.Parent then
        NotifyScreenGui = Instance.new("ScreenGui")
        NotifyScreenGui.Name = "MatchaNotifyGui"
        NotifyScreenGui.ResetOnSpawn = false
        NotifyScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        NotifyScreenGui.DisplayOrder = 9999
        SafeParentGui(NotifyScreenGui)

        NotifyContainer = Instance.new("Frame")
        NotifyContainer.Name = "NotifyContainer"
        NotifyContainer.Size = UDim2.new(0, 280, 1, -40)
        NotifyContainer.Position = UDim2.new(1, -290, 0, 20)
        NotifyContainer.BackgroundTransparency = 1
        NotifyContainer.Parent = NotifyScreenGui

        local listLayout = Instance.new("UIListLayout")
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        listLayout.Padding = UDim.new(0, 8)
        listLayout.Parent = NotifyContainer
    end
end

function MatchaUI:Notify(config)
    EnsureNotifyGui()
    config = config or {}
    local title = config.Title or "Matcha"
    local content = config.Content or ""
    local duration = config.Duration or 3.5
    local notifType = config.Type or "Info"
    local accentColor = config.Accent or MatchaUI.Theme.Accent

    if notifType == "Success" then accentColor = MatchaUI.Theme.Success
    elseif notifType == "Warning" then accentColor = MatchaUI.Theme.Warning
    elseif notifType == "Error" then accentColor = MatchaUI.Theme.Error
    end

    local notifFrame = Instance.new("Frame")
    notifFrame.Name = "Notification"
    notifFrame.Size = UDim2.new(1, 0, 0, 0)
    notifFrame.BackgroundColor3 = MatchaUI.Theme.Card
    notifFrame.ClipsDescendants = true
    notifFrame.Parent = NotifyContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = notifFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = MatchaUI.Theme.Border
    stroke.Thickness = 1
    stroke.Parent = notifFrame

    local leftAccent = Instance.new("Frame")
    leftAccent.Name = "AccentBar"
    leftAccent.Size = UDim2.new(0, 3, 1, 0)
    leftAccent.Position = UDim2.new(0, 0, 0, 0)
    leftAccent.BackgroundColor3 = accentColor
    leftAccent.BorderSizePixel = 0
    leftAccent.Parent = notifFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -20, 0, 18)
    titleLabel.Position = UDim2.new(0, 14, 0, 8)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = MatchaUI.Theme.Text
    titleLabel.TextSize = 13
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = notifFrame

    local msgLabel = Instance.new("TextLabel")
    msgLabel.Name = "Content"
    msgLabel.Size = UDim2.new(1, -24, 0, 32)
    msgLabel.Position = UDim2.new(0, 14, 0, 26)
    msgLabel.BackgroundTransparency = 1
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.Text = content
    msgLabel.TextColor3 = MatchaUI.Theme.TextDark
    msgLabel.TextSize = 11
    msgLabel.TextWrapped = true
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.TextYAlignment = Enum.TextYAlignment.Top
    msgLabel.Parent = notifFrame

    local progressBar = Instance.new("Frame")
    progressBar.Name = "ProgressBar"
    progressBar.Size = UDim2.new(1, 0, 0, 2)
    progressBar.Position = UDim2.new(0, 0, 1, -2)
    progressBar.BackgroundColor3 = accentColor
    progressBar.BorderSizePixel = 0
    progressBar.Parent = notifFrame

    Tween(notifFrame, {Size = UDim2.new(1, 0, 0, 64)}, 0.25, Enum.EasingStyle.Quad)
    Tween(progressBar, {Size = UDim2.new(0, 0, 0, 2)}, duration, Enum.EasingStyle.Linear)

    task.delay(duration, function()
        if notifFrame and notifFrame.Parent then
            local tw = Tween(notifFrame, {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1}, 0.2, Enum.EasingStyle.Quad)
            tw.Completed:Connect(function()
                notifFrame:Destroy()
            end)
        end
    end)
end

-- Global Tooltip Manager
local GlobalTooltip = nil
local function ShowTooltip(text, targetGui)
    if not text or text == "" then return end
    if not GlobalTooltip or not GlobalTooltip.Parent then
        local screen = Instance.new("ScreenGui")
        screen.Name = "MatchaTooltipGui"
        screen.ResetOnSpawn = false
        screen.DisplayOrder = 10000
        SafeParentGui(screen)

        GlobalTooltip = Instance.new("Frame")
        GlobalTooltip.Name = "Tooltip"
        GlobalTooltip.Size = UDim2.new(0, 150, 0, 24)
        GlobalTooltip.BackgroundColor3 = MatchaUI.Theme.Card
        GlobalTooltip.BackgroundTransparency = 1
        GlobalTooltip.ZIndex = 100
        GlobalTooltip.Parent = screen

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = GlobalTooltip

        local s = Instance.new("UIStroke")
        s.Color = MatchaUI.Theme.Border
        s.Thickness = 1
        s.Parent = GlobalTooltip

        local l = Instance.new("TextLabel")
        l.Name = "Label"
        l.Size = UDim2.new(1, -12, 1, 0)
        l.Position = UDim2.new(0, 6, 0, 0)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.Gotham
        l.TextColor3 = MatchaUI.Theme.Text
        l.TextSize = 11
        l.TextXAlignment = Enum.TextXAlignment.Center
        l.Parent = GlobalTooltip
    end

    local label = GlobalTooltip:FindFirstChild("Label")
    if label then
        label.Text = text
        local textBounds = TextService:GetTextSize(text, 11, Enum.Font.Gotham, Vector2.new(300, 100))
        GlobalTooltip.Size = UDim2.new(0, textBounds.X + 16, 0, 24)
    end

    local mousePos = UserInputService:GetMouseLocation()
    GlobalTooltip.Position = UDim2.new(0, mousePos.X + 12, 0, mousePos.Y + 12)
    GlobalTooltip.Visible = true
    Tween(GlobalTooltip, {BackgroundTransparency = 0.05}, 0.15)
end

local function HideTooltip()
    if GlobalTooltip and GlobalTooltip.Parent then
        Tween(GlobalTooltip, {BackgroundTransparency = 1}, 0.15)
        task.delay(0.15, function()
            if GlobalTooltip then GlobalTooltip.Visible = false end
        end)
    end
end

-- ============================================================================
-- ============================================================================
-- WINDOW CLASS (COMPACT & MOBILE RESPONSIVE WITH DRAGGABLE LOGO BUTTON)
-- ============================================================================
local function MakeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragInput, dragStart, startPos

    local function updateDrag(input)
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            updateDrag(input)
        end
    end)
end

function MatchaUI:CreateWindow(config)
    config = config or {}
    local WindowName = config.Name or "Matcha"
    local SubTitle = config.SubTitle or "Interface"
    local BadgeText = config.Badge or ""
    local UserName = config.User or (LocalPlayer and LocalPlayer.Name) or "zen"
    local AccentColor = config.Accent or MatchaUI.Theme.Accent
    local ToggleKeybind = ParseKeyCode(config.Keybind) or Enum.KeyCode.RightControl
    local LogoAsset = config.Logo or config.LogoUrl or config.Icon

    local isMobile = UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled and UserInputService.MouseEnabled)
    local winWidth = isMobile and 500 or 580
    local winHeight = isMobile and 360 or 535
    local winPosCenter = UDim2.new(0.5, -math.floor(winWidth / 2), 0.5, -math.floor(winHeight / 2))
    local winPosOffset = UDim2.new(0.5, -math.floor(winWidth / 2), 0.5, -math.floor(winHeight / 2) + 14)

    local Window = {
        Accent = AccentColor,
        Tabs = {},
        Cards = {},
        ThemeSubscribers = {},
        ActiveTab = nil,
        Keybind = ToggleKeybind,
        Visible = true,
        IsDragging = false,
        Flags = {},
        Options = {},
        Font = Enum.Font.Gotham,
        IsMobile = isMobile,
        WinWidth = winWidth,
        WinHeight = winHeight,
        WinPosCenter = winPosCenter,
        WinPosOffset = winPosOffset,
        BackgroundTransparency = 0,
        CardTransparency = math.clamp(tonumber(config.CardTransparency) or 0, 0, 1)
    }
    MatchaUI.ActiveWindow = Window

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MatchaUI_" .. WindowName
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.DisplayOrder = 1000
    SafeParentGui(ScreenGui)
    Window.ScreenGui = ScreenGui

    -- Main Window Frame (Liquid Metal Aesthetic & Smooth Pro Layout)
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, winWidth, 0, winHeight)
    MainFrame.Position = winPosCenter
    MainFrame.BackgroundColor3 = MatchaUI.Theme.Main
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = false
    MainFrame.Parent = ScreenGui
    Window.MainFrame = MainFrame

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 10)
    local mainCol = MatchaUI.Theme.Main
    local mc1 = mainCol:Lerp(Color3.fromRGB(255, 255, 255), 0.12)
    local mc2 = mainCol:Lerp(Color3.fromRGB(255, 255, 255), 0.05)
    local mc3 = mainCol:Lerp(Color3.fromRGB(0, 0, 0), 0.22)

    local MainGrad = Instance.new("UIGradient")
    MainGrad.Name = "LiquidMetalGrad"
    MainGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, mc1),
        ColorSequenceKeypoint.new(0.5, mc2),
        ColorSequenceKeypoint.new(1, mc3)
    })
    MainGrad.Rotation = 84
    MainGrad.Parent = MainFrame
    Window.MainGrad = MainGrad

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Name = "MainStroke"
    MainStroke.Color = MatchaUI.Theme.Border
    MainStroke.Thickness = 1
    MainStroke.Parent = MainFrame

    local MainScale = Instance.new("UIScale")
    MainScale.Scale = 1
    MainScale.Parent = MainFrame
    Window.MainScale = MainScale

    local function AutoAdjustScale()
        local camera = workspace.CurrentCamera
        if camera then
            local vp = camera.ViewportSize
            if vp.X > 0 and vp.Y > 0 then
                local scaleX = (vp.X - 24) / winWidth
                local scaleY = (vp.Y - 24) / winHeight
                local fitScale = math.clamp(math.min(scaleX, scaleY, 1), 0.55, 1)
                MainScale.Scale = fitScale
            end
        end
    end
    AutoAdjustScale()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(AutoAdjustScale)
    end

    local Shadow = Instance.new("ImageLabel")
    Shadow.Name = "Shadow"
    Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    Shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
    Shadow.Size = UDim2.new(1, 36, 1, 36)
    Shadow.BackgroundTransparency = 1
    Shadow.Image = "rbxassetid://6015897843"
    Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    Shadow.ImageTransparency = 0.4
    Shadow.SliceCenter = Rect.new(49, 49, 450, 450)
    Shadow.ScaleType = Enum.ScaleType.Slice
    Shadow.ZIndex = -1
    Shadow.Parent = MainFrame

    -- DYNAMIC RESIZE SYSTEM (Corner & Edge Handles)
    local minWidth = isMobile and 420 or 460
    local minHeight = isMobile and 300 or 380
    local maxWidth = 1000
    local maxHeight = 850

    local isResizing = false
    local resizeStartPos = Vector2.zero
    local resizeStartSize = Vector2.zero
    local resizeMode = "Corner"

    local function StartResize(input, mode)
        isResizing = true
        resizeMode = mode
        resizeStartPos = Vector2.new(input.Position.X, input.Position.Y)
        resizeStartSize = Vector2.new(MainFrame.AbsoluteSize.X, MainFrame.AbsoluteSize.Y)

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                isResizing = false
            end
        end)
    end

    local ResizeCorner = Instance.new("Frame")
    ResizeCorner.Name = "ResizeCorner"
    ResizeCorner.Size = UDim2.new(0, 18, 0, 18)
    ResizeCorner.Position = UDim2.new(1, -18, 1, -18)
    ResizeCorner.BackgroundTransparency = 1
    ResizeCorner.ZIndex = 250
    ResizeCorner.Parent = MainFrame

    local ResizeIcon = Instance.new("TextLabel")
    ResizeIcon.Name = "Grip"
    ResizeIcon.Size = UDim2.new(1, 0, 1, 0)
    ResizeIcon.Position = UDim2.new(0, -2, 0, -2)
    ResizeIcon.BackgroundTransparency = 1
    ResizeIcon.Font = Enum.Font.GothamBold
    ResizeIcon.Text = "◢"
    ResizeIcon.TextColor3 = MatchaUI.Theme.TextMuted
    ResizeIcon.TextSize = 10
    ResizeIcon.TextXAlignment = Enum.TextXAlignment.Right
    ResizeIcon.TextYAlignment = Enum.TextYAlignment.Bottom
    ResizeIcon.TextStrokeTransparency = 1
    ResizeIcon.Parent = ResizeCorner
    Window.ResizeIcon = ResizeIcon

    ResizeCorner.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            StartResize(input, "Corner")
        end
    end)

    local ResizeRightEdge = Instance.new("Frame")
    ResizeRightEdge.Name = "ResizeRightEdge"
    ResizeRightEdge.Size = UDim2.new(0, 6, 1, -44)
    ResizeRightEdge.Position = UDim2.new(1, -4, 0, 36)
    ResizeRightEdge.BackgroundTransparency = 1
    ResizeRightEdge.ZIndex = 249
    ResizeRightEdge.Parent = MainFrame

    ResizeRightEdge.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            StartResize(input, "Right")
        end
    end)

    local ResizeBottomEdge = Instance.new("Frame")
    ResizeBottomEdge.Name = "ResizeBottomEdge"
    ResizeBottomEdge.Size = UDim2.new(1, -24, 0, 6)
    ResizeBottomEdge.Position = UDim2.new(0, 12, 1, -4)
    ResizeBottomEdge.BackgroundTransparency = 1
    ResizeBottomEdge.ZIndex = 249
    ResizeBottomEdge.Parent = MainFrame

    ResizeBottomEdge.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            StartResize(input, "Bottom")
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isResizing = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if isResizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local currentPos = Vector2.new(input.Position.X, input.Position.Y)
            local delta = currentPos - resizeStartPos

            local newW = resizeStartSize.X
            local newH = resizeStartSize.Y

            if resizeMode == "Corner" or resizeMode == "Right" then
                newW = math.clamp(resizeStartSize.X + delta.X, minWidth, maxWidth)
            end
            if resizeMode == "Corner" or resizeMode == "Bottom" then
                newH = math.clamp(resizeStartSize.Y + delta.Y, minHeight, maxHeight)
            end

            MainFrame.Size = UDim2.new(0, newW, 0, newH)
        end
    end)

    -- MOBILE ROUND DRAGGABLE TOGGLE BUTTON (ONLY ON MOBILE DEVICES)
    local showMobileBtn = isMobile and (config.MobileButton ~= false)
    local MobileBtn = Instance.new("ImageButton")
    MobileBtn.Name = "MatchaMobileBtn"
    MobileBtn.Size = UDim2.new(0, 42, 0, 42)
    MobileBtn.Position = UDim2.new(0, 16, 0.5, -21)
    MobileBtn.BackgroundColor3 = MatchaUI.Theme.Card
    MobileBtn.AutoButtonColor = false
    MobileBtn.Visible = showMobileBtn
    MobileBtn.ZIndex = 200
    MobileBtn.Parent = ScreenGui

    local MobileBtnCorner = Instance.new("UICorner")
    MobileBtnCorner.CornerRadius = UDim.new(0, 8) -- square with soft corners
    MobileBtnCorner.Parent = MobileBtn

    local MobileBtnStroke = Instance.new("UIStroke")
    MobileBtnStroke.Color = MatchaUI.Theme.BorderActive
    MobileBtnStroke.Thickness = 1.2
    MobileBtnStroke.Parent = MobileBtn

    if LogoAsset and LogoAsset ~= "" then
        local LogoImg = Instance.new("ImageLabel")
        LogoImg.Name = "Logo"
        LogoImg.Size = UDim2.new(1, -6, 1, -6)
        LogoImg.Position = UDim2.new(0.5, 0, 0.5, 0)
        LogoImg.AnchorPoint = Vector2.new(0.5, 0.5)
        LogoImg.BackgroundTransparency = 1
        LogoImg.Image = (tonumber(LogoAsset) and ("rbxassetid://" .. LogoAsset)) or LogoAsset
        LogoImg.ImageColor3 = Color3.new(1, 1, 1)
        LogoImg.ImageTransparency = 0
        LogoImg.ScaleType = Enum.ScaleType.Fit
        LogoImg.ResampleMode = Enum.ResamplerMode.Pixelated
        LogoImg.Parent = MobileBtn

        local lic = Instance.new("UICorner")
        lic.CornerRadius = UDim.new(0, 6) -- square logo
        lic.Parent = LogoImg
    else
        local LogoDot = Instance.new("Frame")
        LogoDot.Name = "LogoDot"
        LogoDot.Size = UDim2.new(0, 14, 0, 14)
        LogoDot.Position = UDim2.new(0.5, 0, 0.5, 0)
        LogoDot.AnchorPoint = Vector2.new(0.5, 0.5)
        LogoDot.BackgroundColor3 = Window.Accent
        LogoDot.Parent = MobileBtn

        local ldc = Instance.new("UICorner")
        ldc.CornerRadius = UDim.new(1, 0)
        ldc.Parent = LogoDot
    end

    MakeDraggable(MobileBtn)
    MobileBtn.MouseButton1Click:Connect(function()
        Window:Toggle()
    end)
    Window.MobileBtn = MobileBtn

    -- WATERMARK (Coordinated with Menu Theme, Logo, Script Name & Live Stats/Time)
    local showWatermark = (config.Watermark ~= false)
    local Watermark = Instance.new("Frame")
    Watermark.Name = "MatchaWatermark"
    Watermark.Position = UDim2.new(0, 16, 0, 16)
    Watermark.BackgroundColor3 = MatchaUI.Theme.Main
    Watermark.BorderSizePixel = 0
    Watermark.AutomaticSize = Enum.AutomaticSize.XY
    Watermark.ZIndex = 300
    Watermark.Visible = showWatermark
    Watermark.Parent = ScreenGui
    Window.Watermark = Watermark

    local WatermarkCorner = Instance.new("UICorner")
    WatermarkCorner.CornerRadius = UDim.new(0, 6)
    WatermarkCorner.Parent = Watermark

    local WatermarkGrad = Instance.new("UIGradient")
    WatermarkGrad.Name = "LiquidMetalGrad"
    WatermarkGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 32, 40)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 22, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 14, 18))
    })
    WatermarkGrad.Rotation = 84
    WatermarkGrad.Parent = Watermark

    local WatermarkStroke = Instance.new("UIStroke")
    WatermarkStroke.Color = MatchaUI.Theme.Border
    WatermarkStroke.Thickness = 1
    WatermarkStroke.Parent = Watermark
    Window.WatermarkStroke = WatermarkStroke

    local WatermarkPadding = Instance.new("UIPadding")
    WatermarkPadding.PaddingTop = UDim.new(0, 5)
    WatermarkPadding.PaddingBottom = UDim.new(0, 5)
    WatermarkPadding.PaddingLeft = UDim.new(0, 8)
    WatermarkPadding.PaddingRight = UDim.new(0, 8)
    WatermarkPadding.Parent = Watermark

    local WatermarkLayout = Instance.new("UIListLayout")
    WatermarkLayout.FillDirection = Enum.FillDirection.Horizontal
    WatermarkLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    WatermarkLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    WatermarkLayout.Padding = UDim.new(0, 6)
    WatermarkLayout.SortOrder = Enum.SortOrder.LayoutOrder
    WatermarkLayout.Parent = Watermark

    local WLogoBox = Instance.new("Frame")
    WLogoBox.Name = "LogoBox"
    WLogoBox.Size = UDim2.new(0, 16, 0, 16)
    WLogoBox.BackgroundColor3 = MatchaUI.Theme.Card
    WLogoBox.BorderSizePixel = 0
    WLogoBox.ClipsDescendants = true
    WLogoBox.LayoutOrder = 1
    WLogoBox.Parent = Watermark

    local WLogoCorner = Instance.new("UICorner")
    WLogoCorner.CornerRadius = UDim.new(0, 4)
    WLogoCorner.Parent = WLogoBox

    if LogoAsset and LogoAsset ~= "" then
        local WLogoImg = Instance.new("ImageLabel")
        WLogoImg.Name = "Logo"
        WLogoImg.Size = UDim2.new(1, 0, 1, 0)
        WLogoImg.Position = UDim2.new(0.5, 0, 0.5, 0)
        WLogoImg.AnchorPoint = Vector2.new(0.5, 0.5)
        WLogoImg.BackgroundTransparency = 1
        WLogoImg.Image = (tonumber(LogoAsset) and ("rbxassetid://" .. LogoAsset)) or LogoAsset
        WLogoImg.ImageColor3 = Color3.new(1, 1, 1)
        WLogoImg.ImageTransparency = 0
        WLogoImg.ScaleType = Enum.ScaleType.Fit
        WLogoImg.Parent = WLogoBox
        Window.WLogoImg = WLogoImg
    else
        WLogoBox.Visible = false
    end

    local function HexColor(c)
        return string.format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
    end

    local badgeStr = (BadgeText and BadgeText ~= "") and (' <font color="' .. HexColor(Window.Accent) .. '">' .. string.upper(BadgeText) .. '</font>') or ""
    local WTitle = Instance.new("TextLabel")
    WTitle.Name = "Title"
    WTitle.AutomaticSize = Enum.AutomaticSize.X
    WTitle.Size = UDim2.new(0, 0, 0, 16)
    WTitle.BackgroundTransparency = 1
    WTitle.RichText = true
    WTitle.Text = string.upper(WindowName) .. badgeStr
    WTitle.Font = Enum.Font.GothamBold
    WTitle.TextSize = 10
    WTitle.TextColor3 = MatchaUI.Theme.Text
    WTitle.TextStrokeTransparency = 1
    WTitle.LayoutOrder = 2
    WTitle.Parent = Watermark
    Window.WTitle = WTitle

    local WSep1 = Instance.new("TextLabel")
    WSep1.Name = "Sep1"
    WSep1.AutomaticSize = Enum.AutomaticSize.X
    WSep1.Size = UDim2.new(0, 0, 0, 16)
    WSep1.BackgroundTransparency = 1
    WSep1.Text = "|"
    WSep1.Font = Enum.Font.GothamBold
    WSep1.TextSize = 9
    WSep1.TextColor3 = MatchaUI.Theme.TextMuted
    WSep1.TextStrokeTransparency = 1
    WSep1.LayoutOrder = 3
    WSep1.Parent = Watermark

    local WFPS = Instance.new("TextLabel")
    WFPS.Name = "FPS"
    WFPS.AutomaticSize = Enum.AutomaticSize.X
    WFPS.Size = UDim2.new(0, 0, 0, 16)
    WFPS.BackgroundTransparency = 1
    WFPS.Text = "60 FPS"
    WFPS.Font = Enum.Font.Gotham
    WFPS.TextSize = 10
    WFPS.TextColor3 = MatchaUI.Theme.Text
    WFPS.TextStrokeTransparency = 1
    WFPS.LayoutOrder = 4
    WFPS.Parent = Watermark

    local WSep2 = Instance.new("TextLabel")
    WSep2.Name = "Sep2"
    WSep2.AutomaticSize = Enum.AutomaticSize.X
    WSep2.Size = UDim2.new(0, 0, 0, 16)
    WSep2.BackgroundTransparency = 1
    WSep2.Text = "|"
    WSep2.Font = Enum.Font.GothamBold
    WSep2.TextSize = 9
    WSep2.TextColor3 = MatchaUI.Theme.TextMuted
    WSep2.TextStrokeTransparency = 1
    WSep2.LayoutOrder = 5
    WSep2.Parent = Watermark

    local WPing = Instance.new("TextLabel")
    WPing.Name = "Ping"
    WPing.AutomaticSize = Enum.AutomaticSize.X
    WPing.Size = UDim2.new(0, 0, 0, 16)
    WPing.BackgroundTransparency = 1
    WPing.Text = "0ms"
    WPing.Font = Enum.Font.Gotham
    WPing.TextSize = 10
    WPing.TextColor3 = MatchaUI.Theme.Text
    WPing.TextStrokeTransparency = 1
    WPing.LayoutOrder = 6
    WPing.Parent = Watermark

    local WSep3 = Instance.new("TextLabel")
    WSep3.Name = "Sep3"
    WSep3.AutomaticSize = Enum.AutomaticSize.X
    WSep3.Size = UDim2.new(0, 0, 0, 16)
    WSep3.BackgroundTransparency = 1
    WSep3.Text = "|"
    WSep3.Font = Enum.Font.GothamBold
    WSep3.TextSize = 9
    WSep3.TextColor3 = MatchaUI.Theme.TextMuted
    WSep3.TextStrokeTransparency = 1
    WSep3.LayoutOrder = 7
    WSep3.Parent = Watermark

    local WTime = Instance.new("TextLabel")
    WTime.Name = "Time"
    WTime.AutomaticSize = Enum.AutomaticSize.X
    WTime.Size = UDim2.new(0, 0, 0, 16)
    WTime.BackgroundTransparency = 1
    WTime.Text = os.date("%H:%M:%S")
    WTime.Font = Enum.Font.Gotham
    WTime.TextSize = 10
    WTime.TextColor3 = MatchaUI.Theme.TextDark
    WTime.TextStrokeTransparency = 1
    WTime.LayoutOrder = 8
    WTime.Parent = Watermark

    MakeDraggable(Watermark)

    -- Live Stats updater task
    task.spawn(function()
        local frameCount = 0
        local lastTime = tick()
        local currentFPS = 60

        local stepConn = RunService.RenderStepped:Connect(function()
            frameCount = frameCount + 1
            local now = tick()
            if now - lastTime >= 1 then
                currentFPS = math.floor(frameCount / (now - lastTime))
                frameCount = 0
                lastTime = now
            end
        end)

        while ScreenGui and ScreenGui.Parent do
            local pingVal = 0
            pcall(function()
                local statsService = game:GetService("Stats")
                local netStats = statsService and statsService.Network
                local serverItem = netStats and netStats.ServerStatsItem
                local pingItem = serverItem and serverItem["Data Ping"]
                if pingItem then
                    pingVal = math.floor(pingItem:GetValue())
                end
            end)

            if WFPS and WFPS.Parent then
                WFPS.Text = tostring(currentFPS) .. " FPS"
            end
            if WPing and WPing.Parent then
                WPing.Text = tostring(pingVal) .. "ms"
            end
            if WTime and WTime.Parent then
                WTime.Text = os.date("%H:%M:%S")
            end

            task.wait(0.5)
        end
        if stepConn then stepConn:Disconnect() end
    end)

    function Window:SetWatermark(wmConfig)
        wmConfig = wmConfig or {}
        if wmConfig.Visible ~= nil and Window.Watermark then
            Window.Watermark.Visible = wmConfig.Visible
        end
        if wmConfig.Text and Window.WTitle then
            Window.WTitle.Text = wmConfig.Text
        end
    end

    -- KEYBIND LIST HUD (Floating Live Keybinds Display)
    local KeybindList = Instance.new("Frame")
    KeybindList.Name = "MatchaKeybindList"
    KeybindList.Size = UDim2.new(0, 190, 0, 0)
    KeybindList.AutomaticSize = Enum.AutomaticSize.Y
    KeybindList.Position = UDim2.new(0, 20, 0, 80)
    KeybindList.BackgroundColor3 = MatchaUI.Theme.Main
    KeybindList.BorderSizePixel = 0
    KeybindList.ClipsDescendants = false
    KeybindList.Visible = false
    KeybindList.Parent = ScreenGui
    Window.KeybindList = KeybindList

    local KBCorner = Instance.new("UICorner")
    KBCorner.CornerRadius = UDim.new(0, 8)
    KBCorner.Parent = KeybindList

    local KBStroke = Instance.new("UIStroke")
    KBStroke.Color = MatchaUI.Theme.Border
    KBStroke.Thickness = 1
    KBStroke.Parent = KeybindList
    Window.KBStroke = KBStroke

    local KBHeader = Instance.new("Frame")
    KBHeader.Name = "Header"
    KBHeader.Size = UDim2.new(1, 0, 0, 24)
    KBHeader.BackgroundColor3 = MatchaUI.Theme.CardHeader
    KBHeader.BorderSizePixel = 0
    KBHeader.Parent = KeybindList
    Window.KBHeader = KBHeader

    local KBHCorner = Instance.new("UICorner")
    KBHCorner.CornerRadius = UDim.new(0, 8)
    KBHCorner.Parent = KBHeader

    local KBDot = Instance.new("Frame")
    KBDot.Name = "Dot"
    KBDot.Size = UDim2.new(0, 6, 0, 6)
    KBDot.Position = UDim2.new(0, 10, 0.5, -3)
    KBDot.BackgroundColor3 = Window.Accent
    KBDot.BorderSizePixel = 0
    KBDot.Parent = KBHeader
    local KBDotCorner = Instance.new("UICorner")
    KBDotCorner.CornerRadius = UDim.new(1, 0)
    KBDotCorner.Parent = KBDot
    Window.KBDot = KBDot

    local KBTitle = Instance.new("TextLabel")
    KBTitle.Name = "Title"
    KBTitle.Size = UDim2.new(1, -30, 1, 0)
    KBTitle.Position = UDim2.new(0, 22, 0, 0)
    KBTitle.BackgroundTransparency = 1
    KBTitle.Text = "KEYBINDS"
    KBTitle.Font = Enum.Font.GothamBold
    KBTitle.TextSize = 10
    KBTitle.TextColor3 = MatchaUI.Theme.Text
    KBTitle.TextXAlignment = Enum.TextXAlignment.Left
    KBTitle.Parent = KBHeader

    local KBContainer = Instance.new("Frame")
    KBContainer.Name = "List"
    KBContainer.Size = UDim2.new(1, 0, 0, 0)
    KBContainer.Position = UDim2.new(0, 0, 0, 24)
    KBContainer.AutomaticSize = Enum.AutomaticSize.Y
    KBContainer.BackgroundTransparency = 1
    KBContainer.Parent = KeybindList

    local KBLayout = Instance.new("UIListLayout")
    KBLayout.Padding = UDim.new(0, 3)
    KBLayout.SortOrder = Enum.SortOrder.LayoutOrder
    KBLayout.Parent = KBContainer

    local KBPadding = Instance.new("UIPadding")
    KBPadding.PaddingLeft = UDim.new(0, 8)
    KBPadding.PaddingRight = UDim.new(0, 8)
    KBPadding.PaddingTop = UDim.new(0, 5)
    KBPadding.PaddingBottom = UDim.new(0, 7)
    KBPadding.Parent = KBContainer

    MakeDraggable(KeybindList, KBHeader)

    Window.RegisteredKeybinds = {}

    function Window:UpdateKeybindList()
        for _, child in ipairs(KBContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        local count = 0
        for _, item in ipairs(Window.RegisteredKeybinds) do
            local key = item.GetKey and item.GetKey()
            if key then
                count = count + 1
                local row = Instance.new("Frame")
                row.Name = "KB_" .. (item.Name or "Item")
                row.Size = UDim2.new(1, 0, 0, 18)
                row.BackgroundTransparency = 1
                row.Parent = KBContainer

                local keyStr = "[ " .. FormatKey(key) .. " ]"
                local nameLabel = Instance.new("TextLabel")
                nameLabel.Name = "Name"
                nameLabel.Size = UDim2.new(1, -55, 1, 0)
                nameLabel.Position = UDim2.new(0, 0, 0, 0)
                nameLabel.BackgroundTransparency = 1
                nameLabel.Font = Enum.Font.Gotham
                nameLabel.Text = keyStr .. " " .. (item.Name or "Feature")
                nameLabel.TextColor3 = MatchaUI.Theme.Text
                nameLabel.TextSize = 10
                nameLabel.TextXAlignment = Enum.TextXAlignment.Left
                nameLabel.Parent = row

                local stateLabel = Instance.new("TextLabel")
                stateLabel.Name = "State"
                stateLabel.Size = UDim2.new(0, 50, 1, 0)
                stateLabel.Position = UDim2.new(1, -50, 0, 0)
                stateLabel.BackgroundTransparency = 1
                stateLabel.Font = Enum.Font.GothamBold
                local isActive = item.GetState and item.GetState()
                stateLabel.Text = (isActive == true) and "[ON]" or ((isActive == false) and "[OFF]" or "[ACTIVE]")
                stateLabel.TextColor3 = (isActive == true) and Window.Accent or MatchaUI.Theme.TextDark
                stateLabel.TextSize = 10
                stateLabel.TextXAlignment = Enum.TextXAlignment.Right
                stateLabel.Parent = row
            end
        end
    end

    function Window:SetKeybindListVisible(visible)
        if Window.KeybindList then
            Window.KeybindList.Visible = (visible == true)
            if visible then
                Window:UpdateKeybindList()
            end
        end
    end

    -- HEADER
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Size = UDim2.new(1, 0, 0, 36)
    Header.Position = UDim2.new(0, 0, 0, 0)
    Header.BackgroundTransparency = 1
    Header.Parent = MainFrame

    local BrandArea = Instance.new("Frame")
    BrandArea.Name = "BrandArea"
    BrandArea.Size = UDim2.new(0, 260, 1, 0)
    BrandArea.Position = UDim2.new(0, 12, 0, 0)
    BrandArea.BackgroundTransparency = 1
    BrandArea.Parent = Header

    local BrandLayout = Instance.new("UIListLayout")
    BrandLayout.FillDirection = Enum.FillDirection.Horizontal
    BrandLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    BrandLayout.Padding = UDim.new(0, 8)
    BrandLayout.Parent = BrandArea

    if LogoAsset and LogoAsset ~= "" then
        local BrandLogo = Instance.new("ImageLabel")
        BrandLogo.Name = "BrandLogo"
        BrandLogo.Size = UDim2.new(0, 20, 0, 20)
        BrandLogo.BackgroundTransparency = 1
        BrandLogo.Image = (tonumber(LogoAsset) and ("rbxassetid://" .. LogoAsset)) or LogoAsset
        BrandLogo.ImageColor3 = Color3.new(1, 1, 1)
        BrandLogo.ImageTransparency = 0
        BrandLogo.ScaleType = Enum.ScaleType.Fit
        BrandLogo.LayoutOrder = 0
        BrandLogo.Parent = BrandArea
        local blc = Instance.new("UICorner")
        blc.CornerRadius = UDim.new(0, 4)
        blc.Parent = BrandLogo
        Window.BrandLogo = BrandLogo
    end

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Name = "Title"
    TitleLabel.AutomaticSize = Enum.AutomaticSize.X
    TitleLabel.Size = UDim2.new(0, 0, 1, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Text = WindowName
    TitleLabel.TextColor3 = Window.Accent
    TitleLabel.TextSize = 13
    TitleLabel.TextStrokeTransparency = 1
    TitleLabel.Parent = BrandArea
    Window.TitleLabel = TitleLabel

    local SubTitleLabel = Instance.new("TextLabel")
    SubTitleLabel.Name = "SubTitle"
    SubTitleLabel.AutomaticSize = Enum.AutomaticSize.X
    SubTitleLabel.Size = UDim2.new(0, 0, 1, 0)
    SubTitleLabel.BackgroundTransparency = 1
    SubTitleLabel.Font = Enum.Font.Gotham
    SubTitleLabel.Text = SubTitle
    SubTitleLabel.TextColor3 = MatchaUI.Theme.TextDark
    SubTitleLabel.TextSize = 12
    SubTitleLabel.TextStrokeTransparency = 1
    SubTitleLabel.Parent = BrandArea

    if BadgeText and BadgeText ~= "" then
        local Badge = Instance.new("Frame")
        Badge.Name = "Badge"
        Badge.AutomaticSize = Enum.AutomaticSize.X
        Badge.Size = UDim2.new(0, 0, 0, 16)
        Badge.BackgroundColor3 = Window.Accent
        Badge.BackgroundTransparency = 0.88
        Badge.Parent = BrandArea
        Window.BadgeFrame = Badge

        local BadgeCorner = Instance.new("UICorner")
        BadgeCorner.CornerRadius = UDim.new(0, 4)
        BadgeCorner.Parent = Badge

        local BadgePad = Instance.new("UIPadding")
        BadgePad.PaddingLeft = UDim.new(0, 6)
        BadgePad.PaddingRight = UDim.new(0, 6)
        BadgePad.Parent = Badge

        local BadgeLabel = Instance.new("TextLabel")
        BadgeLabel.Name = "BadgeText"
        BadgeLabel.AutomaticSize = Enum.AutomaticSize.X
        BadgeLabel.Size = UDim2.new(0, 0, 1, 0)
        BadgeLabel.BackgroundTransparency = 1
        BadgeLabel.Font = Enum.Font.GothamBold
        BadgeLabel.Text = BadgeText
        BadgeLabel.TextColor3 = Window.Accent
        BadgeLabel.TextSize = 10
        BadgeLabel.TextStrokeTransparency = 1
        BadgeLabel.Parent = Badge
        Window.BadgeLabel = BadgeLabel
    end

    -- USER TRACKER (Real Roblox Avatar & Username)
    local UserProfileArea = Instance.new("Frame")
    UserProfileArea.Name = "UserProfileArea"
    UserProfileArea.Size = UDim2.new(0, 180, 1, 0)
    UserProfileArea.Size = UDim2.new(0, 215, 1, 0)
    UserProfileArea.Position = UDim2.new(1, -225, 0, 0)
    UserProfileArea.BackgroundTransparency = 1
    UserProfileArea.Parent = Header
    Window.UserProfileArea = UserProfileArea

    local UserProfileLayout = Instance.new("UIListLayout")
    UserProfileLayout.FillDirection = Enum.FillDirection.Horizontal
    UserProfileLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    UserProfileLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    UserProfileLayout.Padding = UDim.new(0, 8)
    UserProfileLayout.Parent = UserProfileArea

    local UserTextFrame = Instance.new("Frame")
    UserTextFrame.Name = "UserTextFrame"
    UserTextFrame.AutomaticSize = Enum.AutomaticSize.X
    UserTextFrame.Size = UDim2.new(0, 0, 1, 0)
    UserTextFrame.BackgroundTransparency = 1
    UserTextFrame.LayoutOrder = 1
    UserTextFrame.Parent = UserProfileArea

    local UserTextLayout = Instance.new("UIListLayout")
    UserTextLayout.FillDirection = Enum.FillDirection.Vertical
    UserTextLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    UserTextLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    UserTextLayout.Padding = UDim.new(0, 0)
    UserTextLayout.Parent = UserTextFrame

    local DisplayNameLabel = Instance.new("TextLabel")
    DisplayNameLabel.Name = "DisplayName"
    DisplayNameLabel.AutomaticSize = Enum.AutomaticSize.X
    DisplayNameLabel.Size = UDim2.new(0, 0, 0, 13)
    DisplayNameLabel.BackgroundTransparency = 1
    DisplayNameLabel.Font = Enum.Font.GothamBold
    DisplayNameLabel.Text = (LocalPlayer and LocalPlayer.DisplayName) or "Player"
    DisplayNameLabel.TextColor3 = MatchaUI.Theme.Text
    DisplayNameLabel.TextSize = 11
    DisplayNameLabel.TextXAlignment = Enum.TextXAlignment.Right
    DisplayNameLabel.TextStrokeTransparency = 1
    DisplayNameLabel.Parent = UserTextFrame
    Window.DisplayNameLabel = DisplayNameLabel

    local UsernameLabel = Instance.new("TextLabel")
    UsernameLabel.Name = "Username"
    UsernameLabel.AutomaticSize = Enum.AutomaticSize.X
    UsernameLabel.Size = UDim2.new(0, 0, 0, 11)
    UsernameLabel.BackgroundTransparency = 1
    UsernameLabel.Font = Enum.Font.Gotham
    UsernameLabel.Text = "@" .. ((LocalPlayer and LocalPlayer.Name) or "username")
    UsernameLabel.TextColor3 = MatchaUI.Theme.TextDark
    UsernameLabel.TextSize = 9
    UsernameLabel.TextXAlignment = Enum.TextXAlignment.Right
    UsernameLabel.TextStrokeTransparency = 1
    UsernameLabel.Parent = UserTextFrame
    Window.UsernameLabel = UsernameLabel

    local AvatarBox = Instance.new("Frame")
    AvatarBox.Name = "AvatarBox"
    AvatarBox.Size = UDim2.new(0, 24, 0, 24)
    AvatarBox.BackgroundColor3 = MatchaUI.Theme.Card
    AvatarBox.LayoutOrder = 2
    AvatarBox.Parent = UserProfileArea

    local AvatarCorner = Instance.new("UICorner")
    AvatarCorner.CornerRadius = UDim.new(1, 0)
    AvatarCorner.Parent = AvatarBox

    local AvatarStroke = Instance.new("UIStroke")
    AvatarStroke.Color = Window.Accent
    AvatarStroke.Thickness = 1
    AvatarStroke.Transparency = 0.3
    AvatarStroke.Parent = AvatarBox
    Window.AvatarStroke = AvatarStroke

    local AvatarImg = Instance.new("ImageLabel")
    AvatarImg.Name = "AvatarImg"
    AvatarImg.Size = UDim2.new(1, 0, 1, 0)
    AvatarImg.Position = UDim2.new(0.5, 0, 0.5, 0)
    AvatarImg.AnchorPoint = Vector2.new(0.5, 0.5)
    AvatarImg.BackgroundTransparency = 1
    AvatarImg.Image = "rbxassetid://0"
    AvatarImg.ScaleType = Enum.ScaleType.Fit
    AvatarImg.Parent = AvatarBox
    Window.AvatarImg = AvatarImg

    local AvImgCorner = Instance.new("UICorner")
    AvImgCorner.CornerRadius = UDim.new(1, 0)
    AvImgCorner.Parent = AvatarImg

    task.spawn(function()
        pcall(function()
            if LocalPlayer and LocalPlayer.UserId and LocalPlayer.UserId > 0 then
                local content, isReady = Players:GetUserThumbnailAsync(
                    LocalPlayer.UserId,
                    Enum.ThumbnailType.HeadShot,
                    Enum.ThumbnailSize.Size48x48
                )
                if content then
                    AvatarImg.Image = content
                end
            end
        end)
    end)

    -- Quick Settings Gear Button
    local GearBtn = Instance.new("TextButton")
    GearBtn.Name = "GearSettingsBtn"
    GearBtn.Size = UDim2.new(0, 22, 0, 22)
    GearBtn.BackgroundColor3 = MatchaUI.Theme.Element
    GearBtn.Text = ""
    GearBtn.AutoButtonColor = false
    GearBtn.LayoutOrder = 3
    GearBtn.Parent = UserProfileArea
    Window.GearBtn = GearBtn

    local GearCorner = Instance.new("UICorner")
    GearCorner.CornerRadius = UDim.new(0, 5)
    GearCorner.Parent = GearBtn

    local GearStroke = Instance.new("UIStroke")
    GearStroke.Color = MatchaUI.Theme.Border
    GearStroke.Thickness = 1
    GearStroke.Parent = GearBtn
    Window.GearStroke = GearStroke

    local GearIcon = Instance.new("TextLabel")
    GearIcon.Name = "Icon"
    GearIcon.Size = UDim2.new(1, 0, 1, 0)
    GearIcon.Position = UDim2.new(0, 0, 0, -1)
    GearIcon.BackgroundTransparency = 1
    GearIcon.Text = "⚙"
    GearIcon.Font = Enum.Font.GothamBold
    GearIcon.TextSize = 13
    GearIcon.TextColor3 = MatchaUI.Theme.TextDark
    GearIcon.Parent = GearBtn
    Window.GearIcon = GearIcon

    -- Quick Settings Popup Card
    local QuickPopup = Instance.new("Frame")
    QuickPopup.Name = "QuickSettingsPopup"
    QuickPopup.Size = UDim2.new(0, 185, 0, 0)
    QuickPopup.Position = UDim2.new(1, -197, 0, 40)
    QuickPopup.BackgroundColor3 = MatchaUI.Theme.Card
    QuickPopup.BorderSizePixel = 0
    QuickPopup.ClipsDescendants = true
    QuickPopup.Visible = false
    QuickPopup.ZIndex = 500
    QuickPopup.Parent = MainFrame
    Window.QuickPopup = QuickPopup

    local QPCorner = Instance.new("UICorner")
    QPCorner.CornerRadius = UDim.new(0, 8)
    QPCorner.Parent = QuickPopup

    local QPStroke = Instance.new("UIStroke")
    QPStroke.Color = MatchaUI.Theme.BorderActive
    QPStroke.Thickness = 1.2
    QPStroke.Parent = QuickPopup
    Window.QPStroke = QPStroke

    local QPContainer = Instance.new("Frame")
    QPContainer.Name = "Content"
    QPContainer.Size = UDim2.new(1, 0, 1, 0)
    QPContainer.BackgroundTransparency = 1
    QPContainer.ZIndex = 501
    QPContainer.Parent = QuickPopup

    local QPLayout = Instance.new("UIListLayout")
    QPLayout.Padding = UDim.new(0, 6)
    QPLayout.SortOrder = Enum.SortOrder.LayoutOrder
    QPLayout.Parent = QPContainer

    local QPPadding = Instance.new("UIPadding")
    QPPadding.PaddingLeft = UDim.new(0, 10)
    QPPadding.PaddingRight = UDim.new(0, 10)
    QPPadding.PaddingTop = UDim.new(0, 8)
    QPPadding.PaddingBottom = UDim.new(0, 8)
    QPPadding.Parent = QPContainer

    local QPTitle = Instance.new("TextLabel")
    QPTitle.Name = "Title"
    QPTitle.Size = UDim2.new(1, 0, 0, 14)
    QPTitle.BackgroundTransparency = 1
    QPTitle.Text = "QUICK HUD SETTINGS"
    QPTitle.Font = Enum.Font.GothamBold
    QPTitle.TextSize = 9
    QPTitle.TextColor3 = MatchaUI.Theme.TextMuted
    QPTitle.TextXAlignment = Enum.TextXAlignment.Left
    QPTitle.ZIndex = 502
    QPTitle.Parent = QPContainer

    local function CreateQuickSwitch(labelName, defaultState, callback)
        local row = Instance.new("Frame")
        row.Name = "Row_" .. labelName
        row.Size = UDim2.new(1, 0, 0, 20)
        row.BackgroundTransparency = 1
        row.ZIndex = 502
        row.Parent = QPContainer

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Label"
        lbl.Size = UDim2.new(1, -40, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.Gotham
        lbl.Text = labelName
        lbl.TextColor3 = MatchaUI.Theme.Text
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 502
        lbl.Parent = row

        local swBtn = Instance.new("TextButton")
        swBtn.Name = "Switch"
        swBtn.Size = UDim2.new(0, 32, 0, 16)
        swBtn.Position = UDim2.new(1, -32, 0.5, -8)
        swBtn.BackgroundColor3 = defaultState and Window.Accent or MatchaUI.Theme.CheckboxOff
        swBtn.Text = ""
        swBtn.AutoButtonColor = false
        swBtn.ZIndex = 502
        swBtn.Parent = row

        local swCorner = Instance.new("UICorner")
        swCorner.CornerRadius = UDim.new(1, 0)
        swCorner.Parent = swBtn

        local swDot = Instance.new("Frame")
        swDot.Name = "Dot"
        swDot.Size = UDim2.new(0, 12, 0, 12)
        swDot.Position = defaultState and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
        swDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        swDot.ZIndex = 503
        swDot.Parent = swBtn

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = swDot

        local isToggled = defaultState
        swBtn.MouseButton1Click:Connect(function()
            isToggled = not isToggled
            if isToggled then
                Tween(swBtn, {BackgroundColor3 = Window.Accent}, 0.15)
                Tween(swDot, {Position = UDim2.new(1, -14, 0.5, -6)}, 0.15)
            else
                Tween(swBtn, {BackgroundColor3 = MatchaUI.Theme.CheckboxOff}, 0.15)
                Tween(swDot, {Position = UDim2.new(0, 2, 0.5, -6)}, 0.15)
            end
            callback(isToggled)
        end)
    end

    CreateQuickSwitch("Watermark HUD", Window.Watermark ~= nil and Window.Watermark.Visible, function(state)
        if Window.Watermark then
            Window.Watermark.Visible = state
        end
    end)

    CreateQuickSwitch("Keybinds HUD", false, function(state)
        Window:SetKeybindListVisible(state)
    end)

    if Window.MobileBtn then
        CreateQuickSwitch("Mobile Button", Window.MobileBtn.Visible, function(state)
            Window.MobileBtn.Visible = state
        end)
    end

    local isQuickOpen = false
    GearBtn.MouseButton1Click:Connect(function()
        isQuickOpen = not isQuickOpen
        if isQuickOpen then
            QuickPopup.Visible = true
            Tween(GearStroke, {Color = Window.Accent}, 0.15)
            Tween(GearIcon, {TextColor3 = Window.Accent}, 0.15)
            Tween(QuickPopup, {Size = UDim2.new(0, 185, 0, 115)}, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        else
            Tween(GearStroke, {Color = MatchaUI.Theme.Border}, 0.15)
            Tween(GearIcon, {TextColor3 = MatchaUI.Theme.TextDark}, 0.15)
            local tw = Tween(QuickPopup, {Size = UDim2.new(0, 185, 0, 0)}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tw.Completed:Connect(function()
                if not isQuickOpen then QuickPopup.Visible = false end
            end)
        end
    end)

    -- NAVBAR (Tabs)
    local NavBar = Instance.new("Frame")
    NavBar.Name = "NavBar"
    NavBar.Size = UDim2.new(1, -24, 0, 26)
    NavBar.Position = UDim2.new(0, 12, 0, 36)
    NavBar.BackgroundTransparency = 1
    NavBar.Parent = MainFrame
    Window.NavBar = NavBar

    local NavList = Instance.new("UIListLayout")
    NavList.FillDirection = Enum.FillDirection.Horizontal
    NavList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    NavList.VerticalAlignment = Enum.VerticalAlignment.Center
    NavList.Padding = UDim.new(0, 4)
    NavList.Parent = NavBar

    -- CONTENT AREA
    local ContentArea = Instance.new("Frame")
    ContentArea.Name = "ContentArea"
    ContentArea.Size = UDim2.new(1, -24, 1, -72)
    ContentArea.Position = UDim2.new(0, 12, 0, 64)
    ContentArea.BackgroundTransparency = 1
    ContentArea.ClipsDescendants = false
    ContentArea.Parent = MainFrame
    Window.ContentArea = ContentArea

    -- DRAG LOGIC
    MakeDraggable(MainFrame, Header)

    function Window:Toggle(state)
        if state == nil then
            Window.Visible = not Window.Visible
        else
            Window.Visible = state
        end

        if Window.Visible then
            MainFrame.Visible = true
            Tween(MainFrame, {
                Position = Window.WinPosCenter,
                BackgroundTransparency = 0
            }, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        else
            local tw = Tween(MainFrame, {
                Position = Window.WinPosOffset,
                BackgroundTransparency = 1
            }, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tw.Completed:Connect(function()
                if not Window.Visible then
                    MainFrame.Visible = false
                end
            end)
        end
    end

    UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and Window.Keybind then
            local isMatch = (input.KeyCode == Window.Keybind)
            if not isMatch and (Window.Keybind == Enum.KeyCode.RightControl or Window.Keybind == Enum.KeyCode.LeftControl) then
                if input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.LeftControl then
                    isMatch = true
                end
            end
            if isMatch then
                Window:Toggle()
            end
        end
    end)

    function Window:SetStatus(statusConfig)
        statusConfig = statusConfig or {}
        if statusConfig.OnlineCount and Window.OnlineCountLabel then
            Window.OnlineCountLabel.Text = statusConfig.OnlineCount
        end
        if statusConfig.Discord and Window.DiscordLabel then
            Window.DiscordLabel.Text = statusConfig.Discord
        end
        if statusConfig.BuildDate and Window.BuildDateLabel then
            Window.BuildDateLabel.Text = 'Build: <font color="#FF3C8C">' .. statusConfig.BuildDate .. '</font>'
        end
    end

    function Window:SetAccent(newAccent)
        Window.Accent = newAccent
        MatchaUI.Theme.Accent = newAccent
        if Window.TitleLabel then Tween(Window.TitleLabel, {TextColor3 = newAccent}, 0.2) end
        if Window.BadgeFrame then
            Tween(Window.BadgeFrame, {BackgroundColor3 = newAccent}, 0.2)
            if Window.BadgeStroke then Tween(Window.BadgeStroke, {Color = newAccent}, 0.2) end
            if Window.BadgeLabel then Tween(Window.BadgeLabel, {TextColor3 = newAccent}, 0.2) end
        end
        if Window.ActiveTab and Window.ActiveTab.Button then
            Tween(Window.ActiveTab.Button, {TextColor3 = newAccent}, 0.2)
        end
    end

    function Window:SetTheme(themeNameOrData)
        local themeData = nil

        if type(themeNameOrData) == "string" then
            if MatchaUI.Themes[themeNameOrData] then
                themeData = MatchaUI.Themes[themeNameOrData]
            elseif MatchaUI.ThemeManager then
                themeData = MatchaUI.ThemeManager:LoadCustomThemeData(themeNameOrData)
            end
        elseif type(themeNameOrData) == "table" then
            if themeNameOrData.Accent or themeNameOrData.Main then
                themeData = themeNameOrData
            elseif typeof(themeNameOrData) == "Color3" then
                themeData = { Accent = themeNameOrData }
            end
        end

        if not themeData then return false end

        for k, v in pairs(themeData) do
            if typeof(v) == "Color3" then
                MatchaUI.Theme[k] = v
            end
        end

        if themeData.Accent then
            Window.Accent = themeData.Accent
        end

        -- Live Update Window
        if Window.MainFrame and MatchaUI.Theme.Main then
            Tween(Window.MainFrame, {BackgroundColor3 = MatchaUI.Theme.Main}, 0.2)
        end
        if Window.MainGrad and MatchaUI.Theme.Main then
            local mainCol = MatchaUI.Theme.Main
            local mc1 = mainCol:Lerp(Color3.fromRGB(255, 255, 255), 0.12)
            local mc2 = mainCol:Lerp(Color3.fromRGB(255, 255, 255), 0.05)
            local mc3 = mainCol:Lerp(Color3.fromRGB(0, 0, 0), 0.22)
            Window.MainGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, mc1),
                ColorSequenceKeypoint.new(0.5, mc2),
                ColorSequenceKeypoint.new(1, mc3)
            })
        end
        if Window.MainStroke and MatchaUI.Theme.Border then
            Tween(Window.MainStroke, {Color = MatchaUI.Theme.Border}, 0.2)
        end
        if Window.NavBar and MatchaUI.Theme.NavBar then
            Tween(Window.NavBar, {BackgroundColor3 = MatchaUI.Theme.NavBar}, 0.2)
        end
        if Window.TitleLabel and MatchaUI.Theme.Accent then
            Tween(Window.TitleLabel, {TextColor3 = MatchaUI.Theme.Accent}, 0.2)
        end
        if Window.BadgeFrame and MatchaUI.Theme.Accent then
            Tween(Window.BadgeFrame, {BackgroundColor3 = MatchaUI.Theme.Accent}, 0.2)
        end
        if Window.BadgeStroke and MatchaUI.Theme.Accent then
            Tween(Window.BadgeStroke, {Color = MatchaUI.Theme.Accent}, 0.2)
        end
        if Window.BadgeLabel and MatchaUI.Theme.Accent then
            Tween(Window.BadgeLabel, {TextColor3 = MatchaUI.Theme.Accent}, 0.2)
        end
        if Window.DisplayNameLabel and MatchaUI.Theme.Text then
            Tween(Window.DisplayNameLabel, {TextColor3 = MatchaUI.Theme.Text}, 0.2)
        end
        if Window.UsernameLabel and MatchaUI.Theme.TextDark then
            Tween(Window.UsernameLabel, {TextColor3 = MatchaUI.Theme.TextDark}, 0.2)
        end
        if Window.AvatarStroke and MatchaUI.Theme.Accent then
            Tween(Window.AvatarStroke, {Color = MatchaUI.Theme.Accent}, 0.2)
        end
        if Window.Watermark and MatchaUI.Theme.Main then
            Tween(Window.Watermark, {BackgroundColor3 = MatchaUI.Theme.Main}, 0.2)
        end
        if Window.WatermarkStroke and MatchaUI.Theme.Border then
            Tween(Window.WatermarkStroke, {Color = MatchaUI.Theme.Border}, 0.2)
        end
        if Window.WTitle and Window.Accent then
            local hex = string.format("#%02X%02X%02X", math.floor(Window.Accent.R * 255), math.floor(Window.Accent.G * 255), math.floor(Window.Accent.B * 255))
            local bStr = (BadgeText and BadgeText ~= "") and (' <font color="' .. hex .. '">' .. string.upper(BadgeText) .. '</font>') or ""
            Window.WTitle.Text = string.upper(WindowName or "MATCHA") .. bStr
        end
        if Window.WLogoTxt and Window.Accent then
            Tween(Window.WLogoTxt, {TextColor3 = Window.Accent}, 0.2)
        end
        if Window.KeybindList and MatchaUI.Theme.Main then
            Tween(Window.KeybindList, {BackgroundColor3 = MatchaUI.Theme.Main}, 0.2)
        end
        if Window.KBHeader and MatchaUI.Theme.CardHeader then
            Tween(Window.KBHeader, {BackgroundColor3 = MatchaUI.Theme.CardHeader}, 0.2)
        end
        if Window.KBStroke and MatchaUI.Theme.Border then
            Tween(Window.KBStroke, {Color = MatchaUI.Theme.Border}, 0.2)
        end
        if Window.KBDot and Window.Accent then
            Tween(Window.KBDot, {BackgroundColor3 = Window.Accent}, 0.2)
        end

        -- Live Update Tabs
        for _, tab in ipairs(Window.Tabs or {}) do
            if tab == Window.ActiveTab then
                Tween(tab.Button, {TextColor3 = Color3.fromRGB(255, 255, 255)}, 0.2)
            else
                Tween(tab.Button, {TextColor3 = MatchaUI.Theme.TextDark}, 0.2)
            end
        end

        -- Live Update All Cards
        for _, card in ipairs(Window.Cards or {}) do
            if card.Frame and MatchaUI.Theme.Card then
                Tween(card.Frame, {BackgroundColor3 = MatchaUI.Theme.Card}, 0.2)
            end
            if card.Grad and MatchaUI.Theme.Card then
                local cardCol = MatchaUI.Theme.Card
                local cg1 = cardCol:Lerp(Color3.fromRGB(255, 255, 255), 0.12)
                local cg2 = cardCol:Lerp(Color3.fromRGB(255, 255, 255), 0.04)
                local cg3 = cardCol:Lerp(Color3.fromRGB(0, 0, 0), 0.25)
                card.Grad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, cg1),
                    ColorSequenceKeypoint.new(0.5, cg2),
                    ColorSequenceKeypoint.new(1, cg3)
                })
            end
            if card.Stroke and MatchaUI.Theme.Border then
                Tween(card.Stroke, {Color = MatchaUI.Theme.Border}, 0.2)
            end
            if card.Title and MatchaUI.Theme.Text then
                Tween(card.Title, {TextColor3 = MatchaUI.Theme.Text}, 0.2)
            end
            if card.SubTabButtons then
                for name, b in pairs(card.SubTabButtons) do
                    Tween(b, {TextColor3 = (card.ActiveSubTab == name) and MatchaUI.Theme.Accent or MatchaUI.Theme.TextDark}, 0.2)
                end
            end
        end

        -- Live Update Theme Subscribers
        for _, sub in ipairs(Window.ThemeSubscribers or {}) do
            pcall(function() sub(MatchaUI.Theme) end)
        end

        if Window.UpdateKeybindList then
            Window:UpdateKeybindList()
        end

        return true
    end

    function Window:SetColor(key, color3)
        if not color3 or typeof(color3) ~= "Color3" then return end
        MatchaUI.Theme[key] = color3
        if key == "Accent" then
            Window.Accent = color3
        end
        Window:SetTheme(MatchaUI.Theme)
    end

    function Window:SetFont(font)
        local targetFont = typeof(font) == "EnumItem" and font or (MatchaUI.Fonts[font] or Enum.Font.Gotham)
        Window.Font = targetFont
        MatchaUI.CurrentFont = targetFont
        if Window.ScreenGui then
            for _, inst in ipairs(Window.ScreenGui:GetDescendants()) do
                if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    pcall(function()
                        inst.Font = targetFont
                    end)
                end
            end
        end
    end

    function Window:SetTransparency(transparency)
        Window.BackgroundTransparency = math.clamp(tonumber(transparency) or 0, 0, 0.95)
        if Window.MainFrame then
            Window.MainFrame.BackgroundTransparency = Window.BackgroundTransparency
        end
    end

    function Window:SetCardTransparency(transparency)
        local val = math.clamp(tonumber(transparency) or 0, 0, 1)
        Window.CardTransparency = val
        for _, card in ipairs(Window.Cards) do
            if card and card.SetTransparency then
                card:SetTransparency(val)
            end
        end
    end

    function Window:BuildSettingsTab()
        local SettingsTab = Window:CreateTab("Settings")
        local ThemeCard = SettingsTab:CreateCard("Theme & Appearance", "Left")
        MatchaUI.ThemeManager:BuildThemeCard(ThemeCard, Window)

        local ConfigCard = SettingsTab:CreateCard("Save Manager & Configs", "Right")
        MatchaUI.SaveManager:BuildConfigCard(ConfigCard, Window)
        return SettingsTab
    end

    -- TAB CREATION
    function Window:CreateTab(tabConfig, tabIcon)
        local tabName = "Tab"
        if type(tabConfig) == "table" then
            tabName = tabConfig.Name or "Tab"
        elseif type(tabConfig) == "string" then
            tabName = tabConfig
        end

        local Tab = {
            Name = tabName,
            LeftCards = {},
            RightCards = {}
        }

        local TabBtn = Instance.new("TextButton")
        TabBtn.Name = "Tab_" .. tabName
        TabBtn.AutomaticSize = Enum.AutomaticSize.X
        TabBtn.Size = UDim2.new(0, 0, 1, 0)
        TabBtn.BackgroundColor3 = MatchaUI.Theme.TabActive
        TabBtn.BackgroundTransparency = 1
        TabBtn.Font = Enum.Font.GothamBold
        TabBtn.Text = tabName
        TabBtn.TextColor3 = MatchaUI.Theme.TextDark
        TabBtn.TextSize = 11
        TabBtn.AutoButtonColor = false
        TabBtn.Parent = Window.NavBar

        local TabCorner = Instance.new("UICorner")
        TabCorner.CornerRadius = UDim.new(0, 6)
        TabCorner.Parent = TabBtn

        local TabStroke = Instance.new("UIStroke")
        TabStroke.Color = MatchaUI.Theme.BorderPill
        TabStroke.Thickness = 1
        TabStroke.Transparency = 1
        TabStroke.Parent = TabBtn

        local TabPad = Instance.new("UIPadding")
        TabPad.PaddingLeft = UDim.new(0, 10)
        TabPad.PaddingRight = UDim.new(0, 10)
        TabPad.Parent = TabBtn

        Tab.Button = TabBtn
        Tab.Stroke = TabStroke

        TabBtn.MouseEnter:Connect(function()
            if Window.ActiveTab ~= Tab then
                Tween(TabBtn, {TextColor3 = MatchaUI.Theme.Text})
            end
        end)

        TabBtn.MouseLeave:Connect(function()
            if Window.ActiveTab ~= Tab then
                Tween(TabBtn, {TextColor3 = MatchaUI.Theme.TextDark})
            end
        end)

        TabBtn.MouseButton1Click:Connect(function()
            Window:SelectTab(Tab)
        end)

        local TabPage = Instance.new("Frame")
        TabPage.Name = "TabPage_" .. tabName
        TabPage.Size = UDim2.new(1, 0, 1, 0)
        TabPage.BackgroundTransparency = 1
        TabPage.Visible = false
        TabPage.Parent = Window.ContentArea
        Tab.Page = TabPage

        local LeftCol = Instance.new("ScrollingFrame")
        LeftCol.Name = "LeftColumn"
        LeftCol.Size = UDim2.new(0.5, -4, 1, 0)
        LeftCol.Position = UDim2.new(0, 0, 0, 0)
        LeftCol.BackgroundTransparency = 1
        LeftCol.BorderSizePixel = 0
        LeftCol.ScrollBarThickness = 0
        LeftCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
        LeftCol.CanvasSize = UDim2.new(0, 0, 0, 0)
        LeftCol.Parent = TabPage

        local LeftList = Instance.new("UIListLayout")
        LeftList.SortOrder = Enum.SortOrder.LayoutOrder
        LeftList.Padding = UDim.new(0, 8)
        LeftList.Parent = LeftCol

        local RightCol = Instance.new("ScrollingFrame")
        RightCol.Name = "RightColumn"
        RightCol.Size = UDim2.new(0.5, -4, 1, 0)
        RightCol.Position = UDim2.new(0.5, 4, 0, 0)
        RightCol.BackgroundTransparency = 1
        RightCol.BorderSizePixel = 0
        RightCol.ScrollBarThickness = 0
        RightCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
        RightCol.CanvasSize = UDim2.new(0, 0, 0, 0)
        RightCol.Parent = TabPage

        local RightList = Instance.new("UIListLayout")
        RightList.SortOrder = Enum.SortOrder.LayoutOrder
        RightList.Padding = UDim.new(0, 8)
        RightList.Parent = RightCol

        Tab.LeftCol = LeftCol
        Tab.RightCol = RightCol

        function Tab:CreateSubTab(subTabName, subTabIcon)
            local SubTab = {}
            function SubTab:CreateCard(cardName, side, subTabsList, cardIcon)
                return Tab:CreateCard(cardName, side, subTabsList, cardIcon or subTabIcon)
            end
            SubTab.AddLeftGroupbox = function(self, name, icon) return Tab:CreateCard(name, "Left", nil, icon or subTabIcon) end
            SubTab.AddRightGroupbox = function(self, name, icon) return Tab:CreateCard(name, "Right", nil, icon or subTabIcon) end
            SubTab.AddLeftTabbox = function(self, name, icon) return Tab:CreateCard(name, "Left", nil, icon or subTabIcon) end
            SubTab.AddRightTabbox = function(self, name, icon) return Tab:CreateCard(name, "Right", nil, icon or subTabIcon) end
            return SubTab
        end

        Tab.AddLeftGroupbox = function(self, name, icon) return Tab:CreateCard(name, "Left", nil, icon) end
        Tab.AddRightGroupbox = function(self, name, icon) return Tab:CreateCard(name, "Right", nil, icon) end
        Tab.AddLeftTabbox = function(self, name, icon) return Tab:CreateCard(name, "Left", nil, icon) end
        Tab.AddRightTabbox = function(self, name, icon) return Tab:CreateCard(name, "Right", nil, icon) end

        function Tab:CreateCard(cardConfig, side, subTabsList, cardIcon)
            local cardName = cardConfig
            local icon = cardIcon
            local cardTransparency = Window.CardTransparency or 0
            if type(cardConfig) == "table" then
                cardName = cardConfig.Name or "Card"
                side = cardConfig.Side or side or "Left"
                subTabsList = cardConfig.SubTabs or subTabsList
                icon = cardConfig.Icon or cardConfig.Logo or cardIcon
                if cardConfig.Transparency ~= nil then
                    cardTransparency = math.clamp(tonumber(cardConfig.Transparency) or 0, 0, 1)
                elseif cardConfig.CardTransparency ~= nil then
                    cardTransparency = math.clamp(tonumber(cardConfig.CardTransparency) or 0, 0, 1)
                end
            end

            side = side or "Left"
            local targetCol = (side == "Right") and RightCol or LeftCol

            local Card = {
                Name = cardName,
                Icon = icon,
                ActiveSubTab = subTabsList and subTabsList[1] or nil,
                SubTabButtons = {},
                Transparency = cardTransparency
            }

            local CardFrame = Instance.new("Frame")
            CardFrame.Name = "Card_" .. cardName
            CardFrame.Size = UDim2.new(1, 0, 0, 0)
            CardFrame.AutomaticSize = Enum.AutomaticSize.Y
            CardFrame.BackgroundColor3 = MatchaUI.Theme.Card
            CardFrame.BackgroundTransparency = cardTransparency
            CardFrame.Parent = targetCol

            local CardCorner = Instance.new("UICorner")
            CardCorner.CornerRadius = UDim.new(0, 8)
            CardCorner.Parent = CardFrame

            local cardCol = MatchaUI.Theme.Card
            local cg1 = cardCol:Lerp(Color3.fromRGB(255, 255, 255), 0.12)
            local cg2 = cardCol:Lerp(Color3.fromRGB(255, 255, 255), 0.04)
            local cg3 = cardCol:Lerp(Color3.fromRGB(0, 0, 0), 0.25)

            local CardGrad = Instance.new("UIGradient")
            CardGrad.Name = "LiquidMetalGrad"
            CardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, cg1),
                ColorSequenceKeypoint.new(0.5, cg2),
                ColorSequenceKeypoint.new(1, cg3)
            })
            CardGrad.Rotation = 84
            CardGrad.Parent = CardFrame
            Card.Grad = CardGrad

            local CardStroke = Instance.new("UIStroke")
            CardStroke.Color = MatchaUI.Theme.Border
            CardStroke.Thickness = 1
            CardStroke.Parent = CardFrame

            local CardPad = Instance.new("UIPadding")
            CardPad.PaddingLeft = UDim.new(0, 10)
            CardPad.PaddingRight = UDim.new(0, 10)
            CardPad.PaddingTop = UDim.new(0, 10)
            CardPad.PaddingBottom = UDim.new(0, 10)
            CardPad.Parent = CardFrame

            local CardList = Instance.new("UIListLayout")
            CardList.SortOrder = Enum.SortOrder.LayoutOrder
            CardList.Padding = UDim.new(0, 6)
            CardList.Parent = CardFrame

            if subTabsList and #subTabsList > 0 then
                local SubTabsBar = Instance.new("Frame")
                SubTabsBar.Name = "SubTabsBar"
                SubTabsBar.Size = UDim2.new(1, 0, 0, 20)
                SubTabsBar.BackgroundTransparency = 1
                SubTabsBar.LayoutOrder = 0
                SubTabsBar.Parent = CardFrame

                local SubList = Instance.new("UIListLayout")
                SubList.FillDirection = Enum.FillDirection.Horizontal
                SubList.HorizontalAlignment = Enum.HorizontalAlignment.Left
                SubList.VerticalAlignment = Enum.VerticalAlignment.Center
                SubList.Padding = UDim.new(0, 8)
                SubList.Parent = SubTabsBar

                for i, stName in ipairs(subTabsList) do
                    local stBtn = Instance.new("TextButton")
                    stBtn.Name = "Sub_" .. stName
                    stBtn.AutomaticSize = Enum.AutomaticSize.X
                    stBtn.Size = UDim2.new(0, 0, 1, 0)
                    stBtn.BackgroundTransparency = 1
                    stBtn.Font = Enum.Font.GothamBold
                    stBtn.Text = stName
                    stBtn.TextColor3 = (i == 1) and Window.Accent or MatchaUI.Theme.TextDark
                    stBtn.TextSize = 11
                    stBtn.AutoButtonColor = false
                    stBtn.Parent = SubTabsBar
                    Card.SubTabButtons[stName] = stBtn

                    stBtn.MouseEnter:Connect(function()
                        if Card.ActiveSubTab ~= stName then
                            Tween(stBtn, {TextColor3 = MatchaUI.Theme.Text})
                        end
                    end)
                    stBtn.MouseLeave:Connect(function()
                        if Card.ActiveSubTab ~= stName then
                            Tween(stBtn, {TextColor3 = MatchaUI.Theme.TextDark})
                        end
                    end)
                    stBtn.MouseButton1Click:Connect(function()
                        Card.ActiveSubTab = stName
                        for name, b in pairs(Card.SubTabButtons) do
                            Tween(b, {TextColor3 = (name == stName) and Window.Accent or MatchaUI.Theme.TextDark})
                        end
                    end)
                end
            elseif cardName and cardName ~= "" and cardName ~= "General" then
                local HeaderRow = Instance.new("Frame")
                HeaderRow.Name = "CardHeader"
                HeaderRow.Size = UDim2.new(1, 0, 0, 18)
                HeaderRow.BackgroundTransparency = 1
                HeaderRow.LayoutOrder = 0
                HeaderRow.Parent = CardFrame
                Card.HeaderRow = HeaderRow

                local HeaderLayout = Instance.new("UIListLayout")
                HeaderLayout.FillDirection = Enum.FillDirection.Horizontal
                HeaderLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                HeaderLayout.Padding = UDim.new(0, 6)
                HeaderLayout.Parent = HeaderRow

                if icon and icon ~= "" then
                    local CardIcon = Instance.new("ImageLabel")
                    CardIcon.Name = "CardIcon"
                    CardIcon.Size = UDim2.new(0, 13, 0, 13)
                    CardIcon.BackgroundTransparency = 1
                    CardIcon.Image = (tonumber(icon) and ("rbxassetid://" .. icon)) or icon
                    CardIcon.ImageColor3 = Window.Accent
                    CardIcon.ScaleType = Enum.ScaleType.Fit
                    CardIcon.LayoutOrder = 1
                    CardIcon.Parent = HeaderRow
                    Card.Icon = CardIcon
                end

                local TitleLbl = Instance.new("TextLabel")
                TitleLbl.Name = "CardTitle"
                TitleLbl.AutomaticSize = Enum.AutomaticSize.X
                TitleLbl.Size = UDim2.new(0, 0, 1, 0)
                TitleLbl.BackgroundTransparency = 1
                TitleLbl.Font = Enum.Font.GothamBold
                TitleLbl.Text = cardName
                TitleLbl.TextColor3 = MatchaUI.Theme.Text
                TitleLbl.TextSize = 11
                TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
                TitleLbl.LayoutOrder = 2
                TitleLbl.Parent = HeaderRow
                Card.Title = TitleLbl
            end

            local ItemsContainer = Instance.new("Frame")
            ItemsContainer.Name = "ItemsContainer"
            ItemsContainer.Size = UDim2.new(1, 0, 0, 0)
            ItemsContainer.AutomaticSize = Enum.AutomaticSize.Y
            ItemsContainer.BackgroundTransparency = 1
            ItemsContainer.LayoutOrder = 1
            ItemsContainer.Parent = CardFrame

            local ItemsList = Instance.new("UIListLayout")
            ItemsList.SortOrder = Enum.SortOrder.LayoutOrder
            ItemsList.Padding = UDim.new(0, 5)
            ItemsList.Parent = ItemsContainer

            Card.Frame = CardFrame
            Card.Stroke = CardStroke
            Card.Container = ItemsContainer
            table.insert(Window.Cards, Card)

            function Card:SetTransparency(transparency)
                local val = math.clamp(tonumber(transparency) or 0, 0, 1)
                Card.Transparency = val
                CardFrame.BackgroundTransparency = val
            end

            function Card:AddToggle(toggleConfig)
                return Card:AddCheckbox(toggleConfig)
            end

            function Card:AddCheckbox(cbConfig)
                cbConfig = cbConfig or {}
                local name = cbConfig.Name or "Enabled"
                local default = cbConfig.Default or false
                local keybind = cbConfig.Keybind
                local tooltip = cbConfig.Tooltip
                local callback = cbConfig.Callback or function() end

                local Checkbox = {
                    Value = default,
                    Keybind = ParseKeyCode(keybind)
                }

                local flag = cbConfig.Flag or name
                Window.Flags[flag] = Checkbox
                Window.Options[flag] = Checkbox
                MatchaUI.Flags[flag] = Checkbox
                MatchaUI.Options[flag] = Checkbox

                function Checkbox.Get(self)
                    return Checkbox.Value
                end
                Checkbox.GetValue = Checkbox.Get

                local Row = Instance.new("Frame")
                Row.Name = "Row_" .. name
                Row.Size = UDim2.new(1, 0, 0, 20)
                Row.BackgroundTransparency = 1
                Row.Parent = ItemsContainer

                local Box = Instance.new("TextButton")
                Box.Name = "Box"
                Box.Size = UDim2.new(0, 14, 0, 14)
                Box.Position = UDim2.new(0, 0, 0.5, -7)
                Box.BackgroundColor3 = default and Window.Accent or MatchaUI.Theme.CheckboxOff
                Box.Text = ""
                Box.AutoButtonColor = false
                Box.Parent = Row

                local BoxCorner = Instance.new("UICorner")
                BoxCorner.CornerRadius = UDim.new(0, 3)
                BoxCorner.Parent = Box

                local BoxStroke = Instance.new("UIStroke")
                BoxStroke.Color = default and Window.Accent or MatchaUI.Theme.BorderActive
                BoxStroke.Thickness = 1
                BoxStroke.Parent = Box

                local CheckMark = Instance.new("ImageLabel")
                CheckMark.Name = "CheckMark"
                CheckMark.AnchorPoint = Vector2.new(0.5, 0.5)
                CheckMark.Position = UDim2.new(0.5, 0, 0.5, 0)
                CheckMark.Size = default and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 0, 0, 0)
                CheckMark.ImageTransparency = default and 0 or 1
                CheckMark.BackgroundTransparency = 1
                CheckMark.Image = "rbxassetid://6031094678"
                CheckMark.ImageColor3 = Color3.fromRGB(255, 255, 255)
                CheckMark.Parent = Box

                local Label = Instance.new("TextButton")
                Label.Name = "Label"
                Label.Size = UDim2.new(1, -65, 1, 0)
                Label.Position = UDim2.new(0, 20, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = default and MatchaUI.Theme.Text or MatchaUI.Theme.TextDark
                Label.TextSize = 11
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.AutoButtonColor = false
                Label.Parent = Row

                Row.MouseEnter:Connect(function()
                    if not Checkbox.Value then
                        Tween(Label, {TextColor3 = MatchaUI.Theme.Text}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                end)
                Row.MouseLeave:Connect(function()
                    if not Checkbox.Value then
                        Tween(Label, {TextColor3 = MatchaUI.Theme.TextDark}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                end)

                if keybind then
                    local KeyBadge = Instance.new("TextButton")
                    KeyBadge.Name = "KeyBadge"
                    KeyBadge.AutomaticSize = Enum.AutomaticSize.X
                    KeyBadge.Size = UDim2.new(0, 0, 0, 16)
                    KeyBadge.Position = UDim2.new(1, 0, 0.5, -8)
                    KeyBadge.AnchorPoint = Vector2.new(1, 0)
                    KeyBadge.BackgroundColor3 = MatchaUI.Theme.Element
                    KeyBadge.Font = Enum.Font.GothamBold
                    KeyBadge.Text = "[ " .. FormatKey(Checkbox.Keybind or keybind) .. " ]"
                    KeyBadge.TextColor3 = MatchaUI.Theme.TextDark
                    KeyBadge.TextSize = 10
                    KeyBadge.AutoButtonColor = false
                    KeyBadge.Parent = Row

                    local kbc = Instance.new("UICorner")
                    kbc.CornerRadius = UDim.new(0, 4)
                    kbc.Parent = KeyBadge

                    local kbs = Instance.new("UIStroke")
                    kbs.Color = MatchaUI.Theme.Border
                    kbs.Thickness = 1
                    kbs.Parent = KeyBadge

                    local kbp = Instance.new("UIPadding")
                    kbp.PaddingLeft = UDim.new(0, 6)
                    kbp.PaddingRight = UDim.new(0, 6)
                    kbp.Parent = KeyBadge

                    local listening = false
                    KeyBadge.MouseEnter:Connect(function()
                        if not listening then
                            Tween(KeyBadge, {TextColor3 = MatchaUI.Theme.Text, BackgroundColor3 = MatchaUI.Theme.ElementHover}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            Tween(kbs, {Color = MatchaUI.Theme.BorderActive}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        end
                    end)
                    KeyBadge.MouseLeave:Connect(function()
                        if not listening then
                            Tween(KeyBadge, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            Tween(kbs, {Color = MatchaUI.Theme.Border}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        end
                    end)

                    KeyBadge.MouseButton1Click:Connect(function()
                        if listening then return end
                        listening = true
                        KeyBadge.Text = "[ ... ]"
                        Tween(kbs, {Color = Window.Accent}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(KeyBadge, {TextColor3 = Window.Accent, BackgroundColor3 = MatchaUI.Theme.ElementHover}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                        local conn
                        conn = UserInputService.InputBegan:Connect(function(input)
                            if input.UserInputType == Enum.UserInputType.Keyboard then
                                if input.KeyCode == Enum.KeyCode.Escape then
                                    Checkbox.Keybind = nil
                                    KeyBadge.Text = "[ NONE ]"
                                else
                                    Checkbox.Keybind = input.KeyCode
                                    KeyBadge.Text = "[ " .. FormatKey(input.KeyCode) .. " ]"
                                end
                                conn:Disconnect()
                                listening = false
                                Tween(kbs, {Color = MatchaUI.Theme.Border}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                                Tween(KeyBadge, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                                Checkbox.Keybind = Enum.UserInputType.MouseButton2
                                KeyBadge.Text = "[ RMB ]"
                                conn:Disconnect()
                                listening = false
                                Tween(kbs, {Color = MatchaUI.Theme.Border}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                                Tween(KeyBadge, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                                Checkbox.Keybind = Enum.UserInputType.MouseButton1
                                KeyBadge.Text = "[ LMB ]"
                                conn:Disconnect()
                                listening = false
                                Tween(kbs, {Color = MatchaUI.Theme.Border}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                                Tween(KeyBadge, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            end
                        end)
                    end)
                end

                if tooltip then
                    local TipIcon = Instance.new("TextLabel")
                    TipIcon.Name = "TipIcon"
                    TipIcon.Size = UDim2.new(0, 14, 0, 14)
                    TipIcon.Position = UDim2.new(1, -14, 0.5, -7)
                    TipIcon.BackgroundTransparency = 1
                    TipIcon.Font = Enum.Font.GothamBold
                    TipIcon.Text = "?"
                    TipIcon.TextColor3 = MatchaUI.Theme.TextMuted
                    TipIcon.TextSize = 10
                    TipIcon.Parent = Row

                    TipIcon.MouseEnter:Connect(function()
                        Tween(TipIcon, {TextColor3 = MatchaUI.Theme.Text}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        ShowTooltip(tooltip, TipIcon)
                    end)
                    TipIcon.MouseLeave:Connect(function()
                        Tween(TipIcon, {TextColor3 = MatchaUI.Theme.TextMuted}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        HideTooltip()
                    end)
                end

                function Checkbox.Set(self, val)
                    if val == nil and type(self) ~= "table" then val = self end
                    Checkbox.Value = (val == true)
                    if Checkbox.Value then
                        Tween(Box, {BackgroundColor3 = Window.Accent}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(BoxStroke, {Color = Window.Accent}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(CheckMark, {Size = UDim2.new(0, 10, 0, 10), ImageTransparency = 0}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(Label, {TextColor3 = MatchaUI.Theme.Text}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    else
                        Tween(Box, {BackgroundColor3 = MatchaUI.Theme.CheckboxOff}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(BoxStroke, {Color = MatchaUI.Theme.BorderActive}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(CheckMark, {Size = UDim2.new(0, 0, 0, 0), ImageTransparency = 1}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(Label, {TextColor3 = MatchaUI.Theme.TextDark}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                    if Window.UpdateKeybindList then
                        Window:UpdateKeybindList()
                    end
                    task.spawn(callback, Checkbox.Value)
                end
                Checkbox.SetValue = Checkbox.Set

                Box.MouseButton1Click:Connect(function()
                    Checkbox:Set(not Checkbox.Value)
                end)
                Label.MouseButton1Click:Connect(function()
                    Checkbox:Set(not Checkbox.Value)
                end)

                UserInputService.InputBegan:Connect(function(input)
                    if UserInputService:GetFocusedTextBox() then return end
                    if Checkbox.Keybind then
                        local kb = typeof(Checkbox.Keybind) == "EnumItem" and Checkbox.Keybind or ParseKeyCode(Checkbox.Keybind)
                        if kb and (input.KeyCode == kb or input.UserInputType == kb) then
                            Checkbox:Set(not Checkbox.Value)
                        end
                    end
                end)

                if keybind or cbConfig.Keybind then
                    table.insert(Window.RegisteredKeybinds, {
                        Name = name,
                        GetKey = function() return Checkbox.Keybind end,
                        GetState = function() return Checkbox.Value end
                    })
                    if Window.UpdateKeybindList then
                        Window:UpdateKeybindList()
                    end
                end

                table.insert(Window.ThemeSubscribers, function(theme)
                    if Checkbox.Value then
                        Tween(Box, {BackgroundColor3 = theme.Accent}, 0.2)
                        Tween(BoxStroke, {Color = theme.Accent}, 0.2)
                    end
                end)

                function Checkbox:AddColorPicker(cpConfig)
                    cpConfig = cpConfig or {}
                    local cpName = cpConfig.Name or (name .. " Color")
                    local cpDefault = cpConfig.Default or Window.Accent
                    local cpCallback = cpConfig.Callback or function() end
                    local cpColor = cpDefault
                    local isPickerOpen = false

                    local CPObj = { Value = cpDefault }
                    local cpFlag = cpConfig.Flag or cpName
                    Window.Flags[cpFlag] = CPObj
                    Window.Options[cpFlag] = CPObj
                    MatchaUI.Flags[cpFlag] = CPObj
                    MatchaUI.Options[cpFlag] = CPObj

                    local SwatchBtn = Instance.new("TextButton")
                    SwatchBtn.Name = "Swatch"
                    SwatchBtn.Size = UDim2.new(0, 14, 0, 14)
                    SwatchBtn.Position = UDim2.new(1, (keybind and -68 or -2), 0.5, -7)
                    SwatchBtn.AnchorPoint = Vector2.new(1, 0)
                    SwatchBtn.BackgroundColor3 = cpColor
                    SwatchBtn.Text = ""
                    SwatchBtn.AutoButtonColor = false
                    SwatchBtn.Parent = Row

                    local SwCorner = Instance.new("UICorner")
                    SwCorner.CornerRadius = UDim.new(0, 3)
                    SwCorner.Parent = SwatchBtn

                    local SwStroke = Instance.new("UIStroke")
                    SwStroke.Color = MatchaUI.Theme.Border
                    SwStroke.Thickness = 1
                    SwStroke.Parent = SwatchBtn

                    local PickerPanel = Instance.new("Frame")
                    PickerPanel.Name = "InlinePicker_" .. cpName
                    PickerPanel.Size = UDim2.new(1, 0, 0, 0)
                    PickerPanel.BackgroundTransparency = 1
                    PickerPanel.ClipsDescendants = true
                    PickerPanel.Visible = false
                    PickerPanel.Parent = ItemsContainer

                    local currentH, currentS, currentV = Color3.toHSV(cpColor)
                    local Wheel = Instance.new("ImageButton")
                    Wheel.Name = "Wheel"
                    Wheel.Size = UDim2.new(0, 68, 0, 68)
                    Wheel.Position = UDim2.new(0, 4, 0, 4)
                    Wheel.BackgroundTransparency = 1
                    Wheel.Image = "rbxassetid://6020299385"
                    Wheel.Parent = PickerPanel

                    local WheelDot = Instance.new("Frame")
                    WheelDot.Name = "Dot"
                    WheelDot.Size = UDim2.new(0, 8, 0, 8)
                    WheelDot.AnchorPoint = Vector2.new(0.5, 0.5)
                    WheelDot.Position = UDim2.new(0.5, 0, 0.5, 0)
                    WheelDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    WheelDot.Parent = Wheel
                    local wdCorner = Instance.new("UICorner")
                    wdCorner.CornerRadius = UDim.new(1, 0)
                    wdCorner.Parent = WheelDot

                    local ValTrack = Instance.new("TextButton")
                    ValTrack.Name = "ValTrack"
                    ValTrack.Size = UDim2.new(1, -90, 0, 10)
                    ValTrack.Position = UDim2.new(0, 80, 0, 10)
                    ValTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    ValTrack.Text = ""
                    ValTrack.AutoButtonColor = false
                    ValTrack.Parent = PickerPanel

                    local vtCorner = Instance.new("UICorner")
                    vtCorner.CornerRadius = UDim.new(1, 0)
                    vtCorner.Parent = ValTrack

                    local ValGrad = Instance.new("UIGradient")
                    ValGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                        ColorSequenceKeypoint.new(1, cpColor)
                    })
                    ValGrad.Parent = ValTrack

                    local ValThumb = Instance.new("Frame")
                    ValThumb.Name = "Thumb"
                    ValThumb.Size = UDim2.new(0, 8, 0, 14)
                    ValThumb.AnchorPoint = Vector2.new(0.5, 0.5)
                    ValThumb.Position = UDim2.new(currentV, 0, 0.5, 0)
                    ValThumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    ValThumb.Parent = ValTrack
                    local vthCorner = Instance.new("UICorner")
                    vthCorner.CornerRadius = UDim.new(0, 2)
                    vthCorner.Parent = ValThumb

                    local HexLbl = Instance.new("TextLabel")
                    HexLbl.Name = "Hex"
                    HexLbl.Size = UDim2.new(1, -90, 0, 16)
                    HexLbl.Position = UDim2.new(0, 80, 0, 26)
                    HexLbl.BackgroundTransparency = 1
                    HexLbl.Font = Enum.Font.GothamBold
                    HexLbl.Text = "#" .. cpColor:ToHex():upper()
                    HexLbl.TextColor3 = MatchaUI.Theme.TextDark
                    HexLbl.TextSize = 10
                    HexLbl.TextXAlignment = Enum.TextXAlignment.Left
                    HexLbl.Parent = PickerPanel

                    local function UpdateCP(newCol, shouldCb)
                        cpColor = newCol
                        CPObj.Value = newCol
                        currentH, currentS, currentV = Color3.toHSV(newCol)
                        SwatchBtn.BackgroundColor3 = newCol
                        HexLbl.Text = "#" .. newCol:ToHex():upper()
                        ValGrad.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                            ColorSequenceKeypoint.new(1, Color3.fromHSV(currentH, currentS, 1))
                        })
                        ValThumb.Position = UDim2.new(currentV, 0, 0.5, 0)
                        if shouldCb ~= false then
                            task.spawn(cpCallback, newCol)
                        end
                    end

                    local function UpdateWheel(screenX, screenY)
                        local wheelAbsPos = Wheel.AbsolutePosition
                        local wheelAbsSize = Wheel.AbsoluteSize
                        local radius = (wheelAbsSize.X > 0 and wheelAbsSize.X or 68) / 2
                        local center = wheelAbsPos + Vector2.new(radius, radius)
                        local delta = Vector2.new(screenX, screenY) - center
                        local dist = delta.Magnitude
                        local clampedDist = math.clamp(dist, 0, radius)
                        local dir = (dist > 0) and (delta / dist) or Vector2.new(0, 0)
                        WheelDot.Position = UDim2.new(0, radius + dir.X * clampedDist, 0, radius + dir.Y * clampedDist)
                        local angle = math.atan2(delta.Y, delta.X)
                        currentH = ((math.pi - angle) / (math.pi * 2)) % 1
                        currentS = math.clamp(clampedDist / radius, 0, 1)
                        UpdateCP(Color3.fromHSV(currentH, currentS, currentV), true)
                    end

                    local activeWheel = false
                    Wheel.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeWheel = true
                            UpdateWheel(input.Position.X, input.Position.Y)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeWheel = false
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input)
                        if activeWheel and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                            UpdateWheel(input.Position.X, input.Position.Y)
                        end
                    end)

                    local activeVal = false
                    ValTrack.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeVal = true
                            local percent = math.clamp((input.Position.X - ValTrack.AbsolutePosition.X) / ValTrack.AbsoluteSize.X, 0, 1)
                            currentV = percent
                            UpdateCP(Color3.fromHSV(currentH, currentS, currentV), true)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeVal = false
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input)
                        if activeVal and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                            local percent = math.clamp((input.Position.X - ValTrack.AbsolutePosition.X) / ValTrack.AbsoluteSize.X, 0, 1)
                            currentV = percent
                            UpdateCP(Color3.fromHSV(currentH, currentS, currentV), true)
                        end
                    end)

                    SwatchBtn.MouseButton1Click:Connect(function()
                        isPickerOpen = not isPickerOpen
                        if isPickerOpen then
                            PickerPanel.Visible = true
                            Tween(PickerPanel, {Size = UDim2.new(1, 0, 0, 76)}, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                            Tween(SwStroke, {Color = Window.Accent}, 0.15)
                        else
                            local tw = Tween(PickerPanel, {Size = UDim2.new(1, 0, 0, 0)}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                            tw.Completed:Connect(function()
                                if not isPickerOpen then PickerPanel.Visible = false end
                            end)
                            Tween(SwStroke, {Color = MatchaUI.Theme.Border}, 0.15)
                        end
                    end)

                    function CPObj:Set(newCol)
                        UpdateCP(newCol, true)
                    end
                    CPObj.SetValue = CPObj.Set

                    return CPObj
                end

                if cbConfig.ColorPicker then
                    Checkbox:AddColorPicker(cbConfig.ColorPicker)
                elseif cbConfig.Color then
                    Checkbox:AddColorPicker({ Default = cbConfig.Color, Callback = cbConfig.ColorCallback })
                end

                return Checkbox
            end

            function Card:AddSlider(sliderConfig)
                sliderConfig = sliderConfig or {}
                local name = sliderConfig.Name or "Slider"
                local min = sliderConfig.Min or 0
                local max = sliderConfig.Max or 100
                local default = sliderConfig.Default or min
                local isFloat = sliderConfig.Float or false
                local suffix = sliderConfig.Suffix or ""
                local prefix = sliderConfig.Prefix or ""
                local callback = sliderConfig.Callback or function() end

                local Slider = { Value = default }
                local flag = sliderConfig.Flag or name
                Window.Flags[flag] = Slider
                Window.Options[flag] = Slider
                MatchaUI.Flags[flag] = Slider
                MatchaUI.Options[flag] = Slider

                function Slider.Get(self)
                    return Slider.Value
                end
                Slider.GetValue = Slider.Get

                local Container = Instance.new("Frame")
                Container.Name = "Slider_" .. name
                Container.Size = UDim2.new(1, 0, 0, 32)
                Container.BackgroundTransparency = 1
                Container.Parent = ItemsContainer

                local Title = Instance.new("TextLabel")
                Title.Name = "Title"
                Title.Size = UDim2.new(1, -60, 0, 16)
                Title.Position = UDim2.new(0, 0, 0, 0)
                Title.BackgroundTransparency = 1
                Title.Font = Enum.Font.Gotham
                Title.Text = name
                Title.TextColor3 = MatchaUI.Theme.Text
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.Parent = Container

                local ValueLabel = Instance.new("TextLabel")
                ValueLabel.Name = "Value"
                ValueLabel.Size = UDim2.new(0, 60, 0, 16)
                ValueLabel.Position = UDim2.new(1, -60, 0, 0)
                ValueLabel.BackgroundTransparency = 1
                ValueLabel.Font = Enum.Font.Gotham
                ValueLabel.TextColor3 = MatchaUI.Theme.TextDark
                ValueLabel.TextSize = 11
                ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
                ValueLabel.Parent = Container

                local function FormatVal(val)
                    if isFloat then
                        return prefix .. string.format("%.2f", val) .. suffix
                    else
                        return prefix .. tostring(math.floor(val + 0.5)) .. suffix
                    end
                end

                ValueLabel.Text = FormatVal(default)

                local Track = Instance.new("TextButton")
                Track.Name = "Track"
                Track.Size = UDim2.new(1, 0, 0, 4)
                Track.Position = UDim2.new(0, 0, 0, 20)
                Track.BackgroundColor3 = MatchaUI.Theme.BorderActive
                Track.Text = ""
                Track.AutoButtonColor = false
                Track.Parent = Container

                local TrackCorner = Instance.new("UICorner")
                TrackCorner.CornerRadius = UDim.new(1, 0)
                TrackCorner.Parent = Track

                local Fill = Instance.new("Frame")
                Fill.Name = "Fill"
                Fill.Size = UDim2.new(math.clamp((default - min) / (max - min), 0, 1), 0, 1, 0)
                Fill.BackgroundColor3 = Window.Accent
                Fill.BorderSizePixel = 0
                Fill.Parent = Track

                local FillCorner = Instance.new("UICorner")
                FillCorner.CornerRadius = UDim.new(1, 0)
                FillCorner.Parent = Fill

                local Thumb = Instance.new("Frame")
                Thumb.Name = "Thumb"
                Thumb.Size = UDim2.new(0, 10, 0, 10)
                Thumb.AnchorPoint = Vector2.new(0.5, 0.5)
                Thumb.Position = UDim2.new(1, 0, 0.5, 0)
                Thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                Thumb.Parent = Fill

                local ThumbCorner = Instance.new("UICorner")
                ThumbCorner.CornerRadius = UDim.new(1, 0)
                ThumbCorner.Parent = Thumb

                local ThumbStroke = Instance.new("UIStroke")
                ThumbStroke.Color = Window.Accent
                ThumbStroke.Thickness = 1
                ThumbStroke.Parent = Thumb

                local dragging = false

                local function UpdateFromPosition(input)
                    local relX = math.clamp(input.Position.X - Track.AbsolutePosition.X, 0, Track.AbsoluteSize.X)
                    local percent = relX / Track.AbsoluteSize.X
                    local rawVal = min + (max - min) * percent
                    local val = isFloat and rawVal or math.floor(rawVal + 0.5)
                    val = math.clamp(val, min, max)

                    Slider.Value = val
                    Fill.Size = UDim2.new(percent, 0, 1, 0)
                    ValueLabel.Text = FormatVal(val)
                    task.spawn(callback, val)
                end

                Track.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        UpdateFromPosition(input)
                    end
                end)

                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)

                UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        UpdateFromPosition(input)
                    end
                end)

                function Slider.Set(self, val)
                    if val == nil and type(self) ~= "table" then val = self end
                    val = math.clamp(tonumber(val) or min, min, max)
                    if not isFloat then val = math.floor(val + 0.5) end
                    Slider.Value = val
                    local percent = (val - min) / (max - min)
                    Tween(Fill, {Size = UDim2.new(percent, 0, 1, 0)}, 0.15)
                    ValueLabel.Text = FormatVal(val)
                    task.spawn(callback, val)
                end
                Slider.SetValue = Slider.Set

                table.insert(Window.ThemeSubscribers, function(theme)
                    Tween(Fill, {BackgroundColor3 = theme.Accent}, 0.2)
                    Tween(ThumbStroke, {Color = theme.Accent}, 0.2)
                end)

                function Slider:AddColorPicker(cpConfig)
                    cpConfig = cpConfig or {}
                    local cpName = cpConfig.Name or (name .. " Color")
                    local cpDefault = cpConfig.Default or Window.Accent
                    local cpCallback = cpConfig.Callback or function() end
                    local cpColor = cpDefault
                    local isPickerOpen = false

                    local CPObj = { Value = cpDefault }
                    local cpFlag = cpConfig.Flag or cpName
                    Window.Flags[cpFlag] = CPObj
                    Window.Options[cpFlag] = CPObj
                    MatchaUI.Flags[cpFlag] = CPObj
                    MatchaUI.Options[cpFlag] = CPObj

                    local SwatchBtn = Instance.new("TextButton")
                    SwatchBtn.Name = "Swatch"
                    SwatchBtn.Size = UDim2.new(0, 14, 0, 14)
                    SwatchBtn.Position = UDim2.new(1, -70, 0, 1)
                    SwatchBtn.BackgroundColor3 = cpColor
                    SwatchBtn.Text = ""
                    SwatchBtn.AutoButtonColor = false
                    SwatchBtn.Parent = Container

                    local SwCorner = Instance.new("UICorner")
                    SwCorner.CornerRadius = UDim.new(0, 3)
                    SwCorner.Parent = SwatchBtn

                    local SwStroke = Instance.new("UIStroke")
                    SwStroke.Color = MatchaUI.Theme.Border
                    SwStroke.Thickness = 1
                    SwStroke.Parent = SwatchBtn

                    local PickerPanel = Instance.new("Frame")
                    PickerPanel.Name = "InlinePicker_" .. cpName
                    PickerPanel.Size = UDim2.new(1, 0, 0, 0)
                    PickerPanel.BackgroundTransparency = 1
                    PickerPanel.ClipsDescendants = true
                    PickerPanel.Visible = false
                    PickerPanel.Parent = ItemsContainer

                    local currentH, currentS, currentV = Color3.toHSV(cpColor)
                    local Wheel = Instance.new("ImageButton")
                    Wheel.Name = "Wheel"
                    Wheel.Size = UDim2.new(0, 68, 0, 68)
                    Wheel.Position = UDim2.new(0, 4, 0, 4)
                    Wheel.BackgroundTransparency = 1
                    Wheel.Image = "rbxassetid://6020299385"
                    Wheel.Parent = PickerPanel

                    local WheelDot = Instance.new("Frame")
                    WheelDot.Name = "Dot"
                    WheelDot.Size = UDim2.new(0, 8, 0, 8)
                    WheelDot.AnchorPoint = Vector2.new(0.5, 0.5)
                    WheelDot.Position = UDim2.new(0.5, 0, 0.5, 0)
                    WheelDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    WheelDot.Parent = Wheel
                    local wdCorner = Instance.new("UICorner")
                    wdCorner.CornerRadius = UDim.new(1, 0)
                    wdCorner.Parent = WheelDot

                    local ValTrack = Instance.new("TextButton")
                    ValTrack.Name = "ValTrack"
                    ValTrack.Size = UDim2.new(1, -90, 0, 10)
                    ValTrack.Position = UDim2.new(0, 80, 0, 10)
                    ValTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    ValTrack.Text = ""
                    ValTrack.AutoButtonColor = false
                    ValTrack.Parent = PickerPanel

                    local vtCorner = Instance.new("UICorner")
                    vtCorner.CornerRadius = UDim.new(1, 0)
                    vtCorner.Parent = ValTrack

                    local ValGrad = Instance.new("UIGradient")
                    ValGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                        ColorSequenceKeypoint.new(1, cpColor)
                    })
                    ValGrad.Parent = ValTrack

                    local ValThumb = Instance.new("Frame")
                    ValThumb.Name = "Thumb"
                    ValThumb.Size = UDim2.new(0, 8, 0, 14)
                    ValThumb.AnchorPoint = Vector2.new(0.5, 0.5)
                    ValThumb.Position = UDim2.new(currentV, 0, 0.5, 0)
                    ValThumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    ValThumb.Parent = ValTrack
                    local vthCorner = Instance.new("UICorner")
                    vthCorner.CornerRadius = UDim.new(0, 2)
                    vthCorner.Parent = ValThumb

                    local HexLbl = Instance.new("TextLabel")
                    HexLbl.Name = "Hex"
                    HexLbl.Size = UDim2.new(1, -90, 0, 16)
                    HexLbl.Position = UDim2.new(0, 80, 0, 26)
                    HexLbl.BackgroundTransparency = 1
                    HexLbl.Font = Enum.Font.GothamBold
                    HexLbl.Text = "#" .. cpColor:ToHex():upper()
                    HexLbl.TextColor3 = MatchaUI.Theme.TextDark
                    HexLbl.TextSize = 10
                    HexLbl.TextXAlignment = Enum.TextXAlignment.Left
                    HexLbl.Parent = PickerPanel

                    local function UpdateCP(newCol, shouldCb)
                        cpColor = newCol
                        CPObj.Value = newCol
                        currentH, currentS, currentV = Color3.toHSV(newCol)
                        SwatchBtn.BackgroundColor3 = newCol
                        HexLbl.Text = "#" .. newCol:ToHex():upper()
                        ValGrad.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                            ColorSequenceKeypoint.new(1, Color3.fromHSV(currentH, currentS, 1))
                        })
                        ValThumb.Position = UDim2.new(currentV, 0, 0.5, 0)
                        if shouldCb ~= false then
                            task.spawn(cpCallback, newCol)
                        end
                    end

                    local function UpdateWheel(screenX, screenY)
                        local wheelAbsPos = Wheel.AbsolutePosition
                        local wheelAbsSize = Wheel.AbsoluteSize
                        local radius = (wheelAbsSize.X > 0 and wheelAbsSize.X or 68) / 2
                        local center = wheelAbsPos + Vector2.new(radius, radius)
                        local delta = Vector2.new(screenX, screenY) - center
                        local dist = delta.Magnitude
                        local clampedDist = math.clamp(dist, 0, radius)
                        local dir = (dist > 0) and (delta / dist) or Vector2.new(0, 0)
                        WheelDot.Position = UDim2.new(0, radius + dir.X * clampedDist, 0, radius + dir.Y * clampedDist)
                        local angle = math.atan2(delta.Y, delta.X)
                        currentH = ((math.pi - angle) / (math.pi * 2)) % 1
                        currentS = math.clamp(clampedDist / radius, 0, 1)
                        UpdateCP(Color3.fromHSV(currentH, currentS, currentV), true)
                    end

                    local activeWheel = false
                    Wheel.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeWheel = true
                            UpdateWheel(input.Position.X, input.Position.Y)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeWheel = false
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input)
                        if activeWheel and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                            UpdateWheel(input.Position.X, input.Position.Y)
                        end
                    end)

                    local activeVal = false
                    ValTrack.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeVal = true
                            local percent = math.clamp((input.Position.X - ValTrack.AbsolutePosition.X) / ValTrack.AbsoluteSize.X, 0, 1)
                            currentV = percent
                            UpdateCP(Color3.fromHSV(currentH, currentS, currentV), true)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            activeVal = false
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input)
                        if activeVal and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                            local percent = math.clamp((input.Position.X - ValTrack.AbsolutePosition.X) / ValTrack.AbsoluteSize.X, 0, 1)
                            currentV = percent
                            UpdateCP(Color3.fromHSV(currentH, currentS, currentV), true)
                        end
                    end)

                    SwatchBtn.MouseButton1Click:Connect(function()
                        isPickerOpen = not isPickerOpen
                        if isPickerOpen then
                            PickerPanel.Visible = true
                            Tween(PickerPanel, {Size = UDim2.new(1, 0, 0, 76)}, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                            Tween(SwStroke, {Color = Window.Accent}, 0.15)
                        else
                            local tw = Tween(PickerPanel, {Size = UDim2.new(1, 0, 0, 0)}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                            tw.Completed:Connect(function()
                                if not isPickerOpen then PickerPanel.Visible = false end
                            end)
                            Tween(SwStroke, {Color = MatchaUI.Theme.Border}, 0.15)
                        end
                    end)

                    function CPObj:Set(newCol)
                        UpdateCP(newCol, true)
                    end
                    CPObj.SetValue = CPObj.Set

                    return CPObj
                end

                if sliderConfig.ColorPicker then
                    Slider:AddColorPicker(sliderConfig.ColorPicker)
                elseif sliderConfig.Color then
                    Slider:AddColorPicker({ Default = sliderConfig.Color, Callback = sliderConfig.ColorCallback })
                end

                return Slider
            end

            function Card:AddDropdown(dropdownConfig)
                dropdownConfig = dropdownConfig or {}
                local name = dropdownConfig.Name or "Dropdown"
                local options = dropdownConfig.Options or {}
                local default = dropdownConfig.Default or options[1] or ""
                local callback = dropdownConfig.Callback or function() end

                local Dropdown = {
                    Value = default,
                    Open = false,
                    Options = options
                }

                local flag = dropdownConfig.Flag or name
                Window.Flags[flag] = Dropdown
                Window.Options[flag] = Dropdown
                MatchaUI.Flags[flag] = Dropdown
                MatchaUI.Options[flag] = Dropdown

                function Dropdown.Get(self)
                    return Dropdown.Value
                end
                Dropdown.GetValue = Dropdown.Get

                local Container = Instance.new("Frame")
                Container.Name = "Dropdown_" .. name
                Container.Size = UDim2.new(1, 0, 0, 48)
                Container.BackgroundTransparency = 1
                Container.ClipsDescendants = false
                Container.Parent = ItemsContainer

                local Title = Instance.new("TextLabel")
                Title.Name = "Title"
                Title.Size = UDim2.new(1, 0, 0, 14)
                Title.Position = UDim2.new(0, 0, 0, 0)
                Title.BackgroundTransparency = 1
                Title.Font = Enum.Font.Gotham
                Title.Text = name
                Title.TextColor3 = MatchaUI.Theme.TextDark
                Title.TextSize = 10
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.Parent = Container

                local MainBox = Instance.new("TextButton")
                MainBox.Name = "MainBox"
                MainBox.Size = UDim2.new(1, 0, 0, 26)
                MainBox.Position = UDim2.new(0, 0, 0, 18)
                MainBox.BackgroundColor3 = MatchaUI.Theme.Element
                MainBox.Text = ""
                MainBox.AutoButtonColor = false
                MainBox.Parent = Container

                local BoxCorner = Instance.new("UICorner")
                BoxCorner.CornerRadius = UDim.new(0, 6)
                BoxCorner.Parent = MainBox

                local BoxStroke = Instance.new("UIStroke")
                BoxStroke.Color = MatchaUI.Theme.Border
                BoxStroke.Thickness = 1
                BoxStroke.Parent = MainBox

                local SelectedLabel = Instance.new("TextLabel")
                SelectedLabel.Name = "SelectedLabel"
                SelectedLabel.Size = UDim2.new(1, -28, 1, 0)
                SelectedLabel.Position = UDim2.new(0, 8, 0, 0)
                SelectedLabel.BackgroundTransparency = 1
                SelectedLabel.Font = Enum.Font.GothamBold
                SelectedLabel.Text = tostring(default)
                SelectedLabel.TextColor3 = MatchaUI.Theme.Text
                SelectedLabel.TextSize = 11
                SelectedLabel.TextXAlignment = Enum.TextXAlignment.Left
                SelectedLabel.Parent = MainBox

                local Arrow = Instance.new("TextLabel")
                Arrow.Name = "Arrow"
                Arrow.Size = UDim2.new(0, 18, 1, 0)
                Arrow.Position = UDim2.new(1, -22, 0, 0)
                Arrow.BackgroundTransparency = 1
                Arrow.Font = Enum.Font.Gotham
                Arrow.Text = "▼"
                Arrow.TextColor3 = MatchaUI.Theme.TextMuted
                Arrow.TextSize = 8
                Arrow.Parent = MainBox

                local DropList = Instance.new("Frame")
                DropList.Name = "DropList_" .. name
                DropList.Size = UDim2.new(0, 0, 0, 0)
                DropList.BackgroundColor3 = Color3.fromRGB(14, 14, 19)
                DropList.BorderSizePixel = 0
                DropList.BackgroundTransparency = 1
                DropList.ClipsDescendants = true
                DropList.Visible = false
                DropList.ZIndex = 500
                DropList.Parent = ScreenGui

                local DropCorner = Instance.new("UICorner")
                DropCorner.CornerRadius = UDim.new(0, 6)
                DropCorner.Parent = DropList

                local DropScroll = Instance.new("ScrollingFrame")
                DropScroll.Name = "Scroll"
                DropScroll.Size = UDim2.new(1, 0, 1, 0)
                DropScroll.BackgroundTransparency = 1
                DropScroll.BorderSizePixel = 0
                DropScroll.ScrollBarThickness = 2
                DropScroll.ScrollBarImageColor3 = MatchaUI.Theme.BorderActive
                DropScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
                DropScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
                DropScroll.ZIndex = 501
                DropScroll.Parent = DropList

                local DropListLayout = Instance.new("UIListLayout")
                DropListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                DropListLayout.Padding = UDim.new(0, 2)
                DropListLayout.Parent = DropScroll

                local DropPad = Instance.new("UIPadding")
                DropPad.PaddingLeft = UDim.new(0, 4)
                DropPad.PaddingRight = UDim.new(0, 4)
                DropPad.PaddingTop = UDim.new(0, 4)
                DropPad.PaddingBottom = UDim.new(0, 4)
                DropPad.Parent = DropScroll

                MainBox.MouseEnter:Connect(function()
                    if not Dropdown.Open then
                        Tween(BoxStroke, {Color = MatchaUI.Theme.BorderActive}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(Arrow, {TextColor3 = MatchaUI.Theme.Text}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                end)

                MainBox.MouseLeave:Connect(function()
                    if not Dropdown.Open then
                        Tween(BoxStroke, {Color = MatchaUI.Theme.Border}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(Arrow, {TextColor3 = MatchaUI.Theme.TextMuted}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                end)

                local function RefreshList()
                    for _, child in ipairs(DropScroll:GetChildren()) do
                        if child:IsA("TextButton") then child:Destroy() end
                    end

                    for _, opt in ipairs(Dropdown.Options) do
                        local optBtn = Instance.new("TextButton")
                        optBtn.Name = "Option_" .. tostring(opt)
                        optBtn.Size = UDim2.new(1, 0, 0, 22)
                        optBtn.BackgroundColor3 = (Dropdown.Value == opt) and MatchaUI.Theme.ElementHover or Color3.fromRGB(0, 0, 0)
                        optBtn.BackgroundTransparency = (Dropdown.Value == opt) and 0 or 1
                        optBtn.Font = Enum.Font.Gotham
                        optBtn.Text = "   " .. tostring(opt)
                        optBtn.TextColor3 = (Dropdown.Value == opt) and Window.Accent or MatchaUI.Theme.TextDark
                        optBtn.TextSize = 11
                        optBtn.TextXAlignment = Enum.TextXAlignment.Left
                        optBtn.AutoButtonColor = false
                        optBtn.ZIndex = 502
                        optBtn.Parent = DropScroll

                        local optCorner = Instance.new("UICorner")
                        optCorner.CornerRadius = UDim.new(0, 4)
                        optCorner.Parent = optBtn

                        optBtn.MouseEnter:Connect(function()
                            if Dropdown.Value ~= opt then
                                Tween(optBtn, {BackgroundTransparency = 0, BackgroundColor3 = MatchaUI.Theme.ElementHover, TextColor3 = Window.Accent}, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            end
                        end)

                        optBtn.MouseLeave:Connect(function()
                            if Dropdown.Value ~= opt then
                                Tween(optBtn, {BackgroundTransparency = 1, TextColor3 = MatchaUI.Theme.TextDark}, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            end
                        end)

                        optBtn.MouseButton1Click:Connect(function()
                            Dropdown:Set(opt)
                            Dropdown:Toggle(false)
                        end)
                    end
                end

                function Dropdown:Toggle(state)
                    if state == nil then
                        Dropdown.Open = not Dropdown.Open
                    else
                        Dropdown.Open = state
                    end

                    if Dropdown.Open then
                        if Window.ActiveDropdown and Window.ActiveDropdown ~= Dropdown then
                            Window.ActiveDropdown:Toggle(false)
                        end
                        Window.ActiveDropdown = Dropdown

                        RefreshList()
                        local p = MainBox.AbsolutePosition
                        local s = MainBox.AbsoluteSize
                        local count = #Dropdown.Options
                        local targetHeight = math.clamp(count * 24 + 8, 28, 140)

                        DropList.Position = UDim2.new(0, p.X, 0, p.Y + s.Y + 3)
                        DropList.Size = UDim2.new(0, s.X, 0, 0)
                        DropList.BackgroundTransparency = 0.5
                        DropList.Visible = true

                        Tween(DropList, {Size = UDim2.new(0, s.X, 0, targetHeight), BackgroundTransparency = 0}, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                        Tween(Arrow, {Rotation = 180, TextColor3 = Window.Accent}, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                        Tween(SelectedLabel, {TextColor3 = Window.Accent}, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                    else
                        if Window.ActiveDropdown == Dropdown then
                            Window.ActiveDropdown = nil
                        end
                        local tw = Tween(DropList, {Size = UDim2.new(0, MainBox.AbsoluteSize.X, 0, 0), BackgroundTransparency = 1}, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                        Tween(Arrow, {Rotation = 0, TextColor3 = MatchaUI.Theme.TextMuted}, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                        Tween(SelectedLabel, {TextColor3 = MatchaUI.Theme.Text}, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                        tw.Completed:Connect(function()
                            if not Dropdown.Open then DropList.Visible = false end
                        end)
                    end
                end

                MainFrame:GetPropertyChangedSignal("Position"):Connect(function()
                    if Dropdown.Open then
                        local p = MainBox.AbsolutePosition
                        local s = MainBox.AbsoluteSize
                        DropList.Position = UDim2.new(0, p.X, 0, p.Y + s.Y + 3)
                        DropList.Size = UDim2.new(0, s.X, 0, DropList.AbsoluteSize.Y)
                    end
                end)

                CardFrame:GetPropertyChangedSignal("Visible"):Connect(function()
                    if not CardFrame.Visible and Dropdown.Open then
                        Dropdown:Toggle(false)
                    end
                end)

                MainBox.AncestryChanged:Connect(function()
                    if not MainBox:IsDescendantOf(game) then
                        DropList:Destroy()
                    end
                end)

                MainBox.MouseButton1Click:Connect(function()
                    Dropdown:Toggle()
                end)

                function Dropdown.Set(self, opt)
                    if opt == nil and type(self) ~= "table" then opt = self end
                    Dropdown.Value = opt
                    SelectedLabel.Text = tostring(opt)
                    RefreshList()
                    task.spawn(callback, opt)
                end
                Dropdown.SetValue = Dropdown.Set

                function Dropdown:Refresh(newOptions)
                    Dropdown.Options = newOptions or {}
                    RefreshList()
                end

                RefreshList()
                return Dropdown
            end

            function Card:AddLabel(text)
                local Label = Instance.new("TextLabel")
                Label.Name = "Label_" .. text
                Label.Size = UDim2.new(1, 0, 0, 18)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.GothamBold
                Label.Text = text
                Label.TextColor3 = MatchaUI.Theme.TextDark
                Label.TextSize = 10
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = ItemsContainer
                return Label
            end

            function Card:AddButton(btnConfig)
                btnConfig = btnConfig or {}
                local name = btnConfig.Name or "Button"
                local callback = btnConfig.Callback or function() end

                local Btn = {}

                local BtnFrame = Instance.new("TextButton")
                BtnFrame.Name = "Button_" .. name
                BtnFrame.Size = UDim2.new(1, 0, 0, 24)
                BtnFrame.BackgroundColor3 = MatchaUI.Theme.Element
                BtnFrame.Font = Enum.Font.GothamBold
                BtnFrame.Text = name
                BtnFrame.TextColor3 = MatchaUI.Theme.Text
                BtnFrame.TextSize = 11
                BtnFrame.AutoButtonColor = false
                BtnFrame.Parent = ItemsContainer

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = BtnFrame

                local Stroke = Instance.new("UIStroke")
                Stroke.Color = MatchaUI.Theme.Border
                Stroke.Thickness = 1
                Stroke.Parent = BtnFrame

                BtnFrame.MouseEnter:Connect(function()
                    Tween(BtnFrame, {BackgroundColor3 = MatchaUI.Theme.ElementHover}, 0.15)
                    Tween(Stroke, {Color = Window.Accent}, 0.15)
                end)

                BtnFrame.MouseLeave:Connect(function()
                    Tween(BtnFrame, {BackgroundColor3 = MatchaUI.Theme.Element}, 0.15)
                    Tween(Stroke, {Color = MatchaUI.Theme.Border}, 0.15)
                end)

                BtnFrame.MouseButton1Click:Connect(function()
                    task.spawn(callback)
                end)

                return Btn
            end

            function Card:AddColorPicker(cpConfig)
                cpConfig = cpConfig or {}
                local name = cpConfig.Name or "Color"
                local default = cpConfig.Default or Window.Accent
                local callback = cpConfig.Callback or function() end
                local currentColor = default
                local isPickerOpen = false

                local ColorPicker = { Value = default }
                local flag = cpConfig.Flag or name
                Window.Flags[flag] = ColorPicker
                Window.Options[flag] = ColorPicker
                MatchaUI.Flags[flag] = ColorPicker
                MatchaUI.Options[flag] = ColorPicker

                function ColorPicker.Get(self)
                    return ColorPicker.Value
                end
                ColorPicker.GetValue = ColorPicker.Get

                local currentHue, currentSat, currentVal = Color3.toHSV(default)

                local ColorPickerRow = Instance.new("Frame")
                ColorPickerRow.Name = "ColorPicker_" .. name
                ColorPickerRow.Size = UDim2.new(1, 0, 0, 22)
                ColorPickerRow.AutomaticSize = Enum.AutomaticSize.Y
                ColorPickerRow.BackgroundTransparency = 1
                ColorPickerRow.Parent = ItemsContainer

                local HeaderRow = Instance.new("Frame")
                HeaderRow.Name = "HeaderRow"
                HeaderRow.Size = UDim2.new(1, 0, 0, 22)
                HeaderRow.BackgroundTransparency = 1
                HeaderRow.Parent = ColorPickerRow

                local Title = Instance.new("TextLabel")
                Title.Name = "Title"
                Title.Size = UDim2.new(1, -95, 1, 0)
                Title.Position = UDim2.new(0, 0, 0, 0)
                Title.BackgroundTransparency = 1
                Title.Font = Enum.Font.Gotham
                Title.Text = name
                Title.TextColor3 = MatchaUI.Theme.Text
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.Parent = HeaderRow

                local SwatchHolder = Instance.new("Frame")
                SwatchHolder.Name = "SwatchHolder"
                SwatchHolder.Size = UDim2.new(0, 90, 1, 0)
                SwatchHolder.Position = UDim2.new(1, -90, 0, 0)
                SwatchHolder.BackgroundTransparency = 1
                SwatchHolder.Parent = HeaderRow

                local SwatchBtn = Instance.new("TextButton")
                SwatchBtn.Name = "SwatchBtn"
                SwatchBtn.Size = UDim2.new(0, 16, 0, 16)
                SwatchBtn.Position = UDim2.new(1, -16, 0.5, -8)
                SwatchBtn.BackgroundColor3 = currentColor
                SwatchBtn.Text = ""
                SwatchBtn.AutoButtonColor = false
                SwatchBtn.Parent = SwatchHolder

                local SwatchCorner = Instance.new("UICorner")
                SwatchCorner.CornerRadius = UDim.new(0, 4)
                SwatchCorner.Parent = SwatchBtn

                local SwatchStroke = Instance.new("UIStroke")
                SwatchStroke.Color = MatchaUI.Theme.Border
                SwatchStroke.Thickness = 1.2
                SwatchStroke.Parent = SwatchBtn

                local HexLabel = Instance.new("TextLabel")
                HexLabel.Name = "HexLabel"
                HexLabel.Size = UDim2.new(1, -22, 1, 0)
                HexLabel.Position = UDim2.new(0, 0, 0, 0)
                HexLabel.BackgroundTransparency = 1
                HexLabel.Text = "#" .. currentColor:ToHex():upper()
                HexLabel.Font = Enum.Font.GothamBold
                HexLabel.TextSize = 10
                HexLabel.TextColor3 = MatchaUI.Theme.TextDark
                HexLabel.TextXAlignment = Enum.TextXAlignment.Right
                HexLabel.Parent = SwatchHolder

                local PickerPanel = Instance.new("Frame")
                PickerPanel.Name = "PickerPanel"
                PickerPanel.Size = UDim2.new(1, 0, 0, 0)
                PickerPanel.Position = UDim2.new(0, 0, 0, 24)
                PickerPanel.BackgroundColor3 = MatchaUI.Theme.Element
                PickerPanel.BorderSizePixel = 0
                PickerPanel.ClipsDescendants = true
                PickerPanel.Visible = false
                PickerPanel.Parent = ColorPickerRow

                local PanelCorner = Instance.new("UICorner")
                PanelCorner.CornerRadius = UDim.new(0, 6)
                PanelCorner.Parent = PickerPanel

                local PanelStroke = Instance.new("UIStroke")
                PanelStroke.Color = MatchaUI.Theme.Border
                PanelStroke.Thickness = 1
                PanelStroke.Parent = PickerPanel

                local PanelPadding = Instance.new("UIPadding")
                PanelPadding.PaddingTop = UDim.new(0, 6)
                PanelPadding.PaddingBottom = UDim.new(0, 6)
                PanelPadding.PaddingLeft = UDim.new(0, 6)
                PanelPadding.PaddingRight = UDim.new(0, 6)
                PanelPadding.Parent = PickerPanel

                local Wheel = Instance.new("ImageButton")
                Wheel.Name = "ColorWheel"
                Wheel.Size = UDim2.new(0, 78, 0, 78)
                Wheel.Position = UDim2.new(0, 0, 0, 0)
                Wheel.BackgroundTransparency = 1
                Wheel.Image = "rbxassetid://6020299385"
                Wheel.AutoButtonColor = false
                Wheel.Parent = PickerPanel

                local WheelCorner = Instance.new("UICorner")
                WheelCorner.CornerRadius = UDim.new(1, 0)
                WheelCorner.Parent = Wheel

                local WheelStroke = Instance.new("UIStroke")
                WheelStroke.Color = MatchaUI.Theme.BorderActive
                WheelStroke.Thickness = 1
                WheelStroke.Parent = Wheel

                local WheelDot = Instance.new("Frame")
                WheelDot.Name = "Dot"
                WheelDot.Size = UDim2.new(0, 10, 0, 10)
                WheelDot.AnchorPoint = Vector2.new(0.5, 0.5)
                WheelDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                WheelDot.BorderSizePixel = 0
                WheelDot.Active = false
                WheelDot.Parent = Wheel

                local DotCorner = Instance.new("UICorner")
                DotCorner.CornerRadius = UDim.new(1, 0)
                DotCorner.Parent = WheelDot

                local DotStroke = Instance.new("UIStroke")
                DotStroke.Color = Color3.fromRGB(0, 0, 0)
                DotStroke.Thickness = 1.5
                DotStroke.Parent = WheelDot

                local RightControls = Instance.new("Frame")
                RightControls.Name = "RightControls"
                RightControls.Size = UDim2.new(1, -86, 0, 78)
                RightControls.Position = UDim2.new(0, 86, 0, 0)
                RightControls.BackgroundTransparency = 1
                RightControls.Parent = PickerPanel

                local RightLayout = Instance.new("UIListLayout")
                RightLayout.Padding = UDim.new(0, 5)
                RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
                RightLayout.Parent = RightControls

                local SwatchGrid = Instance.new("Frame")
                SwatchGrid.Name = "SwatchGrid"
                SwatchGrid.Size = UDim2.new(1, 0, 0, 14)
                SwatchGrid.BackgroundTransparency = 1
                SwatchGrid.Parent = RightControls

                local GridLay = Instance.new("UIListLayout")
                GridLay.FillDirection = Enum.FillDirection.Horizontal
                GridLay.Padding = UDim.new(0, 4)
                GridLay.Parent = SwatchGrid

                local QuickColors = {
                    Color3.fromRGB(255, 85, 136),
                    Color3.fromRGB(80, 230, 150),
                    Color3.fromRGB(0, 229, 255),
                    Color3.fromRGB(155, 90, 255),
                    Color3.fromRGB(255, 45, 75),
                    Color3.fromRGB(255, 180, 35),
                    Color3.fromRGB(255, 255, 255),
                    Color3.fromRGB(25, 28, 36)
                }

                local ValRow = Instance.new("Frame")
                ValRow.Name = "ValRow"
                ValRow.Size = UDim2.new(1, 0, 0, 18)
                ValRow.BackgroundTransparency = 1
                ValRow.Parent = RightControls

                local ValLabel = Instance.new("TextLabel")
                ValLabel.Size = UDim2.new(0, 34, 1, 0)
                ValLabel.BackgroundTransparency = 1
                ValLabel.Text = "Light"
                ValLabel.Font = Enum.Font.Gotham
                ValLabel.TextSize = 9
                ValLabel.TextColor3 = MatchaUI.Theme.TextMuted
                ValLabel.TextXAlignment = Enum.TextXAlignment.Left
                ValLabel.Parent = ValRow

                local ValTrack = Instance.new("TextButton")
                ValTrack.Name = "ValTrack"
                ValTrack.Size = UDim2.new(1, -38, 0, 8)
                ValTrack.Position = UDim2.new(0, 38, 0.5, -4)
                ValTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ValTrack.Text = ""
                ValTrack.AutoButtonColor = false
                ValTrack.Parent = ValRow

                local ValCorner = Instance.new("UICorner")
                ValCorner.CornerRadius = UDim.new(1, 0)
                ValCorner.Parent = ValTrack

                local ValGrad = Instance.new("UIGradient")
                ValGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                    ColorSequenceKeypoint.new(1, Color3.fromHSV(currentHue, currentSat, 1))
                })
                ValGrad.Parent = ValTrack

                local ValThumb = Instance.new("Frame")
                ValThumb.Name = "ValThumb"
                ValThumb.Size = UDim2.new(0, 10, 0, 10)
                ValThumb.AnchorPoint = Vector2.new(0.5, 0.5)
                ValThumb.Position = UDim2.new(currentVal, 0, 0.5, 0)
                ValThumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ValThumb.BorderSizePixel = 0
                ValThumb.Parent = ValTrack

                local ValThumbCorner = Instance.new("UICorner")
                ValThumbCorner.CornerRadius = UDim.new(1, 0)
                ValThumbCorner.Parent = ValThumb

                local ValThumbStroke = Instance.new("UIStroke")
                ValThumbStroke.Color = Color3.fromRGB(0, 0, 0)
                ValThumbStroke.Thickness = 1
                ValThumbStroke.Parent = ValThumb

                local PreviewBar = Instance.new("Frame")
                PreviewBar.Name = "PreviewBar"
                PreviewBar.Size = UDim2.new(1, 0, 0, 20)
                PreviewBar.BackgroundColor3 = currentColor
                PreviewBar.BorderSizePixel = 0
                PreviewBar.Parent = RightControls

                local PreviewCorner = Instance.new("UICorner")
                PreviewCorner.CornerRadius = UDim.new(0, 4)
                PreviewCorner.Parent = PreviewBar

                local PreviewStroke = Instance.new("UIStroke")
                PreviewStroke.Color = MatchaUI.Theme.Border
                PreviewStroke.Thickness = 1
                PreviewStroke.Parent = PreviewBar

                local PreviewHex = Instance.new("TextLabel")
                PreviewHex.Name = "PreviewHex"
                PreviewHex.Size = UDim2.new(1, 0, 1, 0)
                PreviewHex.BackgroundTransparency = 1
                PreviewHex.Text = "#" .. currentColor:ToHex():upper()
                PreviewHex.Font = Enum.Font.GothamBold
                PreviewHex.TextSize = 10
                PreviewHex.TextColor3 = (currentVal > 0.5) and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
                PreviewHex.Parent = PreviewBar

                local function UpdateDotPosition()
                    local radius = ((Wheel.AbsoluteSize.X > 0 and Wheel.AbsoluteSize.X or 78) / 2)
                    local dotAngle = math.pi - (currentHue * math.pi * 2)
                    local clampedDist = currentSat * radius
                    local dotX = radius + math.cos(dotAngle) * clampedDist
                    local dotY = radius + math.sin(dotAngle) * clampedDist
                    WheelDot.Position = UDim2.new(0, dotX, 0, dotY)
                end

                local function UpdateColor(col, triggerCallback)
                    currentColor = col
                    ColorPicker.Value = col
                    currentHue, currentSat, currentVal = Color3.toHSV(col)
                    SwatchBtn.BackgroundColor3 = currentColor
                    HexLabel.Text = "#" .. currentColor:ToHex():upper()
                    PreviewBar.BackgroundColor3 = currentColor
                    PreviewHex.Text = "#" .. currentColor:ToHex():upper()
                    PreviewHex.TextColor3 = (currentVal > 0.5) and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)

                    ValGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                        ColorSequenceKeypoint.new(1, Color3.fromHSV(currentHue, currentSat, 1))
                    })
                    ValThumb.Position = UDim2.new(currentVal, 0, 0.5, 0)
                    UpdateDotPosition()

                    if triggerCallback ~= false then
                        task.spawn(callback, currentColor)
                    end
                end

                for _, qCol in ipairs(QuickColors) do
                    local QBtn = Instance.new("TextButton")
                    QBtn.Size = UDim2.new(0, 14, 0, 14)
                    QBtn.BackgroundColor3 = qCol
                    QBtn.Text = ""
                    QBtn.AutoButtonColor = false
                    QBtn.Parent = SwatchGrid

                    local QCorner = Instance.new("UICorner")
                    QCorner.CornerRadius = UDim.new(0, 3)
                    QCorner.Parent = QBtn

                    local QStroke = Instance.new("UIStroke")
                    QStroke.Color = MatchaUI.Theme.Border
                    QStroke.Thickness = 1
                    QStroke.Parent = QBtn

                    QBtn.MouseButton1Click:Connect(function()
                        UpdateColor(qCol, true)
                    end)
                end

                local function UpdateFromWheelPos(screenX, screenY)
                    local wheelAbsPos = Wheel.AbsolutePosition
                    local wheelAbsSize = Wheel.AbsoluteSize
                    local radius = (wheelAbsSize.X > 0 and wheelAbsSize.X or 78) / 2
                    local center = wheelAbsPos + Vector2.new(radius, radius)

                    local delta = Vector2.new(screenX, screenY) - center
                    local dist = delta.Magnitude
                    local clampedDist = math.clamp(dist, 0, radius)

                    local dir = (dist > 0) and (delta / dist) or Vector2.new(0, 0)
                    local dotX = radius + dir.X * clampedDist
                    local dotY = radius + dir.Y * clampedDist
                    WheelDot.Position = UDim2.new(0, dotX, 0, dotY)

                    local angle = math.atan2(delta.Y, delta.X)
                    currentHue = ((math.pi - angle) / (math.pi * 2)) % 1
                    currentSat = math.clamp(clampedDist / radius, 0, 1)

                    currentColor = Color3.fromHSV(currentHue, currentSat, currentVal)
                    ColorPicker.Value = currentColor
                    SwatchBtn.BackgroundColor3 = currentColor
                    HexLabel.Text = "#" .. currentColor:ToHex():upper()
                    PreviewBar.BackgroundColor3 = currentColor
                    PreviewHex.Text = "#" .. currentColor:ToHex():upper()
                    PreviewHex.TextColor3 = (currentVal > 0.5) and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)

                    ValGrad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                        ColorSequenceKeypoint.new(1, Color3.fromHSV(currentHue, currentSat, 1))
                    })

                    task.spawn(callback, currentColor)
                end

                local function UpdateFromValPos(screenX)
                    local trackAbsPos = ValTrack.AbsolutePosition
                    local trackAbsSize = ValTrack.AbsoluteSize
                    local width = (trackAbsSize.X > 0 and trackAbsSize.X) or 1
                    local percent = math.clamp((screenX - trackAbsPos.X) / width, 0, 1)
                    currentVal = percent

                    ValThumb.Position = UDim2.new(currentVal, 0, 0.5, 0)

                    currentColor = Color3.fromHSV(currentHue, currentSat, currentVal)
                    ColorPicker.Value = currentColor
                    SwatchBtn.BackgroundColor3 = currentColor
                    HexLabel.Text = "#" .. currentColor:ToHex():upper()
                    PreviewBar.BackgroundColor3 = currentColor
                    PreviewHex.Text = "#" .. currentColor:ToHex():upper()
                    PreviewHex.TextColor3 = (currentVal > 0.5) and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)

                    task.spawn(callback, currentColor)
                end

                local activeWheelInput = nil
                local activeValInput = nil

                Wheel.InputBegan:Connect(function(input)
                    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and input.UserInputState == Enum.UserInputState.Begin then
                        activeWheelInput = input
                        UpdateFromWheelPos(input.Position.X, input.Position.Y)
                    end
                end)

                Wheel.MouseButton1Down:Connect(function(x, y)
                    activeWheelInput = true
                    UpdateFromWheelPos(x, y)
                end)

                ValTrack.InputBegan:Connect(function(input)
                    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and input.UserInputState == Enum.UserInputState.Begin then
                        activeValInput = input
                        UpdateFromValPos(input.Position.X)
                    end
                end)

                ValTrack.MouseButton1Down:Connect(function(x, y)
                    activeValInput = true
                    UpdateFromValPos(x)
                end)

                UserInputService.InputChanged:Connect(function(input)
                    if activeWheelInput and (input == activeWheelInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        UpdateFromWheelPos(input.Position.X, input.Position.Y)
                    elseif activeValInput and (input == activeValInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        UpdateFromValPos(input.Position.X)
                    end
                end)

                UserInputService.InputEnded:Connect(function(input)
                    if activeWheelInput and (input == activeWheelInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                        activeWheelInput = nil
                    end
                    if activeValInput and (input == activeValInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                        activeValInput = nil
                    end
                end)

                local function TogglePicker()
                    isPickerOpen = not isPickerOpen
                    if isPickerOpen then
                        UpdateColor(currentColor, false)
                        PickerPanel.Visible = true
                        Tween(PickerPanel, {Size = UDim2.new(1, 0, 0, 94)}, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                        Tween(SwatchStroke, {Color = Window.Accent}, 0.15)
                    else
                        local tw = Tween(PickerPanel, {Size = UDim2.new(1, 0, 0, 0)}, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                        tw.Completed:Connect(function()
                            if not isPickerOpen then PickerPanel.Visible = false end
                        end)
                        Tween(SwatchStroke, {Color = MatchaUI.Theme.Border}, 0.15)
                    end
                end

                SwatchBtn.MouseButton1Click:Connect(TogglePicker)

                function ColorPicker.Set(self, newColor, triggerCallback)
                    if newColor == nil and typeof(self) == "Color3" then
                        newColor = self
                        triggerCallback = true
                    end
                    if typeof(newColor) == "Color3" then
                        UpdateColor(newColor, triggerCallback ~= false)
                    end
                end
                ColorPicker.SetValue = ColorPicker.Set

                return ColorPicker
            end

            function Card:AddKeybind(keybindConfig)
                keybindConfig = keybindConfig or {}
                local name = keybindConfig.Name or "Keybind"
                local default = ParseKeyCode(keybindConfig.Default) or Enum.KeyCode.Delete
                local callback = keybindConfig.Callback or function() end

                local Keybind = { Value = default, Listening = false }

                local flag = keybindConfig.Flag or name
                Window.Flags[flag] = Keybind
                Window.Options[flag] = Keybind
                MatchaUI.Flags[flag] = Keybind
                MatchaUI.Options[flag] = Keybind

                function Keybind.Get(self)
                    return Keybind.Value
                end
                Keybind.GetValue = Keybind.Get

                local KeyRow = Instance.new("Frame")
                KeyRow.Name = "Keybind_" .. name
                KeyRow.Size = UDim2.new(1, 0, 0, 20)
                KeyRow.BackgroundTransparency = 1
                KeyRow.Parent = ItemsContainer

                local Title = Instance.new("TextLabel")
                Title.Name = "Title"
                Title.Size = UDim2.new(1, -60, 1, 0)
                Title.BackgroundTransparency = 1
                Title.Font = Enum.Font.Gotham
                Title.Text = name
                Title.TextColor3 = MatchaUI.Theme.Text
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.Parent = KeyRow

                local KeyBtn = Instance.new("TextButton")
                KeyBtn.Name = "KeyButton"
                KeyBtn.AutomaticSize = Enum.AutomaticSize.X
                KeyBtn.Size = UDim2.new(0, 40, 0, 16)
                KeyBtn.Position = UDim2.new(1, 0, 0.5, -8)
                KeyBtn.AnchorPoint = Vector2.new(1, 0)
                KeyBtn.BackgroundColor3 = MatchaUI.Theme.Element
                KeyBtn.Font = Enum.Font.GothamBold
                KeyBtn.Text = "[ " .. FormatKey(default) .. " ]"
                KeyBtn.TextColor3 = MatchaUI.Theme.TextDark
                KeyBtn.TextSize = 10
                KeyBtn.AutoButtonColor = false
                KeyBtn.Parent = KeyRow

                local KeyCorner = Instance.new("UICorner")
                KeyCorner.CornerRadius = UDim.new(0, 4)
                KeyCorner.Parent = KeyBtn

                local KeyStroke = Instance.new("UIStroke")
                KeyStroke.Color = MatchaUI.Theme.Border
                KeyStroke.Thickness = 1
                KeyStroke.Parent = KeyBtn

                local KeyPad = Instance.new("UIPadding")
                KeyPad.PaddingLeft = UDim.new(0, 6)
                KeyPad.PaddingRight = UDim.new(0, 6)
                KeyPad.Parent = KeyBtn

                KeyBtn.MouseEnter:Connect(function()
                    if not Keybind.Listening then
                        Tween(KeyBtn, {TextColor3 = MatchaUI.Theme.Text, BackgroundColor3 = MatchaUI.Theme.ElementHover}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(KeyStroke, {Color = MatchaUI.Theme.BorderActive}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                end)
                KeyBtn.MouseLeave:Connect(function()
                    if not Keybind.Listening then
                        Tween(KeyBtn, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        Tween(KeyStroke, {Color = MatchaUI.Theme.Border}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                end)

                KeyBtn.MouseButton1Click:Connect(function()
                    if Keybind.Listening then return end
                    Keybind.Listening = true
                    KeyBtn.Text = "[ ... ]"
                    Tween(KeyStroke, {Color = Window.Accent}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    Tween(KeyBtn, {TextColor3 = Window.Accent, BackgroundColor3 = MatchaUI.Theme.ElementHover}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                    local conn
                    conn = UserInputService.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            if input.KeyCode == Enum.KeyCode.Escape then
                                Keybind.Value = nil
                                KeyBtn.Text = "[ NONE ]"
                            else
                                Keybind.Value = input.KeyCode
                                KeyBtn.Text = "[ " .. FormatKey(input.KeyCode) .. " ]"
                            end
                            conn:Disconnect()
                            Keybind.Listening = false
                            Tween(KeyStroke, {Color = MatchaUI.Theme.Border}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            Tween(KeyBtn, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            task.spawn(callback, Keybind.Value)
                        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                            Keybind.Value = Enum.UserInputType.MouseButton2
                            KeyBtn.Text = "[ RMB ]"
                            conn:Disconnect()
                            Keybind.Listening = false
                            Tween(KeyStroke, {Color = MatchaUI.Theme.Border}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            Tween(KeyBtn, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            task.spawn(callback, Keybind.Value)
                        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                            Keybind.Value = Enum.UserInputType.MouseButton1
                            KeyBtn.Text = "[ LMB ]"
                            conn:Disconnect()
                            Keybind.Listening = false
                            Tween(KeyStroke, {Color = MatchaUI.Theme.Border}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            Tween(KeyBtn, {TextColor3 = MatchaUI.Theme.TextDark, BackgroundColor3 = MatchaUI.Theme.Element}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                            task.spawn(callback, Keybind.Value)
                            if Window.UpdateKeybindList then Window:UpdateKeybindList() end
                        end
                    end)
                end)

                table.insert(Window.RegisteredKeybinds, {
                    Name = name,
                    GetKey = function() return Keybind.Value end,
                    GetState = function() return nil end
                })
                if Window.UpdateKeybindList then Window:UpdateKeybindList() end

                function Keybind.Set(self, newKey)
                    if newKey == nil and type(self) ~= "table" then newKey = self end
                    Keybind.Value = ParseKeyCode(newKey)
                    KeyBtn.Text = "[ " .. FormatKey(Keybind.Value) .. " ]"
                    task.spawn(callback, Keybind.Value)
                    if Window.UpdateKeybindList then Window:UpdateKeybindList() end
                end
                Keybind.SetValue = Keybind.Set

                return Keybind
            end

            function Card:AddTextBox(tbConfig)
                tbConfig = tbConfig or {}
                local name = tbConfig.Name or "Input"
                local placeholder = tbConfig.Placeholder or "Type here..."
                local default = tbConfig.Default or ""
                local callback = tbConfig.Callback or function() end

                local TextBoxObj = { Value = default }
                local flag = tbConfig.Flag or name
                Window.Flags[flag] = TextBoxObj
                Window.Options[flag] = TextBoxObj
                MatchaUI.Flags[flag] = TextBoxObj
                MatchaUI.Options[flag] = TextBoxObj

                function TextBoxObj.Get(self)
                    return TextBoxObj.Value
                end
                TextBoxObj.GetValue = TextBoxObj.Get

                local BoxRow = Instance.new("Frame")
                BoxRow.Name = "Row_" .. name
                BoxRow.Size = UDim2.new(1, 0, 0, 44)
                BoxRow.BackgroundTransparency = 1
                BoxRow.Parent = ItemsContainer

                local Title = Instance.new("TextLabel")
                Title.Name = "Title"
                Title.Size = UDim2.new(1, 0, 0, 16)
                Title.BackgroundTransparency = 1
                Title.Font = Enum.Font.Gotham
                Title.Text = name
                Title.TextColor3 = MatchaUI.Theme.Text
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.Parent = BoxRow

                local Box = Instance.new("TextBox")
                Box.Name = "TextBox"
                Box.Size = UDim2.new(1, 0, 0, 24)
                Box.Position = UDim2.new(0, 0, 0, 18)
                Box.BackgroundColor3 = MatchaUI.Theme.Element
                Box.Font = Enum.Font.Gotham
                Box.Text = default
                Box.PlaceholderText = placeholder
                Box.PlaceholderColor3 = MatchaUI.Theme.TextMuted
                Box.TextColor3 = MatchaUI.Theme.Text
                Box.TextSize = 11
                Box.ClearTextOnFocus = false
                Box.Parent = BoxRow

                local BoxCorner = Instance.new("UICorner")
                BoxCorner.CornerRadius = UDim.new(0, 5)
                BoxCorner.Parent = Box

                local BoxStroke = Instance.new("UIStroke")
                BoxStroke.Color = MatchaUI.Theme.Border
                BoxStroke.Thickness = 1
                BoxStroke.Parent = Box

                local BoxPadding = Instance.new("UIPadding")
                BoxPadding.PaddingLeft = UDim.new(0, 8)
                BoxPadding.PaddingRight = UDim.new(0, 8)
                BoxPadding.Parent = Box

                Box.Focused:Connect(function()
                    Tween(BoxStroke, {Color = Window.Accent}, 0.15)
                end)
                Box.FocusLost:Connect(function(enterPressed)
                    Tween(BoxStroke, {Color = MatchaUI.Theme.Border}, 0.15)
                    TextBoxObj.Value = Box.Text
                    task.spawn(callback, Box.Text, enterPressed)
                end)

                function TextBoxObj.Set(self, val)
                    if val == nil and type(self) ~= "table" then val = self end
                    TextBoxObj.Value = tostring(val or "")
                    Box.Text = tostring(val or "")
                end
                TextBoxObj.SetValue = TextBoxObj.Set

                return TextBoxObj
            end

            return Card
        end

        table.insert(Window.Tabs, Tab)
        if #Window.Tabs == 1 then
            Window:SelectTab(Tab)
        end

        return Tab
    end

    function Window:SelectTab(tab)
        if Window.ActiveDropdown then
            pcall(function()
                Window.ActiveDropdown:Toggle(false)
            end)
            Window.ActiveDropdown = nil
        end

        Window.ActiveTab = tab

        for _, t in ipairs(Window.Tabs) do
            local isCurrent = (t == tab)
            t.Page.Visible = isCurrent

            if isCurrent then
                Tween(t.Button, {
                    BackgroundTransparency = 0,
                    TextColor3 = Color3.fromRGB(255, 255, 255)
                })
                Tween(t.Stroke, {Transparency = 0})
            else
                Tween(t.Button, {
                    BackgroundTransparency = 1,
                    TextColor3 = MatchaUI.Theme.TextDark
                })
                Tween(t.Stroke, {Transparency = 1})
            end
        end
    end

    table.insert(MatchaUI.Windows, Window)
    return Window
end

-- ======================================================================================
-- SAVE MANAGER / CONFIG PROFILES (SEROTONIN / NAMELESS COMPATIBLE)
-- ============================================================================
local function EnsureFolder(folderPath)
    if makefolder and isfolder then
        local parts = string.split(folderPath, "/")
        local current = ""
        for _, part in ipairs(parts) do
            if part ~= "" then
                current = (current == "") and part or (current .. "/" .. part)
                if not isfolder(current) then
                    pcall(function() makefolder(current) end)
                end
            end
        end
    end
end

local SaveManager = {
    Library = MatchaUI,
    Folder = "MatchaConfigs",
    AutoLoadPath = "MatchaConfigs/autoload.txt",
    InMemoryConfigs = {}
}

function SaveManager:SetLibrary(library)
    self.Library = library
end

function SaveManager:SetFolder(folderPath)
    self.Folder = folderPath
    self.AutoLoadPath = folderPath .. "/autoload.txt"
    EnsureFolder(folderPath)
end

function SaveManager:GetConfigs()
    local list = {}
    EnsureFolder(self.Folder)

    if listfiles and isfolder and isfolder(self.Folder) then
        local success, files = pcall(function() return listfiles(self.Folder) end)
        if success and type(files) == "table" then
            for _, f in ipairs(files) do
                local name = f:match("([^/\\]+)%.json$")
                if name then
                    table.insert(list, name)
                end
            end
        end
    else
        for name, _ in pairs(self.InMemoryConfigs) do
            if not name:find("^__") and not table.find(list, name) then
                table.insert(list, name)
            end
        end
    end
    table.sort(list)
    return list
end

function SaveManager:Save(name)
    if not name or name == "" then return false end
    EnsureFolder(self.Folder)

    local lib = self.Library or MatchaUI
    local flags = (lib and lib.Flags) or (lib.ActiveWindow and lib.ActiveWindow.Flags) or {}
    local data = {}

    for flag, ctrl in pairs(flags) do
        if ctrl and ctrl.Get then
            local val = ctrl.Get()
            if typeof(val) == "Color3" then
                data[flag] = { __type = "Color3", R = val.R, G = val.G, B = val.B }
            elseif typeof(val) == "EnumItem" then
                data[flag] = { __type = "EnumItem", EnumType = tostring(val.EnumType), Name = val.Name }
            else
                data[flag] = val
            end
        elseif ctrl and ctrl.Value ~= nil then
            local val = ctrl.Value
            if typeof(val) == "Color3" then
                data[flag] = { __type = "Color3", R = val.R, G = val.G, B = val.B }
            elseif typeof(val) == "EnumItem" then
                data[flag] = { __type = "EnumItem", EnumType = tostring(val.EnumType), Name = val.Name }
            else
                data[flag] = val
            end
        end
    end

    local HttpService = game:GetService("HttpService")
    local jsonStr = HttpService:JSONEncode(data)
    local path = self.Folder .. "/" .. name .. ".json"

    if writefile then
        local success = pcall(function() writefile(path, jsonStr) end)
        if success then
            if lib and lib.Notify then
                lib:Notify({
                    Title = "Config Saved",
                    Content = "Profile '" .. name .. "' saved successfully.",
                    Duration = 2.5,
                    Type = "Success"
                })
            end
            return true
        end
    end

    self.InMemoryConfigs[name] = jsonStr
    if lib and lib.Notify then
        lib:Notify({
            Title = "Config Saved (Memory)",
            Content = "Profile '" .. name .. "' saved in memory.",
            Duration = 2.5,
            Type = "Success"
        })
    end
    return true
end

function SaveManager:Load(name)
    if not name or name == "" then return false end
    EnsureFolder(self.Folder)

    local path = self.Folder .. "/" .. name .. ".json"
    local rawJson = nil

    if isfile and isfile(path) and readfile then
        local success, content = pcall(function() return readfile(path) end)
        if success and content then
            rawJson = content
        end
    elseif self.InMemoryConfigs[name] then
        rawJson = self.InMemoryConfigs[name]
    end

    local lib = self.Library or MatchaUI
    if not rawJson then
        if lib and lib.Notify then
            lib:Notify({
                Title = "Config Not Found",
                Content = "Could not find profile '" .. name .. "'.",
                Duration = 2.5,
                Type = "Error"
            })
        end
        return false
    end

    local HttpService = game:GetService("HttpService")
    local decodeSuccess, data = pcall(function() return HttpService:JSONDecode(rawJson) end)
    if not decodeSuccess or type(data) ~= "table" then
        return false
    end

    local flags = (lib and lib.Flags) or (lib.ActiveWindow and lib.ActiveWindow.Flags) or {}

    for flag, value in pairs(data) do
        local ctrl = flags[flag]
        if ctrl and ctrl.Set then
            pcall(function()
                if type(value) == "table" and value.__type then
                    if value.__type == "Color3" then
                        ctrl.Set(Color3.new(value.R, value.G, value.B))
                    elseif value.__type == "EnumItem" then
                        if value.EnumType == "KeyCode" and Enum.KeyCode[value.Name] then
                            ctrl.Set(Enum.KeyCode[value.Name])
                        elseif value.EnumType == "UserInputType" and Enum.UserInputType[value.Name] then
                            ctrl.Set(Enum.UserInputType[value.Name])
                        end
                    end
                else
                    ctrl.Set(value)
                end
            end)
        end
    end

    if lib and lib.Notify then
        lib:Notify({
            Title = "Config Loaded",
            Content = "Profile '" .. name .. "' loaded successfully.",
            Duration = 2.5,
            Type = "Success"
        })
    end
    return true
end

function SaveManager:Delete(name)
    if not name or name == "" then return false end
    EnsureFolder(self.Folder)

    local path = self.Folder .. "/" .. name .. ".json"
    local removed = false

    if isfile and isfile(path) and delfile then
        local success = pcall(function() delfile(path) end)
        if success then removed = true end
    end

    if self.InMemoryConfigs[name] then
        self.InMemoryConfigs[name] = nil
        removed = true
    end

    local lib = self.Library or MatchaUI
    if removed then
        if lib and lib.Notify then
            lib:Notify({
                Title = "Config Deleted",
                Content = "Profile '" .. name .. "' was removed.",
                Duration = 2.5,
                Type = "Info"
            })
        end
        return true
    end
    return false
end

function SaveManager:SetAutoLoad(name)
    EnsureFolder(self.Folder)
    if name and name ~= "" then
        if writefile then
            pcall(function() writefile(self.AutoLoadPath, name) end)
        end
        self.InMemoryConfigs["__autoload"] = name
        local lib = self.Library or MatchaUI
        if lib and lib.Notify then
            lib:Notify({
                Title = "Auto-Load Set",
                Content = "Default profile set to: " .. name,
                Duration = 2,
                Type = "Info"
            })
        end
    else
        if isfile and isfile(self.AutoLoadPath) and delfile then
            pcall(function() delfile(self.AutoLoadPath) end)
        end
        self.InMemoryConfigs["__autoload"] = nil
    end
end

function SaveManager:GetAutoLoad()
    EnsureFolder(self.Folder)
    if isfile and isfile(self.AutoLoadPath) and readfile then
        local success, res = pcall(function() return readfile(self.AutoLoadPath) end)
        if success and res and res ~= "" then
            return res
        end
    end
    return self.InMemoryConfigs["__autoload"] or nil
end

function SaveManager:AutoLoad()
    local autoName = self:GetAutoLoad()
    if autoName and autoName ~= "" then
        task.spawn(function()
            task.wait(0.5)
            self:Load(autoName)
        end)
    end
end

function SaveManager:ExportToClipboard(name)
    if not name or name == "" then return false end
    EnsureFolder(self.Folder)

    local path = self.Folder .. "/" .. name .. ".json"
    local rawJson = nil

    if isfile and isfile(path) and readfile then
        local success, content = pcall(function() return readfile(path) end)
        if success and content then rawJson = content end
    elseif self.InMemoryConfigs[name] then
        rawJson = self.InMemoryConfigs[name]
    end

    if rawJson then
        if setclipboard then
            setclipboard(rawJson)
            MatchaUI:Notify({
                Title = "Copied to Clipboard",
                Content = "Config profile '" .. name .. "' copied as JSON.",
                Duration = 2.5,
                Type = "Success"
            })
            return true
        else
            MatchaUI:Notify({
                Title = "Clipboard Unavailable",
                Content = "Your executor does not support setclipboard.",
                Duration = 2.5,
                Type = "Error"
            })
        end
    end
    return false
end

function SaveManager:ImportFromClipboard(name)
    if not name or name == "" then return false end
    if not getclipboard then
        MatchaUI:Notify({
            Title = "Clipboard Unavailable",
            Content = "Your executor does not support getclipboard.",
            Duration = 2.5,
            Type = "Error"
        })
        return false
    end

    local clip = getclipboard()
    if not clip or clip == "" then return false end

    local HttpService = game:GetService("HttpService")
    local ok, data = pcall(function() return HttpService:JSONDecode(clip) end)
    if not ok or type(data) ~= "table" then
        MatchaUI:Notify({
            Title = "Import Failed",
            Content = "Clipboard does not contain valid config JSON.",
            Duration = 2.5,
            Type = "Error"
        })
        return false
    end

    EnsureFolder(self.Folder)
    local path = self.Folder .. "/" .. name .. ".json"
    if writefile then
        pcall(function() writefile(path, clip) end)
    end
    self.InMemoryConfigs[name] = clip

    MatchaUI:Notify({
        Title = "Config Imported",
        Content = "Imported '" .. name .. "' from clipboard successfully.",
        Duration = 2.5,
        Type = "Success"
    })
    return true
end

function SaveManager:BuildConfigCard(Card, Window)
    local configNameInput = "Default"
    Card:AddTextBox({
        Name = "Profile Name",
        Placeholder = "Enter config name...",
        Default = configNameInput,
        Callback = function(val)
            configNameInput = val
        end
    })

    local configList = self:GetConfigs()
    local selectedConfig = configList[1] or "Default"

    local ConfigDropdown

    Card:AddButton({
        Name = "Create / Save Config",
        Callback = function()
            if configNameInput and configNameInput ~= "" then
                self:Save(configNameInput)
                if ConfigDropdown and ConfigDropdown.Refresh then
                    local updated = self:GetConfigs()
                    ConfigDropdown:Refresh((#updated > 0) and updated or {"Default"})
                end
            end
        end
    })

    ConfigDropdown = Card:AddDropdown({
        Name = "Select Saved Config",
        Options = (#configList > 0) and configList or {"Default"},
        Default = selectedConfig,
        Callback = function(v)
            selectedConfig = v
        end
    })

    Card:AddButton({
        Name = "Load Selected Config",
        Callback = function()
            if selectedConfig and selectedConfig ~= "" then
                self:Load(selectedConfig)
            end
        end
    })

    Card:AddButton({
        Name = "Overwrite / Save Selected",
        Callback = function()
            if selectedConfig and selectedConfig ~= "" then
                self:Save(selectedConfig)
            end
        end
    })

    Card:AddButton({
        Name = "Delete Selected Config",
        Callback = function()
            if selectedConfig and selectedConfig ~= "" then
                self:Delete(selectedConfig)
                if ConfigDropdown and ConfigDropdown.Refresh then
                    local updated = self:GetConfigs()
                    ConfigDropdown:Refresh((#updated > 0) and updated or {"Default"})
                end
            end
        end
    })

    Card:AddButton({
        Name = "Refresh Config List",
        Callback = function()
            if ConfigDropdown and ConfigDropdown.Refresh then
                local updated = self:GetConfigs()
                ConfigDropdown:Refresh((#updated > 0) and updated or {"Default"})
                MatchaUI:Notify({
                    Title = "Configs Refreshed",
                    Content = "Configuration profiles list updated.",
                    Duration = 1.8,
                    Type = "Info"
                })
            end
        end
    })

    Card:AddButton({
        Name = "Export Config to Clipboard",
        Callback = function()
            if selectedConfig and selectedConfig ~= "" then
                self:ExportToClipboard(selectedConfig)
            end
        end
    })

    Card:AddButton({
        Name = "Import Config from Clipboard",
        Callback = function()
            if configNameInput and configNameInput ~= "" then
                self:ImportFromClipboard(configNameInput)
                if ConfigDropdown and ConfigDropdown.Refresh then
                    local updated = self:GetConfigs()
                    ConfigDropdown:Refresh((#updated > 0) and updated or {"Default"})
                end
            end
        end
    })

    local autoProfile = self:GetAutoLoad()
    Card:AddToggle({
        Name = "Set as Auto-Load on Startup",
        Default = (autoProfile == selectedConfig and selectedConfig ~= ""),
        Callback = function(state)
            if state then
                self:SetAutoLoad(selectedConfig)
            else
                self:SetAutoLoad(nil)
            end
        end
    })
end

SaveManager.BuildConfigSection = SaveManager.BuildConfigCard
MatchaUI.SaveManager = SaveManager

-- ============================================================================
-- THEME MANAGER (GRANULAR CONTROLS & PALETTES)
-- ============================================================================
local ThemeManager = {
    Folder = "MatchaThemes",
    CustomThemes = {},
    Library = MatchaUI
}

function ThemeManager:SetFolder(f)
    self.Folder = f
    EnsureFolder(f)
end

function ThemeManager:GetCustomThemes()
    local list = {}
    EnsureFolder(self.Folder)
    if listfiles and isfolder and isfolder(self.Folder) then
        local success, files = pcall(function() return listfiles(self.Folder) end)
        if success and type(files) == "table" then
            for _, f in ipairs(files) do
                local name = f:match("([^/\\]+)%.json$")
                if name then
                    table.insert(list, name)
                end
            end
        end
    end
    for name, _ in pairs(self.CustomThemes) do
        if not table.find(list, name) then
            table.insert(list, name)
        end
    end
    table.sort(list)
    return list
end

function ThemeManager:SaveCustomTheme(name)
    if not name or name == "" then return false end
    EnsureFolder(self.Folder)

    local payload = {
        Name = name,
        Colors = {
            Accent = { R = math.floor(MatchaUI.Theme.Accent.R * 255), G = math.floor(MatchaUI.Theme.Accent.G * 255), B = math.floor(MatchaUI.Theme.Accent.B * 255) },
            Main = { R = math.floor(MatchaUI.Theme.Main.R * 255), G = math.floor(MatchaUI.Theme.Main.G * 255), B = math.floor(MatchaUI.Theme.Main.B * 255) },
            Card = { R = math.floor(MatchaUI.Theme.Card.R * 255), G = math.floor(MatchaUI.Theme.Card.G * 255), B = math.floor(MatchaUI.Theme.Card.B * 255) },
            NavBar = { R = math.floor(MatchaUI.Theme.NavBar.R * 255), G = math.floor(MatchaUI.Theme.NavBar.G * 255), B = math.floor(MatchaUI.Theme.NavBar.B * 255) },
            Border = { R = math.floor(MatchaUI.Theme.Border.R * 255), G = math.floor(MatchaUI.Theme.Border.G * 255), B = math.floor(MatchaUI.Theme.Border.B * 255) },
            Element = { R = math.floor(MatchaUI.Theme.Element.R * 255), G = math.floor(MatchaUI.Theme.Element.G * 255), B = math.floor(MatchaUI.Theme.Element.B * 255) },
            Text = { R = math.floor(MatchaUI.Theme.Text.R * 255), G = math.floor(MatchaUI.Theme.Text.R * 255), B = math.floor(MatchaUI.Theme.Text.B * 255) },
            TextDark = { R = math.floor(MatchaUI.Theme.TextDark.R * 255), G = math.floor(MatchaUI.Theme.TextDark.G * 255), B = math.floor(MatchaUI.Theme.TextDark.B * 255) },
        }
    }

    local HttpService = game:GetService("HttpService")
    local jsonStr = HttpService:JSONEncode(payload)
    local path = self.Folder .. "/" .. name .. ".json"

    if writefile then
        pcall(function() writefile(path, jsonStr) end)
    end
    self.CustomThemes[name] = payload

    MatchaUI:Notify({
        Title = "Theme Saved",
        Content = "Custom theme '" .. name .. "' saved successfully.",
        Duration = 2.5,
        Type = "Success"
    })
    return true
end

function ThemeManager:LoadCustomThemeData(name)
    local path = self.Folder .. "/" .. name .. ".json"
    local rawJson = nil
    if isfile and isfile(path) and readfile then
        local success, content = pcall(function() return readfile(path) end)
        if success and content then rawJson = content end
    end

    local HttpService = game:GetService("HttpService")
    local data = nil
    if rawJson then
        local ok, res = pcall(function() return HttpService:JSONDecode(rawJson) end)
        if ok then data = res end
    end

    if not data and self.CustomThemes[name] then
        data = self.CustomThemes[name]
    end

    if data and data.Colors then
        local themeData = { Name = name }
        for colKey, rgb in pairs(data.Colors) do
            themeData[colKey] = Color3.fromRGB(rgb.R or 255, rgb.G or 255, rgb.B or 255)
        end
        return themeData
    end
    return nil
end

function ThemeManager:DeleteCustomTheme(name)
    local path = self.Folder .. "/" .. name .. ".json"
    if isfile and isfile(path) and delfile then
        pcall(function() delfile(path) end)
    end
    self.CustomThemes[name] = nil
    MatchaUI:Notify({
        Title = "Theme Deleted",
        Content = "Removed custom theme '" .. name .. "'.",
        Duration = 2,
        Type = "Info"
    })
    return true
end

function ThemeManager:BuildThemeCard(Card, Window)
    Card:AddDropdown({
        Name = "Preset Themes",
        Options = MatchaUI.ThemeNames,
        Default = "Matcha Pink",
        Callback = function(themeName)
            Window:SetTheme(themeName)
            MatchaUI:Notify({
                Title = "Theme Applied",
                Content = "Loaded theme: " .. themeName,
                Duration = 2,
                Type = "Success"
            })
        end
    })

    Card:AddSlider({
        Name = "Menu Transparency",
        Min = 0,
        Max = 80,
        Default = 0,
        Suffix = "%",
        Callback = function(val)
            Window:SetTransparency(val / 100)
        end
    })

    Card:AddSlider({
        Name = "Card Transparency",
        Min = 0,
        Max = 100,
        Default = math.floor((Window.CardTransparency or 0) * 100),
        Suffix = "%",
        Callback = function(val)
            Window:SetCardTransparency(val / 100)
        end
    })

    Card:AddDropdown({
        Name = "UI Font Family",
        Options = MatchaUI.FontNames,
        Default = "Gotham",
        Callback = function(fontName)
            Window:SetFont(fontName)
            MatchaUI:Notify({
                Title = "Font Applied",
                Content = "UI Font set to: " .. fontName,
                Duration = 2,
                Type = "Info"
            })
        end
    })

    local AccentPicker = Card:AddColorPicker({
        Name = "Accent Highlight",
        Default = MatchaUI.Theme.Accent,
        Callback = function(color)
            Window:SetColor("Accent", color)
        end
    })

    local MainPicker = Card:AddColorPicker({
        Name = "Menu Background",
        Default = MatchaUI.Theme.Main,
        Callback = function(color)
            Window:SetColor("Main", color)
        end
    })

    local CardPicker = Card:AddColorPicker({
        Name = "Cards Background",
        Default = MatchaUI.Theme.Card,
        Callback = function(color)
            Window:SetColor("Card", color)
        end
    })

    local NavPicker = Card:AddColorPicker({
        Name = "Navbar & Headers",
        Default = MatchaUI.Theme.NavBar,
        Callback = function(color)
            Window:SetColor("NavBar", color)
            Window:SetColor("CardHeader", color)
        end
    })

    local BorderPicker = Card:AddColorPicker({
        Name = "Borders & Outlines",
        Default = MatchaUI.Theme.Border,
        Callback = function(color)
            Window:SetColor("Border", color)
        end
    })

    local TextPicker = Card:AddColorPicker({
        Name = "Main Text Color",
        Default = MatchaUI.Theme.Text,
        Callback = function(color)
            Window:SetColor("Text", color)
        end
    })

    local TextDarkPicker = Card:AddColorPicker({
        Name = "Muted Text Color",
        Default = MatchaUI.Theme.TextDark,
        Callback = function(color)
            Window:SetColor("TextDark", color)
        end
    })

    local ElementPicker = Card:AddColorPicker({
        Name = "Controls Background",
        Default = MatchaUI.Theme.Element,
        Callback = function(color)
            Window:SetColor("Element", color)
        end
    })

    -- Auto-Sync ColorPickers when any Theme Preset is loaded
    table.insert(Window.ThemeSubscribers, function(theme)
        if AccentPicker and theme.Accent then AccentPicker:SetValue(theme.Accent, false) end
        if MainPicker and theme.Main then MainPicker:SetValue(theme.Main, false) end
        if CardPicker and theme.Card then CardPicker:SetValue(theme.Card, false) end
        if NavPicker and theme.NavBar then NavPicker:SetValue(theme.NavBar, false) end
        if BorderPicker and theme.Border then BorderPicker:SetValue(theme.Border, false) end
        if TextPicker and theme.Text then TextPicker:SetValue(theme.Text, false) end
        if TextDarkPicker and theme.TextDark then TextDarkPicker:SetValue(theme.TextDark, false) end
        if ElementPicker and theme.Element then ElementPicker:SetValue(theme.Element, false) end
    end)

    local customThemeInput = "MyCustomTheme"
    Card:AddTextBox({
        Name = "Custom Theme Name",
        Placeholder = "Enter theme name...",
        Default = customThemeInput,
        Callback = function(val)
            customThemeInput = val
        end
    })

    local customThemesList = self:GetCustomThemes()
    local selectedCustomTheme = customThemesList[1] or "None"

    local CustomThemeDropdown = Card:AddDropdown({
        Name = "Saved Custom Themes",
        Options = (#customThemesList > 0) and customThemesList or {"None"},
        Default = selectedCustomTheme,
        Callback = function(val)
            selectedCustomTheme = val
        end
    })

    Card:AddButton({
        Name = "Save Custom Theme",
        Callback = function()
            if customThemeInput and customThemeInput ~= "" then
                self:SaveCustomTheme(customThemeInput)
                local updated = self:GetCustomThemes()
                CustomThemeDropdown:Refresh((#updated > 0) and updated or {"None"})
            end
        end
    })

    Card:AddButton({
        Name = "Load Custom Theme",
        Callback = function()
            if selectedCustomTheme and selectedCustomTheme ~= "None" then
                Window:SetTheme(selectedCustomTheme)
                MatchaUI:Notify({
                    Title = "Custom Theme Loaded",
                    Content = "Applied custom theme '" .. selectedCustomTheme .. "'.",
                    Duration = 2,
                    Type = "Success"
                })
            end
        end
    })

    Card:AddButton({
        Name = "Delete Custom Theme",
        Callback = function()
            if selectedCustomTheme and selectedCustomTheme ~= "None" then
                self:DeleteCustomTheme(selectedCustomTheme)
                local updated = self:GetCustomThemes()
                CustomThemeDropdown:Refresh((#updated > 0) and updated or {"None"})
            end
        end
    })



    Card:AddKeybind({
        Name = "Menu Toggle Key",
        Default = Window.Keybind or Enum.KeyCode.RightControl,
        Callback = function(key)
            Window.Keybind = key
            MatchaUI:Notify({
                Title = "Keybind Changed",
                Content = "Menu toggle set to: " .. tostring(key),
                Duration = 2,
                Type = "Info"
            })
        end
    })



    Card:AddButton({
        Name = "Unload Menu",
        Callback = function()
            if Window.ScreenGui then
                Window.ScreenGui:Destroy()
            end
        end
    })
end
MatchaUI.ThemeManager = ThemeManager

-- MatchaUI Library loaded (no early return)
-- ==================== MATCHA SCRIPT FEATURES ====================

-- ==================== SERVICES ====================
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local camera = workspace.CurrentCamera
local RS = game:GetService("ReplicatedStorage")

local SilentAimModule

-- ==================== VSKILL & DAMAGE STATE ====================
local sharkZActive, vActive, cursedZActive = false, false, false
local rightTouchActive = false
local damageDetected = false
local isBunnyHopping = false

-- ==================== LOADERS AHK ====================
local ahk_soru_loaded = false
local function UnloadAHKsoru()
    ahk_soru_loaded = false
    _G.MatchaAHKRunning = nil
    pcall(function()
        local containers = {lp:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}
        for _, parent in ipairs(containers) do
            if parent then
                for _, child in pairs(parent:GetChildren()) do
                    if child.Name:find("AHK_Soru") or child.Name:find("Matcha_AHK_Soru") then
                        child:Destroy()
                    end
                end
            end
        end
    end)
    MatchaUI:Notify({ Title = "Matcha", Content = "Script disabled!", Duration = 3 })
end

local function LoadAHKsoru()
    _G.MatchaAHKRunning = nil
    ahk_soru_loaded = false
    local success, err = pcall(function()
        local script_code = game:HttpGet("https://raw.githubusercontent.com/sykq0/Namelesssoru/refs/heads/main/ahk.lua")
        loadstring(script_code)()
    end)
    if success then
        ahk_soru_loaded = true
        MatchaUI:Notify({ Title = "Matcha", Content = "Script loaded!", Duration = 3 })
    else
        MatchaUI:Notify({ Title = "Matcha", Content = "Loading error.", Duration = 3, Type = "Error" })
    end
end

local ahk_combo_script_loaded = false
local function UnloadAHKComboScript()
    ahk_combo_script_loaded = false
    _G.MatchaComboRunning = nil
    pcall(function()
        local containers = {lp:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}
        for _, parent in ipairs(containers) do
            if parent then
                for _, child in pairs(parent:GetChildren()) do
                    if child.Name:find("AHK_Combo") or child.Name:find("Matcha_AHK_Combo") then
                        child:Destroy()
                    end
                end
            end
        end
    end)
    MatchaUI:Notify({ Title = "Matcha", Content = "Script disabled!", Duration = 3 })
end

local function LoadAHKComboScript()
    _G.MatchaComboRunning = nil
    ahk_combo_script_loaded = false
    local success, err = pcall(function()
        local script_code = game:HttpGet("https://raw.githubusercontent.com/sykq0/Namelesssoru/refs/heads/main/fetched-1.lua")
        loadstring(script_code)()
    end)
    if success then
        ahk_combo_script_loaded = true
        MatchaUI:Notify({ Title = "Matcha", Content = "Script loaded!", Duration = 3 })
    else
        MatchaUI:Notify({ Title = "Matcha", Content = "Loading error.", Duration = 3, Type = "Error" })
    end
end



-- ==================== DAMAGE MONITOR ====================
local function watchDamageCounter()
    task.spawn(function()
        while true do
            local gui = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("Main")
            local dmgCounter = gui and gui:FindFirstChild("DmgCounter")
            local dmgTextLabel = dmgCounter and dmgCounter:FindFirstChild("Text")
            
            if dmgTextLabel then
                dmgTextLabel:GetPropertyChangedSignal("Text"):Connect(function()
                    local dmgText = tonumber(dmgTextLabel.Text) or 0
                    damageDetected = (dmgText > 0)
                end)
                break
            end
            task.wait(1)
        end
    end)
end
watchDamageCounter()

local function isValidStopCondition()
    local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
    return (tool and tool.Name == "Shark Anchor" and sharkZActive)
        or (vActive)
        or (tool and tool.Name == "Cursed Dual Katana" and cursedZActive)
end

-- ==================== BOOSTS (Sanguine, Diamond, EClaw) ====================
local multiEnabled = false; local multiPower = 400; local multiDuration = 0.9
local multiCharging = false; local multiChargeStart = 0; local multiRequiredCharge = 1.0

local diamondEnabled = false; local diamondPower = 250; local diamondDuration = 0.3
local diamondCharging = false; local diamondChargeStart = 0; local diamondRequiredCharge = 1.0

local dtalonEnabled = false; local dtalonPower = 400; local dtalonDuration = 0.9
local dtalonCharging = false; local dtalonChargeStart = 0; local dtalonRequiredCharge = 1.0

local EClawBoost

local function MegaBoost()
    local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChild("Humanoid")
    if not hrp or not hum then return end
    
    local dir = camera.CFrame.LookVector

    hum.PlatformStand = true
    local att = Instance.new("Attachment", hrp); local lv = Instance.new("LinearVelocity", hrp)
    lv.MaxForce = 9999999; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector; lv.VectorVelocity = dir * multiPower; lv.Attachment0 = att
    local boostActive = true; local boostEndTime = tick() + multiDuration; local dmgConn
    local function stopPropulsion()
        if not boostActive then return end; boostActive = false
        if lv then lv:Destroy() end; if att then att:Destroy() end; if hum then hum.PlatformStand = false end; if dmgConn then dmgConn:Disconnect() end
    end
    local dmgLabel = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("Main") and lp.PlayerGui.Main:FindFirstChild("DmgCounter") and lp.PlayerGui.Main.DmgCounter:FindFirstChild("Text")
    local startText = dmgLabel and dmgLabel.Text or ""
    if dmgLabel then
        dmgConn = dmgLabel:GetPropertyChangedSignal("Text"):Connect(function()
            local currentText = dmgLabel.Text
            if (currentText ~= startText and currentText ~= "" and currentText ~= "0") or (rightTouchActive and isValidStopCondition()) then
                stopPropulsion()
            end
        end)
    end
    while boostActive and tick() < boostEndTime do task.wait() end; stopPropulsion()
end

RunService.Heartbeat:Connect(function()
    if not multiEnabled then return end
    local char = lp.Character; local hum = char and char:FindFirstChild("Humanoid"); if not hum then return end
    local isGC = false
    for _, a in pairs(hum:GetPlayingAnimationTracks()) do
        if a.Animation.AnimationId:find("14418367908") or a.Name == "GhoulZCharge" then isGC = true; break end
    end
    if isGC then if not multiCharging then multiCharging = true; multiChargeStart = tick() end
    else if multiCharging then if (tick() - multiChargeStart) >= multiRequiredCharge then task.spawn(MegaBoost) end; multiCharging = false; multiChargeStart = 0 end end
end)

local function DiamondBoost()
    local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChild("Humanoid")
    if not hrp or not hum then return end

    local dir = camera.CFrame.LookVector

    hum.PlatformStand = true
    local att = Instance.new("Attachment", hrp); local lv = Instance.new("LinearVelocity", hrp)
    lv.MaxForce = 9999999; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector; lv.VectorVelocity = dir * diamondPower; lv.Attachment0 = att
    local boostActive = true; local boostEndTime = tick() + diamondDuration; local dmgConn
    local function stopPropulsion()
        if not boostActive then return end; boostActive = false
        if lv then lv:Destroy() end; if att then att:Destroy() end; if hum then hum.PlatformStand = false end; if dmgConn then dmgConn:Disconnect() end
    end
    local dmgLabel = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("Main") and lp.PlayerGui.Main:FindFirstChild("DmgCounter") and lp.PlayerGui.Main.DmgCounter:FindFirstChild("Text")
    local startText = dmgLabel and dmgLabel.Text or ""
    if dmgLabel then
        dmgConn = dmgLabel:GetPropertyChangedSignal("Text"):Connect(function()
            local currentText = dmgLabel.Text
            if (currentText ~= startText and currentText ~= "" and currentText ~= "0") or (rightTouchActive and isValidStopCondition()) then
                stopPropulsion()
            end
        end)
    end
    while boostActive and tick() < boostEndTime do task.wait() end; stopPropulsion()
end

RunService.Heartbeat:Connect(function()
    if not diamondEnabled then return end
    local char = lp.Character; local hum = char and char:FindFirstChild("Humanoid"); if not hum then return end
    local isC = false
    for _, a in pairs(hum:GetPlayingAnimationTracks()) do
        if a.Animation.AnimationId:find("14414815375") then isC = true; break end
    end
    if isC then if not diamondCharging then diamondCharging = true; diamondChargeStart = tick() end
    else if diamondCharging then if (tick() - diamondChargeStart) >= diamondRequiredCharge then task.spawn(DiamondBoost) end; diamondCharging = false; diamondChargeStart = 0 end end
end)

local function DTalonBoost()
    local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChild("Humanoid")
    if not hrp or not hum then return end

    local dir = camera.CFrame.LookVector

    hum.PlatformStand = true
    local att = Instance.new("Attachment", hrp); local lv = Instance.new("LinearVelocity", hrp)
    lv.MaxForce = 9999999; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector; lv.VectorVelocity = dir * dtalonPower; lv.Attachment0 = att
    local boostActive = true; local boostEndTime = tick() + dtalonDuration; local dmgConn
    local function stopPropulsion()
        if not boostActive then return end; boostActive = false
        if lv then lv:Destroy() end; if att then att:Destroy() end; if hum then hum.PlatformStand = false end; if dmgConn then dmgConn:Disconnect() end
    end
    local dmgLabel = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("Main") and lp.PlayerGui.Main:FindFirstChild("DmgCounter") and lp.PlayerGui.Main.DmgCounter:FindFirstChild("Text")
    local startText = dmgLabel and dmgLabel.Text or ""
    if dmgLabel then
        dmgConn = dmgLabel:GetPropertyChangedSignal("Text"):Connect(function()
            local currentText = dmgLabel.Text
            if (currentText ~= startText and currentText ~= "" and currentText ~= "0") or (rightTouchActive and isValidStopCondition()) then
                stopPropulsion()
            end
        end)
    end
    while boostActive and tick() < boostEndTime do task.wait() end; stopPropulsion()
end

RunService.Heartbeat:Connect(function()
    if not dtalonEnabled then return end
    local char = lp.Character; local hum = char and char:FindFirstChild("Humanoid"); if not hum then return end
    local isC = false
    for _, a in pairs(hum:GetPlayingAnimationTracks()) do
        if a.Animation.AnimationId:find("18839089313") or a.Name == "DTalon_ZCharge" then isC = true; break end
    end
    if isC then if not dtalonCharging then dtalonCharging = true; dtalonChargeStart = tick() end
    else if dtalonCharging then if (tick() - dtalonChargeStart) >= dtalonRequiredCharge then task.spawn(DTalonBoost) end; dtalonCharging = false; dtalonChargeStart = 0 end end
end)

EClawBoost = (function()
    local M = {}; local enabled = false; local power = 400; local duration = 1.7; local requiredCharge = 0.0; local boosted = false
    local function boost()
        local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end; local mouse = lp:GetMouse(); local dir = (mouse.Hit.p - hrp.Position).Unit
        hum.PlatformStand = true; local att = Instance.new("Attachment", hrp); local lv = Instance.new("LinearVelocity", hrp)
        lv.MaxForce = 9999999; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector; lv.VectorVelocity = dir * power; lv.Attachment0 = att
        local boostActive = true; local boostEndTime = tick() + duration; local dmgConn
        local function stopPropulsion()
            if not boostActive then return end; boostActive = false
            if lv then lv:Destroy() end; if att then att:Destroy() end; if hum then hum.PlatformStand = false end; if dmgConn then dmgConn:Disconnect() end
        end
        local dmgLabel = lp:FindFirstChild("PlayerGui") and lp.PlayerGui:FindFirstChild("Main") and lp.PlayerGui.Main:FindFirstChild("DmgCounter") and lp.PlayerGui.Main.DmgCounter:FindFirstChild("Text")
        local startText = dmgLabel and dmgLabel.Text or ""
        if dmgLabel then
            dmgConn = dmgLabel:GetPropertyChangedSignal("Text"):Connect(function()
                local currentText = dmgLabel.Text
                if (currentText ~= startText and currentText ~= "" and currentText ~= "0") or (rightTouchActive and isValidStopCondition()) then
                    stopPropulsion()
                end
            end)
        end
        while boostActive and tick() < boostEndTime do task.wait() end; stopPropulsion()
    end
    local function hookAnimations(hum)
        hum.AnimationPlayed:Connect(function(track)
            if not enabled then return end
            if track.Animation.AnimationId:find("6875496851") or track.Name == "ElectroClawXImpact" then
                boosted = false; local chargeStart = tick()
                track.Stopped:Connect(function()
                    if not enabled and not boosted then return end
                    if (tick() - chargeStart) >= requiredCharge then boosted = true; task.spawn(boost) end
                end)
            end
        end)
    end
    function M:Toggle(v) enabled = v; if not v then boosted = false end end
    function M:SetPower(v) power = v end
    function M:SetDuration(v) duration = v end
    function M:SetRequiredCharge(v) requiredCharge = v end
    function M:Init(char) local hum = char:WaitForChild("Humanoid"); hookAnimations(hum) end
    return M
end)()
lp.CharacterAdded:Connect(function(char) EClawBoost:Init(char) end)
if lp.Character then EClawBoost:Init(lp.Character) end

-- ==================== FAKE ITEMS (Headless / Korblox) ====================
local fakeHeadlessEnabled = false
local fakeHeadlessVersion = "V1"
local fakeKorbloxEnabled = false
local fakeKorbloxVersion = "V1"
local korbloxMeshes = {}

function applyFakeKorblox()
    local char = lp.Character if not char then return end
    local rl  = char:FindFirstChild("RightUpperLeg")
    local rl2 = char:FindFirstChild("RightLowerLeg")
    local rf  = char:FindFirstChild("RightFoot")
    if rl then
        rl.Transparency = 1
        for _, c in pairs(rl:GetChildren()) do if c:IsA("SpecialMesh") then c:Destroy() end end
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshId = "rbxassetid://139607718"
        mesh.TextureId = "rbxassetid://139607673"
        mesh.Scale = Vector3.new(1,1,1) mesh.Parent = rl
        table.insert(korbloxMeshes, mesh)
    end
    if rl2 then rl2.Transparency = 1 end
    if rf  then rf.Transparency  = 1 end
    if fakeKorbloxVersion == "V2" then
        for _, n in pairs({"LeftUpperLeg","LeftLowerLeg","LeftFoot"}) do
            local p = char:FindFirstChild(n) if p then p.Transparency = 1 end
        end
    end
end

function removeFakeKorblox()
    for _, m in pairs(korbloxMeshes) do pcall(function() m:Destroy() end) end
    korbloxMeshes = {}
    local char = lp.Character if not char then return end
    for _, n in pairs({"RightUpperLeg","RightLowerLeg","RightFoot","LeftUpperLeg","LeftLowerLeg","LeftFoot"}) do
        local p = char:FindFirstChild(n) if p then p.Transparency = 0 end
    end
end

function applyFakeHeadless()
    local char = lp.Character if not char then return end
    local head = char:FindFirstChild("Head")
    if head then
        head.Transparency = 1
        local face = head:FindFirstChild("face")
        if face then face.Transparency = 1 end
    end
    if fakeHeadlessVersion == "V2" then
        for _, obj in pairs(char:GetChildren()) do
            if obj:IsA("Accessory") then
                local handle = obj:FindFirstChild("Handle")
                if handle then handle.Transparency = 1 end
            end
        end
    end
end

function removeFakeHeadless()
    local char = lp.Character if not char then return end
    local head = char:FindFirstChild("Head")
    if head then
        head.Transparency = 0
        local face = head:FindFirstChild("face")
        if face then face.Transparency = 0 end
    end
    for _, obj in pairs(char:GetChildren()) do
        if obj:IsA("Accessory") then
            local handle = obj:FindFirstChild("Handle")
            if handle then handle.Transparency = 0 end
        end
    end
end

local function onCharacterAddedApparence(char)
    task.spawn(function()
        task.wait(0.3)
        if fakeHeadlessEnabled then applyFakeHeadless() end
        if fakeKorbloxEnabled then applyFakeKorblox() end
    end)
end
lp.CharacterAdded:Connect(onCharacterAddedApparence)
if lp.Character then onCharacterAddedApparence(lp.Character) end

-- ==================== MOVEMENT FEATURES ====================
local bunnyHopEnabled = false

local superJumpEnabled = false
local superJumpMode = "V1"
local superJumpPower = 150
local normalJumpPower = 50
local superJumpButton = nil

local dashLengthEnabled = false
local dashLengthValue = 1
local dashLengthConnection = nil

local flySettings = { flyActive = false, noclipActive = false, mode = "CFrame", speed = 50, incore = nil, nocore = nil }
local flyMiniGui = nil; local flyMiniButton = nil; local flyDragConn, flyEndConn = nil, nil

local speedSettings = { speedActive = false, mode = "WalkSpeed", speedValue = 50, incore = nil }
local speedMiniGui = nil; local speedMiniButton = nil; local speedDragConn, speedEndConn = nil, nil

-- ==================== FLY LOGIC ====================
local function StartFly()
    if flySettings.incore then flySettings.incore:Disconnect() end
    flySettings.flyActive = true
    flySettings.incore = RunService.Stepped:Connect(function()
        local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not flySettings.flyActive or not hrp or not hum then return end
        local moveDir = hum.MoveDirection
        local camCF = camera.CFrame
        local direction = Vector3.new(0, 0, 0)

        if moveDir.Magnitude > 0 then
            local relativeMove = camCF:VectorToObjectSpace(moveDir)
            direction = ((camCF.RightVector * relativeMove.X) + (camCF.LookVector * -relativeMove.Z)).Unit
        end

        if flySettings.mode == "CFrame" then
            hum.PlatformStand = true
            hrp.CFrame = hrp.CFrame + (direction * (flySettings.speed / 10))
            hrp.Velocity = Vector3.zero
        elseif flySettings.mode == "Velocity" then
            hrp.Velocity = (direction * flySettings.speed) + Vector3.new(0, 2, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then hrp.CFrame = hrp.CFrame + Vector3.new(0, flySettings.speed / 15, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then hrp.CFrame = hrp.CFrame + Vector3.new(0, -flySettings.speed / 15, 0) end
    end)
end
local function StopFly()
    flySettings.flyActive = false; if flySettings.incore then flySettings.incore:Disconnect(); flySettings.incore = nil end
    if lp.Character and lp.Character:FindFirstChild("Humanoid") then lp.Character.Humanoid.PlatformStand = false end
end
local function StartNoClip()
    if flySettings.nocore then flySettings.nocore:Disconnect() end
    flySettings.nocore = RunService.Stepped:Connect(function()
        if lp.Character then for _, p in pairs(lp.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
    end)
end
local function StopNoClip()
    if flySettings.nocore then flySettings.nocore:Disconnect(); flySettings.nocore = nil end
end

-- ==================== SPEED HACK LOGIC ====================
local function applySpeedHack()
    local char = lp.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    local moveDir = hum.MoveDirection
    if speedSettings.mode == "WalkSpeed" then
        hum.WalkSpeed = speedSettings.speedValue
    elseif speedSettings.mode == "CFrame" and moveDir.Magnitude > 0 then
        hrp.CFrame = hrp.CFrame + (moveDir * (speedSettings.speedValue / 100))
    elseif speedSettings.mode == "Velocity" and moveDir.Magnitude > 0 then
        hrp.Velocity = Vector3.new(moveDir.X * speedSettings.speedValue, hrp.Velocity.Y, moveDir.Z * speedSettings.speedValue)
    elseif speedSettings.mode == "TP-Flash" and moveDir.Magnitude > 0 then
        hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -speedSettings.speedValue / 50)
    elseif speedSettings.mode == "AnimSpeed" then
        hum.WalkSpeed = speedSettings.speedValue
        for _, track in pairs(hum:GetPlayingAnimationTracks()) do track:AdjustSpeed(speedSettings.speedValue / 16) end
    end
end

local function StartSpeedHack()
    speedSettings.speedActive = true
end
local function StopSpeedHack()
    speedSettings.speedActive = false
    if lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then lp.Character.Humanoid.WalkSpeed = 16 end
end

RunService.Heartbeat:Connect(function()
    if not speedSettings.speedActive then return end
    applySpeedHack()
end)

-- ==================== SUPER JUMP ====================
local function applySuperJumpV1()
    local char = lp.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = superJumpPower
    end
end

local function resetSuperJumpToNormal()
    local char = lp.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.JumpPower = normalJumpPower
    end
end

local function createSuperJumpButton()
    if superJumpButton then return end
    local gui = Instance.new("ScreenGui", game:GetService("CoreGui"))
    gui.Name = "SuperJumpBtn"
    local btn = Instance.new("TextButton", gui)
    btn.Size = UDim2.new(0, 120, 0, 50)
    btn.Position = UDim2.new(0.05, 0, 0.8, 0)
    btn.BackgroundColor3 = Color3.fromRGB(200, 70, 30)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.Text = "🚀 SUPER JUMP"
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

    btn.MouseButton1Click:Connect(function()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            if damageDetected then return end
            hrp.Velocity = Vector3.new(hrp.Velocity.X, superJumpPower, hrp.Velocity.Z)
        end
    end)

    local dragging, dragStart, startPos
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = btn.AbsolutePosition
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - dragStart
            local vp = workspace.CurrentCamera.ViewportSize
            btn.Position = UDim2.new(0, math.clamp(startPos.X + delta.X, 0, vp.X - btn.AbsoluteSize.X), 0, math.clamp(startPos.Y + delta.Y, 0, vp.Y - btn.AbsoluteSize.Y))
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)

    superJumpButton = gui
end

local function destroySuperJumpButton()
    if superJumpButton then superJumpButton:Destroy(); superJumpButton = nil end
end

local function updateSuperJumpState()
    if not superJumpEnabled then
        resetSuperJumpToNormal()
        if superJumpButton then destroySuperJumpButton() end
        return
    end

    if superJumpMode == "V1" then
        if superJumpButton then destroySuperJumpButton() end
        applySuperJumpV1()
    elseif superJumpMode == "V2" then
        resetSuperJumpToNormal()
        createSuperJumpButton()
    elseif superJumpMode == "V3" then
        resetSuperJumpToNormal()
        if superJumpButton then destroySuperJumpButton() end
    end
end

RunService.Heartbeat:Connect(function()
    if superJumpEnabled and superJumpMode == "V1" and lp.Character then
        local hum = lp.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = (damageDetected or isBunnyHopping) and normalJumpPower or superJumpPower end
    end
end)

-- ==================== CORRECTION SUPER JUMP V3 ====================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if superJumpEnabled and superJumpMode == "V3" and input.KeyCode == Enum.KeyCode.Space then
        local char = lp.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end
        
        -- Détection du sol robuste par Raycast (fallback si FloorMaterial bugue)
        local onGround = false
        if hum.FloorMaterial ~= Enum.Material.Air then
            onGround = true
        else
            local raycastParams = RaycastParams.new()
            raycastParams.FilterDescendantsInstances = {char}
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            local ray = workspace:Raycast(hrp.Position, Vector3.new(0, -4.5, 0), raycastParams)
            if ray then
                onGround = true
            end
        end
        
        if not onGround then return end
        if damageDetected then return end
        
        local originalJumpPower = hum.JumpPower
        hum.JumpPower = superJumpPower
        hum:Jump()
        task.delay(0.1, function()
            if hum then hum.JumpPower = originalJumpPower end
        end)
    end
end)

-- ==================== MINI TOGGLES ====================
local function CreateFlyMiniToggle()
    if flyMiniGui then return end
    local screenGui = Instance.new("ScreenGui"); screenGui.Name = "FlyMiniToggle"; screenGui.ResetOnSpawn = false; screenGui.Parent = game:GetService("CoreGui")
    flyMiniGui = screenGui
    local button = Instance.new("TextButton", screenGui)
    button.Size = UDim2.new(0, 80, 0, 40); button.Position = UDim2.new(0, 10, 0.5, -20); button.Text = "FLY: ON"; button.TextScaled = true
    button.BackgroundColor3 = Color3.fromRGB(30, 30, 30); button.TextColor3 = Color3.fromRGB(255, 255, 255); button.BorderSizePixel = 0
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    local gradient = Instance.new("UIGradient", button); gradient.Rotation = 45
    local function updateButton(state)
        button.Text = "FLY: "..(state and "ON" or "OFF")
        gradient.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, state and Color3.fromRGB(50,200,50) or Color3.fromRGB(80,80,80)),
            ColorSequenceKeypoint.new(1, state and Color3.fromRGB(50,255,50) or Color3.fromRGB(50,50,50))
        }
    end
    local function onButtonClick()
        local newState = not flySettings.flyActive
        if newState then StartFly() else StopFly() end
        updateButton(newState)
        local toggle = MatchaUI.Options and MatchaUI.Options.FlyToggle
        if toggle then toggle:SetValue(newState) end
    end
    button.MouseButton1Click:Connect(onButtonClick)
    flyMiniButton = button
    local dragging, dragStart, startPos
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = button.AbsolutePosition
        end
    end)
    flyDragConn = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart; local vp = camera.ViewportSize
            button.Position = UDim2.new(0, math.clamp(startPos.X + delta.X, 0, vp.X - button.AbsoluteSize.X), 0, math.clamp(startPos.Y + delta.Y, 0, vp.Y - button.AbsoluteSize.Y))
        end
    end)
    flyEndConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end
local function DestroyFlyMiniToggle()
    if flyDragConn then flyDragConn:Disconnect(); flyDragConn = nil end
    if flyEndConn then flyEndConn:Disconnect(); flyEndConn = nil end
    if flyMiniGui then flyMiniGui:Destroy(); flyMiniGui = nil; flyMiniButton = nil end
end

local function CreateSpeedMiniToggle()
    if speedMiniGui then return end
    local screenGui = Instance.new("ScreenGui"); screenGui.Name = "SpeedMiniToggle"; screenGui.ResetOnSpawn = false; screenGui.Parent = game:GetService("CoreGui")
    speedMiniGui = screenGui
    local button = Instance.new("TextButton", screenGui)
    button.Size = UDim2.new(0, 80, 0, 40); button.Position = UDim2.new(0, 10, 0.5, 30); button.Text = "SPEED: ON"; button.TextScaled = true
    button.BackgroundColor3 = Color3.fromRGB(30, 30, 30); button.TextColor3 = Color3.fromRGB(255, 255, 255); button.BorderSizePixel = 0
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    local gradient = Instance.new("UIGradient", button); gradient.Rotation = 45
    local function updateButton(state)
        button.Text = "SPEED: "..(state and "ON" or "OFF")
        gradient.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, state and Color3.fromRGB(50,200,50) or Color3.fromRGB(80,80,80)),
            ColorSequenceKeypoint.new(1, state and Color3.fromRGB(50,255,50) or Color3.fromRGB(50,50,50))
        }
    end
    local function onButtonClick()
        local newState = not speedSettings.speedActive
        if newState then StartSpeedHack() else StopSpeedHack() end
        updateButton(newState)
        local toggle = MatchaUI.Options and MatchaUI.Options.SpeedHackToggle
        if toggle then toggle:SetValue(newState) end
    end
    button.MouseButton1Click:Connect(onButtonClick)
    speedMiniButton = button
    local dragging, dragStart, startPos
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = button.AbsolutePosition
        end
    end)
    speedDragConn = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart; local vp = camera.ViewportSize
            button.Position = UDim2.new(0, math.clamp(startPos.X + delta.X, 0, vp.X - button.AbsoluteSize.X), 0, math.clamp(startPos.Y + delta.Y, 0, vp.Y - button.AbsoluteSize.Y))
        end
    end)
    speedEndConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end
local function DestroySpeedMiniToggle()
    if speedDragConn then speedDragConn:Disconnect(); speedDragConn = nil end
    if speedEndConn then speedEndConn:Disconnect(); speedEndConn = nil end
    if speedMiniGui then speedMiniGui:Destroy(); speedMiniGui = nil; speedMiniButton = nil end
end

-- ==================== DASH GLITCH (Skull Guitar) – V1 & V2 uniquement ====================
local DashGlitch = (function()
    local module = {}
    local enabled = false
    local version = "V1"
    local cooldown = 1.5
    local dashLength = 190
    local speedBoost = 350
    local airWalkSpeed = 400

    local tapButton = nil
    local tapGui = nil
    local v1Active = false
    local v2Trigger = false

    local autoLoop = nil

    local args = {
        "TAP",
        Vector3.new(-1221.487548828125, 69.36107635498047, -566.5001220703125)
    }

    local function createTapButton()
        if tapGui then return end
        local gui = Instance.new("ScreenGui")
        gui.Name = "DashGlitchTap"
        gui.ResetOnSpawn = false
        gui.Parent = game:GetService("CoreGui")
        tapGui = gui

        local btn = Instance.new("TextButton", gui)
        btn.Size = UDim2.new(0, 50, 0, 30)
        btn.Position = UDim2.new(0.02, 0, 0.45, 0)
        btn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
        btn.TextColor3 = Color3.fromRGB(255,255,255)
        btn.Text = (version == "V1") and "DASH: OFF" or "TAP"
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 9
        btn.BorderSizePixel = 0
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        
        local dragging, dragStart, startPos
        btn.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true; dragStart = i.Position; startPos = btn.AbsolutePosition
            end
        end)
        UserInputService.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local delta = i.Position - dragStart
                local vp = camera.ViewportSize
                btn.Position = UDim2.new(0, math.clamp(startPos.X + delta.X, 0, vp.X - btn.AbsoluteSize.X), 0, math.clamp(startPos.Y + delta.Y, 0, vp.Y - btn.AbsoluteSize.Y))
            end
        end)
        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        
        btn.MouseButton1Click:Connect(function()
            if version == "V2" then
                v2Trigger = true
            elseif version == "V1" then
                v1Active = not v1Active
                btn.Text = "DASH: " .. (v1Active and "ON" or "OFF")
                btn.BackgroundColor3 = v1Active and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(200, 70, 30)
            end
        end)
        tapButton = btn
    end

    local function destroyTapButton()
        if tapGui then tapGui:Destroy(); tapGui = nil; tapButton = nil end
    end

    local function doDashCombo()
        local char = lp.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        local tool = char:FindFirstChildOfClass("Tool")
        if not tool or tool.Name ~= "Skull Guitar" or not hrp or not hum then return end
        local remote = tool:FindFirstChild("RemoteEvent")
        if not remote then return end

        hum.PlatformStand = true
        hum:ChangeState(Enum.HumanoidStateType.Physics)
        remote:FireServer(unpack(args))

        char:SetAttribute("DashLength", dashLength)
        char:SetAttribute("DashLengthAir", dashLength)
        hrp.AssemblyLinearVelocity = hrp.CFrame.LookVector * speedBoost

        task.delay(0.2, function()
            if char then
                char:SetAttribute("DashLength", 1)
                char:SetAttribute("DashLengthAir", 1)
            end
        end)
        task.wait(0.25)
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end

    local function startAuto()
        if autoLoop then return end
        autoLoop = task.spawn(function()
            while enabled and (version == "V1") do
                if v1Active then
                    local char = lp.Character
                    local tool = char and char:FindFirstChildOfClass("Tool")
                    if tool and tool.Name == "Skull Guitar" then
                        doDashCombo()
                    end
                end
                task.wait(cooldown)
            end
        end)
    end

    local function stopAuto()
        if autoLoop then task.cancel(autoLoop); autoLoop = nil end
        local char = lp.Character
        if char then
            char:SetAttribute("DashLength", 1)
            char:SetAttribute("DashLengthAir", 1)
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.PlatformStand = false; hum.WalkSpeed = 16 end
        end
    end

    local function v2Watch()
        task.spawn(function()
            while enabled and version == "V2" do
                if v2Trigger then
                    v2Trigger = false
                    doDashCombo()
                end
                task.wait(0.05)
            end
        end)
    end

    function module:SetEnabled(state)
        if state == enabled then return end
        enabled = state
        if state then
            if version == "V1" then
                v1Active = false
                createTapButton()
                startAuto()
            elseif version == "V2" then
                createTapButton()
                v2Watch()
            end
        else
            stopAuto()
            destroyTapButton()
            v2Trigger = false
            v1Active = false
        end
    end

    function module:SetVersion(v)
        if v == version then return end
        local wasEnabled = enabled
        if wasEnabled then module:SetEnabled(false) end
        version = v
        if wasEnabled then module:SetEnabled(true) end
    end

    function module:SetCooldown(v) cooldown = v end
    function module:SetDashLength(v) dashLength = v end
    function module:SetSpeedBoost(v) speedBoost = v end
    function module:SetAirWalkSpeed(v) airWalkSpeed = v end

    RunService.Stepped:Connect(function()
        if not enabled or version ~= "V1" then return end
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local tool = char and char:FindFirstChildOfClass("Tool")
        if hum and tool and tool.Name == "Skull Guitar" then
            if hum.FloorMaterial == Enum.Material.Air then
                hum.WalkSpeed = airWalkSpeed
            else
                hum.WalkSpeed = 16
                hum.PlatformStand = false
            end
        elseif hum then
            hum.WalkSpeed = 16
            hum.PlatformStand = false
        end
    end)

    return module
end)()

-- ==================== MISC FEATURES ====================
local fontChangerEnabled = false
local fontPreset = "GothamSsm"
local updatedFonts = {}
local fontConn = nil

local antiMoverEnabled = false
local antiMoverConnection = nil

local unbreakableEnabled = false
local unbreakableConnection = nil

local function enableFonts()
    if fontConn then fontConn:Disconnect() end
    fontConn = RunService.Heartbeat:Connect(function()
        local guiList = { lp:FindFirstChild("PlayerGui"), game:GetService("CoreGui") }
        for _, gui in pairs(guiList) do
            if gui then
                for _, obj in pairs(gui:GetDescendants()) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        if obj.Font ~= Enum.Font[fontPreset] then
                            obj.Font = Enum.Font[fontPreset]
                            table.insert(updatedFonts, obj)
                        end
                    end
                end
            end
        end
    end)
end

local function disableFonts()
    if fontConn then fontConn:Disconnect(); fontConn = nil end
    for _, obj in pairs(updatedFonts) do pcall(function() obj.Font = Enum.Font.SourceSans end) end
    updatedFonts = {}
end

local function loadCustomFont(fileName)
    if fileName == "None" then return end
end

-- ==================== NO GFX MODULE ====================
local noGfxMode = "Off"
local noGfxConnections = {}
local noGfxModifiedObjects = {}
local hotbarIconsOriginals = {}

local function restoreNoGfx()
    for obj, data in pairs(noGfxModifiedObjects) do
        pcall(function()
            if data.Texture ~= nil then obj.Texture = data.Texture end
            if data.Enabled ~= nil then obj.Enabled = data.Enabled end
        end)
    end
    noGfxModifiedObjects = {}
    for iconLabel, oldImage in pairs(hotbarIconsOriginals) do
        pcall(function() iconLabel.Image = oldImage or "" end)
    end
    hotbarIconsOriginals = {}
    if noGfxConnections.DescendantAdded then noGfxConnections.DescendantAdded:Disconnect(); noGfxConnections.DescendantAdded = nil end
    if noGfxConnections.HotbarChildAdded then noGfxConnections.HotbarChildAdded:Disconnect(); noGfxConnections.HotbarChildAdded = nil end
end

local function processObject(inst)
    local className = inst.ClassName
    if className == "Beam" or className == "Trail" then
        if not noGfxModifiedObjects[inst] then
            noGfxModifiedObjects[inst] = {Texture = inst.Texture}
            inst.Texture = "rbxassetid://84308155859778"
        end
    elseif className == "ParticleEmitter" then
        if not noGfxModifiedObjects[inst] then
            noGfxModifiedObjects[inst] = {Texture = inst.Texture, Enabled = inst.Enabled}
            inst.Texture = ""
            inst.Enabled = false
        end
    end
end

local function startNoGfxV1()
    restoreNoGfx()
    task.spawn(function()
        local descendants = workspace:GetDescendants()
        for i = 1, #descendants do
            local inst = descendants[i]
            if not inst:IsA("Terrain") and not inst:IsA("Camera") then processObject(inst) end
            if i % 100 == 0 then RunService.Heartbeat:Wait() end
        end
    end)
    noGfxConnections.DescendantAdded = workspace.DescendantAdded:Connect(processObject)
end

local function startNoGfxV2()
    restoreNoGfx()
    task.spawn(function()
        local descendants = workspace:GetDescendants()
        for i = 1, #descendants do
            local inst = descendants[i]
            if not inst:IsA("Terrain") and not inst:IsA("Camera") then processObject(inst) end
            if i % 100 == 0 then RunService.Heartbeat:Wait() end
        end
    end)
    noGfxConnections.DescendantAdded = workspace.DescendantAdded:Connect(processObject)
    task.spawn(function()
        local PlayerGui = lp:WaitForChild("PlayerGui")
        local Backpack = PlayerGui:WaitForChild("Backpack")
        local HotbarContainer = Backpack:WaitForChild("Hotbar"):WaitForChild("Container")
        local function updateHotbarIconSilent()
            for _, slot in ipairs(HotbarContainer:GetChildren()) do
                local iconLabel = slot:FindFirstChild("Icon") or slot:FindFirstChild("Image") or slot:FindFirstChildOfClass("ImageLabel")
                if iconLabel and iconLabel:IsA("ImageLabel") then
                    if not hotbarIconsOriginals[iconLabel] then hotbarIconsOriginals[iconLabel] = iconLabel.Image end
                    iconLabel.Image = "rbxassetid://84308155859778"
                    iconLabel.ImageColor3 = Color3.fromRGB(255,255,255)
                end
            end
        end
        updateHotbarIconSilent()
        noGfxConnections.HotbarChildAdded = HotbarContainer.ChildAdded:Connect(function() task.defer(updateHotbarIconSilent) end)
    end)
end

local function stopNoGfx() restoreNoGfx() end

local function setNoGfxMode(mode)
    if mode == noGfxMode then return end
    noGfxMode = mode
    stopNoGfx()
    if mode == "V1" then startNoGfxV1() elseif mode == "V2" then startNoGfxV2() end
end

-- ==================== DELETE SHIP MODULE ====================
local deleteShipActive = false
local deleteShipRunning = false

local function deleteShipStructure()
    if not deleteShipActive then return end
    task.spawn(function()
        local shipNames = {"CursedShip", "Cursed Ship", "Ship"}
        local exteriorNames = {"Wall", "Floor", "Ceiling", "Base", "Hull", "Window", "DoorFrame"}
        for _, obj in pairs(workspace:GetDescendants()) do
            for _, sName in ipairs(shipNames) do
                if obj.Name:find(sName) and (obj:IsA("Model") or obj:IsA("Folder")) then
                    for _, child in pairs(obj:GetDescendants()) do
                        if child:IsA("BasePart") and not child.Parent:FindFirstChild("Humanoid") then
                            local isExterior = false
                            for _, ext in ipairs(exteriorNames) do
                                if child.Name:find(ext) then
                                    isExterior = true
                                    break
                                end
                            end
                            if not isExterior then
                                child:Destroy()
                            end
                        end
                    end
                end
            end
        end
    end)
end

local function startDeleteShipLoop()
    if deleteShipRunning then return end
    deleteShipRunning = true
    task.spawn(function()
        while deleteShipActive do
            deleteShipStructure()
            task.wait(3)
        end
        deleteShipRunning = false
    end)
end

-- ==================== WALK ON WATER MODULE ====================
local WalkOnWaterEnabled = false
local waterPart = nil

task.spawn(function()
    local function getWaterPart()
        if not waterPart or not waterPart.Parent then
            waterPart = Instance.new("Part")
            waterPart.Size = Vector3.new(200, 1, 200)
            waterPart.Transparency = 1
            waterPart.Anchored = true
            waterPart.CanCollide = false
            waterPart.Name = "SacredWaterPlatform"
            waterPart.Parent = workspace
        end
        return waterPart
    end

    while true do
        task.wait(0.15)
        if WalkOnWaterEnabled then
            local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local wp = getWaterPart()
            if hrp and hrp.Position.Y >= 9.5 then
                wp.Position = Vector3.new(hrp.Position.X, 9.2, hrp.Position.Z)
                wp.CanCollide = true
            else
                wp.CanCollide = false
            end
        elseif waterPart and waterPart.Parent then
            waterPart.CanCollide = false
        end
    end
end)

-- ==================== ANTI LAVA MODULE ====================
local antiLavaActive = false
local antiLavaConnection = nil

local function startAntiLava()
    if antiLavaConnection then antiLavaConnection:Disconnect() end
    local antiLavaTimer = 0
    antiLavaConnection = RunService.Stepped:Connect(function(_, dt)
        antiLavaTimer = antiLavaTimer + dt
        if antiLavaTimer < 0.2 then return end
        antiLavaTimer = 0
        local char = lp.Character
        if not (char and antiLavaActive) then return end
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart"
                and part.Name ~= "Torso" and part.Name ~= "UpperTorso"
                and part.Name ~= "LowerTorso" and part.Name ~= "Head" then
                part.CanTouch = false
            end
        end
    end)
end

local function stopAntiLava()
    if antiLavaConnection then
        antiLavaConnection:Disconnect()
        antiLavaConnection = nil
    end
end

-- ==================== BIG SKIN BUG MODULE ====================
local bigSkinBugEnabled = false
local bigSkinBugOriginal = {}
local bigSkinBugConnections = {}

local function applyBigSkin(char)
    local data = bigSkinBugOriginal[char]
    if not data then return end
    for item, saved in pairs(data.accessories) do
        item.Parent = nil
    end
    for part, saved in pairs(data.parts) do
        part.Color = Color3.fromRGB(128, 128, 128)
        part.Material = Enum.Material.SmoothPlastic
        part.CanCollide = true
        if part:IsA("MeshPart") then part.TextureID = "" end
        local nameLower = part.Name:lower()
        if nameLower:match("torso") then
            part.Size = Vector3.new(5.6, 4.4, 3.4)
        elseif nameLower:match("leg") or nameLower:match("arm") then
            part.Size = Vector3.new(2.6, 4.8, 2.6)
        elseif nameLower == "head" then
            part.Size = Vector3.new(2.2, 2.2, 2.2)
            local mesh = part:FindFirstChildOfClass("SpecialMesh")
            if mesh then mesh.Parent = nil end
        end
    end
    for joint, saved in pairs(data.joints) do
        local jName = joint.Name:lower()
        local c0 = saved.C0
        if jName:match("rightshoulder") or jName:match("right shoulder") then
            joint.C0 = c0 * CFrame.new(2.4, 0.6, 0)
        elseif jName:match("leftshoulder") or jName:match("left shoulder") then
            joint.C0 = c0 * CFrame.new(-2.4, 0.6, 0)
        elseif jName:match("righthip") or jName:match("right hip") then
            joint.C0 = c0 * CFrame.new(0.9, -0.6, 0)
        elseif jName:match("lefthip") or jName:match("left hip") then
            joint.C0 = c0 * CFrame.new(-0.9, -0.6, 0)
        elseif jName:match("neck") then
            joint.C0 = c0 * CFrame.new(0, 0.8, 0)
        end
    end
end

local function saveBigSkinOriginal(char)
    local data = { parts = {}, accessories = {}, joints = {} }
    for _, item in pairs(char:GetDescendants()) do
        if item:IsA("Accessory") or item:IsA("Clothing") or item:IsA("ShirtGraphic") or item:IsA("Decal") then
            data.accessories[item] = { Parent = item.Parent }
        elseif item:IsA("BasePart") and item.Name ~= "HumanoidRootPart" then
            local saved = { Size = item.Size, Color = item.Color, Material = item.Material, TextureID = item:IsA("MeshPart") and item.TextureID or nil }
            if item.Name == "Head" then
                local mesh = item:FindFirstChildOfClass("SpecialMesh")
                if mesh then saved.MeshParent = mesh.Parent end
            end
            data.parts[item] = saved
        elseif item:IsA("Motor6D") and item.Part0 and item.Part1 then
            data.joints[item] = { C0 = item.C0, C1 = item.C1 }
        end
    end
    bigSkinBugOriginal[char] = data
end

local function restoreBigSkin(char)
    local data = bigSkinBugOriginal[char]
    if not data then return end
    for item, saved in pairs(data.accessories) do
        if saved.Parent then item.Parent = saved.Parent end
    end
    for part, saved in pairs(data.parts) do
        part.Size = saved.Size
        part.Color = saved.Color
        part.Material = saved.Material
        if saved.TextureID and part:IsA("MeshPart") then part.TextureID = saved.TextureID end
        if saved.MeshParent and part.Name == "Head" then
            local mesh = part:FindFirstChildOfClass("SpecialMesh")
            if not mesh and saved.MeshParent ~= part then
                local oldMesh = saved.MeshParent:FindFirstChildOfClass("SpecialMesh")
                if oldMesh then oldMesh.Parent = part end
            end
        end
    end
    for joint, saved in pairs(data.joints) do
        joint.C0 = saved.C0
        joint.C1 = saved.C1
    end
    bigSkinBugOriginal[char] = nil
end

local function onCharAddedBigSkin(char)
    if not bigSkinBugEnabled then return end
    task.wait(0.4)
    saveBigSkinOriginal(char)
    applyBigSkin(char)
end

local function enableBigSkin()
    if bigSkinBugEnabled then return end
    bigSkinBugEnabled = true
    if lp.Character then
        saveBigSkinOriginal(lp.Character)
        applyBigSkin(lp.Character)
    end
    bigSkinBugConnections.CharAdded = lp.CharacterAdded:Connect(onCharAddedBigSkin)
end

local function disableBigSkin()
    bigSkinBugEnabled = false
    if bigSkinBugConnections.CharAdded then
        bigSkinBugConnections.CharAdded:Disconnect()
        bigSkinBugConnections.CharAdded = nil
    end
    if lp.Character then
        restoreBigSkin(lp.Character)
    end
end

-- ==================== ESP MODULE ====================
local ESPModule = (function()
    local module = {}
    local ESPEnabled = false
    local ShowBox, ShowName, ShowDistance, ShowHealth, ShowLine = true, true, true, true, true
    local BoxColor, TextColor, LineColor = "Red", "White", "Red"
    local ShowAllPlayers = false
    local LineOrigin = "Player"
    local drawings = {}
    local function clearDrawings() for _, d in pairs(drawings) do pcall(function() d:Remove() end) end drawings = {} end
    local function getColor(name)
        local colors = { Red=Color3.new(1,0,0), Green=Color3.new(0,1,0), Blue=Color3.new(0,0,1), Yellow=Color3.new(1,1,0), White=Color3.new(1,1,1), Black=Color3.new(0,0,0), Cyan=Color3.new(0,1,1), Magenta=Color3.new(1,0,1) }
        return colors[name] or Color3.new(1,1,1)
    end
    local function isEnemy(plr)
        if plr == lp then return false end
        if ShowAllPlayers then return true end
        local myTeam = lp.Team; local targetTeam = plr.Team
        if myTeam and targetTeam then
            if myTeam.Name=="Pirates" and targetTeam.Name=="Marines" then return true
            elseif myTeam.Name=="Marines" and targetTeam.Name=="Pirates" then return true end
            if myTeam.Name=="Pirates" and targetTeam.Name=="Pirates" then return true end
            if myTeam.Name=="Marines" and targetTeam.Name=="Marines" then return false end
        end
        return true
    end
    local function updateESP()
        clearDrawings()
        if not ESPEnabled then return end
        local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local vp = camera.ViewportSize
        for _, plr in pairs(Players:GetPlayers()) do
            if plr == lp or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then continue end
            if not isEnemy(plr) then continue end
            local hrp = plr.Character.HumanoidRootPart
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then continue end
            local pos, onScreen = camera:WorldToViewportPoint(hrp.Position)
            local screenPos = Vector2.new(pos.X, pos.Y)
            local isVisible = onScreen
            local lineEnd = screenPos
            if pos.Z < 0 then
                local center = Vector2.new(vp.X/2, vp.Y/2)
                local dirToTarget = (center - screenPos).Unit
                local maxX, maxY = (vp.X/2)-5, (vp.Y/2)-5
                local t = 1
                if math.abs(dirToTarget.X)>0.001 and math.abs(dirToTarget.Y)>0.001 then t = math.min(math.abs(maxX/dirToTarget.X), math.abs(maxY/dirToTarget.Y))
                elseif math.abs(dirToTarget.X)>0.001 then t = math.abs(maxX/dirToTarget.X)
                elseif math.abs(dirToTarget.Y)>0.001 then t = math.abs(maxY/dirToTarget.Y) end
                lineEnd = center + dirToTarget * t
            end
            local boxCol = getColor(BoxColor)
            local txtCol = getColor(TextColor)
            local lineCol = getColor(LineColor)
            if ShowBox and isVisible then
                local size = Vector2.new(2000/(camera.CFrame.Position-hrp.Position).Magnitude, 4000/(camera.CFrame.Position-hrp.Position).Magnitude)
                local topLeft = Vector2.new(pos.X-size.X/2, pos.Y-size.Y/2)
                local topRight = Vector2.new(pos.X+size.X/2, pos.Y-size.Y/2)
                local bottomLeft = Vector2.new(pos.X-size.X/2, pos.Y+size.Y/2)
                local bottomRight = Vector2.new(pos.X+size.X/2, pos.Y+size.Y/2)
                local function addLine(p1,p2) local l=Drawing.new("Line"); l.Visible=true; l.Color=boxCol; l.Thickness=1; l.From=p1; l.To=p2; table.insert(drawings,l) end
                addLine(topLeft, topRight); addLine(topRight, bottomRight); addLine(bottomRight, bottomLeft); addLine(bottomLeft, topLeft)
            end
            if ShowName and isVisible then
                local size = Vector2.new(2000/(camera.CFrame.Position-hrp.Position).Magnitude, 4000/(camera.CFrame.Position-hrp.Position).Magnitude)
                local t = Drawing.new("Text"); t.Visible=true; t.Text=plr.Name; t.Color=txtCol; t.Size=13; t.Center=true; t.Position=Vector2.new(pos.X, pos.Y-size.Y/2-15); t.Font=2; table.insert(drawings,t)
            end
            if ShowDistance and isVisible then
                local dist = math.floor((hrp.Position-(myHrp and myHrp.Position or Vector3.zero)).Magnitude)
                local t = Drawing.new("Text"); t.Visible=true; t.Text=dist.."m"; t.Color=txtCol; t.Size=13; t.Center=true; t.Position=Vector2.new(pos.X, pos.Y+size.Y/2+2); t.Font=2; table.insert(drawings,t)
            end
            if ShowHealth and isVisible then
                local size = Vector2.new(2000/(camera.CFrame.Position-hrp.Position).Magnitude, 4000/(camera.CFrame.Position-hrp.Position).Magnitude)
                local hpRatio = math.clamp(hum.Health/hum.MaxHealth,0,1)
                local barW, barH = size.X, 4
                local barPos = Vector2.new(pos.X-barW/2, pos.Y+size.Y/2+12)
                local bg = Drawing.new("Square"); bg.Visible=true; bg.Color=Color3.new(0,0,0); bg.Filled=true; bg.Size=Vector2.new(barW,barH); bg.Position=barPos; table.insert(drawings,bg)
                local fg = Drawing.new("Square"); fg.Visible=true; fg.Color=Color3.new(1-hpRatio, hpRatio, 0); fg.Filled=true; fg.Size=Vector2.new(barW*hpRatio,barH); fg.Position=barPos; table.insert(drawings,fg)
            end
            if ShowLine then
                local lineStart = nil
                if LineOrigin == "Player" then
                    if myHrp then
                        local myPos, onScr = camera:WorldToViewportPoint(myHrp.Position)
                        if onScr then lineStart = Vector2.new(myPos.X, myPos.Y) else lineStart = Vector2.new(vp.X/2, vp.Y/2) end
                    else lineStart = Vector2.new(vp.X/2, vp.Y/2) end
                elseif LineOrigin == "Center" then lineStart = Vector2.new(vp.X/2, vp.Y/2)
                elseif LineOrigin == "Top" then lineStart = Vector2.new(vp.X/2, 0) end
                if lineStart then
                    local l = Drawing.new("Line"); l.Visible=true; l.Color=lineCol; l.Thickness=1; l.From=lineStart; l.To=lineEnd; table.insert(drawings,l)
                end
            end
        end
    end
    local espConnection
    function module:SetESPEnabled(state) ESPEnabled=state; if state then if espConnection then espConnection:Disconnect() end espConnection=RunService.RenderStepped:Connect(updateESP) else if espConnection then espConnection:Disconnect(); espConnection=nil end clearDrawings() end end
    function module:SetShowBox(v) ShowBox=v end
    function module:SetShowName(v) ShowName=v end
    function module:SetShowDistance(v) ShowDistance=v end
    function module:SetShowHealth(v) ShowHealth=v end
    function module:SetShowLine(v) ShowLine=v end
    function module:SetBoxColor(c) BoxColor=c end
    function module:SetTextColor(c) TextColor=c end
    function module:SetLineColor(c) LineColor=c end
    function module:SetShowAllPlayers(v) ShowAllPlayers=v end
    function module:SetLineOrigin(v) LineOrigin=v end
    return module
end)()

-- ==================== M1 EXTENDER ====================
local M1Extender = (function()
    local M = {}; local active = false; local maxRange = 100
    local Net, RegisterHit, RegisterAttack = nil, nil, nil
    pcall(function()
        local modules = RS:FindFirstChild("Modules") or RS:WaitForChild("Modules", 5)
        if modules then
            Net = modules:FindFirstChild("Net") or modules:WaitForChild("Net", 3)
            if Net then
                RegisterHit = Net["RE/RegisterHit"]
                RegisterAttack = Net["RE/RegisterAttack"]
            end
        end
    end)
    local function getTarget()
        local myChar = lp.Character; local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local target, shortestDist = nil, maxRange
        for _, folder in pairs({workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters")}) do
            if folder then for _, v in pairs(folder:GetChildren()) do
                local eRoot = v:FindFirstChild("HumanoidRootPart"); local eHum = v:FindFirstChildOfClass("Humanoid")
                if v ~= myChar and eRoot and eHum and eHum.Health > 0 then
                    local dist = (eRoot.Position - myRoot.Position).Magnitude
                    if dist < shortestDist then shortestDist = dist; target = v end
                end
            end end
        end
        return target
    end
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed or not active then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local target = getTarget()
            local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
            if target and tool then
                local head = target:FindFirstChild("Head") or target:FindFirstChild("HumanoidRootPart")
                if head then
                    local sessionId = tostring(lp.UserId):sub(2,4) .. tostring(coroutine.running()):sub(11,15)
                    pcall(function()
                        if RegisterAttack then RegisterAttack:FireServer() end
                        local hitData = {}
                        for _, part in pairs(target:GetChildren()) do if part:IsA("BasePart") then table.insert(hitData, {target, part}) end end
                        if RegisterHit then RegisterHit:FireServer(head, hitData, {}, sessionId) end
                    end)
                end
            end
        end
    end)
    function M:Toggle(v) active = v end
    function M:SetRange(v) maxRange = v end
    return M
end)()

-- ==================== GUN CLICK SL MODULE ====================
local GunClickSL = (function()
    local enabled = false
    local aimPos = nil
    local hookInstalled = false

    local function getClosestTarget()
        local char = lp.Character
        if not char then return nil end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return nil end
        local closest, dist = nil, math.huge
        local myPos = root.Position
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= lp and player.Character then
                local entity = player.Character
                local targetPart = entity:FindFirstChild("HumanoidRootPart")
                if targetPart then
                    local hum = entity:FindFirstChildOfClass("Humanoid")
                    if not hum or hum.Health > 0 then
                        local d = (targetPart.Position - myPos).Magnitude
                        if d < dist then
                            dist = d
                            closest = targetPart
                        end
                    end
                end
            end
        end
        return closest
    end

    local function installHook()
        if hookInstalled then return end
        if not getrawmetatable or not newcclosure or not setreadonly then return end
        hookInstalled = true
        local mt = getrawmetatable(game)
        if not mt then return end
        local oldNamecall = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local args = {...}
            local method = getnamecallmethod()
            if enabled and aimPos and method == "FireServer" then
                local remoteName = tostring(self.Name or self)
                if remoteName:find("ShootGunEvent") then
                    if typeof(args[1]) == "Vector3" then
                        args[1] = aimPos.Position
                    end
                    if typeof(args[2]) == "table" then
                        args[2] = { [1] = aimPos }
                    end
                end
            end
            return oldNamecall(self, unpack(args))
        end)
        setreadonly(mt, true)
    end

    local function startLoop()
        task.spawn(function()
            while enabled do
                aimPos = getClosestTarget()
                task.wait(0.05)
            end
        end)
    end

    local M = {}
    function M:SetEnabled(state)
        if state == enabled then return end
        enabled = state
        if state then
            aimPos = nil
            installHook()
            startLoop()
        else
            aimPos = nil
        end
    end
    return M
end)()

-- ==================== SILENT AIM MODULE (prédiction fixe + override Melee & Sword ====================
SilentAimModule = nil
local saOk, saResult = pcall(function() return (function()
    local module = {}
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local camera = workspace.CurrentCamera
    local RS = game:GetService("ReplicatedStorage")
    local commE = nil
    pcall(function()
        local remotes = RS:FindFirstChild("Remotes") or RS:WaitForChild("Remotes", 5)
        if remotes then
            commE = remotes:FindFirstChild("CommE") or remotes:WaitForChild("CommE", 3)
        end
    end)
    local MouseModule = RS:FindFirstChild("Mouse")
    local Mouse = nil
    if MouseModule and typeof(MouseModule) == "Instance" then
        local ok, res = pcall(require, MouseModule)
        if ok and type(res) == "table" then Mouse = res end
    end

    -- FIXES : pas de toggle dans l'UI, tout est verrouillé en interne
    local SilentAimPlayersEnabled = false
    local SilentAimNPCsEnabled = false
    local PredictionEnabled = true       -- activé par défaut
    local PredictionAmount = 0.12        -- valeur fixe
    local ZSkillorM1 = true
    local ShowFOVCircle = false; local FOVRadius = 100; local FOVMode = "V1"; local AimMode = "360"; local TargetPriority = "Nearest"
    local SoruAutoAimEnabled = false; local SoruAutoAimRange = 300; local SoruTargetingMode = "360"; local SoruFOVType = "V1"; local SoruFOVRadius = 100; local SoruTargetPriority = "Nearest"; local SoruShowFOVCircle = false; local SoruCurrentTarget = nil
    local TracerEnabled = false; local TracerColor = "Red"; local tracerModel, tracerAttachment0, tracerAttachment1, tracerBeam = nil, nil, nil, nil
    local renderConnection, heartbeatConnection = nil, nil
    local currentTool, currentToolCategory = nil, "Melee"
    local PlayersPosition, NPCPosition = nil, nil
    local Selectedplayer = nil
    local characterConnections = {}
    local Skills = {"X"}; local Booms = {}; local maxRange = 1000
    local BlacklistedKeys = {
        Melee = { Z=false, X=false, C=false },
        Sword = { Z=false, X=false },
        Fruit = { Z=false, X=false, C=false, V=false, F=false, TAP=false },
        Gun   = { Z=false, X=false }
    }
    local currentSkillKey = nil; local SKILL_KEYS = {"Z","X","C","V","F","TAP"}
    local lastSkillTime = 0

    -- ==================== OVERRIDE MELEE & SWORD (Yama incluse) ====================
    local OverrideGodhumanSanguineEnabled = true  -- toujours activé en arrière-plan

    -- Fonction élargie : accepte Godhuman, Sanguine, et toutes les épées (dont Yama)
    local function isOverrideTool(tool)
        if not tool then return false end
        local name = string.lower(tool.Name)
        -- On accepte Godhuman, Sanguine, et toutes les épées (catégorie Sword)
        if name == "godhuman" or string.find(name, "sanguine") then
            return true
        end
        -- On vérifie la catégorie via getToolCategory (qui sera définie plus tard)
        -- Mais getToolCategory est définie plus bas, donc on va utiliser une approche directe :
        if currentToolCategory == "Sword" then
            return true
        end
        -- Sinon, on vérifie si le nom contient "yama" (pour être sûr)
        if string.find(name, "yama") then
            return true
        end
        return false
    end

    -- ==================== ROTATION VERS LA CIBLE ====================
    local function faceTarget(targetPos)
        if not targetPos then return end
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local currentPos = hrp.Position
        local lookVector = (Vector3.new(targetPos.X, currentPos.Y, targetPos.Z) - currentPos).Unit
        if lookVector.Magnitude < 0.001 then return end

        local newCFrame = CFrame.lookAt(currentPos, currentPos + lookVector, Vector3.new(0, 1, 0))
        hrp.CFrame = newCFrame

        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = true end
    end

    local function setCurrentSkillKey(key)
        currentSkillKey = key
        lastSkillTime = os.clock()

        if SilentAimPlayersEnabled or SilentAimNPCsEnabled then
            local targetPos = PlayersPosition or NPCPosition
            if targetPos then
                task.spawn(function() faceTarget(targetPos) end)
            end
        end

        task.spawn(function()
            local myTime = lastSkillTime
            task.wait(1.5)
            if lastSkillTime == myTime and currentSkillKey == key then
                currentSkillKey = nil
            end
        end)
    end

    local ScreenGui = Instance.new("ScreenGui"); ScreenGui.Name="FOV_System_Linoria"; ScreenGui.ResetOnSpawn=false; ScreenGui.IgnoreGuiInset=true
    if syn and syn.protect_gui then syn.protect_gui(ScreenGui); ScreenGui.Parent=CoreGui elseif getgui then ScreenGui.Parent=getgui() else ScreenGui.Parent=CoreGui or player:WaitForChild("PlayerGui") end
    local FOVFrame = Instance.new("Frame"); FOVFrame.Name="FOVCircle"; FOVFrame.AnchorPoint=Vector2.new(0.5,0.5); FOVFrame.BackgroundTransparency=1; FOVFrame.Visible=false; FOVFrame.Parent=ScreenGui
    local UIStroke = Instance.new("UIStroke"); UIStroke.Color=Color3.fromRGB(255,0,0); UIStroke.Thickness=2; UIStroke.Parent=FOVFrame
    local FOVCorner = Instance.new("UICorner"); FOVCorner.CornerRadius=UDim.new(1,0); FOVCorner.Parent=FOVFrame
    local SoruFOVFrame = Instance.new("Frame"); SoruFOVFrame.Name="SoruFOVCircle"; SoruFOVFrame.AnchorPoint=Vector2.new(0.5,0.5); SoruFOVFrame.BackgroundTransparency=1; SoruFOVFrame.Visible=false; SoruFOVFrame.Parent=ScreenGui
    local SoruUIStroke = Instance.new("UIStroke"); SoruUIStroke.Color=Color3.fromRGB(0,255,0); SoruUIStroke.Thickness=2; SoruUIStroke.Parent=SoruFOVFrame
    local SoruFOVCorner = Instance.new("UICorner"); SoruFOVCorner.CornerRadius=UDim.new(1,0); SoruFOVCorner.Parent=SoruFOVFrame
    module.ScreenGui = ScreenGui

    local PingService = game:GetService("Stats").Network.ServerStatsItem

    local function getToolCategory(tool)
        if not tool then return "Melee" end
        local name = string.lower(tool.Name)
        local gunNames = {"guitar","rifle","cannon","gun","slingshot","kabucha","serpent bow","bow"}
        for _,g in ipairs(gunNames) do if string.find(name,g) then return "Gun" end end
        local meleeNames = {"claw","godhuman","superhuman","talon","step","karate","breath","kung fu","combat","fist","sanguine"}
        for _,m in ipairs(meleeNames) do if string.find(name,m) then return "Melee" end end
        if string.find(name,"fruit") or string.find(name,"-") then return "Fruit" end
        return "Sword"   -- tout le reste est considéré comme épée
    end

    local function isKeyCurrentlyBlacklisted(key)
        if not key then return false end
        local cat = currentToolCategory
        if BlacklistedKeys[cat] and BlacklistedKeys[cat][key] ~= nil then return BlacklistedKeys[cat][key] end
        return false
    end
    local function getHRP(model) if model and model:FindFirstChild("HumanoidRootPart") then return model.HumanoidRootPart end return nil end
    local function clearConnections() for _,c in ipairs(characterConnections) do pcall(function() c:Disconnect() end) end characterConnections = {} end

    -- ==================== PRÉDICTION INTELLIGENTE FIXE ====================
    local lastVelocity = nil
    local lastDirection = nil

    local function predicted(hrp)
        if not hrp then return nil end
        local hum = hrp.Parent:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return hrp.Position end
        if not PredictionEnabled then return hrp.Position end

        local vel = hrp.Velocity
        local speed = vel.Magnitude

        if speed < 5 then
            lastVelocity = nil
            lastDirection = nil
            return hrp.Position
        end

        local currentDirection = vel.Unit

        if lastDirection then
            local dot = lastDirection:Dot(currentDirection)
            if dot < 0.7 then
                lastVelocity = nil
                lastDirection = nil
                return hrp.Position
            end
        end

        lastDirection = currentDirection
        lastVelocity = vel

        local ping = 0
        pcall(function()
            if PingService then
                ping = PingService:GetValue() / 1000
            end
        end)
        ping = math.clamp(ping, 0, 0.35)
        local predictionFactor = PredictionAmount + ping

        if speed > 100 then
            predictionFactor = math.min(predictionFactor, 0.15)
        end

        return hrp.Position + (vel * predictionFactor)
    end

    local function isAllyWithMe(targetplayer)
        local myGui = player:FindFirstChild("PlayerGui")
        if not myGui then return false end
        local scrolling = myGui:FindFirstChild("Main") and myGui.Main:FindFirstChild("Allies") and myGui.Main.Allies:FindFirstChild("Container") and myGui.Main.Allies.Container:FindFirstChild("Allies") and myGui.Main.Allies.Container.Allies:FindFirstChild("ScrollingFrame")
        if scrolling then for _,frame in pairs(scrolling:GetDescendants()) do if frame:IsA("ImageButton") and frame.Name==targetplayer.Name then return true end end end
        return false
    end
    local function isTargetProtected(targetPlayer)
        if not targetPlayer then return false end
        local char = targetPlayer.Character; if not char then return false end
        if char:GetAttribute("SafeZone")==true or char:GetAttribute("PvpDisabled")==true or char:GetAttribute("CombatProtected")==true or char:GetAttribute("PVP")==false then return true end
        if targetPlayer:GetAttribute("SafeZone")==true or targetPlayer:GetAttribute("PvpDisabled")==true or targetPlayer:GetAttribute("CombatProtected")==true then return true end
        if char:FindFirstChild("SafeZone") or char:FindFirstChild("CombatPD") or char:FindFirstChild("PvpDisabled") then return true end
        if char:FindFirstChildWhichIsA("ForceField") then return true end
        return false
    end
    local function isEnemy(targetplayer)
        if not targetplayer or targetplayer==player then return false end
        if isTargetProtected(targetplayer) then return false end
        local myTeam = player.Team; local targetTeam = targetplayer.Team
        if myTeam and targetTeam then
            if myTeam.Name=="Pirates" and targetTeam.Name=="Marines" then return true
            elseif myTeam.Name=="Marines" and targetTeam.Name=="Pirates" then return true end
            if myTeam.Name=="Pirates" and targetTeam.Name=="Pirates" then return not isAllyWithMe(targetplayer) end
            if myTeam.Name=="Marines" and targetTeam.Name=="Marines" then return false end
        end
        return true
    end
    local function getFOVCenter(mode)
        if mode=="V2" then return UserInputService:GetMouseLocation() end
        if not camera then camera=workspace.CurrentCamera end
        return camera.ViewportSize/2
    end
    local function isTargetValid(hrp, lpHRP, aimMode, fovRadius, fovType)
        if not hrp or not lpHRP then return false end
        if aimMode=="180" then local dir=(hrp.Position-lpHRP.Position).Unit; if lpHRP.CFrame.LookVector:Dot(dir)<0 then return false end
        elseif aimMode=="FOV" then
            local screenPos, onScreen = camera:WorldToViewportPoint(hrp.Position)
            if not onScreen then return false end
            local center = getFOVCenter(fovType)
            if (Vector2.new(screenPos.X, screenPos.Y)-center).Magnitude > fovRadius then return false end
        end
        return true
    end
    local function getClosestplayer(lpHRP)
        if not lpHRP then return nil end
        if TargetPriority=="Lock Player" then
            if Selectedplayer and Selectedplayer.Character and Selectedplayer.Character.Parent then
                if isTargetProtected(Selectedplayer) then return nil end
                local hum = Selectedplayer.Character:FindFirstChildWhichIsA("Humanoid"); local hrp = getHRP(Selectedplayer.Character)
                if hum and hum.Health>0 and hrp then
                    if isTargetValid(hrp, lpHRP, AimMode, FOVRadius, FOVMode) and (hrp.Position-lpHRP.Position).Magnitude <= maxRange then return Selectedplayer end
                end
            end
            return nil
        end
        local valid = {}
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=player and isEnemy(pl) and pl.Character and pl.Character.Parent then
                local hum = pl.Character:FindFirstChildWhichIsA("Humanoid"); local hrp = getHRP(pl.Character)
                if hum and hum.Health>0 and hrp and isTargetValid(hrp, lpHRP, AimMode, FOVRadius, FOVMode) then
                    local dist = (hrp.Position-lpHRP.Position).Magnitude
                    if dist <= maxRange then table.insert(valid, {Player=pl, Humanoid=hum, HRP=hrp, Distance=dist}) end
                end
            end
        end
        if #valid==0 then return nil end
        if AimMode == "360" or AimMode == "180" then
            if TargetPriority=="Nearest" then table.sort(valid, function(a,b) return a.Distance<b.Distance end)
            elseif TargetPriority=="Low HP" then table.sort(valid, function(a,b) return a.Humanoid.Health<b.Humanoid.Health end)
            elseif TargetPriority=="Looking At Me" then table.sort(valid, function(a,b) local dirA=(lpHRP.Position-a.HRP.Position).Unit; local lookA=a.HRP.CFrame.LookVector; local dirB=(lpHRP.Position-b.HRP.Position).Unit; local lookB=b.HRP.CFrame.LookVector; return lookA:Dot(dirA)>lookB:Dot(dirB) end) end
        else
            local center = getFOVCenter(FOVMode)
            table.sort(valid, function(a,b)
                local pA = camera:WorldToViewportPoint(a.HRP.Position)
                local pB = camera:WorldToViewportPoint(b.HRP.Position)
                return (Vector2.new(pA.X, pA.Y) - center).Magnitude < (Vector2.new(pB.X, pB.Y) - center).Magnitude
            end)
        end
        return valid[1].Player
    end
    local function getClosestNPC(lpHRP)
        if not lpHRP then return nil end
        local enemiesFolder = workspace:FindFirstChild("Enemies"); if not enemiesFolder then return nil end
        local closest, closestDist = nil, math.huge
        for _,npc in ipairs(enemiesFolder:GetChildren()) do
            if npc:IsA("Model") then
                local hum = npc:FindFirstChildWhichIsA("Humanoid"); local hrp = getHRP(npc)
                if hum and hum.Health>0 and hrp and isTargetValid(hrp, lpHRP, AimMode, FOVRadius, FOVMode) then
                    local dist = (hrp.Position-lpHRP.Position).Magnitude
                    if dist<=maxRange and dist<closestDist then closestDist=dist; closest=npc end
                end
            end
        end
        return closest
    end

    local SoruPredictedPosition = nil
    local function getSoruTarget(lpHRP)
        if not lpHRP then return nil end
        local valid = {}
        for _,pl in ipairs(Players:GetPlayers()) do
            if pl~=player and pl.Character and pl.Character.Parent then
                if not isEnemy(pl) then continue end
                local hum = pl.Character:FindFirstChildWhichIsA("Humanoid"); local hrp = getHRP(pl.Character)
                if hum and hum.Health>0 and hrp then
                    if isTargetValid(hrp, lpHRP, SoruTargetingMode, SoruFOVRadius, SoruFOVType) then
                        local dist = (hrp.Position-lpHRP.Position).Magnitude
                        if dist <= SoruAutoAimRange then table.insert(valid, {HRP=hrp, Humanoid=hum, Distance=dist}) end
                    end
                end
            end
        end
        if #valid==0 then return nil end
        if SoruTargetingMode == "360" or SoruTargetingMode == "180" then
            if SoruTargetPriority=="Nearest" then table.sort(valid, function(a,b) return a.Distance<b.Distance end)
            elseif SoruTargetPriority=="Low HP" then table.sort(valid, function(a,b) return a.Humanoid.Health<b.Humanoid.Health end)
            elseif SoruTargetPriority=="Looking At Me" then table.sort(valid, function(a,b) local dirA=(lpHRP.Position-a.HRP.Position).Unit; local lookA=a.HRP.CFrame.LookVector; local dirB=(lpHRP.Position-b.HRP.Position).Unit; local lookB=b.HRP.CFrame.LookVector; return lookA:Dot(dirA)>lookB:Dot(dirB) end) end
        else
            local center = getFOVCenter(SoruFOVType)
            table.sort(valid, function(a,b)
                local pA = camera:WorldToViewportPoint(a.HRP.Position)
                local pB = camera:WorldToViewportPoint(b.HRP.Position)
                return (Vector2.new(pA.X, pA.Y) - center).Magnitude < (Vector2.new(pB.X, pB.Y) - center).Magnitude
            end)
        end
        return valid[1].HRP
    end

    task.spawn(function()
        while true do
            task.wait(0.2)
            if SoruAutoAimEnabled then
                local myHRP = getHRP(player.Character)
                local targetHRP = myHRP and getSoruTarget(myHRP)
                if targetHRP then
                    SoruPredictedPosition = targetHRP.Position
                    SoruCurrentTarget = targetHRP
                else
                    SoruCurrentTarget = nil
                    SoruPredictedPosition = nil
                end
            else
                SoruCurrentTarget = nil
                SoruPredictedPosition = nil
            end
        end
    end)

    local function handleAttackRotation(key)
        -- Retirée
    end

    local function createTracer()
        if tracerModel then return end
        tracerModel = Instance.new("Model", workspace); tracerModel.Name="SilentAimTracer"
        tracerAttachment0 = Instance.new("Attachment", tracerModel); tracerAttachment1 = Instance.new("Attachment", tracerModel)
        tracerBeam = Instance.new("Beam", tracerModel)
        tracerBeam.Attachment0 = tracerAttachment0; tracerBeam.Attachment1 = tracerAttachment1
        tracerBeam.Width0=0.1; tracerBeam.Width1=0.1; tracerBeam.FaceCamera=true
        updateTracerColor()
    end
    local function destroyTracer() if tracerModel then tracerModel:Destroy(); tracerModel=nil; tracerAttachment0=nil; tracerAttachment1=nil; tracerBeam=nil end end
    local function updateTracerColor()
        if not tracerBeam then return end
        local colorMap = { Red=Color3.fromRGB(255,0,0), Green=Color3.fromRGB(0,255,0), Blue=Color3.fromRGB(0,0,255), Yellow=Color3.fromRGB(255,255,0), White=Color3.fromRGB(255,255,255) }
        local col = colorMap[TracerColor] or Color3.fromRGB(255,0,0)
        tracerBeam.Color = ColorSequence.new(col)
    end
    function module:SetTracerEnabled(state) TracerEnabled=state; if state then createTracer() else destroyTracer() end end
    function module:SetTracerColor(color) TracerColor=color; updateTracerColor() end

    -- ==================== OVERRIDE MELEE & SWORD : INSTALLATION DU HOOK ====================
    local function installMouseOverride()
        if not getrawmetatable or not setreadonly then return end
        local MouseModuleInstance = RS:FindFirstChild("Mouse")
        if not MouseModuleInstance then return end
        local MouseModule = nil
        pcall(function() MouseModule = require(MouseModuleInstance) end)
        if not MouseModule or typeof(MouseModule) ~= "table" then return end
        local realStore = { Hit = rawget(MouseModule, "Hit"), Target = rawget(MouseModule, "Target") }
        local mmt = getrawmetatable(MouseModule)
        if mmt then pcall(setreadonly, mmt, false) else mmt = {}; setmetatable(MouseModule, mmt) end
        rawset(MouseModule, "Hit", nil); rawset(MouseModule, "Target", nil)
        mmt.__index = function(self, key)
            if key == "Hit" then
                if OverrideGodhumanSanguineEnabled and (SilentAimPlayersEnabled or SilentAimNPCsEnabled) and (PlayersPosition or NPCPosition) and isOverrideTool(currentTool) and currentSkillKey == "Z" and not isKeyCurrentlyBlacklisted(currentSkillKey) then
                    local pos = PlayersPosition or NPCPosition
                    if pos then return CFrame.new(pos) end
                end
                return realStore.Hit
            elseif key == "Target" then
                if OverrideGodhumanSanguineEnabled and (SilentAimPlayersEnabled or SilentAimNPCsEnabled) and (PlayersPosition or NPCPosition) and isOverrideTool(currentTool) and currentSkillKey == "Z" and not isKeyCurrentlyBlacklisted(currentSkillKey) then
                    return nil
                end
                return realStore.Target
            end
            return rawget(self, key)
        end
        mmt.__newindex = function(self, key, value)
            if key == "Hit" or key == "Target" then realStore[key] = value else rawset(self, key, value) end
        end
        setreadonly(mmt, true)
    end
    pcall(installMouseOverride)

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        local keyMap = { [Enum.KeyCode.Z]="Z", [Enum.KeyCode.X]="X", [Enum.KeyCode.C]="C", [Enum.KeyCode.V]="V", [Enum.KeyCode.F]="F" }
        local key = keyMap[input.KeyCode]
        if key then setCurrentSkillKey(key) end
    end)

    local function hookMobileButton(btn)
        if btn:GetAttribute("Hooked") then return end; btn:SetAttribute("Hooked", true)
        local key = btn.Name
        if table.find(SKILL_KEYS, key) then
            btn.Activated:Connect(function() setCurrentSkillKey(key) end)
        end
    end
    spawn(function()
        while not player.PlayerGui do wait(0.5) end
        local pg = player.PlayerGui; local main = pg:WaitForChild("Main",10)
        if main then
            local skills = main:WaitForChild("Skills",10)
            if skills then
                for _,wf in ipairs(skills:GetChildren()) do if wf:IsA("GuiObject") then for _,b in ipairs(wf:GetChildren()) do if b:IsA("ImageButton") or b:IsA("TextButton") then hookMobileButton(b) end end end end
                skills.ChildAdded:Connect(function(wf) if wf:IsA("GuiObject") then for _,b in ipairs(wf:GetChildren()) do if b:IsA("ImageButton") or b:IsA("TextButton") then hookMobileButton(b) end end end end)
            end
        end
    end)

    local function getSkillKeyFromArgs(args)
        for _,arg in ipairs(args) do if type(arg)=="string" and table.find(SKILL_KEYS, arg) then return arg end end
        return nil
    end

    local function startRenderLoop()
        if not renderConnection then
            renderConnection = RunService.RenderStepped:Connect(function()
                if ShowFOVCircle then local center=getFOVCenter(FOVMode); FOVFrame.Position=UDim2.new(0,center.X,0,center.Y); FOVFrame.Size=UDim2.new(0,FOVRadius*2,0,FOVRadius*2); FOVFrame.Visible=true else FOVFrame.Visible=false end
                if SoruShowFOVCircle then local center=getFOVCenter(SoruFOVType); SoruFOVFrame.Position=UDim2.new(0,center.X,0,center.Y); SoruFOVFrame.Size=UDim2.new(0,SoruFOVRadius*2,0,SoruFOVRadius*2); SoruFOVFrame.Visible=true else SoruFOVFrame.Visible=false end
                pcall(function()
                    local lpChar = player.Character; if not lpChar then return end
                    local lpHRP = lpChar:FindFirstChild("HumanoidRootPart"); if not lpHRP then return end
                    if not SilentAimPlayersEnabled and not SilentAimNPCsEnabled then
                        if TracerEnabled and tracerBeam then tracerBeam.Enabled=false end
                        PlayersPosition = nil; NPCPosition = nil
                        return
                    end
                    if SilentAimPlayersEnabled then
                        local targetplayer = getClosestplayer(lpHRP)
                        if targetplayer and targetplayer.Character then
                            PlayersPosition = predicted(getHRP(targetplayer.Character))
                        else PlayersPosition=nil end
                    end
                    if SilentAimNPCsEnabled then
                        local npc = getClosestNPC(lpHRP)
                        if npc then NPCPosition = predicted(getHRP(npc))
                        else NPCPosition=nil end
                    end
                    if TracerEnabled and tracerBeam and tracerAttachment0 and tracerAttachment1 then
                        local targetPos = PlayersPosition or NPCPosition
                        if lpHRP and targetPos then tracerAttachment0.WorldPosition=lpHRP.Position; tracerAttachment1.WorldPosition=targetPos; tracerBeam.Enabled=true
                        else tracerBeam.Enabled=false end
                    end
                end)
            end)
        end
        if not heartbeatConnection then
            heartbeatConnection = RunService.Heartbeat:Connect(function()
                if not ZSkillorM1 or (not SilentAimPlayersEnabled and not SilentAimNPCsEnabled) then return end
                if currentSkillKey and isKeyCurrentlyBlacklisted(currentSkillKey) then return end
                if currentTool and (string.find(string.lower(currentTool.Name),"portal") or string.find(string.lower(currentTool.Name),"lightning")) then return end
                
                -- ========== OVERRIDE MELEE & SWORD ==========
                if not OverrideGodhumanSanguineEnabled then return end
                if not isOverrideTool(currentTool) then return end
                if currentSkillKey ~= "Z" then return end

                local targetPos = PlayersPosition or NPCPosition
                if targetPos and Mouse then
                    local targetCFrame = CFrame.new(targetPos)
                    pcall(function() Mouse.Hit = targetCFrame; Mouse.Target = nil end)
                    if MouseModule then pcall(function() local MouseData = require(MouseModule); MouseData.Hit = targetCFrame; MouseData.Target = nil end) end
                end
                -- ===========================================
            end)
        end
    end

    local function stopRenderLoop()
        if renderConnection then renderConnection:Disconnect(); renderConnection=nil end
        if heartbeatConnection then heartbeatConnection:Disconnect(); heartbeatConnection=nil end
        FOVFrame.Visible=false; SoruFOVFrame.Visible=false; destroyTracer()
        PlayersPosition = nil; NPCPosition = nil
        if Mouse then pcall(function() Mouse.Hit = CFrame.new(0,0,0) end) end
    end

    local Mouse = player:GetMouse()
    spawn(function()
        local mt = getrawmetatable(game); if not mt then return end
        local oldNamecall = mt.__namecall; local oldIndex = mt.__index
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local Method = getnamecallmethod(); local args = {...}
            if args[1]=="TAP" then return oldNamecall(self, ...) end
            local skillKey = getSkillKeyFromArgs(args)
            if skillKey then
                if SilentAimPlayersEnabled or SilentAimNPCsEnabled then
                    local targetPos = PlayersPosition or NPCPosition
                    if targetPos then
                        task.spawn(function() faceTarget(targetPos) end)
                    end
                end
                setCurrentSkillKey(skillKey)
            end
            
            -- SORU AUTO AIM (INTACT)
            if SoruAutoAimEnabled and SoruPredictedPosition and skillKey=="C" then
                for i,arg in ipairs(args) do
                    if typeof(arg)=="Vector3" then
                        args[i]=SoruPredictedPosition
                    end
                end
            end
            
            local skip = false
            if skillKey and isKeyCurrentlyBlacklisted(skillKey) then skip=true
            elseif not skillKey and currentSkillKey and isKeyCurrentlyBlacklisted(currentSkillKey) then skip=true end
            if not skip then
                if Method=="FireServer" then
                    if typeof(args[1])=="Vector3" then
                        if SilentAimPlayersEnabled and PlayersPosition then args[1]=PlayersPosition
                        elseif SilentAimNPCsEnabled and NPCPosition then args[1]=NPCPosition end
                    end
                elseif Method=="InvokeServer" and currentTool and currentTool.Name=="Buddy Sword" then
                    if type(args[1])=="string" and table.find(Skills, args[1]) then
                        if SilentAimPlayersEnabled and PlayersPosition then args[2]=PlayersPosition
                        elseif SilentAimNPCsEnabled and NPCPosition then args[2]=NPCPosition end
                    end
                end
            end
            return oldNamecall(self, unpack(args))
        end)
        mt.__index = newcclosure(function(t,k)
            -- SORU AUTO AIM (INTACT)
            if SoruAutoAimEnabled and t==Mouse and SoruPredictedPosition then
                if k=="Hit" then return CFrame.new(SoruPredictedPosition) end
                if k=="Target" then return nil end
            end
            return oldIndex(t,k)
        end)
        setreadonly(mt, true)
    end)

    local function onCharacterAdded(char)
        clearConnections()
        local hum = char:WaitForChild("Humanoid", 10)
        if hum then
            table.insert(characterConnections, hum.AnimationPlayed:Connect(function(track)
                local anim = track.Animation
                local id = anim and tostring(anim.AnimationId):match("%d+")
                local animName = string.lower(anim and anim.Name or "")
                if bunnyHopEnabled and (string.find(animName, "dash") or string.find(animName, "flashstep") or id == "17555632156" or id == "1846164274" or id == "1846163351") then
                    task.spawn(function()
                        task.wait(0.05)
                        if hum and hum.FloorMaterial ~= Enum.Material.Air then
                            hum:ChangeState(Enum.HumanoidStateType.Jumping)
                        end
                    end)
                end
            end))
        end
        for _,child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") then currentTool=child; currentToolCategory=getToolCategory(child); currentSkillKey=nil
                table.insert(characterConnections, child.AncestryChanged:Connect(function(_,p) if not p then currentTool=nil end end)) end
        end
        table.insert(characterConnections, char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then currentTool=child; currentToolCategory=getToolCategory(child); currentSkillKey=nil
                table.insert(characterConnections, child.AncestryChanged:Connect(function(_,p) if not p then currentTool=nil end end)) end
        end))
        table.insert(characterConnections, char.ChildRemoved:Connect(function(child) if child==currentTool then currentTool=nil end end))
    end
    player.CharacterAdded:Connect(onCharacterAdded)
    if player.Character then onCharacterAdded(player.Character) end

    local UserWantsplayerAim, UserWantsNPCAim = false, false
    function module:SetZSkillorM1(state) ZSkillorM1=state end
    function module:SetPrediction(state) PredictionEnabled=state end
    function module:SetPredictionAmount(amt) PredictionAmount=amt end
    function module:SetDistanceLimit(num) if type(num)=="number" then maxRange=num end end
    function module:SetSelectedPlayer(playerName) if not playerName or playerName=="" then Selectedplayer=nil return end; Selectedplayer=Players:FindFirstChild(playerName) end
    function module:SetPlayerSilentAim(state) UserWantsplayerAim=state; SilentAimPlayersEnabled=state; if state then startRenderLoop() elseif not SilentAimNPCsEnabled then stopRenderLoop() end end
    function module:SetNPCSilentAim(state) UserWantsNPCAim=state; SilentAimNPCsEnabled=state; if state then startRenderLoop() elseif not SilentAimPlayersEnabled then stopRenderLoop() end end
    function module:SetBlacklistKey(cat,key,state) if BlacklistedKeys[cat] and BlacklistedKeys[cat][key]~=nil then BlacklistedKeys[cat][key]=state end end
    function module:IsKeyBlacklisted(cat,key) return BlacklistedKeys[cat] and BlacklistedKeys[cat][key] or false end
    function module:SetAimMode(mode) AimMode=mode end
    function module:SetTargetPriority(prio) TargetPriority=prio end
    function module:SetShowFOVCircle(state) ShowFOVCircle=state end
    function module:SetFOVRadius(num) FOVRadius=num end
    function module:SetFOVMode(mode) FOVMode=mode end
    function module:SetSoruAutoAim(state) SoruAutoAimEnabled=state; if not state then SoruCurrentTarget=nil; SoruPredictedPosition=nil end end
    function module:SetSoruRange(r) SoruAutoAimRange=r end
    function module:SetSoruAimMode(mode) SoruTargetingMode=mode end
    function module:SetSoruFOVType(mode) SoruFOVType=mode end
    function module:SetSoruFOVRadius(r) SoruFOVRadius=r end
    function module:SetSoruPriority(p) SoruTargetPriority=p end
    function module:SetSoruShowFOVCircle(state) SoruShowFOVCircle=state end
    function module:GetTargetPos() return PlayersPosition or NPCPosition end
    return module
end)()
end)

if saOk then
    SilentAimModule = saResult
    print("[Matcha] SilentAim loaded")
else
    warn("[Matcha] SilentAim failed:", saResult)
    SilentAimModule = setmetatable({}, {__index = function() return function() end end})
end

-- ==================== UI CREATION (Matcha UI Library) ====================

print("[Matcha] Building UI...")
-- ==================== MATCHA WINDOW + TABS ====================
local Window
local uiOk, uiErr = pcall(function()
Window = MatchaUI:CreateWindow({
    Name = "Matcha",
    SubTitle = "on top",
    Badge = "PRO",
    User = (game:GetService("Players").LocalPlayer and game:GetService("Players").LocalPlayer.Name) or "User",
    Accent = Color3.fromRGB(255, 60, 140), -- Matcha Pink
    Keybind = Enum.KeyCode.RightControl,
    Logo = "rbxassetid://75285177302938",
    Watermark = true,
    MobileButton = true,
})
end)

if not uiOk then
    warn("[Matcha] UI CreateWindow failed:", uiErr)
    print("[Matcha] UI ERROR:", uiErr)
else
    print("[Matcha] Window created OK")
end

-- Apply Matcha Pink theme
pcall(function()
    if Window then Window:SetTheme("Matcha Pink") end
end)

-- ==================== MACRO TAB ====================
if not Window then
    warn("[Matcha] No Window - UI aborted")
    return
end

local MacroTab = Window:CreateTab("Macro")
local MacroLeft = MacroTab:AddLeftGroupbox("Automation")
MacroLeft:AddToggle({ Name = "Enable AHK Soru", Default = false, Callback = function(v) if v then LoadAHKsoru() else UnloadAHKsoru() end end })
MacroLeft:AddToggle({ Name = "Enable AHK Combo", Default = false, Callback = function(v) if v then LoadAHKComboScript() else UnloadAHKComboScript() end end })

local SoruGroup = MacroTab:AddRightGroupbox("Soru Auto Aim")
SoruGroup:AddToggle({ Name = "Enable Soru Auto Aim", Default = false, Callback = function(v) SilentAimModule:SetSoruAutoAim(v) end })
SoruGroup:AddDropdown({ Name = "Aim Mode", Options = {"360","180","FOV"}, Default = "360", Callback = function(v) SilentAimModule:SetSoruAimMode(v) end })
SoruGroup:AddDropdown({ Name = "FOV Type", Options = {"V1","V2"}, Default = "V1", Callback = function(v) SilentAimModule:SetSoruFOVType(v) end })
SoruGroup:AddDropdown({ Name = "Target Priority", Options = {"Nearest","Low HP","Looking At Me"}, Default = "Nearest", Callback = function(v) SilentAimModule:SetSoruPriority(v) end })
SoruGroup:AddSlider({ Name = "FOV Radius", Min = 10, Max = 800, Default = 100, Callback = function(v) SilentAimModule:SetSoruFOVRadius(v) end })
SoruGroup:AddSlider({ Name = "Max Range", Min = 50, Max = 500, Default = 300, Suffix = " studs", Callback = function(v) SilentAimModule:SetSoruRange(v) end })
SoruGroup:AddToggle({ Name = "Show FOV Circle", Default = false, Callback = function(v) SilentAimModule:SetSoruShowFOVCircle(v) end })

-- ==================== SILENT AIM TAB ====================
local SATab = Window:CreateTab("Silent Aim")
local MainGroup = SATab:AddLeftGroupbox("Main")
MainGroup:AddToggle({ Name = "Player Silent Aim", Default = false, Callback = function(v) SilentAimModule:SetPlayerSilentAim(v) end })
MainGroup:AddToggle({ Name = "NPC Silent Aim", Default = false, Callback = function(v) SilentAimModule:SetNPCSilentAim(v) end })

local TargetGroup = SATab:AddLeftGroupbox("Target Settings")
TargetGroup:AddDropdown({ Name = "Aim Angle Mode", Options = {"360","180","FOV"}, Default = "360", Callback = function(v) SilentAimModule:SetAimMode(v) end })
TargetGroup:AddDropdown({ Name = "Target Priority", Options = {"Nearest","Low HP","Looking At Me","Lock Player"}, Default = "Nearest", Callback = function(v) SilentAimModule:SetTargetPriority(v) end })

local FOVGroup = SATab:AddLeftGroupbox("FOV Settings")
FOVGroup:AddToggle({ Name = "Show FOV Circle", Default = false, Callback = function(v) SilentAimModule:SetShowFOVCircle(v) end })
FOVGroup:AddDropdown({ Name = "FOV Mode", Options = {"V1","V2"}, Default = "V1", Callback = function(v) SilentAimModule:SetFOVMode(v) end })
FOVGroup:AddSlider({ Name = "FOV Radius Size", Min = 10, Max = 800, Default = 100, Callback = function(v) SilentAimModule:SetFOVRadius(v) end })

local M1ExtGroup = SATab:AddRightGroupbox("M1 Extender")
M1ExtGroup:AddToggle({ Name = "Enable M1 Extender", Default = false, Callback = function(v) M1Extender:Toggle(v) end })
M1ExtGroup:AddSlider({ Name = "Extender Range", Min = 10, Max = 100, Default = 50, Callback = function(v) M1Extender:SetRange(v) end })

local GunGroup = SATab:AddRightGroupbox("Gun Click SL")
GunGroup:AddToggle({ Name = "Enable Gun Click SL", Default = false, Callback = function(v) GunClickSL:SetEnabled(v) end })

local OptionsGroup = SATab:AddRightGroupbox("Options")
local PlayerDropdown = OptionsGroup:AddDropdown({ Name = "Target Player List", Options = {"None"}, Default = "None", Callback = function(v) SilentAimModule:SetSelectedPlayer(v) end })
local function refreshPlayerList()
    local list = {"None"}
    for _,p in ipairs(Players:GetPlayers()) do if p ~= lp then table.insert(list, p.Name) end end
    if PlayerDropdown and PlayerDropdown.Refresh then PlayerDropdown:Refresh(list) end
end
task.spawn(function() while true do refreshPlayerList(); task.wait(5) end end)
OptionsGroup:AddButton({ Name = "Refresh Player List", Callback = refreshPlayerList })
OptionsGroup:AddSlider({ Name = "Max Range", Min = 100, Max = 3000, Default = 1000, Suffix = "m", Callback = function(v) SilentAimModule:SetDistanceLimit(v) end })
OptionsGroup:AddToggle({ Name = "Enable Tracer", Default = false, Callback = function(v) SilentAimModule:SetTracerEnabled(v) end })
OptionsGroup:AddDropdown({ Name = "Tracer Color", Options = {"Red","Green","Blue","Yellow","White"}, Default = "Red", Callback = function(v) SilentAimModule:SetTracerColor(v) end })

-- ==================== SA BLACKLIST TAB ====================
local BLTab = Window:CreateTab("SA Blacklist")
local BlacklistLeft = BLTab:AddLeftGroupbox("Blacklist Melee & Fruit")
local BlacklistRight = BLTab:AddRightGroupbox("Blacklist Swords & Guns")

BlacklistLeft:AddLabel("--- MELEES ---")
for _,key in ipairs({"Z","X","C"}) do
    BlacklistLeft:AddToggle({ Name = "Melee: Blacklist "..key, Default = false, Callback = function(v) SilentAimModule:SetBlacklistKey("Melee", key, v) end })
end
BlacklistLeft:AddLabel("--- FRUITS ---")
for _,key in ipairs({"Z","X","C","V","F","TAP"}) do
    BlacklistLeft:AddToggle({ Name = "Fruit: Blacklist "..key, Default = false, Callback = function(v) SilentAimModule:SetBlacklistKey("Fruit", key, v) end })
end
BlacklistRight:AddLabel("--- SWORDS ---")
for _,key in ipairs({"Z","X"}) do
    BlacklistRight:AddToggle({ Name = "Sword: Blacklist "..key, Default = false, Callback = function(v) SilentAimModule:SetBlacklistKey("Sword", key, v) end })
end
BlacklistRight:AddLabel("--- GUNS ---")
for _,key in ipairs({"Z","X"}) do
    BlacklistRight:AddToggle({ Name = "Gun: Blacklist "..key, Default = false, Callback = function(v) SilentAimModule:SetBlacklistKey("Gun", key, v) end })
end

-- ==================== GLITCH TAB ====================
local GlitchTab = Window:CreateTab("Glitch")
local SanguineGroup = GlitchTab:AddLeftGroupbox("Sanguine Z Boost")
SanguineGroup:AddToggle({ Name = "Enable Sanguine", Default = false, Callback = function(v) multiEnabled=v; if not v then multiCharging=false; multiChargeStart=0 end end })
SanguineGroup:AddSlider({ Name = "Power", Min = 100, Max = 5000, Default = 400, Suffix = " force", Callback = function(v) multiPower=v end })
SanguineGroup:AddSlider({ Name = "Duration (cs)", Min = 10, Max = 200, Default = 90, Suffix = " cs", Callback = function(v) multiDuration=v/100 end })
SanguineGroup:AddSlider({ Name = "Min Charge", Min = 1, Max = 50, Default = 10, Callback = function(v) multiRequiredCharge=v/10 end })

local DTalonGroup = GlitchTab:AddLeftGroupbox("DTalon Z Boost")
DTalonGroup:AddToggle({ Name = "Enable DTalon", Default = false, Callback = function(v) dtalonEnabled=v; if not v then dtalonCharging=false; dtalonChargeStart=0 end end })
DTalonGroup:AddSlider({ Name = "Power", Min = 100, Max = 5000, Default = 400, Suffix = " force", Callback = function(v) dtalonPower=v end })
DTalonGroup:AddSlider({ Name = "Duration (cs)", Min = 10, Max = 200, Default = 90, Suffix = " cs", Callback = function(v) dtalonDuration=v/100 end })
DTalonGroup:AddSlider({ Name = "Min Charge", Min = 1, Max = 50, Default = 10, Callback = function(v) dtalonRequiredCharge=v/10 end })

local BigSkinGroup = GlitchTab:AddLeftGroupbox("Big Skin Bug")
BigSkinGroup:AddToggle({ Name = "Enable Big Skin Bug", Default = false, Callback = function(v) if v then enableBigSkin() else disableBigSkin() end end })

local DiamondGroup = GlitchTab:AddRightGroupbox("Diamond Boost")
DiamondGroup:AddToggle({ Name = "Enable Diamond", Default = false, Callback = function(v) diamondEnabled=v; if not v then diamondCharging=false; diamondChargeStart=0 end end })
DiamondGroup:AddSlider({ Name = "Power", Min = 100, Max = 5000, Default = 250, Suffix = " force", Callback = function(v) diamondPower=v end })
DiamondGroup:AddSlider({ Name = "Duration (cs)", Min = 10, Max = 200, Default = 30, Suffix = " cs", Callback = function(v) diamondDuration=v/100 end })
DiamondGroup:AddSlider({ Name = "Min Charge", Min = 1, Max = 50, Default = 10, Callback = function(v) diamondRequiredCharge=v/10 end })

local EClawGroup = GlitchTab:AddRightGroupbox("EClaw X Boost")
EClawGroup:AddToggle({ Name = "Enable EClaw Boost", Default = false, Callback = function(v) EClawBoost:Toggle(v) end })
EClawGroup:AddSlider({ Name = "Power", Min = 100, Max = 5000, Default = 400, Suffix = " force", Callback = function(v) EClawBoost:SetPower(v) end })
EClawGroup:AddSlider({ Name = "Duration (cs)", Min = 10, Max = 200, Default = 170, Suffix = " cs", Callback = function(v) EClawBoost:SetDuration(v/100) end })
EClawGroup:AddSlider({ Name = "Min Charge", Min = 0, Max = 50, Default = 0, Callback = function(v) EClawBoost:SetRequiredCharge(v/10) end })

-- ==================== MOVEMENT TAB ====================
local MoveTab = Window:CreateTab("Movement")
local MoveGroup = MoveTab:AddLeftGroupbox("Player Movement")
MoveGroup:AddToggle({ Name = "Bunny Hop", Default = false, Callback = function(v) bunnyHopEnabled=v end })

local SuperJumpGroup = MoveTab:AddLeftGroupbox("Super Jump")
SuperJumpGroup:AddToggle({ Name = "Enable Super Jump", Default = false, Callback = function(v) superJumpEnabled=v; updateSuperJumpState(); if not v then resetSuperJumpToNormal(); if superJumpButton then destroySuperJumpButton() end end end })
SuperJumpGroup:AddDropdown({ Name = "Mode", Options = {"V1","V2","V3"}, Default = "V1", Callback = function(v) superJumpMode=v; updateSuperJumpState() end })
SuperJumpGroup:AddSlider({ Name = "Jump Power", Min = 50, Max = 500, Default = 150, Callback = function(v) superJumpPower=v; if superJumpEnabled and superJumpMode=="V1" then applySuperJumpV1() end end })

local DashLengthGroup = MoveTab:AddRightGroupbox("Dash Length")
DashLengthGroup:AddToggle({ Name = "Enable Dash Length", Default = false, Callback = function(v)
    dashLengthEnabled=v
    if v then
        if dashLengthConnection then task.cancel(dashLengthConnection) end
        dashLengthConnection = task.spawn(function()
            while dashLengthEnabled do task.wait(0.1)
                local character = lp.Character
                if character then
                    local cv = character:GetAttribute("DashLength")
                    if cv ~= dashLengthValue then character:SetAttribute("DashLength", dashLengthValue); character:SetAttribute("DashLengthAir", dashLengthValue) end
                end
            end
        end)
    else
        if dashLengthConnection then task.cancel(dashLengthConnection); dashLengthConnection=nil end
        if lp.Character then lp.Character:SetAttribute("DashLength",1); lp.Character:SetAttribute("DashLengthAir",1) end
    end
end })
DashLengthGroup:AddSlider({ Name = "Dash Distance", Min = 1, Max = 300, Default = 1, Callback = function(v) dashLengthValue=v end })

local SpeedGroup = MoveTab:AddLeftGroupbox("Speed Hack")
SpeedGroup:AddToggle({ Name = "Enable Speed Hack", Default = false, Flag = "SpeedHackToggle", Callback = function(v) if v then StartSpeedHack(); CreateSpeedMiniToggle() else StopSpeedHack(); DestroySpeedMiniToggle() end end })
SpeedGroup:AddDropdown({ Name = "Mode", Options = {"WalkSpeed","CFrame","Velocity","TP-Flash","AnimSpeed"}, Default = "WalkSpeed", Callback = function(v) speedSettings.mode=v end })
SpeedGroup:AddSlider({ Name = "Speed Value", Min = 16, Max = 500, Default = 50, Callback = function(v) speedSettings.speedValue=v end })

local FlyGroup = MoveTab:AddRightGroupbox("Fly")
FlyGroup:AddToggle({ Name = "Toggle Fly", Default = false, Flag = "FlyToggle", Callback = function(v) if v then StartFly(); CreateFlyMiniToggle() else StopFly(); DestroyFlyMiniToggle() end; flySettings.flyActive=v end })
FlyGroup:AddDropdown({ Name = "Mode", Options = {"CFrame","Velocity","Swim","TP-Fast","Float","Tween"}, Default = "CFrame", Callback = function(v) flySettings.mode=v; if flySettings.flyActive then StopFly(); StartFly() end end })
FlyGroup:AddSlider({ Name = "Speed", Min = 10, Max = 500, Default = 50, Callback = function(v) flySettings.speed=v end })
FlyGroup:AddToggle({ Name = "NoClip", Default = false, Callback = function(v) flySettings.noclipActive=v; if v then StartNoClip() else StopNoClip() end end })

local DashGlitchGroup = MoveTab:AddRightGroupbox("Skull Guitar Dash")
DashGlitchGroup:AddToggle({ Name = "Enable Dash Glitch", Default = false, Callback = function(v) DashGlitch:SetEnabled(v) end })
DashGlitchGroup:AddDropdown({ Name = "Version", Options = {"V1 (Auto)","V2 (Manual Tap)"}, Default = "V1 (Auto)", Callback = function(v)
    local ver = v:match("^(%w+)")
    DashGlitch:SetVersion(ver)
end })
DashGlitchGroup:AddSlider({ Name = "Cooldown", Min = 0.2, Max = 5, Default = 1.5, Suffix = "s", Callback = function(v) DashGlitch:SetCooldown(v) end })
DashGlitchGroup:AddSlider({ Name = "Dash Length", Min = 10, Max = 500, Default = 190, Callback = function(v) DashGlitch:SetDashLength(v) end })
DashGlitchGroup:AddSlider({ Name = "Propulsion", Min = 50, Max = 1000, Default = 350, Callback = function(v) DashGlitch:SetSpeedBoost(v) end })
DashGlitchGroup:AddSlider({ Name = "Air Speed", Min = 50, Max = 1000, Default = 400, Callback = function(v) DashGlitch:SetAirWalkSpeed(v) end })

lp.CharacterAdded:Connect(function(char) if dashLengthEnabled then task.wait(0.1); char:SetAttribute("DashLength", dashLengthValue); char:SetAttribute("DashLengthAir", dashLengthValue) end end)

-- ==================== APPEARANCE TAB ====================
local ApparenceTab = Window:CreateTab("Appearance")
local HeadlessGroup = ApparenceTab:AddLeftGroupbox("Fake Headless")
HeadlessGroup:AddDropdown({ Name = "Version", Options = {"V1","V2"}, Default = "V1", Callback = function(v) fakeHeadlessVersion=v; if fakeHeadlessEnabled then removeFakeHeadless(); applyFakeHeadless() end end })
HeadlessGroup:AddToggle({ Name = "Enable Fake Headless", Default = false, Callback = function(v) fakeHeadlessEnabled=v; if v then applyFakeHeadless() else removeFakeHeadless() end end })

local KorbloxGroup = ApparenceTab:AddRightGroupbox("Fake Korblox")
KorbloxGroup:AddDropdown({ Name = "Version", Options = {"V1","V2"}, Default = "V1", Callback = function(v) fakeKorbloxVersion=v; if fakeKorbloxEnabled then removeFakeKorblox(); applyFakeKorblox() end end })
KorbloxGroup:AddToggle({ Name = "Enable Fake Korblox", Default = false, Callback = function(v) fakeKorbloxEnabled=v; if v then applyFakeKorblox() else removeFakeKorblox() end end })

-- ==================== MISC TAB ====================
local MiscTab = Window:CreateTab("Misc")
local FontChangerGroup = MiscTab:AddLeftGroupbox("Font Changer")
local fontList = {}
for _,v in Enum.Font:GetEnumItems() do table.insert(fontList, tostring(v):split(".")[3]) end
FontChangerGroup:AddDropdown({ Name = "Font Style", Options = fontList, Default = "Gotham", Callback = function(v) fontPreset=v; if fontChangerEnabled then disableFonts(); enableFonts() end end })
FontChangerGroup:AddToggle({ Name = "Enable Font Changer", Default = false, Callback = function(v) fontChangerEnabled=v; if v then enableFonts() else disableFonts() end end })

local AntiMoverGroup = MiscTab:AddRightGroupbox("Anti Mover")
AntiMoverGroup:AddToggle({ Name = "Enable Anti Mover", Default = false, Callback = function(v)
    antiMoverEnabled=v
    if v then
        local function add(char) if not char:FindFirstChild("AntiMover") then Instance.new("Folder", char).Name="AntiMover" end end
        if lp.Character then add(lp.Character) end
        antiMoverConnection = lp.CharacterAdded:Connect(add)
    else
        if antiMoverConnection then antiMoverConnection:Disconnect(); antiMoverConnection=nil end
        if lp.Character and lp.Character:FindFirstChild("AntiMover") then lp.Character.AntiMover:Destroy() end
    end
end })

local UnbreakableGroup = MiscTab:AddRightGroupbox("Unbreakable")
UnbreakableGroup:AddToggle({ Name = "Enable Unbreakable", Default = false, Callback = function(v)
    unbreakableEnabled=v
    if v then
        if unbreakableConnection then task.cancel(unbreakableConnection) end
        unbreakableConnection = task.spawn(function()
            while unbreakableEnabled do task.wait(0.1); if lp.Character and lp.Character:GetAttribute("UnbreakableAll")~=true then lp.Character:SetAttribute("UnbreakableAll", true) end end
        end)
    else
        if unbreakableConnection then task.cancel(unbreakableConnection); unbreakableConnection=nil end
        if lp.Character then lp.Character:SetAttribute("UnbreakableAll", false) end
    end
end })

local NoGFXGroup = MiscTab:AddRightGroupbox("No GFX")
NoGFXGroup:AddDropdown({ Name = "No GFX Mode", Options = {"Off","V1","V2"}, Default = "Off", Callback = function(v) setNoGfxMode(v) end })

local DeleteShipGroup = MiscTab:AddLeftGroupbox("Delete Ship")
DeleteShipGroup:AddToggle({ Name = "Enable Delete Ship", Default = false, Callback = function(v)
    deleteShipActive = v
    if v then startDeleteShipLoop() end
end })

local WalkOnWaterGroup = MiscTab:AddLeftGroupbox("Walk on Water")
WalkOnWaterGroup:AddToggle({ Name = "Enable Walk on Water", Default = false, Callback = function(v) WalkOnWaterEnabled = v end })

local AntiLavaGroup = MiscTab:AddLeftGroupbox("Anti Lava")
AntiLavaGroup:AddToggle({ Name = "Enable Anti Lava", Default = false, Callback = function(v)
    antiLavaActive = v
    if v then startAntiLava() else stopAntiLava() end
end })

-- ==================== ESP TAB ====================
local ESPTab = Window:CreateTab("ESP")
local ESPGroup = ESPTab:AddLeftGroupbox("ESP Settings")
local ESPVisualGroup = ESPTab:AddRightGroupbox("ESP Appearance")

ESPGroup:AddToggle({ Name = "Enable ESP", Default = false, Callback = function(v) ESPModule:SetESPEnabled(v) end })
ESPGroup:AddToggle({ Name = "Show Box", Default = true, Callback = function(v) ESPModule:SetShowBox(v) end })
ESPGroup:AddToggle({ Name = "Show Name", Default = true, Callback = function(v) ESPModule:SetShowName(v) end })
ESPGroup:AddToggle({ Name = "Show Distance", Default = true, Callback = function(v) ESPModule:SetShowDistance(v) end })
ESPGroup:AddToggle({ Name = "Show Health Bar", Default = true, Callback = function(v) ESPModule:SetShowHealth(v) end })
ESPGroup:AddToggle({ Name = "Show All Players", Default = false, Callback = function(v) ESPModule:SetShowAllPlayers(v) end })
ESPGroup:AddDropdown({ Name = "Line Origin", Options = {"Player","Center","Top"}, Default = "Player", Callback = function(v) ESPModule:SetLineOrigin(v) end })

ESPVisualGroup:AddToggle({ Name = "Show Tracers (Lines)", Default = true, Callback = function(v) ESPModule:SetShowLine(v) end })
ESPVisualGroup:AddDropdown({ Name = "Box Color", Options = {"Red","Green","Blue","Yellow","White","Cyan","Magenta"}, Default = "Red", Callback = function(v) ESPModule:SetBoxColor(v) end })
ESPVisualGroup:AddDropdown({ Name = "Text Color", Options = {"Red","Green","Blue","Yellow","White","Cyan","Magenta"}, Default = "White", Callback = function(v) ESPModule:SetTextColor(v) end })
ESPVisualGroup:AddDropdown({ Name = "Line Color", Options = {"Red","Green","Blue","Yellow","White","Cyan","Magenta"}, Default = "Red", Callback = function(v) ESPModule:SetLineColor(v) end })

-- ==================== SETTINGS TAB ====================
local SettingsTab = Window:CreateTab("Settings")
local MenuGroup = SettingsTab:AddLeftGroupbox("Menu")

local function closeTheScript()
    _G.MatchaLoaded = false
    _G.MatchaAuthToken = nil
    _G.MatchaScriptBasiqueRunning = nil
    _G.MatchaAHKRunning = nil
    _G.MatchaComboRunning = nil

    pcall(UnloadAHKsoru)
    pcall(UnloadAHKComboScript)

    pcall(function()
        if Window and Window.ScreenGui then Window.ScreenGui:Destroy() end
    end)

    pcall(function()
        local containers = {lp:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}
        if get_hidden_gui then table.insert(containers, get_hidden_gui()) end
        for _, parent in ipairs(containers) do
            if parent then
                for _, g in pairs(parent:GetChildren()) do
                    if g:IsA("ScreenGui") and (g.Name:find("Matcha") or g.Name:find("matcha") or g.Name:find("Nameless") or g.Name:find("nameless") or g.Name:find("AHK") or g.Name:find("NM_Notify") or g.Name:find("Obsidian") or g.Name:find("Linoria")) then
                        g:Destroy()
                    end
                end
            end
        end
    end)
end

MenuGroup:AddButton({ Name = "Unload Menu", Callback = function() if Window.ScreenGui then Window.ScreenGui:Destroy() end end })
MenuGroup:AddButton({ Name = "Close The Script", Callback = closeTheScript })

-- Build Theme + Config cards using built-in managers
pcall(function()
    local ThemeCard = SettingsTab:AddRightGroupbox("Theme Manager")
    MatchaUI.ThemeManager:BuildThemeCard(ThemeCard, Window)
end)

pcall(function()
    local ConfigCard = SettingsTab:AddLeftGroupbox("Save Manager")
    MatchaUI.SaveManager:SetFolder("MatchaConfigs")
    MatchaUI.SaveManager:BuildConfigCard(ConfigCard, Window)
    MatchaUI.SaveManager:AutoLoad()
end)

-- Chat commands
local function onChatted(msg)
    local msgLower = msg:lower()
    if not msgLower:match("^/e%s+") then return end
    local command = msgLower:gsub("^/e%s+", ""):gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
    if command == "hide" then
        if Window.MainFrame then Window.MainFrame.Visible = false end
    elseif command == "unhide" or command == "show" then
        if Window.MainFrame then Window.MainFrame.Visible = true end
    end
end
lp.Chatted:Connect(onChatted)

MatchaUI:Notify({
    Title = "Matcha",
    Content = "Script loaded successfully!",
    Duration = 3,
    Type = "Success"
})

print("[Matcha] Loaded with Matcha UI Library")
