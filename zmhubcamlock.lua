-- [[ ZM Hub - CamLock com Interface Gráfica ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Configurações Globais
local ZM_Hub_Config = {
    Enabled = false,      -- Começa desligado
    LockNPCs = false,     -- Começa desligado
    LockPlayers = false,  -- Começa desligado
    MaxDistance = 500
}

---------------------------------------------------------
-- [ INTERFACE GRÁFICA (GUI) - DESIGN MINIMALISTA ] --
---------------------------------------------------------

-- Criar a ScreenGui protegida contra detecção simples de alguns jogos
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZM_Hub_Gui"
-- Tenta colocar no CoreGui se o executor permitir, senão vai para PlayerGui
local success, err = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not success then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Container Principal para alinhar os botões
local MainContainer = Instance.new("Frame")
MainContainer.Name = "MainContainer"
MainContainer.Size = UDim2.new(0, 150, 0, 140)
MainContainer.Position = UDim2.new(0.05, 0, 0.4, 0) -- Posição inicial no canto esquerdo
MainContainer.BackgroundTransparency = 1
MainContainer.Parent = ScreenGui

-- Tornar o painel arrastável (Draggable)
local dragging, dragInput, dragStart, startPos
local function update(input)
    local delta = input.Position - dragStart
    MainContainer.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
MainContainer.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainContainer.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
MainContainer.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Função auxiliar para criar os botões no padrão solicitado
local function CreateButton(name, text, positionY)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, 0, 0, 35)
    button.Position = UDim2.new(0, 0, 0, positionY)
    button.BackgroundColor3 = Color3.fromRGB(20, 20, 20) -- Retângulo Preto
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255) -- Texto Branco
    button.Font = Enum.Font.SourceSansBold
    button.TextSize = 16
    button.AutoButtonColor = true
    button.Parent = MainContainer
    
    -- Efeito de borda arredondada sutil (opcional, pode remover se preferir quadrado absoluto)
    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 4)
    uiCorner.Parent = button

    return button
end

-- Criando os 3 retângulos pretos solicitados
local CamLockButton = CreateButton("CamLockButton", "ZM Hub OFF", 0)
local NpcButton = CreateButton("NpcButton", "NPC OFF", 45)
local PlayerButton = CreateButton("PlayerButton", "PLAYERS OFF", 90)

-- Funções Visuais de Alternância (On / Off)
local function ToggleCamLock()
    ZM_Hub_Config.Enabled = not ZM_Hub_Config.Enabled
    if ZM_Hub_Config.Enabled then
        CamLockButton.Text = "ZM Hub ON"
        CamLockButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35) -- Fica levemente mais claro indicando ativo
    else
        CamLockButton.Text = "ZM Hub OFF"
        CamLockButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    end
end

local function ToggleNPCs()
    ZM_Hub_Config.LockNPCs = not ZM_Hub_Config.LockNPCs
    if ZM_Hub_Config.LockNPCs then
        NpcButton.Text = "NPC ON"
    else
        NpcButton.Text = "NPC OFF"
    end
end

local function TogglePlayers()
    ZM_Hub_Config.LockPlayers = not ZM_Hub_Config.LockPlayers
    if ZM_Hub_Config.LockPlayers then
        PlayerButton.Text = "PLAYERS ON"
    else
        PlayerButton.Text = "PLAYERS OFF"
    end
end

-- Conectando os cliques dos botões
CamLockButton.MouseButton1Click:Connect(ToggleCamLock)
NpcButton.MouseButton1Click:Connect(ToggleNPCs)
PlayerButton.MouseButton1Click:Connect(TogglePlayers)


---------------------------------------------------------
-- [ LÓGICA DO CAMLOCK (MIRA) ] --
---------------------------------------------------------

local function GetClosestTarget()
    local closestTarget = nil
    local shortestDistance = ZM_Hub_Config.MaxDistance
    local character = LocalPlayer.Character
    
    if not character or not character:FindFirstChild("HumanoidRootPart") then 
        return nil 
    end
    
    local myPos = character.HumanoidRootPart.Position

    -- Lógica para Players (Só roda se "PLAYERS ON" estiver ativo)
    if ZM_Hub_Config.LockPlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
                if player.Character.Humanoid.Health > 0 then
                    local targetPos = player.Character.HumanoidRootPart.Position
                    local distance = (targetPos - myPos).Magnitude
                    
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closestTarget = player.Character.HumanoidRootPart
                    end
                end
            end
        end
    end

    -- Lógica para NPCs (Só roda se "NPC ON" estiver ativo)
    if ZM_Hub_Config.LockNPCs then
        -- No Blox Fruits os inimigos costumam ficar na pasta "Enemies" ou direto no Workspace
        local folders = {Workspace, Workspace:FindFirstChild("Enemies")}
        
        for _, container in pairs(folders) do
            if container then
                for _, model in ipairs(container:GetChildren()) do
                    if model:IsA("Model") and model ~= character and model:FindFirstChild("HumanoidRootPart") and model:FindFirstChild("Humanoid") then
                        -- Verifica se o modelo não é um Player (para não confundir com NPC)
                        if model.Humanoid.Health > 0 and not Players:GetPlayerFromCharacter(model) then
                            local targetPos = model.HumanoidRootPart.Position
                            local distance = (targetPos - myPos).Magnitude
                            
                            if distance < shortestDistance then
                                shortestDistance = distance
                                closestTarget = model.HumanoidRootPart
                            end
                        end
                    end
                end
            end
        end
    end

    return closestTarget
end

-- Loop que trava a câmera no alvo selecionado
RunService.RenderStepped:Connect(function()
    if ZM_Hub_Config.Enabled then
        local currentTarget = GetClosestTarget()
        
        if currentTarget then
            -- Trava a rotação da câmera olhando diretamente para o torso do alvo
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, currentTarget.Position)
        end
    end
end)
