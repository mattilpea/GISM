local HudGui = {}
HudGui.__index = HudGui

local players = game:GetService("Players")
local tweenService = game:GetService("TweenService")

local localPlayer = players.LocalPlayer
local barTweenInfo = TweenInfo.new(.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

function HudGui:HealthChanged()
	local factor = shared.humanoid.Health / shared.humanoid.MaxHealth
	tweenService:Create(self.healthFrame.Bar, barTweenInfo, {Size = UDim2.fromScale(math.clamp(factor, 0, 1), 1)}):Play()
	
	self.healthFrame.Amount.Text = `{math.round(factor * 100)} %`
end

function HudGui:StaminaChanged()
	local factor = shared.humanoid:GetAttribute("Stamina") / shared.humanoid:GetAttribute("MaxStamina")
	tweenService:Create(self.staminaFrame.Bar, barTweenInfo, {Size = UDim2.fromScale(math.clamp(factor, 0, 1), 1)}):Play()
	
	self.staminaFrame.Amount.Text = `{math.round(factor * 100)} %`
end

function HudGui:CharacterAdded(character: Model)
	self.character = character
	self.humanoid = self.character:WaitForChild("Humanoid")
	
	self.connections.healthChanged = self.humanoid:GetPropertyChangedSignal("Health"):Connect(function(...)
		self:HealthChanged(...)
	end)
	
	self.connections.maxHealthChanged = self.humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(function(...)
		self:HealthChanged(...)
	end)
	
	self.connections.staminaChanged = self.humanoid:GetAttributeChangedSignal("Stamina"):Connect(function(...)
		self:StaminaChanged(...)
	end)
	
	self.connections.maxStaminaChanged = self.humanoid:GetAttributeChangedSignal("MaxStamina"):Connect(function(...)
		self:StaminaChanged(...)
	end)
	
	self:HealthChanged()
	self:StaminaChanged()
end

function HudGui.new(screenGui: ScreenGui)
	local self = setmetatable({}, HudGui)
	self.screenGui = screenGui
	self.primaryFrame = self.screenGui:WaitForChild("PrimaryFrame")
	self.frame = self.primaryFrame:WaitForChild("Frame")
	self.healthFrame = self.frame:WaitForChild("HealthFrame")
	self.staminaFrame = self.frame:WaitForChild("StaminaFrame")
	
	self.connections = {}
	
	self.connections.characterAdded = localPlayer.CharacterAdded:Connect(function(...)
		self:CharacterAdded(...)
	end)

	if shared.character then
		self:CharacterAdded(shared.character)
	end
	
	return self
end

function HudGui:Destroy()
	_G.Table:Destroy(self)
end

return HudGui