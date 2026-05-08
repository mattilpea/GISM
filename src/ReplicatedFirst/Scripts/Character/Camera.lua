
local Camera = {roll = 0, rollFloat = 0, pitch = 0, pitchFloat = 0, yaw = 0, yawFloat = 0}
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local starterPlayer = game:GetService("StarterPlayer")
local lighting = game:GetService("Lighting")

local oldCamLV = Vector3.zero
local blur = lighting:FindFirstChildWhichIsA("Blur") --or Instance.new("BlurEffect", lighting)
local bobbleOffset = CFrame.new()

shared.cameraOffset = Vector3.new(0, 0, 0)
shared.camera = workspace.CurrentCamera

local dccConfig

function Camera.IsFirstPerson()
	return shared.camera and shared.head and (shared.head.CFrame.Position - shared.camera.CFrame.Position).Magnitude < .8
end

function Camera.MotionBlur(dt: number)
	if not shared.camera then return end
	
	local camCF = shared.camera.CFrame
	
	local angle = math.deg(math.acos(camCF.LookVector:Dot(oldCamLV)))
	if angle ~= angle then angle = 0 end
	
	--blur.Size = _G.BezierCurve:Lerp(blur.Size, angle * dccConfig.camera.motionBlur, dccConfig.camera.motionBlurResponsiveness * dt)
	
	oldCamLV = camCF.LookVector
end

function Camera.RollUpdate(dt: number)
	if not shared.camera or not shared.hrp or not shared.humanoid then return end
	
	local hrpCF = shared.hrp.CFrame
	local dot = hrpCF.RightVector:Dot(shared.humanoid.MoveDirection)

	--Camera.roll = -dot * dccConfig.camera.tilt * (shared.isCharacterMoving and 1 or 0)
	
	local mouseDelta = userInputService:GetMouseDelta()
	local roll = Camera.roll ~= 0 and Camera.roll or math.clamp(mouseDelta.X, -dccConfig.camera.sway, dccConfig.camera.sway)
	
	--Camera.rollFloat = _G.BezierCurve:Lerp(Camera.rollFloat, roll, dccConfig.camera.rollResponsiveness * dt)
	
	local camCF = shared.camera.CFrame
	--shared.camera.CFrame = camCF * CFrame.Angles(0, 0, math.rad(Camera.rollFloat))
end

function Camera.BobbingUpdate(dt: number)
	if not shared.camera then return end
	local camCF = shared.camera.CFrame
	local now = os.clock()
	
	local speed = math.round(shared.humanoidRunningSpeed)
	
	bobbleOffset = bobbleOffset:Lerp(
		CFrame.Angles(
			shared.isCharacterMoving and 
				math.rad(math.sin(now * dccConfig.camera.bobbingAmplitudeX)) / (speed/dccConfig.camera.bobbingSpeedX) or
				0,
			shared.isCharacterMoving and 
				math.rad(math.sin(now * dccConfig.camera.bobbingAmplitudeY)) / (speed/dccConfig.camera.bobbingSpeedY) or 
				0,
			0
		),
		dccConfig.camera.bobbingResponsiveness
	)

	--shared.camera.CFrame = camCF * bobbleOffset
end

function Camera.OffsetUpdate(dt: number)
	if not shared.camera or not shared.character or not shared.humanoid or not shared.hrp or not shared.head then return end
	
	local headCF = shared.head.CFrame
	local hrpCF = shared.hrp.CFrame	
	local rR = workspace:Raycast(hrpCF.Position, hrpCF.LookVector * 2, shared.noCharacterParams)
	local action = shared.character:GetAttribute("Action")
	
	local cameraOffset = (action or not Camera.IsFirstPerson() or rR) and Vector3.zero or shared.cameraOffset
	local offset = Camera.IsFirstPerson() and hrpCF:PointToObjectSpace(headCF.Position + Vector3.new(0, -1.5, 0)) or Vector3.zero
	
	--shared.humanoid.CameraOffset = shared.dynamicCameraOffset and shared.humanoid.CameraOffset:Lerp(shared.dynamicCameraOffset, dt * dccConfig.camera.dynamicOffestResponsiveness) or shared.humanoid.CameraOffset:Lerp(cameraOffset + offset, dt * dccConfig.camera.offsetResponsiveness)
end

function Camera.Initiate()
	dccConfig = _G.Configuration("DCC")
	
	runService:BindToRenderStep("CameraRollUpdate", Enum.RenderPriority.Camera.Value + 1, Camera.RollUpdate)
	runService:BindToRenderStep("CameraBobbingUpdate", Enum.RenderPriority.Camera.Value + 2, Camera.BobbingUpdate)
	runService:BindToRenderStep("CameraMotionBlur", Enum.RenderPriority.Camera.Value + 3, Camera.MotionBlur)
	runService:BindToRenderStep("CameraOffsetUpdate", Enum.RenderPriority.Camera.Value, Camera.OffsetUpdate)	
end

return Camera
