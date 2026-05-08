local Jumping = {}

local runService = game:GetService("RunService")
local starterPlayer = game:GetService("StarterPlayer")

local coyoteTime = 0
local isGrounded = false

local dccConfig

function Jumping.OnJump()
	shared.jumpInput = true
	
	if dccConfig.ledgeGrabbing.useJumpKeyCodes then
		if _G.LedgeGrabbing.Start() then return end
	end
	
	if coyoteTime < 0 then return end
	if shared.cooldowns[script.Name] and os.clock() - shared.cooldowns[script.Name] < dccConfig.jumping.cooldown then return end
	
	if not shared.character or not shared.humanoid then return end
	
	local action = shared.character:GetAttribute("Action")

	if action and action ~= "Running" then return end
	
	local stamina = shared.humanoid:GetAttribute("Stamina")
	if stamina < dccConfig.jumping.stamina then return end
	shared.humanoid:SetAttribute("Stamina", stamina - dccConfig.jumping.stamina)
	
	local hrpCF = shared.hrp.CFrame
	
	shared.humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	shared.cooldowns[script.Name] = os.clock()
end

function Jumping.InputEnded()
	shared.jumpInput = nil
	coyoteTime = 0
end

function Jumping.Landing(deltaTime)
	if not shared.character or not shared.humanoid or not shared.hrp then return end
	
	local raycastResult = workspace:Raycast(shared.hrp.CFrame.Position, -shared.hrp.CFrame.UpVector * dccConfig.jumping.groundRayLength, shared.noCharacterParams)
	
	if raycastResult or shared.humanoid.FloorMaterial ~= Enum.Material.Air then
		coyoteTime = dccConfig.jumping.coyoteTime
		isGrounded = true
	else
		coyoteTime -= deltaTime
		isGrounded = false
	end
end

function Jumping.ActionUpdate(deltaTime)
	if not shared.character or not shared.hrp then return end
	
	shared.isCharacterGrounded = _G.Character:IsGrounded(shared.character, dccConfig.jumping.groundRayLength)
end

function Jumping.JumpRequest(actionName, inputState, inputObject)
	if inputState == Enum.UserInputState.Begin then
		Jumping.OnJump()
	elseif inputState == Enum.UserInputState.End then
		Jumping.InputEnded()
	end
end

function Jumping.Initiate()
	dccConfig = _G.Configuration("DCC")
	coyoteTime = dccConfig.jumping.coyoteTime
	
	_G.ContextActionUtility:BindAction("JumpRequest", Jumping.JumpRequest, false, unpack(dccConfig.jumping.keyCodes))
	runService.PostSimulation:Connect(Jumping.Landing)
	runService.PostSimulation:Connect(Jumping.ActionUpdate)
end

return Jumping