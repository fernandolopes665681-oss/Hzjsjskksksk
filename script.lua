--[[
    Premium Movement Controller UI
    Script completo para controle de WalkSpeed e JumpPower
    Design moderno, animações fluidas e código modular
]]

-- Serviços
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Variáveis do jogador
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Configurações padrão
local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50
local MIN_WALKSPEED = 16
local MAX_WALKSPEED = 500
local MIN_JUMP = 50
local MAX_JUMP = 500

-- Variáveis de estado
local isMinimized = false
local currentWalkSpeed = DEFAULT_WALKSPEED
local currentJumpPower = DEFAULT_JUMPPOWER

-- Configurações de animação
local TWEEN_INFO = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local TWEEN_INFO_FAST = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

-- Criar ScreenGui principal
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PremiumMovementUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Função para criar sombra
local function createShadow(parent, size)
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://6014261993"
    shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    shadow.ImageTransparency = 0.5
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(49, 49, 49, 49)
    shadow.Size = size or UDim2.new(1, 30, 1, 30)
    shadow.Position = UDim2.new(0, -15, 0, -15)
    shadow.Parent = parent
    shadow.ZIndex = 0
    return shadow
end

-- Criar janela principal
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 320, 0, 380)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
mainFrame.ZIndex = 1

-- Sombra da janela principal
createShadow(mainFrame, UDim2.new(1, 30, 1, 30))

-- Cantos arredondados da janela principal
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

-- Barra de título
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 50)
titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame
titleBar.ZIndex = 2

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

-- Corrigir cantos da barra de título
local titlePadding = Instance.new("Frame")
titlePadding.Size = UDim2.new(1, 0, 0, 12)
titlePadding.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
titlePadding.BorderSizePixel = 0
titlePadding.Parent = titleBar
titlePadding.ZIndex = 2

-- Título
local titleText = Instance.new("TextLabel")
titleText.Name = "TitleText"
titleText.Size = UDim2.new(0.7, 0, 1, 0)
titleText.Position = UDim2.new(0, 15, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "Movement Controller"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.TextSize = 18
titleText.Font = Enum.Font.GothamBold
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar
titleText.ZIndex = 3

-- Gradiente de título
local titleGradient = Instance.new("UIGradient")
titleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 180, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 120, 255))
})
titleGradient.Parent = titleText

-- Botão de minimizar
local minimizeButton = Instance.new("TextButton")
minimizeButton.Name = "MinimizeButton"
minimizeButton.Size = UDim2.new(0, 30, 0, 30)
minimizeButton.Position = UDim2.new(1, -40, 0, 10)
minimizeButton.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
minimizeButton.BorderSizePixel = 0
minimizeButton.Text = "—"
minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeButton.TextSize = 16
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.Parent = titleBar
minimizeButton.ZIndex = 3

local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 6)
minimizeCorner.Parent = minimizeButton

-- Conteúdo principal
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -30, 1, -70)
contentFrame.Position = UDim2.new(0, 15, 0, 60)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame
contentFrame.ZIndex = 2

-- Função para criar seções
local function createSection(parent, title, yPosition)
    local section = Instance.new("Frame")
    section.Name = title.."Section"
    section.Size = UDim2.new(1, 0, 0, 130)
    section.Position = UDim2.new(0, 0, 0, yPosition)
    section.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    section.BorderSizePixel = 0
    section.Parent = parent
    section.ZIndex = 2
    
    local sectionCorner = Instance.new("UICorner")
    sectionCorner.CornerRadius = UDim.new(0, 8)
    sectionCorner.Parent = section
    
    -- Título da seção
    local sectionTitle = Instance.new("TextLabel")
    sectionTitle.Size = UDim2.new(1, -20, 0, 25)
    sectionTitle.Position = UDim2.new(0, 10, 0, 10)
    sectionTitle.BackgroundTransparency = 1
    sectionTitle.Text = title
    sectionTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
    sectionTitle.TextSize = 14
    sectionTitle.Font = Enum.Font.GothamSemibold
    sectionTitle.TextXAlignment = Enum.TextXAlignment.Left
    sectionTitle.Parent = section
    sectionTitle.ZIndex = 3
    
    return section
end

-- Criar seção WalkSpeed
local walkSpeedSection = createSection(contentFrame, "Walk Speed", 0)

-- Slider de WalkSpeed
local walkSpeedSlider = Instance.new("Frame")
walkSpeedSlider.Name = "WalkSpeedSlider"
walkSpeedSlider.Size = UDim2.new(1, -20, 0, 6)
walkSpeedSlider.Position = UDim2.new(0, 10, 0, 45)
walkSpeedSlider.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
walkSpeedSlider.BorderSizePixel = 0
walkSpeedSlider.Parent = walkSpeedSection
walkSpeedSlider.ZIndex = 3

