local Players = game:GetService("Players")
local Loader = require(script.Parent:WaitForChild("Loader"))
local GUI_Animator = require(script.Parent:WaitForChild("GUI_Animator"))

local player = Players.LocalPlayer

local TestModule = {}

function TestModule.Init()
    local OnLoadedEvent = game:GetService("ReplicatedStorage"):WaitForChild("Events"):WaitForChild("GuiLoadedEvent")

    if not Loader.Loaded then
        OnLoadedEvent.Event:Wait()
    end

    GUI_Animator.LinkButtonToFrame(Loader.Main.Button, Loader.Main.Frame)

    workspace:GetAttributeChangedSignal("Timer"):Connect(TestModule.UpdateTimer)
    workspace:GetAttributeChangedSignal("State"):Connect(TestModule.UpdateState)

    TestModule.UpdateState()
    TestModule.UpdateTimer()
end

function TestModule.UpdateTimer()
    local timer = workspace:GetAttribute("Timer")
    Loader.Main.Timer.Text = `Timer: {timer}s`
end

function TestModule.UpdateState()
    local state = workspace:GetAttribute("State")
    Loader.Main.State.Text = `State: {state}`

    if state == "Round in progress" then
        player.CameraMode = Enum.CameraMode.LockFirstPerson
        GUI_Animator.CloseAll()
    else
        player.CameraMode = Enum.CameraMode.Classic
    end
end

return TestModule