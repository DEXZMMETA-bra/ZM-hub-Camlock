-- [[ ZM Hub - Versão Oficial Completa com Sistema de Key ]] --

---------------------------------------------------------
-- [ 1. SISTEMA DE AUTENTICAÇÃO PREMIUM (KEYS) ] --
---------------------------------------------------------

-- Toda vez que alguém comprar o script permanente com você, adicione a key aqui embaixo:
local Chaves_Pagas = {
    ["ZM-PREMIUM-XYZ123"] = true,
    ["ZM-PERMANENTE-VIP99"] = true,
    ["TESTE-DO-ZM-HUB"] = true,
    ["DEXZM-DONO-999"] = true -- Sua key de criador
}

-- Pega a chave que o comprador digitou no executor antes do loadstring
local Key_Usuario = _G.ZM_Hub_Key

if not Key_Usuario or not Chaves_Pagas[Key_Usuario] then
    -- Se não colocou chave ou digitou errado, o script avisa e fecha
    local StarterGui = game:GetService("StarterGui")
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "❌ ZM HUB - ERRO",
            Text = "Chave incorreta ou expirada! Compre seu acesso permanente.",
            Duration = 10
        })
    end)
    warn("ZM Hub: Acesso negado. Chave invalida.")
    return -- Para o script aqui e não abre mais nada
end

-- Se chegou aqui, a Key tá certa! Avisa o jogador e carrega o painel
pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "✅ ZM HUB - PREMIUM",
        Text = "Chave verificada! Carregando todas as funcoes...",
        Duration = 5
    })
end)

---------------------------------------------------------
-- [ 2. CONFIGURAÇÕES GLOBAIS E VARIÁVEIS ] --
---------------------------------------------------------

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local ZM_Hub_Config = {
    Enabled = false,
    LockNPCs = false,
    LockPlayers = false,
    MaxDistance = 500,
    TargetPart = "HumanoidRootPart",
    WalkSpeedValue = 16,
    JumpPowerValue = 50,
    InfiniteSoroActive = false,
    SoroAimbotMode = false
}

---------------------------------------------------------
-- [ 3. INTERFACE GRÁFICA (GUI) PRINCIPAL ] --
---------------------------------------------------------

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZM_Hub_Ultimate"
local success, err = pcall(function() ScreenGui.Parent = CoreGui end)
if not success then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Janela Principal (Retângulo Preto do Menu)
local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Size = UDim2.new(0, 220, 0, 350)
MainWindow.Position = UDim2.new(0.1, 0, 0.3, 0)
MainWindow.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainWindow.BorderSizePixel = 0
MainWindow.Active = true
MainWindow.Draggable = true
MainWindow.Parent = ScreenGui

local WindowCorner = Instance.new("UICorner")
WindowCorner.CornerRadius = UDim.new(0, 6)
WindowCorner.Parent = MainWindow

-- Título
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "ZM HUB - CONTROL PANEL"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.Parent = MainWindow

-- Função para Criar Botões Internos
local function CreateMenuButton(text, posY, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 190, 0, 30)
    btn.Position = UDim2.new(0, 15, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    btn.Parent = MainWindow
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = btn

    btn.MouseButton1Click:Connect(function() callback(btn) end)
    return btn
end

-- Botões do CamLock
local CamLockBtn = CreateMenuButton("CamLock: OFF", 40, function(b)
    ZM_Hub_Config.Enabled = not ZM_Hub_Config.Enabled
    b.Text = ZM_Hub_Config.Enabled and "CamLock: ON" or "CamLock: OFF"
end)

local NpcBtn = CreateMenuButton("Target NPC: OFF", 75, function(b)
    ZM_Hub_Config.LockNPCs = not ZM_Hub_Config.LockNPCs
    b.Text = ZM_Hub_Config.LockNPCs and "Target NPC: ON" or "Target NPC: OFF"
end)

local PlayerBtn = CreateMenuButton("Target Players: OFF", 110, function(b)
    ZM_Hub_Config.LockPlayers = not ZM_Hub_Config.LockPlayers
    b.Text = ZM_Hub_Config.LockPlayers and "Target Players: ON" or "Target Players: OFF"
end)

-- Botão do Modo do Soro
local SoroAimBtn = CreateMenuButton("Soro Mode: Mouse Go", 145, function(b)
    ZM_Hub_Config.SoroAimbotMode = not ZM_Hub_Config.SoroAimbotMode
    b.Text = ZM_Hub_Config.SoroAimbotMode and "Soro Mode: Aimbot Target" or "Soro Mode: Mouse Go"
end)

---------------------------------------------------------
-- [ 4. SEÇÃO DE SLIDERS (SPEED & JUMP) ] --
---------------------------------------------------------

local function CreateSlider(name, labelText, posY, min, max, default, callback)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 190, 0, 20)
    label.Position = UDim2.new(0, 15, 0, posY)
    label.BackgroundTransparency = 1
    label.Text = labelText .. ": " .. default
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.SourceSans
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = MainWindow

    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(0, 190, 0, 8)
    sliderBg.Position = UDim2.new(0, 15, 0, posY + 20)
    sliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = MainWindow

    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg

    local function UpdateSlider(input)
        local percentage = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        sliderFill.Size = UDim2.new(percentage, 0, 1, 0)
        local value = math.floor(min + (percentage * (max - min)))
        label.Text = labelText .. ": " .. value
        callback(value)
    end

    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            UpdateSlider(input)
            local moveConnection
            moveConnection = UserInputService.InputChanged:Connect(function(moveInput)
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then UpdateSlider(moveInput) end
            end)
            UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then if moveConnection then moveConnection:Disconnect() end end
            end)
        end
    end)