local walkSliderCorner = Instance.new("UICorner")
walkSliderCorner.CornerRadius = UDim.new(0, 3)
walkSliderCorner.Parent = walkSpeedSlider

-- Preenchimento do slider
local walkSpeedFill = Instance.new("Frame")
walkSpeedFill.Name = "WalkSpeedFill"
walkSpeedFill.Size = UDim2.new(0, 0, 1, 0)
walkSpeedFill.BackgroundColor3 = Color3.fromRGB(100, 180, 255)
walkSpeedFill.BorderSizePixel = 0
walkSpeedFill.Parent = walkSpeedSlider
walkSpeedFill.ZIndex = 4

local walkFillCorner = Instance.new("UICorner")
walkFillCorner.CornerRadius = UDim.new(0, 3)
walkFillCorner.Parent = walkSpeedFill

local walkFillGradient = Instance.new("UIGradient")
walkFillGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 180, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 100, 255))
})
walkFillGradient.Parent = walkSpeedFill

-- Botão do slider
local walkSpeedButton = Instance.new("TextButton")
walkSpeedButton.Name = "WalkSpeedButton"
walkSpeedButton.Size = UDim2.new(0, 18, 0, 18)
walkSpeedButton.Position = UDim2.new(0, -9, 0.5, -9)
walkSpeedButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
walkSpeedButton.BorderSizePixel = 0
walkSpeedButton.Text = ""
walkSpeedButton.Parent = walkSpeedFill
walkSpeedButton.ZIndex = 5

local walkButtonCorner = Instance.new("UICorner")
walkButtonCorner.CornerRadius = UDim.new(0, 9)
walkButtonCorner.Parent = walkSpeedButton

-- Valor do WalkSpeed
local walkSpeedValue = Instance.new("TextLabel")
walkSpeedValue.Name = "WalkSpeedValue"
walkSpeedValue.Size = UDim2.new(1, -20, 0, 30)
walkSpeedValue.Position = UDim2.new(0, 10, 0, 60)
walkSpeedValue.BackgroundTransparency = 1
walkSpeedValue.Text = "WalkSpeed: "..currentWalkSpeed
walkSpeedValue.TextColor3 = Color3.fromRGB(150, 150, 150)
walkSpeedValue.TextSize = 16
walkSpeedValue.Font = Enum.Font.GothamMedium
walkSpeedValue.TextXAlignment = Enum.TextXAlignment.Center
walkSpeedValue.Parent = walkSpeedSection
walkSpeedValue.ZIndex = 3

-- Input de WalkSpeed
local walkSpeedInput = Instance.new("TextBox")
walkSpeedInput.Name = "WalkSpeedInput"
walkSpeedInput.Size = UDim2.new(0.4, 0, 0, 30)
walkSpeedInput.Position = UDim2.new(0.3, 0, 0, 95)
walkSpeedInput.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
walkSpeedInput.BorderSizePixel = 0
walkSpeedInput.Text = tostring(currentWalkSpeed)
walkSpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
walkSpeedInput.TextSize = 14
walkSpeedInput.Font = Enum.Font.GothamMedium
walkSpeedInput.PlaceholderText = "Valor"
walkSpeedInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
walkSpeedInput.Parent = walkSpeedSection
walkSpeedInput.ZIndex = 3

local walkInputCorner = Instance.new("UICorner")
walkInputCorner.CornerRadius = UDim.new(0, 6)
walkInputCorner.Parent = walkSpeedInput

-- Criar seção Jump
local jumpSection = createSection(contentFrame, "Jump Power", 145)

-- Slider de Jump
local jumpSlider = Instance.new("Frame")
jumpSlider.Name = "JumpSlider"
jumpSlider.Size = UDim2.new(1, -20, 0, 6)
jumpSlider.Position = UDim2.new(0, 10, 0, 45)
jumpSlider.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
jumpSlider.BorderSizePixel = 0
jumpSlider.Parent = jumpSection
jumpSlider.ZIndex = 3

local jumpSliderCorner = Instance.new("UICorner")
jumpSliderCorner.CornerRadius = UDim.new(0, 3)
jumpSliderCorner.Parent = jumpSlider

-- Preenchimento do slider
local jumpFill = Instance.new("Frame")
jumpFill.Name = "JumpFill"
jumpFill.Size = UDim2.new(0, 0, 1, 0)
jumpFill.BackgroundColor3 = Color3.fromRGB(180, 120, 255)
jumpFill.BorderSizePixel = 0
jumpFill.Parent = jumpSlider
jumpFill.ZIndex = 4

local jumpFillCorner = Instance.new("UICorner")
jumpFillCorner.CornerRadius = UDim.new(0, 3)
jumpFillCorner.Parent = jumpFill

