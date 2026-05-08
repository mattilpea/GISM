local CharacterController = {}

local players = game:GetService("Players")
local userInputService = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local starterPlayer = game:GetService("StarterPlayer")
local starterGui = game:GetService("StarterGui")
local runService = game:GetService("RunService")

local remoteEvents = replicatedStorage:WaitForChild("RemoteEvents")

local prefabs = replicatedStorage:WaitForChild("Prefabs")

local localPlayer = players.LocalPlayer
local connections = {}

shared.humanoidRunningSpeed = 0
shared.isCharacterMoving = false

local dccConfig

function CharacterController.CharacterAdded(character)
	shared.character = character
	
	shared.humanoid = shared.character:WaitForChild("Humanoid")
	shared.humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	shared.humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	shared.humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
	shared.humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	shared.humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	
	shared.humanoid:SetAttribute("Stamina", dccConfig.character.stamina)
	shared.humanoid:SetAttribute("MaxStamina", dccConfig.character.maxStamina)
	shared.humanoid.WalkSpeed = dccConfig.walking.speed
	
	shared.character:GetAttributeChangedSignal("Action"):Connect(function()
		remoteEvents.Character.Attribute.Replicate:FireServer("ServerAction", shared.character:GetAttribute("Action"))
	end)
	
	shared.humanoid.Died:Once(function()
		for k, v in shared.hrp:GetChildren() do
			if v:IsA("AlignOrientation") or v:IsA("AlignPosition") 
				or v:IsA("LinearVelocity") or v:IsA("VectorForce")
			then
				v.Enabled = false
			end
		end
	end)
	
	shared.humanoid.Running:Connect(function(speed)
		shared.humanoidRunningSpeed = speed
		shared.isCharacterMoving = speed > 0.01
	end)
	
	shared.humanoid:GetPropertyChangedSignal("PlatformStand"):Connect(function()
		shared.isCharacterMoving = false
	end)
	
	local lastZero = 0
	local isDoubleTapped = false
	
	shared.humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
		if not isDoubleTapped and os.clock() - lastZero < .25 then
			lastZero = 0
			isDoubleTapped = true
		end
		
		if shared.humanoid.MoveDirection == Vector3.zero then
			isDoubleTapped = false
			lastZero = os.clock()
		end
	end)
	
	shared.hrp = shared.character:WaitForChild("HumanoidRootPart")
	shared.rootAttachment = shared.hrp:WaitForChild("RootAttachment")
	shared.head = shared.character:WaitForChild("Head")
	shared.torso = shared.character:WaitForChild("Torso")
	shared.leftArm = shared.character:WaitForChild("Left Arm")
	shared.rightArm = shared.character:WaitForChild("Right Arm")
	shared.leftLeg = shared.character:WaitForChild("Left Leg")
	shared.rightLeg = shared.character:WaitForChild("Right Leg")

	shared.animator = shared.humanoid:WaitForChild("Animator")
	shared.rootJoint = {shared.hrp:WaitForChild("RootJoint"), shared.hrp.RootJoint.C0, shared.hrp.RootJoint.C1}
	shared.neck = {shared.torso:WaitForChild("Neck"), shared.torso.Neck.C0, shared.torso.Neck.C1}
	shared.leftHip = {shared.torso["Left Hip"], shared.torso["Left Hip"].C0, shared.torso["Left Hip"].C1}
	shared.rightHip = {shared.torso["Right Hip"], shared.torso["Right Hip"].C0, shared.torso["Right Hip"].C1}
	
	shared.noCharacterParams = RaycastParams.new()
	shared.noCharacterParams.FilterType = Enum.RaycastFilterType.Exclude
	shared.noCharacterParams.FilterDescendantsInstances = {character}
	shared.noCharacterParams.RespectCanCollide = true
	
	shared.noCharacterOverlapParams = OverlapParams.new()
	shared.noCharacterOverlapParams.FilterType = Enum.RaycastFilterType.Exclude
	shared.noCharacterOverlapParams.FilterDescendantsInstances = {character}
	shared.noCharacterOverlapParams.RespectCanCollide = true
	
	shared.animationTracks = {}
	shared.cooldowns = {regeneration = 0}
	
	for k, v in prefabs.Animations.Parkour:GetChildren() do
		shared.animationTracks[v.Name] = {}
		for _, animation in v:GetChildren() do
			shared.animationTracks[v.Name][animation.Name] = shared.animator:LoadAnimation(animation)
		end
	end
	
	shared.rootPart = Instance.new("Part")
	shared.rootPart.Anchored = true
	shared.rootPart.CanCollide = false
	shared.rootPart.CanQuery = false
	shared.rootPart.Transparency = 1
	shared.rootPart.Parent = workspace
	
	shared.physicAttachment = Instance.new("Attachment")
	shared.physicAttachment.Parent = shared.rootPart
	
	shared.linearVelocity = Instance.new("LinearVelocity")
	shared.linearVelocity.Enabled = false
	shared.linearVelocity.Attachment0 = shared.rootAttachment
	shared.linearVelocity.Attachment1 = shared.physicAttachment
	shared.linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	shared.linearVelocity.MaxForce = 1e5
	shared.linearVelocity.SecondaryTangentAxis = Vector3.zAxis
	shared.linearVelocity.Parent = shared.hrp
	
	shared.alignPosition = Instance.new("AlignPosition")
	shared.alignPosition.Enabled = false
	shared.alignPosition.Attachment0 = shared.rootAttachment
	shared.alignPosition.Attachment1 = shared.physicAttachment
	shared.alignPosition.Responsiveness = 1e2
	shared.alignPosition.Parent = shared.hrp
	
	shared.alignOrientation = Instance.new("AlignOrientation")
	shared.alignOrientation.Enabled = false
	shared.alignOrientation.RigidityEnabled = true
	shared.alignOrientation.Attachment0 = shared.rootAttachment
	shared.alignOrientation.Attachment1 = shared.physicAttachment
	shared.alignOrientation.Parent = shared.hrp
	
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
end

