local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local NPC_Class = require(ServerScriptService.Server.Modules.Classes.NPC_Class)
local PathfindingConfig = require(ServerStorage.CONFIGURATION.Pathfinding)

local NPC_Handler = {}
NPC_Handler.Target = nil
NPC_Handler.RunConnection = nil :: RBXScriptConnection?

function NPC_Handler.Initialize()
    NPC_Handler.Object = NPC_Class.new()

    NPC_Handler.Run()
end

function NPC_Handler.Run()
    if NPC_Handler.RunConnection and NPC_Handler.RunConnection.Connected then
        NPC_Handler.RunConnection:Disconnect()
    end

    local list = Players:GetPlayers()

    local last = nil
    NPC_Handler.RunConnection = RunService.Heartbeat:Connect(function()
        if last and os.clock() - last < PathfindingConfig.SpatialCheckInterval then
            return
        end
        last = os.clock()

        local closestDistance = math.huge

        local newTarget = nil

        for _, player in list do
            if not player then
                continue
            end
            local character = player.Character
            if not character then
                continue
            end

            local distance = (NPC_Handler.Object.Model.PrimaryPart.Position - character.PrimaryPart.Position).Magnitude
            if distance < closestDistance then
                closestDistance = distance
                newTarget = character
            end
        end

        if closestDistance > NPC_Handler.Object._CONFIG.AggroRange then
            return
        end

        if not newTarget then
            NPC_Handler.Object:Pacify()
            NPC_Handler.Target = nil
            return
        end

        if NPC_Handler.Target ~= newTarget then
            NPC_Handler.Target = newTarget
            NPC_Handler.Object:Aggro(NPC_Handler.Target)

        else
            for _, player in NPC_Handler.Object:GetHitboxTargets() do
                if not player then
                    continue
                end

                local character = player.Character
                if not character then
                    continue
                end

                local Humanoid = character:FindFirstChild("Humanoid")
                if not Humanoid then
                    continue
                end

                Humanoid:TakeDamage(NPC_Handler.Object._CONFIG.Damage)
            end
        end
    end)
end

function NPC_Handler.Cleanup()
    if NPC_Handler.RunConnection and NPC_Handler.RunConnection.Connected then
        NPC_Handler.RunConnection:Disconnect()
    end

    if NPC_Handler.Object then
        NPC_Handler.Object:Cleanup()
    end

    NPC_Handler.Target = nil
end

return NPC_Handler