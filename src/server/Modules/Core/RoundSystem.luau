local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local _CONFIG = require(ServerStorage.CONFIGURATION.RoundSystem)
local NPC_Handler = require(ServerScriptService.Server.Modules.Systems.NPC_Handler)

local DataManager = require(ServerScriptService.Server.Modules.Data.DataManager)

local RoundSystem = {}
RoundSystem.OngoingConnections = {} :: {[Player]: RBXScriptConnection}
RoundSystem.CharacterConnections = {} :: {[Player]: RBXScriptConnection}
RoundSystem.CooldownThread = nil :: thread?

function RoundSystem.Init()
    workspace:SetAttribute("State", _CONFIG.Enums.Waiting)

    Players.PlayerAdded:Connect(function(player: Player)
        local character = player.Character or player.CharacterAdded:Wait()
        character:PivotTo(workspace.IntermissionSpawn.CFrame)

        RoundSystem.CharacterConnections[player] = player.CharacterAdded:Connect(function(character)
            character:PivotTo(workspace.IntermissionSpawn.CFrame)
        end)

        if #Players:GetPlayers() >= _CONFIG.MinimumPlayers then
            RoundSystem.Intermission()
        end
    end)

    Players.PlayerRemoving:Connect(function(player: Player)
        if RoundSystem.CharacterConnections[player] and RoundSystem.CharacterConnections[player].Connected then
            RoundSystem.CharacterConnections[player]:Disconnect()
        end
        RoundSystem.CharacterConnections[player] = nil

        if #Players:GetPlayers() - 1 < _CONFIG.MinimumPlayers then
            RoundSystem.Cleanup()
        end
    end)
end

function RoundSystem.Intermission()
    if workspace:GetAttribute("State") ~= _CONFIG.Enums.Waiting then
        return
    end

    workspace:SetAttribute("State", _CONFIG.Enums.Intermission)

    if RoundSystem.CooldownThread and coroutine.status(RoundSystem.CooldownThread) == "suspended" then
        coroutine.close(RoundSystem.CooldownThread)
    end

    RoundSystem.CooldownThread = task.defer(function()
        local timer = _CONFIG.IntermissionLength
        workspace:SetAttribute("Timer", timer)

        while task.wait(1) do
            if workspace:GetAttribute("State") ~= _CONFIG.Enums.Intermission then
                break
            end

            if timer <= 0 then
                RoundSystem.StartRound()
                break
            end

            timer -= 1
            workspace:SetAttribute("Timer", timer)
        end
    end)
end

function RoundSystem.StartRound()
    if workspace:GetAttribute("State") == _CONFIG.Enums.InProgress then
        return
    end

    workspace:SetAttribute("State", _CONFIG.Enums.InProgress)

    for _, player in Players:GetPlayers() do
        if player.Character then
            RoundSystem.OngoingConnections[player] = player.CharacterRemoving:Once(function()
               if #Players:GetPlayers() - 1 < _CONFIG.MinimumPlayers then
                    RoundSystem.Cleanup()
                end

                RoundSystem.OngoingConnections[player] = nil
            end)
            player.Character:PivotTo(workspace.GameSpawn.CFrame)
        end
    end

    task.defer(NPC_Handler.Initialize)

    if RoundSystem.CooldownThread and coroutine.status(RoundSystem.CooldownThread) == "suspended" then
        coroutine.close(RoundSystem.CooldownThread)
    end

    RoundSystem.CooldownThread = task.defer(function()
        local timer = _CONFIG.GameLength
        workspace:SetAttribute("Timer", timer)

        while task.wait(1) do
            if workspace:GetAttribute("State") ~= _CONFIG.Enums.InProgress then
                break
            end

            if timer <= 0 then
                RoundSystem.Cleanup()
                break
            end

            timer -= 1
            workspace:SetAttribute("Timer", timer)
        end
    end)
end

function RoundSystem.Cleanup()
    if workspace:GetAttribute("State") == _CONFIG.Enums.Waiting then
        return
    end

    NPC_Handler.Cleanup()

    if RoundSystem.CooldownThread and coroutine.status(RoundSystem.CooldownThread) == "suspended" then
        coroutine.close(RoundSystem.CooldownThread)
    end

    for _, player in Players:GetPlayers() do
        if player.Character then
            player.Character:PivotTo(workspace.IntermissionSpawn.CFrame)
        end
    end

    for player, connection in RoundSystem.OngoingConnections do
        if player.Character and player.Parent == Players then
            DataManager.AddWins(player, 1)
        end

        if connection and connection.Connected then
            connection:Disconnect()
        end
    end

    workspace:SetAttribute("State", _CONFIG.Enums.Waiting)
    workspace:SetAttribute("Timer", "N/A")

    if #Players:GetPlayers() >= _CONFIG.MinimumPlayers then
        RoundSystem.Intermission()
    end
end

return RoundSystem