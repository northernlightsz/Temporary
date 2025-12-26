local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local NPC_Config = require(ServerStorage.CONFIGURATION.NPCs)
local Pool = require(ReplicatedStorage.Shared.Utils.Pool)
local PathfindingConfig = require(ServerStorage.CONFIGURATION.Pathfinding)

local ComponentModules = ServerScriptService.Server.Modules.Components

local Model = ServerStorage.Assets.Chaser

local Components = {
    Hitbox = require(ComponentModules.Hitbox),
}

local function _CreateParams(model: Model)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { model }
    return params
end

local NPC_Class = {
    Pool = Pool.new(Model),
}
NPC_Class.__index = NPC_Class

function NPC_Class.new()
    local self = setmetatable({}, NPC_Class)

    self.Model = self.Pool:Fetch()
    self._CONFIG = NPC_Config[self.Model.Name]

    self.Humanoid = self.Model.Humanoid
    self.Humanoid.WalkSpeed = self._CONFIG.WalkSpeed
    self.Humanoid.MaxHealth = self._CONFIG.MaxHealth
    self.Humanoid.Health = self._CONFIG.MaxHealth
    self.Humanoid.JumpPower = self._CONFIG.JumpPower
    self.Model.Parent = workspace

    self._Params = _CreateParams(self.Model)

    self.Hitbox = Components.Hitbox.new({
        Character = self.Model,
        HitboxSize = self._CONFIG.Hitbox,
    })

    task.defer(self.Pacify, self)

    return self
end

function NPC_Class:GetHitboxTargets(): {Player?}
    return self.Hitbox:Run()
end

function NPC_Class:MoveTo(position: Vector3)
    self.Humanoid:MoveTo(position)
end

function NPC_Class:Aggro(target: Model)
    if self.MoveConnection and self.MoveConnection.Connected then
        self.MoveConnection:Disconnect()
    end

    self.Humanoid.WalkSpeed = self._CONFIG.RunSpeed
    self.Humanoid:MoveTo(target.PrimaryPart.Position)

    self.MoveConnection = self.Humanoid.MoveToFinished:Connect(function()
        if not target then
            self.MoveConnection:Disconnect()
            return
        end

        self:MoveTo(target.PrimaryPart.Position)
    end)
end

function NPC_Class:Pacify()
    if self.MoveConnection and self.MoveConnection.Connected then
        self.MoveConnection:Disconnect()
    end

    self.Humanoid.WalkSpeed = self._CONFIG.WalkSpeed

    local position = Vector3.new(
        math.random(-PathfindingConfig.PatrolRadius, PathfindingConfig.PatrolRadius),
        0,
        math.random(-PathfindingConfig.PatrolRadius, PathfindingConfig.PatrolRadius)
    )

    local path = PathfindingService:CreatePath(PathfindingConfig.Params)

	path:ComputeAsync(self.Model.PrimaryPart.Position, position)

	if path.Status ~= Enum.PathStatus.Success then
		return
	end

	local waypoints = path:GetWaypoints()

    local thread = coroutine.running()

	for _, waypoint in waypoints do
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			self.Humanoid.Jump = true
		end

		self.Humanoid:MoveTo(waypoint.Position)
		self.MoveConnection = self.Humanoid.MoveToFinished:Once(function()
            if thread and coroutine.status(thread) == "suspended" then
                coroutine.resume(thread)
            end
        end)

        coroutine.yield()
	end

    self:Pacify()
end

function NPC_Class:Cleanup()
    if self.MoveConnection and self.MoveConnection.Connected then
        self.MoveConnection:Disconnect()
    end

    self.Pool:Restore(self.Model)
end

return NPC_Class