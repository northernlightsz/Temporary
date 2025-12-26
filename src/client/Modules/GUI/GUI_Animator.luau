type ButtonData = {
	IsOpen: boolean,
	Original: UDim2,
	_Data: {
		Info: {
			Enter: TweenInfo,
			Exit: TweenInfo,
		},
		SizeGoals: {
			Enter: UDim2,
			Exit: UDim2?
		},
	},
	Tween: Tween?,
}

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local _CONFIG = require(ReplicatedStorage.Shared.CONFIGURATION.GUI)

local GuiAnimation = {}
GuiAnimation.Connections = {} :: { [any]: RBXScriptConnection }
GuiAnimation.Data = {} :: { [any]: ButtonData }
GuiAnimation.Links = {} :: { [TextButton | ImageButton]: Frame }
GuiAnimation.ButtonConnections = {} :: { [TextButton | ImageButton]: {
	MouseEnter: RBXScriptConnection,
    MouseLeave: RBXScriptConnection,
	Click: RBXScriptConnection,
} }
GuiAnimation.ButtonData = {} :: { [TextButton | ImageButton]: { Tween: Tween?, } }

local function SetupGUI(button: TextButton | ImageButton)
    GuiAnimation.ButtonData[button] = {
			Original = button.Size,
			State = "Idle",
		}

		GuiAnimation.ButtonConnections[button] = {
			MouseEnter = button.MouseEnter:Connect(function()
				GuiAnimation.ButtonHover(button, true)
			end),
			MouseLeave = button.MouseLeave:Connect(function()
				GuiAnimation.ButtonHover(button, false)
			end),
			Click = button.Activated:Connect(function()
				GuiAnimation.ButtonClick(button)
			end),
		}
end

function GuiAnimation.Init()
	for _, button: TextButton | ImageButton in CollectionService:GetTagged("UIButtons") do
		SetupGUI(button)
	end
	CollectionService:GetInstanceAddedSignal("UIButtons"):Connect(SetupGUI)
end

function GuiAnimation.ButtonHover(button: TextButton | ImageButton, boolean: boolean)
	if GuiAnimation.ButtonData[button].State == "Click" then
		return
	end
	
	if GuiAnimation.ButtonData[button].Tween and GuiAnimation.ButtonData[button].Tween.PlaybackState == Enum.PlaybackState.Playing then
		GuiAnimation.ButtonData[button].Tween:Cancel()
	end

	if GuiAnimation.ButtonData[button].Connection and GuiAnimation.ButtonData[button].Connection.Connected then
		GuiAnimation.ButtonData[button].Connection:Disconnect()
	end
	
	GuiAnimation.ButtonData[button].State = boolean and "Entering" or "Exiting"
	
	local goal
	if boolean then
		goal = UDim2.new(
			GuiAnimation.ButtonData[button].Original.X.Scale * _CONFIG.HoverMulti,
			GuiAnimation.ButtonData[button].Original.X.Offset * _CONFIG.HoverMulti,
			GuiAnimation.ButtonData[button].Original.Y.Scale * _CONFIG.HoverMulti,
			GuiAnimation.ButtonData[button].Original.Y.Offset * _CONFIG.HoverMulti
		)
	else
		goal = GuiAnimation.ButtonData[button].Original
	end
	
	GuiAnimation.ButtonData[button].Tween = GuiAnimation.SizeTween(
		button, goal, _CONFIG.ButtonInfo[GuiAnimation.ButtonData[button].State]
	)
end

function GuiAnimation.ButtonClick(button: TextButton | ImageButton)
	if GuiAnimation.ButtonData[button].Tween and GuiAnimation.ButtonData[button].Tween.PlaybackState == Enum.PlaybackState.Playing then
		GuiAnimation.ButtonData[button].Tween:Cancel()
	end
	
	if GuiAnimation.ButtonData[button].Connection and GuiAnimation.ButtonData[button].Connection.Connected then
		GuiAnimation.ButtonData[button].Connection:Disconnect()
	end

	if GuiAnimation.ButtonData[button].State == "Click" then -- double click
		button.Size = GuiAnimation.ButtonData[button].Original
	end
	GuiAnimation.ButtonData[button].State = "Click"
	
	local goal = UDim2.new(
		GuiAnimation.ButtonData[button].Original.X.Scale * _CONFIG.ClickMin,
		GuiAnimation.ButtonData[button].Original.X.Offset * _CONFIG.ClickMin,
		GuiAnimation.ButtonData[button].Original.Y.Scale * _CONFIG.ClickMin,
		GuiAnimation.ButtonData[button].Original.Y.Offset * _CONFIG.ClickMin
	)

	GuiAnimation.ButtonData[button].Tween = GuiAnimation.SizeTween(
		button, goal, _CONFIG.ButtonInfo.ClickIn
	)
	
	GuiAnimation.ButtonData[button].Connection = GuiAnimation.ButtonData[button].Tween.Completed:Connect(function()
		GuiAnimation.ButtonData[button].Connection:Disconnect()
		goal = UDim2.new(
			GuiAnimation.ButtonData[button].Original.X.Scale * _CONFIG.ClickMax,
			GuiAnimation.ButtonData[button].Original.X.Offset * _CONFIG.ClickMax,
			GuiAnimation.ButtonData[button].Original.Y.Scale * _CONFIG.ClickMax,
			GuiAnimation.ButtonData[button].Original.Y.Offset * _CONFIG.ClickMax
		)
		
		GuiAnimation.ButtonData[button].Tween = GuiAnimation.SizeTween(
			button, goal, _CONFIG.ButtonInfo.ClickOut
		)
		
		GuiAnimation.ButtonData[button].State = "Idle"
		
		GuiAnimation.ButtonData[button].Tween = GuiAnimation.SizeTween(
			button, GuiAnimation.ButtonData[button].Original, _CONFIG.ButtonInfo.Exiting
		)
	end)
