local Modules = script.Modules

for _, module in Modules:GetDescendants() do
    if not module:IsA("ModuleScript") then
       continue
    end

    print(module)

     local loaded = require(module)
    if type(loaded) == "table" and type(loaded.Init) == "function" then
        task.spawn(loaded.Init)
     end
end