local oldStamina = 0

function CharacterController.StaminaRegeneration(dt: number)
	if not shared.humanoid then return end
	
	local stamina = shared.humanoid:GetAttribute("Stamina")
	
	if oldStamina > stamina then
		shared.cooldowns.regeneration = os.clock()
	end
	oldStamina = stamina
	
	if os.clock() - shared.cooldowns.regeneration >= dccConfig.character.staminaRegenerationCooldown then
		shared.humanoid:SetAttribute("Stamina", math.min(stamina + dccConfig.character.staminaRegeneration * dt, shared.humanoid:GetAttribute("MaxStamina")))
	end
end

function CharacterController.Update()
	if not shared.character or not shared.humanoid then return end
	
	local action = shared.character:GetAttribute("Action")
	
	local characters = {}
	
	for _, player: Player in players:GetPlayers() do
		table.insert(characters, player.Character)
	end
	
	shared.noCharacterParams.FilterDescendantsInstances = characters
	
	for _, player: Player in players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		if not hrp or not humanoid then continue end
		
		local dirtPart = character:FindFirstChild("DirtPart")
		local particle = dirtPart and dirtPart:FindFirstChildWhichIsA("ParticleEmitter")
		if not particle then continue end

		local action = character:GetAttribute(player == localPlayer and "Action" or "ServerAction")
		local isGrounded = _G.Character:IsGrounded(character, dccConfig.jumping.groundRayLength)
		
		particle.Enabled = isGrounded and (action == "Running" or action == "Sliding")
		particle.Rate = hrp.AssemblyLinearVelocity.Magnitude
		
		local playerAttach = dirtPart:FindFirstChild("PlayerAttach")
		
		if playerAttach then
			playerAttach.C1 = CFrame.new(Vector3.new(0, -2.5 - humanoid.HipHeight, 0))
		end

		if particle.Enabled and isGrounded.Instance then
			local groundColor = isGrounded.Instance.Color

			particle.Color = dccConfig.dirtParticles.useSurfaceColor and _G.ColorSequence:FromTable(groundColor, dccConfig.dirtParticles.surfaceColorGradient) or particle.Color
		end
	end
end

function CharacterController.Initiate()
	dccConfig = _G.Configuration("DCC")
	
	connections.characterAdded = localPlayer.CharacterAdded:Connect(CharacterController.CharacterAdded)
	connections.staminaRegeneration = runService.PreRender:Connect(CharacterController.StaminaRegeneration)
	connections.update = runService.PreRender:Connect(CharacterController.Update)
	
	if localPlayer.Character then
		CharacterController.CharacterAdded(localPlayer.Character)
	end
end

return CharacterController