end

-- Sliders com os limites pedidos
CreateSlider("WalkSpeedSlider", "Velocidade (Max 300)", 190, 16, 300, 16, function(value) ZM_Hub_Config.WalkSpeedValue = value end)
CreateSlider("JumpPowerSlider", "Pulo (Max 150)", 240, 50, 150, 50, function(value) ZM_Hub_Config.JumpPowerValue = value end)

---------------------------------------------------------
-- [ 5. BOTÃO REDONDO ISOLADO: INFINITE SORO ] --
---------------------------------------------------------

local InfiniteSoroBtn = Instance.new("TextButton")
InfiniteSoroBtn.Name = "InfiniteSoroButton"
InfiniteSoroBtn.Size = UDim2.new(0, 75, 0, 75)
InfiniteSoroBtn.Position = UDim2.new(0.1, 0, 0.75, 0)
InfiniteSoroBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
InfiniteSoroBtn.BorderSizePixel = 0
InfiniteSoroBtn.Text = "INFINITE\nSORO\nOFF"
InfiniteSoroBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
InfiniteSoroBtn.Font = Enum.Font.SourceSansBold
InfiniteSoroBtn.TextSize = 12
InfiniteSoroBtn.Active = true
InfiniteSoroBtn.Draggable = true
InfiniteSoroBtn.Parent = ScreenGui

local RoundCorner = Instance.new("UICorner")
RoundCorner.CornerRadius = UDim.new(1, 0)
RoundCorner.Parent = InfiniteSoroBtn

InfiniteSoroBtn.MouseButton1Click:Connect(function()
    ZM_Hub_Config.InfiniteSoroActive = not ZM_Hub_Config.InfiniteSoroActive
    if ZM_Hub_Config.InfiniteSoroActive then
        InfiniteSoroBtn.Text = "INFINITE\nSORO\nON"
        InfiniteSoroBtn.BackgroundColor3 = Color3.fromRGB(0, 45, 90)
    else
        InfiniteSoroBtn.Text = "INFINITE\nSORO\nOFF"
        InfiniteSoroBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    end
end)

---------------------------------------------------------
-- [ 6. LÓGICA DE PROCURA DE ALVOS ] --
---------------------------------------------------------

local function GetClosestTarget()
    local closestTarget = nil
    local shortestDistance = ZM_Hub_Config.MaxDistance
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return nil end
    local myPos = character.HumanoidRootPart.Position

    if ZM_Hub_Config.LockPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(ZM_Hub_Config.TargetPart) and player.Character:FindFirstChild("Humanoid") then
                if player.Character.Humanoid.Health > 0 then
                    local distance = (player.Character[ZM_Hub_Config.TargetPart].Position - myPos).Magnitude
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closestTarget = player.Character[ZM_Hub_Config.TargetPart]
                    end
                end
            end
        end
    end

    if ZM_Hub_Config.LockNPCs then
        local folders = {Workspace, Workspace:FindFirstChild("Enemies")}
        for _, container in pairs(folders) do
            if container then
                for _, model in ipairs(container:GetChildren()) do
                    if model:IsA("Model") and model ~= character and model:FindFirstChild(ZM_Hub_Config.TargetPart) and model:FindFirstChild("Humanoid") then
                        if model.Humanoid.Health > 0 and not Players:GetPlayerFromCharacter(model) then
                            local distance = (model[ZM_Hub_Config.TargetPart].Position - myPos).Magnitude
                            if distance < shortestDistance then
                                shortestDistance = distance
                                closestTarget = model[ZM_Hub_Config.TargetPart]
                            end
                        end
                    end
                end
            end
        end
    end

    return closestTarget
end

---------------------------------------------------------
-- [ 7. EXECUÇÃO DO SORO E LOOPS ] --
---------------------------------------------------------

local function ExecuteSoro()
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    if ZM_Hub_Config.SoroAimbotMode then
        local target = GetClosestTarget()
        if target then
            character.HumanoidRootPart.CFrame = target.CFrame * CFrame.new(0, 0, 3)
        end
    else
        local targetPos = Mouse.Hit.Position
        character.HumanoidRootPart.CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))
    end
end

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.R then
        if ZM_Hub_Config.InfiniteSoroActive then
            ExecuteSoro()
        end
    end
end)

RunService.RenderStepped:Connect(function()
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.WalkSpeed = ZM_Hub_Config.WalkSpeedValue
        character.Humanoid.JumpPower = ZM_Hub_Config.JumpPowerValue
    end

    if ZM_Hub_Config.Enabled then
        local target = GetClosestTarget()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

print("ZM Hub Premium carregado com sucesso!")
