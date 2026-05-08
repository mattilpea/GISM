local TouchGui = {}
TouchGui.__index = TouchGui

local userInputService = game:GetService("UserInputService")
local players = game:GetService("Players")

local localPlayer = players.LocalPlayer
local playerGui = localPlayer.PlayerGui

local touchEnabled = userInputService.TouchEnabled

local dccConfig

function TouchGui:HandleThumbstick()
	local lastTap = 0
	local touchStarted = false
	local isDoubleTapped = false

	userInputService.TouchStarted:Connect(function(inputObject: InputObject, gameProcessedEvent: boolean)
		if _G.GuiObject:IsInPosition(inputObject.Position, self.dynamicThumbstickFrame) then
			if not isDoubleTapped then
				if os.clock() - lastTap < .25 then
					lastTap = 0
					isDoubleTapped = true
					shared.isTouchInThumbstick = true
					_G.Running.Start()
				end
				
				lastTap = os.clock()
			end
		end
	end)
	
	userInputService.TouchEnded:Connect(function(inputObject: InputObject, gameProcessedEvent: boolean) 
		if _G.GuiObject:IsInPosition(inputObject.Position, self.dynamicThumbstickFrame) then
			if isDoubleTapped then
				lastTap = 0
				isDoubleTapped = false
				shared.isTouchInThumbstick = false
				_G.Running.Stop()
			end
		end
	end)
end

function TouchGui.new(screenGui: ScreenGui)
	local self = setmetatable({}, TouchGui)
	self.screenGui = screenGui
	self.touchControlFrame = self.screenGui:WaitForChild("TouchControlFrame")
	self.dynamicThumbstickFrame = self.touchControlFrame:WaitForChild("DynamicThumbstickFrame")
	self.jumpButton = self.touchControlFrame:WaitForChild("JumpButton")
	
	self.connections = {}
	
	self.jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
		self.jumpButton.Visible = true
	end)
	
	self.connections.jumpButtonDown = self.jumpButton.MouseButton1Down:Connect(function()
		_G.Jumping.OnJump()
	end)
	
	self.connections.jumpButtonUp = self.jumpButton.MouseButton1Up:Connect(function()
		_G.Jumping.InputEnded()
	end)
	
	self.jumpButton.Visible = true
	
	if dccConfig.running.thumbstickActivation then
		self:HandleThumbstick()
	end
	
	return self
end

function TouchGui:Destroy()
	_G.Table:Destroy(self)
end

function TouchGui.Initiate()
	dccConfig = _G.Configuration("DCC")
end

return TouchGui