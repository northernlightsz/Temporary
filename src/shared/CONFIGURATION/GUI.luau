--[[
    GUI Frame configurations setup:
        FrameName = {
            SizeGoals = {
                Enter = UDim2, -- when it's fully displayed
                Exit = UDim2, -- when it's minimized
            },
            Info = {
                Enter = TweenInfo, -- tween info for entering animation
                Exit = TweenInfo, -- tween info for exiting animation
            }
        }
]]

return {
    --Animation info for button states
    ButtonInfo = {
        Entering = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), -- when the button is hovered on
        Exiting = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), -- when the button is no longer hovered on
        ClickIn = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), -- when the button is clicked in
        ClickOut = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), -- when the button is released
    },

    --Hover multiplier that will be applied to the button's size when it's being hovered on
    HoverMulti = 1.05,

    --Button size multipliers, Min for the click in animation, Max for click out animation
    ClickMin = 0.9,
    ClickMax = 1.25,

    --// GUI FRAME CONFIGURATIONS:
    Main = {
        SizeGoals = {
            Enter = UDim2.fromScale(.5, .5),
            Exit = UDim2.new(0, 0, 0, 0),
        },
        Info = {
            Enter = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            Exit = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        },
    }
}