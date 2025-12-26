local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local kickMessage = "Data error occured. Please rejoin."

local ProfileStore = require(ReplicatedStorage.Packages.ProfileStore)

local function GetStoreName()
	return RunService:IsStudio() and "Test" or "Live"
end

local Template = require(ServerScriptService.Server.Modules.Data.Template)
local DataManager = require(ServerScriptService.Server.Modules.Data.DataManager)

local PlayerStore = ProfileStore.New(GetStoreName(), Template)

local function Initialize(player: Player, profile: typeof(PlayerStore:StartSessionAsync()))
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local Wins = Instance.new("IntValue")
	Wins.Name = "Wins"
	Wins.Value = profile.Data.Wins
	Wins.Parent = leaderstats
end

local function PlayerAdded(player: Player)
	local profile = PlayerStore:StartSessionAsync("Player_"..player.UserId, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile ~= nil then
		profile:AddUserId(player.UserId)
		profile:Reconcile()

		profile.OnSessionEnd:Connect(function()
			DataManager.Profiles[player] = nil
			player:Kick(kickMessage)
		end)

		if player.Parent == Players then
			DataManager.Profiles[player] = profile
			Initialize(player, profile)
		else
			profile:EndSession()
		end

	else
		player:Kick(kickMessage)
	end
end

local DataInit = {}

function DataInit.Init()
    for _, player in Players:GetPlayers() do
	    task.spawn(PlayerAdded, player)
    end

    Players.PlayerAdded:Connect(PlayerAdded)

    Players.PlayerRemoving:Connect(function(player)
	    local profile = DataManager.Profiles[player]
	    if not profile then
	    	return
	    end

	    profile:EndSession()

	    DataManager.Profiles[player] = nil
    end)
end

return DataInit