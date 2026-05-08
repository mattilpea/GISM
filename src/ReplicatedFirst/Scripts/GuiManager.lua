local GuiManager = {}

local players = game:GetService("Players")
local userInputService = game:GetService("UserInputService")

local localPlayer = players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

shared.isTouchEnabled = userInputService.TouchEnabled
shared.isTouchInThumbstick = false
shared.buttonsInput = {}

local screenGuiHandlers = {}

function GuiManager.ScreenGuiAdded(screenGui : ScreenGui)
	if screenGuiHandlers[screenGui] then return end
	if _G[screenGui.Name] and _G[screenGui.Name].new then
		screenGuiHandlers[screenGui] = _G[screenGui.Name].new(screenGui)
	end
end

function GuiManager.ScreenGuiRemoved(screenGui : ScreenGui)
	if screenGuiHandlers[screenGui] and screenGuiHandlers[screenGui].Destroy then
		screenGuiHandlers[screenGui]:Destroy()
	end
end

function GuiManager.Initialize()
	playerGui.ChildAdded:Connect(GuiManager.ScreenGuiAdded)
	playerGui.ChildRemoved:Connect(GuiManager.ScreenGuiRemoved)
end

function GuiManager.Initiate()
	for _, screenGui in playerGui:GetChildren() do
		GuiManager.ScreenGuiAdded(screenGui)
	end
end

return GuiManager