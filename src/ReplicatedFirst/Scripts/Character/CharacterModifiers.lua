local Character = {}

local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local starterPlayer = game:GetService("StarterPlayer")

local remoteEvents = replicatedStorage:WaitForChild("RemoteEvents")

local oldMoveDirection = Vector3.one
local dccConfig

function Character.CharacterUpdate(deltaTime)
	if not shared.camera or not shared.character or not shared.humanoid or not shared.hrp then return end

	local cameraCF = shared.camera.CFrame
	local hrpCF = shared.hrp.CFrame
	local mouseDelta = userInputService:GetMouseDelta()

	local velocity = shared.hrp.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local direction = velocity.Unit

	local angle = shared.humanoidRunningSpeed < 2 and 0 or hrpCF.LookVector:Dot(direction) * dccConfig.character.tilt
	local angle2 = shared.humanoidRunningSpeed < 2 and 0 or hrpCF.RightVector:Dot(direction) * dccConfig.character.tilt
	
	local action = shared.character:GetAttribute("Action")

	shared.rootJoint[1].C0 = shared.rootJoint[1].C0:Lerp((action and action ~= "Running") and shared.rootJoint[2] or shared.rootJoint[2] * CFrame.Angles(0, -angle2, 0), dccConfig.character.tiltResponsiveness * deltaTime)


end

function Character.NeckUpdate(dt: number)
	if not shared.neck then return end
	local lookVector = shared.hrp.CFrame:toObjectSpace(shared.camera.CFrame).lookVector

	shared.neck[1].C0 = shared.neck[1].C0:Lerp(CFrame.new(0, shared.neck[2].Y, 0) * CFrame.Angles(3 * math.pi/2, 0, math.pi) * CFrame.Angles(0, 0, -math.asin(lookVector.x)) * CFrame.Angles(-math.asin(lookVector.y), 0, 0), dccConfig.character.headResponsiveness * dt)
end

function Character.Motor6DUpdate()
	if not shared.camera or not shared.character or not shared.humanoid or not shared.hrp then return end
	if shared.cooldowns["motor6DUpdate"] and os.clock() - shared.cooldowns["motor6DUpdate"] < .25 then return end
	shared.cooldowns["motor6DUpdate"] = os.clock()
	
	remoteEvents.Character.Motor6D.Replicate:FireServer(
		{
			{motor = shared.rootJoint[1], c0 = shared.rootJoint[1].C0},
			{motor = shared.neck[1], c0 = shared.neck[1].C0}
		}
	)
end


function Character.Initiate()
	dccConfig = _G.Configuration("DCC")
	
	runService.PreSimulation:Connect(Character.CharacterUpdate)
	runService:BindToRenderStep("characterNeckUpdate", Enum.RenderPriority.Character.Value + 2, Character.NeckUpdate)
	runService.PreRender:Connect(Character.Motor6DUpdate)
end

return Character
