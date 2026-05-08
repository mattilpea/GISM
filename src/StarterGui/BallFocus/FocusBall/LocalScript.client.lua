local rs = game:GetService('RunService')
local bool = false
local camera = workspace.CurrentCamera
local a 

script.Parent.Activated:Connect(function()
	if bool == false then
		local partToTween = workspace:FindFirstChild('PartToTween')
		if partToTween then
			bool = true
			script.Parent.Text = "Focus: ON"

			local plrScripts = game:GetService('Players').LocalPlayer.PlayerScripts
			local smoothShift = plrScripts.SmoothShiftLock.SmoothShiftLock.ToggleShiftLock
			smoothShift:Fire(true)

			local char = game:GetService('Players').LocalPlayer.Character
			local headPosition = char:WaitForChild('Head').Position
			local Uppart = Instance.new('Part')
			Uppart.Size = Vector3.new(1,1,1)
			Uppart.Transparency = 1
			Uppart.CanCollide = false
			local weld = Instance.new('WeldConstraint')
			weld.Parent = Uppart
			weld.Part1 = Uppart
			Uppart.Name = "Uppart"
			Uppart.Parent = char:WaitForChild('Head')
			Uppart.Position = char:WaitForChild('Head').Position + Vector3.new(0,6,0)
			weld.Part0 = char:WaitForChild('Head')
			camera.CameraSubject = Uppart
			
			a = rs.RenderStepped:Connect(function()
				if bool then
					local cameraPosition = camera.CFrame.Position
					local cameraFocusPoint = partToTween.Position

					local newCFrame = CFrame.lookAt(cameraPosition, cameraFocusPoint)

					-- Smoothing factor
					local smoothingFactor = 0.08
					camera.CFrame = camera.CFrame:Lerp(newCFrame, smoothingFactor)
				else
					a:Disconnect()
				end
			end)
		end
	else
		local plrScripts = game:GetService('Players').LocalPlayer.PlayerScripts
		local smoothShift = plrScripts.SmoothShiftLock.SmoothShiftLock.ToggleShiftLock
		smoothShift:Fire(false)

		local char = game:GetService('Players').LocalPlayer.Character
		camera.CameraSubject = char.Head

		local uppart = char:WaitForChild('Head'):FindFirstChild('Uppart')
uppart:Destroy()
		bool = false
		a:Disconnect()
		script.Parent.Text = "Focus: OFF"
	end
end)
