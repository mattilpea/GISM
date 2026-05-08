local CharacterManager = {}

local replicatedStorage = game:GetService("ReplicatedStorage")
local tweenService = game:GetService("TweenService")

local remoteEvents = replicatedStorage:WaitForChild("RemoteEvents")

local tweenInfo = TweenInfo.new(.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function CharacterManager.ReplicateMotor6D(motors6D)
	for _, motorData in motors6D do
		if not motorData.motor then continue end
		
		local tweenInfo = motorData.tweenInfo or tweenInfo
		
		if motorData.c0 then
			tweenService:Create(motorData.motor, tweenInfo, {C0 = motorData.c0}):Play()
		end
		
		if motorData.c1 then
			tweenService:Create(motorData.motor, tweenInfo, {C1 = motorData.c1}):Play()
		end
	end
end

function CharacterManager.Initialize()
	remoteEvents.Character.Motor6D.Replicate.OnClientEvent:Connect(CharacterManager.ReplicateMotor6D)
end

return CharacterManager