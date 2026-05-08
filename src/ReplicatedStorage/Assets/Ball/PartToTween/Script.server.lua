local sp = script.Parent

-- Quadratic Bezier function
function quadBezier(t, p0, p1, p2)
	return (1 - t)^2 * p0 + 2 * (1 - t) * t * p1 + t^2 * p2
end



local debounce = false
local stopLoop = false

sp.Touched:connect(function(hit)
	if hit and hit.Parent:FindFirstChild('Humanoid') and debounce == false then
		debounce = true
		local char = hit.Parent
		local hrp = char:FindFirstChild('HumanoidRootPart')
		local startPoint =  hrp.Position + (hrp.CFrame.LookVector * 1.1)
		local midpoint = workspace.RCentrePoint.Position + Vector3.new(0,5,0)
		local readyPlayers = workspace.playersInGame:GetChildren()
		local rad = math.random(1,#readyPlayers)
		local randomPlr = readyPlayers[rad]
		if randomPlr == char then
			if readyPlayers[rad+1] then
			randomPlr = readyPlayers[rad+1]
			else
				randomPlr = readyPlayers[rad-1]
			end
		end
		
		
		local endpoint = randomPlr.HumanoidRootPart.Position + Vector3.new(0,5,math.random(1,9))
		
		for i=0,0.95, 0.01 do
			if stopLoop == true then
				script.Parent.CanCollide = true
				script.Parent.Anchored = false
				stopLoop = false
				print("loop stopped")
				debounce = false
				break
			end
			script.Parent.AssemblyAngularVelocity = Vector3.zero
			task.wait(0.0005)
			local newPos = quadBezier(i, startPoint, midpoint, endpoint )
			script.Parent.Position = newPos
		end
		debounce = false
		
	end
	
end)


local stopBind = script.Parent.Stop
stopBind.Event:Connect(function()
	stopLoop = true
end)