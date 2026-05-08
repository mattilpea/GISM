local LedgeGrabbing = {}

local runService = game:GetService("RunService")
local starterGui = game:GetService("StarterGui")

local dccConfig
local front, top
local connections = {}

function LedgeGrabbing.Start()
	if not top or not shared.humanoid or shared.humanoid.Health <= 0 or not shared.character then return end
	local action = shared.character:GetAttribute("Action")
	
	if action == script.Name then return LedgeGrabbing.Stop() end
	if action and action ~= "Running" then return end 
	if shared.cooldowns[script.Name] and os.clock() - shared.cooldowns[script.Name] < dccConfig.ledgeGrabbing.cooldown then return end
	
	local stamina = shared.humanoid:GetAttribute("Stamina")
	if stamina < dccConfig.ledgeGrabbing.stamina then return end
	shared.cooldowns.regeneration = os.clock()
	
	shared.character:SetAttribute("Action", script.Name)
	
	_G.Character:SetCollissionState(shared.character, false)
	
	shared.humanoid.AutoRotate = false
	shared.humanoid.PlatformStand = true
	
	local position = Vector3.new(front.Position.X, top.Position.Y - 2, front.Position.Z)
	shared.physicAttachment.WorldCFrame = CFrame.new(position + front.Normal, position)
	
	shared.alignPosition.Enabled = true
	shared.alignOrientation.Enabled = true
	
	shared.animationTracks[script.Name].Grab:Play(.15)
	
	connections.keyframeReached = shared.animationTracks[script.Name].Grab.KeyframeReached:Connect(function(keyframeName: string)
		if keyframeName ~= "LoopMeta" then return end
		shared.animationTracks[script.Name].Grab.TimePosition = shared.animationTracks[script.Name].Grab:GetTimeOfKeyframe("LoopStart")
	end)
	
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	shared.humanoid:UnequipTools()
	
	return true
end

function LedgeGrabbing.Stop(forceFall)
	if not shared.character then return end
	
	local action = shared.character:GetAttribute("Action")
	if action ~= script.Name then return end
	
	for _, animationTrack in shared.animationTracks[script.Name] do
		animationTrack:Stop(.25)
	end	
	
	if not forceFall then
		local climbOnWall = false
		local camCF = shared.camera.CFrame

		if front.Normal then
			local dot = front.Normal and camCF.LookVector:Dot(front.Normal)
			climbOnWall = dot and dot < -.3
		end

		if climbOnWall then
			local cFrame = shared.hrp.CFrame
			shared.animationTracks[script.Name].Climb:Play(.25)
			shared.physicAttachment.WorldCFrame += cFrame.UpVector * 6 + cFrame.LookVector * 2

			task.wait(.1)
		end
	end

	_G.Character:SetCollissionState(shared.character, true)
	
	shared.alignPosition.Enabled = false
	shared.alignOrientation.Enabled = false

	shared.humanoid.PlatformStand = false
	shared.humanoid.AutoRotate = true
	
	front, top = nil, nil
	
	shared.cooldowns[script.Name] = os.clock()
	shared.character:SetAttribute("Action", (_G.ContextActionUtility:IsKeyDown(dccConfig.running.keyCodes, script.Name, dccConfig.running.thumbstickActivation) or _G.ContextActionUtility:IsKeyDown(dccConfig.running.keyCodes, "Running", dccConfig.running.thumbstickActivation)) and "Running")
	
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
	return true
end

function LedgeGrabbing.Update(dt: number)
	if shared.isCharacterGrounded or not shared.character or not shared.head or not shared.hrp or not shared.humanoid or shared.humanoid.Health <= 0 then return end
	
	local hrpCF = shared.hrp.CFrame
	local headCF = shared.head.CFrame
	
	local action = shared.character:GetAttribute("Action")
	
	if action == script.Name then
		local stamina = shared.humanoid:GetAttribute("Stamina")

		if stamina < dccConfig.ledgeGrabbing.stamina then
			LedgeGrabbing.Stop(true)
		else
			shared.humanoid:SetAttribute("Stamina", math.max(stamina - dccConfig.ledgeGrabbing.staminaConsume * dt, 0))
		end
		
		return
	end
	
	for i = 0, dccConfig.ledgeGrabbing.threshold, dccConfig.ledgeGrabbing.precision do
		front = workspace:Raycast(headCF.Position - Vector3.yAxis * i - hrpCF.LookVector, hrpCF.LookVector * dccConfig.ledgeGrabbing.range, shared.noCharacterParams)
		
		if front and  _G.Ray:IsTilted(front) then
			front = nil
		end
		
		if front then break end
	end
	
	top = front and workspace:Raycast(front.Position + Vector3.yAxis, -Vector3.yAxis * 2, shared.noCharacterParams)
	if not dccConfig.ledgeGrabbing.useJumpKeyCodes then _G.ContextActionUtility:ToggleButtonVisibility(script.Name, top ~= nil) end
end

function LedgeGrabbing.Initiate()
	dccConfig = _G.Configuration("DCC")
	
	_G.ContextActionUtility:BindAction(script.Name, function(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
		if inputState == Enum.UserInputState.Begin then
			LedgeGrabbing.Start()
		end
	end, not dccConfig.ledgeGrabbing.useJumpKeyCodes, unpack(dccConfig.ledgeGrabbing.keyCodes))
	
	if not dccConfig.ledgeGrabbing.useJumpKeyCodes then
		_G.ContextActionUtility:SetImage(script.Name, dccConfig.ledgeGrabbing.icon)
		_G.ContextActionUtility:ToggleButtonVisibility(script.Name, false)
	end
	
	connections.ledgeGrabUpdate = runService.PreRender:Connect(LedgeGrabbing.Update)
end

return LedgeGrabbing