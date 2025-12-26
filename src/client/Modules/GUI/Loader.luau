--!strict

local player = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local playerGui = player:WaitForChild("PlayerGui")

local Loader = {}

function Loader.Init()
    --// OnLoaded event signal creation
    local GuiBindable = Instance.new("BindableEvent")
    GuiBindable.Name = "GuiLoadedEvent"
    GuiBindable.Parent = ReplicatedStorage.Events

    --// GUI REFERENCES \\--
    -- Main Screen:
    Loader.Main = {}

    Loader.Main.Screen = playerGui:WaitForChild("Screen")
    Loader.Main.Button = Loader.Main.Screen:WaitForChild("Auxiliary"):WaitForChild("Button")
    Loader.Main.Frame = Loader.Main.Screen:WaitForChild("Main")

    Loader.Main.TopFrame = Loader.Main.Screen:WaitForChild("Top")
    Loader.Main.State = Loader.Main.TopFrame:WaitForChild("State")
    Loader.Main.Timer = Loader.Main.TopFrame:WaitForChild("Timer")

    Loader.Loaded = true
    GuiBindable:Fire()
end

return Loader