end

function GuiAnimation.SizeTween(object: GuiObject, Goal: UDim2, tweenInfo: TweenInfo): Tween
	local tween = TweenService:Create(object, tweenInfo, {
		Size = Goal,
	})
	tween:Play()
	
	return tween
end

function GuiAnimation.LinkButtonToFrame(button: TextButton | ImageButton, frame: Frame)
	GuiAnimation.Links[button] = frame
	GuiAnimation.Data[frame] = {
		IsOpen = false,
		_Data = _CONFIG[frame.Name],
	}
	
	GuiAnimation.Connections[button] = button.Activated:Connect(function()
		GuiAnimation.Data[frame].IsOpen = not GuiAnimation.Data[frame].IsOpen
		
		if GuiAnimation.Data[frame].IsOpen then
			for _, linkedFrame in GuiAnimation.Links do
				if linkedFrame == frame then
					continue
				end
				
				GuiAnimation.Data[linkedFrame].IsOpen = false
				GuiAnimation.CloseFrame(linkedFrame, true)
			end
			
			GuiAnimation.OpenFrame(frame)
			
		else
			GuiAnimation.CloseFrame(frame)
		end
	end)
end

function GuiAnimation.OpenFrame(frame: Frame)
	if GuiAnimation.Data[frame].Tween and GuiAnimation.Data[frame].Tween.PlaybackState == Enum.PlaybackState.Playing then
		GuiAnimation.Data[frame].Tween:Cancel()
	end
	
	if GuiAnimation.Data[frame].Connection and GuiAnimation.Data[frame].Connection.Connected then
		GuiAnimation.Data[frame].Connection:Disconnect()
	end
	
	frame.Visible = true
	
	frame.Size = GuiAnimation.Data[frame]._Data.SizeGoals.Exit
	GuiAnimation.Data[frame].Tween = GuiAnimation.SizeTween(
		frame, GuiAnimation.Data[frame]._Data.SizeGoals.Enter, GuiAnimation.Data[frame]._Data.Info.Enter
	)
end

function GuiAnimation.CloseFrame(frame: Frame, speeded: boolean?)
	if GuiAnimation.Data[frame].Tween and GuiAnimation.Data[frame].Tween.PlaybackState == Enum.PlaybackState.Playing then
		GuiAnimation.Data[frame].Tween:Cancel()
	end

	if GuiAnimation.Data[frame].Connection and GuiAnimation.Data[frame].Connection.Connected then
		GuiAnimation.Data[frame].Connection:Disconnect()
	end
	
	local tweenTime = speeded and GuiAnimation.Data[frame]._Data.Info.Exit.Time / _CONFIG.CloseSpeed or GuiAnimation.Data[frame]._Data.Info.Exit.Time
	
	GuiAnimation.Data[frame].Tween = GuiAnimation.SizeTween(
		frame, GuiAnimation.Data[frame]._Data.SizeGoals.Exit, TweenInfo.new(
			tweenTime,
			GuiAnimation.Data[frame]._Data.Info.Exit.EasingStyle,
			GuiAnimation.Data[frame]._Data.Info.Exit.EasingDirection
		)
	)
	
	GuiAnimation.Data[frame].Connection = GuiAnimation.Data[frame].Tween.Completed:Connect(function()
		GuiAnimation.Data[frame].Connection:Disconnect()
		frame.Visible = false
		GuiAnimation.Data[frame].IsOpen = false
	end)
end

function GuiAnimation.CloseAll()
	for frame, data in GuiAnimation.Data do
		if data.IsOpen then
			GuiAnimation.CloseFrame(frame)
			data.IsOpen = false
		end
	end
end

return GuiAnimation
