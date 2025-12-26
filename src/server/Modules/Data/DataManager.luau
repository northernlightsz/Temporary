local DataManager = {}

DataManager.Profiles = {}

function DataManager.AddWins(player: Player, amount: number)
    local profile = DataManager.Profiles[player]
    if not profile then
        return
    end

    local leaderstats = player.leaderstats
    if not leaderstats then
        return
    end

    local WinsStat = leaderstats.Wins
    if not WinsStat then
        return
    end
    
    profile.Data.Wins += amount
    WinsStat.Value = profile.Data.Wins
end

return DataManager