-- [[ ZM Hub - CamLock Script ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Configurações do ZM Hub
local ZM_Hub_Config = {
    Enabled = true,          -- Ativa/Desativa o CamLock
    LockNPCs = true,         -- Se true, trava em NPCs. Se false, apenas Players.
    MaxDistance = 500,       -- Distância máxima para trancar a mira
    Keybind = Enum.KeyCode.E -- Tecla para ativar/desativar (opcional)
}

local CurrentTarget = nil

-- Função para encontrar o alvo mais próximo (Player ou NPC)
local function GetClosestTarget()
    local closestTarget = nil
    local shortestDistance = ZM_Hub_Config.MaxDistance
    local character = LocalPlayer.Character
    
    if not character or not character:FindFirstChild("HumanoidRootPart") then 
        return nil 
    end
    
    local myPos = character.HumanoidRootPart.Position

    -- Buscar por Players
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

    -- Buscar por NPCs (Se ativado)
    if ZM_Hub_Config.LockNPCs and Workspace:FindFirstChild("Enemies") then
        -- Nota: No Blox Fruits, a maioria dos NPCs fica na pasta "Enemies" ou direto no Workspace
        local folders = {Workspace, Workspace:FindFirstChild("Enemies")}
        
        for _, container in pairs(folders) do
            if container then
                for _, model in ipairs(container:GetChildren()) do
                    if model:IsA("Model") and model ~= character and model:FindFirstChild("HumanoidRootPart") and model:FindFirstChild("Humanoid") then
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

-- Loop de atualização da Câmera (Roda a cada frame)
RunService.RenderStepped:Connect(function()
    if ZM_Hub_Config.Enabled then
        CurrentTarget = GetClosestTarget()
        
        if CurrentTarget then
            -- Suaviza ou foca diretamente a câmera no alvo
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, CurrentTarget.Position)
        end
    end
end)

-- Sistema de Toggle por tecla (Opcional - Aperte E para ligar/desligar)
game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == ZM_Hub_Config.Keybind then
        ZM_Hub_Config.Enabled = not ZM_Hub_Config.Enabled
        print("ZM Hub - CamLock:", ZM_Hub_Config.Enabled and "ATIVADO" or "DESATIVADO")
    end
end)