local jumpFillGradient = Instance.new("UIGradient")
jumpFillGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 120, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 180, 255))
})
jumpFillGradient.Parent = jumpFill

-- Botão do slider
local jumpButton = Instance.new("TextButton")
jumpButton.Name = "JumpButton"
jumpButton.Size = UDim2.new(0, 18, 0, 18)
jumpButton.Position = UDim2.new(0, -9, 0.5, -9)
jumpButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
jumpButton.BorderSizePixel = 0
jumpButton.Text = ""
jumpButton.Parent = jumpFill
jumpButton.ZIndex = 5

local jumpButtonCorner = Instance.new("UICorner")
jumpButtonCorner.CornerRadius = UDim.new(0, 9)
jumpButtonCorner.Parent = jumpButton

-- Valor do Jump
local jumpValue = Instance.new("TextLabel")
jumpValue.Name = "JumpValue"
jumpValue.Size = UDim2.new(1, -20, 0, 30)
jumpValue.Position = UDim2.new(0, 10, 0, 60)
jumpValue.BackgroundTransparency = 1
jumpValue.Text = "Jump: "..currentJumpPower
jumpValue.TextColor3 = Color3.fromRGB(150, 150, 150)
jumpValue.TextSize = 16
jumpValue.Font = Enum.Font.GothamMedium
jumpValue.TextXAlignment = Enum.TextXAlignment.Center
jumpValue.Parent = jumpSection
jumpValue.ZIndex = 3

-- Input de Jump
local jumpInput = Instance.new("TextBox")
jumpInput.Name = "JumpInput"
jumpInput.Size = UDim2.new(0.4, 0, 0, 30)
jumpInput.Position = UDim2.new(0.3, 0, 0, 95)
jumpInput.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
jumpInput.BorderSizePixel = 0
jumpInput.Text = tostring(currentJumpPower)
jumpInput.TextColor3 = Color3.fromRGB(255, 255, 255)
jumpInput.TextSize = 14
jumpInput.Font = Enum.Font.GothamMedium
jumpInput.PlaceholderText = "Valor"
jumpInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
jumpInput.Parent = jumpSection
jumpInput.ZIndex = 3

local jumpInputCorner = Instance.new("UICorner")
jumpInputCorner.CornerRadius = UDim.new(0, 6)
jumpInputCorner.Parent = jumpInput

-- Botão flutuante para minimizar/restaurar
local floatButton = Instance.new("TextButton")
floatButton.Name = "FloatButton"
floatButton.Size = UDim2.new(0, 50, 0, 50)
floatButton.Position = UDim2.new(0.9, 0, 0.8, 0)
floatButton.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
floatButton.BorderSizePixel = 0
floatButton.Text = "⚡"
floatButton.TextColor3 = Color3.fromRGB(255, 255, 255)
floatButton.TextSize = 24
floatButton.Font = Enum.Font.GothamBold
floatButton.Visible = false
floatButton.Parent = screenGui
floatButton.ZIndex = 10

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(0, 25)
floatCorner.Parent = floatButton

local floatGradient = Instance.new("UIGradient")
floatGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 180, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 120, 255))
})
floatGradient.Parent = floatButton

createShadow(floatButton, UDim2.new(1, 20, 1, 20))

-- Funções de utilidade
local function updateHumanoid()
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        humanoid = player.Character.Humanoid
        humanoid.WalkSpeed = currentWalkSpeed
        
        -- Verificar se usa JumpHeight ou JumpPower
        local successJumpPower = pcall(function()
            humanoid.JumpPower = currentJumpPower
        end)
        
        if not successJumpPower then
            pcall(function()
                humanoid.JumpHeight = currentJumpPower / 50  -- Conversão aproximada
            end)
        end
    end
end

local function updateWalkSpeed(value)
    currentWalkSpeed = math.clamp(value, MIN_WALKSPEED, MAX_WALKSPEED)
    walkSpeedValue.Text = "WalkSpeed: "..math.floor(currentWalkSpeed)
    walkSpeedInput.Text = tostring(math.floor(currentWalkSpeed))
    
    local percent = (currentWalkSpeed - MIN_WALKSPEED) / (MAX_WALKSPEED - MIN_WALKSPEED)
    
    local tween = TweenService:Create(walkSpeedFill, TWEEN_INFO_FAST, {
        Size = UDim2.new(percent, 0, 1, 0)
    })
    tween:Play()
    
    updateHumanoid()
end

