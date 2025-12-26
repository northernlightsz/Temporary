repeat
    task.wait()
until game:IsLoaded()

local Modules = script:WaitForChild("Modules")

local function SetupModule(module: ModuleScript)
    if not module:IsA("ModuleScript") then
        return
    end
    
    local loaded = require(module)
    if type(loaded) == "table" and type(loaded.Init) == "function" then
        task.spawn(loaded.Init)
    end
end

for _, descendant in Modules:GetDescendants() do
    SetupModule(descendant)
end
Modules.DescendantAdded:Connect(SetupModule)