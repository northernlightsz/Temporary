local Players = game:GetService("Players")
export type HitboxData = {
    Character: Model,
    HitboxSize: Vector3,
}

local HitboxComponent = {
    _Visualize = true,
    _VisualizeTime = .5, -- (in seconds)
}
HitboxComponent.__index = HitboxComponent

local function _Visualize(cframe: CFrame, size: Vector3)
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.Size = size
    part.CFrame = cframe
    part.Transparency = 0.5
    part.Parent = workspace

    task.delay(HitboxComponent._VisualizeTime, part.Destroy, part)
end

local function _CreateParams(character: Model): OverlapParams
    local overlap = OverlapParams.new()
    overlap.FilterType = Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances = { character }

    return overlap
end

function HitboxComponent.new(data: HitboxData)
    return setmetatable({
        Character = data.Character,
        HitboxSize = data.HitboxSize,
        Params = _CreateParams(data.Character),
    }, HitboxComponent)
end

function HitboxComponent:Run(): {Player?}
    if not self.Character then
        return
    end

    if self._Visualize then
        _Visualize(self.Character:GetPivot(), self.HitboxSize)
    end

    local targets = {}

    local found = workspace:GetPartBoundsInBox(self.Character:GetPivot(), self.HitboxSize, self.Params)
    for _, part in found do
        local parent = part.Parent
        if not parent then
            continue
        end

        local player = Players:GetPlayerFromCharacter(parent)
        if player and not table.find(targets, player) then
            table.insert(targets, player)
        end
    end

    return targets
end

return HitboxComponent