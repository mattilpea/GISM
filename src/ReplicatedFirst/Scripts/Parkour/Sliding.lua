local Sliding = {}

local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local starterPlayer = game:GetService("StarterPlayer")
local connections = {}

local tweenInfo = TweenInfo.new(.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local dccConfig
local canSlide

function Sliding.Start()
	if not canSlide or not shared.character then return end
	if shared.cooldowns[script.Name] and os.clock() - shared.cooldowns[script.Name] < dccConfig.sliding.cooldown then return end
	shared.cooldowns[script.Name] = os.clock()
	
	local action = shared.character:GetAttribute("Action")
	
	local stamina = shared.humanoid:GetAttribute("Stamina")
	if stamina < dccConfig.sliding.stamina then return end
	shared.humanoid:SetAttribute("Stamina", stamina - dccConfig.sliding.stamina)

	local hrpCF = shared.hrp.CFrame
	
	shared.character:SetAttribute("Action", script.Name)
	tweenService:Create(shared.humanoid, tweenInfo, {HipHeight = -1}):Play()
	
	shared.animationTracks[script.Name].Slide:Play()
	
	connections.keyframeReached = shared.animationTracks[script.Name].Slide.KeyframeReached:Connect(function(keyframeName: string)
		if keyframeName ~= "LoopMeta" then return end
		shared.animationTracks[script.Name].Slide.TimePosition = shared.animationTracks[script.Name].Slide:GetTimeOfKeyframe("LoopStart")
	end)
	
	local velocity = dccConfig.sliding.velocity
	
	local hrpCF = shared.hrp.CFrame
	local direction = Vector2.new(hrpCF.LookVector.X, hrpCF.LookVector.Z)
	
	local lastY = 0
	local deceleration = dccConfig.sliding.deceleration
	
	connections.update = runService.PreRender:Connect(function(dt: number)
		if not shared.hrp then return end
		
		local hrpCF = shared.hrp.CFrame
		
		local isGrounded = shared.isCharacterGrounded
		if not isGrounded and dccConfig.sliding.hasToBeOnGround then Sliding.Stop() return end
		
		local delta = 0
		
		if isGrounded then
			delta = isGrounded.Position.Y - lastY or 0
			lastY = isGrounded.Position.Y
		end
		
		deceleration = delta < 0 and 0 or delta > 0 and dccConfig.sliding.upHillDeceleration or dccConfig.sliding.deceleration
		
		shared.linearVelocity.PlaneVelocity = direction * velocity
		
		velocity = math.max(velocity - deceleration * dt, 0)
		
		if velocity <= 0 then
			Sliding.Stop()
		end
		
		shared.cooldowns.regeneration = os.clock()
	end)
	
	shared.linearVelocity.Enabled = true
end

function Sliding.Stop()
	if not shared.character then return end
	
	if shared.character:GetAttribute("Action") ~= script.Name then return end
	
	shared.character:SetAttribute("Action", (_G.ContextActionUtility:IsKeyDown(dccConfig.running.keyCodes, "Sliding", dccConfig.running.thumbstickActivation) or _G.ContextActionUtility:IsKeyDown(dccConfig.running.keyCodes, "Running", dccConfig.running.thumbstickActivation)) and "Running")
	
	if connections.update then
		connections.update:Disconnect()
		connections.update = nil
	end
	
	for _, animationTrack in shared.animationTracks[script.Name] do
		animationTrack:Stop(.5)
	end	
	
	shared.linearVelocity.Enabled = false
	tweenService:Create(shared.humanoid, tweenInfo, {HipHeight = 0}):Play()
	shared.cooldowns[script.Name] = os.clock()
end

function Sliding.Update()
	if not shared.hrp or not shared.humanoid or not shared.character then
		canSlide = false
	else
		local stamina = shared.humanoid:GetAttribute("Stamina")
		local action = shared.character:GetAttribute("Action")
		
		local isGrounded = dccConfig.sliding.hasToBeOnGround and shared.isCharacterGrounded or not dccConfig.sliding.hasToBeOnGround and true
		
		canSlide = isGrounded and not shared.humanoid.PlatformStand and stamina >= dccConfig.sliding.stamina and (action == "Running" or action == "Sliding")
	end
	
	_G.ContextActionUtility:ToggleButtonVisibility(script.Name, canSlide)
end

function Sliding.Initiate()
	dccConfig = _G.Configuration("DCC")
	
	_G.ContextActionUtility:BindAction(script.Name, function(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
		if inputState == Enum.UserInputState.Begin then
			Sliding.Start()
			
			if shared.isTouchEnabled then
				shared.buttonsInput[actionName] = true
			end
		else
			Sliding.Stop()
			
			if shared.isTouchEnabled then
				shared.buttonsInput[actionName] = false
			end
		end
	end, true, unpack(dccConfig.sliding.keyCodes))
	_G.ContextActionUtility:SetImage(script.Name, dccConfig.sliding.icon)
	_G.ContextActionUtility:ToggleButtonVisibility(script.Name, false)
	
	connections.slideUpdate = runService.PreRender:Connect(Sliding.Update)
end

return Sliding