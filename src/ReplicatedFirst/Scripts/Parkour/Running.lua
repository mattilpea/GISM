local Running = {}

local runService = game:GetService("RunService")
local starterPlayer = game:GetService("StarterPlayer")

local oldMoveDirection = Vector3.one
local connections = {}

local dccConfig

function Running.Start()
	if not shared.character then return end
	
	local action = shared.character:GetAttribute("Action")
	if action then return end
	
	if shared.cooldowns[script.Name] and os.clock() - shared.cooldowns[script.Name] < dccConfig.running.cooldown then return end
	shared.cooldowns[script.Name] = os.clock()
	
	local stamina = shared.humanoid:GetAttribute("Stamina")
	if stamina < dccConfig.running.stamina then return end
	shared.cooldowns.regeneration = os.clock()
	
	shared.character:SetAttribute("Action", script.Name)
end

function Running.Stop()
	if not shared.character or shared.character:GetAttribute("Action") ~= script.Name then return end
	shared.cooldowns[script.Name] = os.clock()
	
	shared.character:SetAttribute("Action")
end

function Running.Initiate()
	dccConfig = _G.Configuration("DCC")
	
	_G.ContextActionUtility:BindAction(script.Name, function(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
		if not shared.character then return end
		local action = shared.character:GetAttribute("Action")
		
		if dccConfig.running.toggleButton then
			if inputState == Enum.UserInputState.Begin then
				if action ~= script.Name then
					Running.Start()
					
					shared.buttonsInput[actionName] = true
				else
					Running.Stop()
					
					shared.buttonsInput[actionName] = false
				end
			end

			return
		end
		
		if inputState == Enum.UserInputState.Begin then
			Running.Start()
			
			if shared.isTouchEnabled then
				shared.buttonsInput[actionName] = true
			end
		else
			Running.Stop()
			
			if shared.isTouchEnabled then
				shared.buttonsInput[actionName] = false
			end
		end
	end, not dccConfig.running.thumbstickActivation, unpack(dccConfig.running.keyCodes))
	
	if not dccConfig.running.thumbstickActivation then
		_G.ContextActionUtility:SetImage(script.Name, dccConfig.running.icon)
	end
	
	connections.update = runService.PreRender:Connect(function(dt: number)
		if not shared.humanoid or not shared.character then return end

		local moveDirection = shared.humanoid.MoveDirection
		local angle = math.deg(math.acos(oldMoveDirection:Dot(moveDirection)))
		oldMoveDirection = moveDirection

		if angle ~= angle then angle = 0 end
		
		local action = shared.character:GetAttribute("Action")

		local speed = action == script.Name and dccConfig.running.speed or dccConfig.walking.speed
		
		shared.humanoid.WalkSpeed = shared.humanoid.WalkSpeed - angle * (speed/dccConfig.character.turnDeceleration) * dt
		shared.humanoid.WalkSpeed = _G.BezierCurve:Lerp(shared.humanoid.WalkSpeed, speed, dt * dccConfig.character.speedResponsiveness)
		
		if action == script.Name then
			local stamina = shared.humanoid:GetAttribute("Stamina")
			
			if stamina < dccConfig.running.stamina then
				Running.Stop()
			elseif shared.humanoid.MoveDirection ~= Vector3.zero then
				shared.humanoid:SetAttribute("Stamina", math.max(stamina - dccConfig.running.staminaConsume * dt, 0))
				shared.cooldowns.regeneration = os.clock()
			end
		end
	end)
end

return Running