local function updateJumpPower(value)
    currentJumpPower = math.clamp(value, MIN_JUMP, MAX_JUMP)
    jumpValue.Text = "Jump: "..math.floor(currentJumpPower)
    jumpInput.Text = tostring(math.floor(currentJumpPower))
    
    local percent = (currentJumpPower - MIN_JUMP) / (MAX_JUMP - MIN_JUMP)
    
    local tween = TweenService:Create(jumpFill, TWEEN_INFO_FAST, {
        Size = UDim2.new(percent, 0, 1, 0)
    })
    tween:Play()
    
    updateHumanoid()
end

-- Função para animar a janela
local function animateWindow(open)
    local targetSize = open and UDim2.new(0, 320, 0, 380) or UDim2.new(0, 320, 0, 0)
    local targetTransparency = open and 0 or 1
    
    if not open then
        mainFrame.Size = targetSize
        mainFrame.BackgroundTransparency = 0
        
        local tween = TweenService:Create(mainFrame, TWEEN_INFO, {
            Size = UDim2.new(0, 320, 0, 380)
        })
        tween:Play()
        tween.Completed:Connect(function()
            mainFrame.Visible = true
        end)
    else
        local tween = TweenService:Create(mainFrame, TWEEN_INFO, {
            Size = targetSize,
            BackgroundTransparency = targetTransparency
        })
        tween:Play()
        tween.Completed:Connect(function()
            if not open then
                mainFrame.Visible = false
            end
        end)
    end
end

-- Manipulação do slider de WalkSpeed
local isDraggingWalkSpeed = false

walkSpeedButton.MouseButton1Down:Connect(function()
    isDraggingWalkSpeed = true
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDraggingWalkSpeed = false
        isDraggingJump = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if isDraggingWalkSpeed then
            local mousePos = UserInputService:GetMouseLocation()
            local sliderPos = walkSpeedSlider.AbsolutePosition
            local sliderSize = walkSpeedSlider.AbsoluteSize
            
            local percent = (mousePos.X - sliderPos.X) / sliderSize.X
            percent = math.clamp(percent, 0, 1)
            
            local value = MIN_WALKSPEED + (MAX_WALKSPEED - MIN_WALKSPEED) * percent
            updateWalkSpeed(value)
        elseif isDraggingJump then
            local mousePos = UserInputService:GetMouseLocation()
            local sliderPos = jumpSlider.AbsolutePosition
            local sliderSize = jumpSlider.AbsoluteSize
            
            local percent = (mousePos.X - sliderPos.X) / sliderSize.X
            percent = math.clamp(percent, 0, 1)
            
            local value = MIN_JUMP + (MAX_JUMP - MIN_JUMP) * percent
            updateJumpPower(value)
        end
    end
end)

walkSpeedSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDraggingWalkSpeed = true
    end
end)

-- Input de WalkSpeed
walkSpeedInput.FocusLost:Connect(function(enterPressed)
    local value = tonumber(walkSpeedInput.Text)
    if value then
        updateWalkSpeed(value)
    else
        walkSpeedInput.Text = tostring(math.floor(currentWalkSpeed))
    end
end)

-- Manipulação do slider de Jump
local isDraggingJump = false

jumpButton.MouseButton1Down:Connect(function()
    isDraggingJump = true
end)

jumpSlider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDraggingJump = true
    end
end)

-- Input de Jump
jumpInput.FocusLost:Connect(function(enterPressed)
    local value = tonumber(jumpInput.Text)
    if value then
        updateJumpPower(value)
    else
        jumpInput.Text = tostring(math.floor(currentJumpPower))
    end
end)

-- Botão de minimizar
minimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    
    if isMinimized then
        -- Minimizar
        local tween = TweenService:Create(mainFrame, TWEEN_INFO, {
            Size = UDim2.new(0, 320, 0, 0),
            BackgroundTransparency = 1
        })
        tween:Play()
        tween.Completed:Connect(function()
            mainFrame.Visible = false
            floatButton.Visible = true
            
            -- Animação do botão flutuante
            local floatTween = TweenService:Create(floatButton, TWEEN_INFO, {
                Size = UDim2.new(0, 50, 0, 50)
            })
            floatTween:Play()
        end)
    else
        -- Restaurar
        mainFrame.Visible = true
        floatButton.Visible = false
        
        local tween = TweenService:Create(mainFrame, TWEEN_INFO, {
            Size = UDim2.new(0, 320, 0, 380),
            BackgroundTransparency = 0
        })
        tween:Play()
    end
end)

-- Botão flutuante
floatButton.MouseButton1Click:Connect(function()
    isMinimized = false
    mainFrame.Visible = true
    floatButton.Visible = false
    
    local tween = TweenService:Create(mainFrame, TWEEN_INFO, {
        Size = UDim2.new(0, 320, 0, 380),
        BackgroundTransparency = 0
    })
    tween:Play()
end)

-- Tornar a janela principal arrastável
local isDraggingMain = false
local dragStart = nil
local startPos = nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDraggingMain = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and isDraggingMain then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Conne
