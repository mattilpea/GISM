local rep = game:GetService('ReplicatedStorage')
local runService = game:GetService('RunService')
local p2t = workspace.PartToTween
local debounce = false

-- Function to calculate position along a quadratic bezier curve
local function quadBezier(t, p0, p1, p2)
	return (1 - t)^2 * p0 + 2 * (1 - t) * t * p1 + t^2 * p2
end

-- Function to check for collisions using Raycast
local function checkCollision(fromPos, toPos)
	local direction = (toPos - fromPos).unit
	local distance = (toPos - fromPos).magnitude
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = {p2t}
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local rayResult = workspace:Raycast(fromPos, direction * distance, rayParams)
	if rayResult and rayResult.Instance and rayResult.Instance.CanCollide then
		
		return true, rayResult.Position
		
	else
		return false, nil
	end
end

local function handleTouch(hit)
	local acceleration = script.acceleration.Value
	local velocity = (0.00005 / script.velocity.Value) * 100
	local archeight = script.archeight.Value
	local enddistance = script.endpoint.Value
	local middistance = script.midpoint.Value
	if hit and hit.Parent and hit.Parent:FindFirstChild('Humanoid') and not debounce then
		debounce = true

		local char = hit.Parent
		local hrp = char:FindFirstChild('HumanoidRootPart')

		local direction = hrp.CFrame.Position + hrp.CFrame.LookVector * enddistance
		workspace.HitPoint.CFrame = CFrame.new(direction)
		workspace.HitPoint.Position = Vector3.new(workspace.HitPoint.Position.X, 1.1, workspace.HitPoint.Position.Z)

		local direction2 = hrp.CFrame.Position + hrp.CFrame.LookVector * middistance
		workspace.MidPoint.CFrame = CFrame.new(direction2) + Vector3.new(0, archeight, 0)

		local frame = hrp.CFrame.Position + hrp.CFrame.LookVector * 2
		workspace.StartPoint.CFrame = CFrame.new(frame)

		local lastPosition = workspace.StartPoint.Position

		for t = 0, 1, acceleration / 100 do
			local newPosition = quadBezier(
				t,
				workspace.StartPoint.Position,
				workspace.MidPoint.Position, 
				workspace.HitPoint.Position
			)
			local collision, collisionPosition = checkCollision(lastPosition, newPosition)
			if collision then
				-- Stop the part just before the collision point
				
				p2t.Position = quadBezier(t-((acceleration/100)*2 ), workspace.StartPoint.Position, 
					workspace.MidPoint.Position,workspace.HitPoint.Position)
				p2t.Position = lastPosition
				p2t.VectorForce.Force = -newPosition * 1000
				task.wait(0.1)
				
				break
				
			else
				p2t.Position = newPosition
				lastPosition = newPosition
			end
			task.wait(velocity)
		end
		p2t.VectorForce.Force = Vector3.zero
		debounce = false
	end
end

p2t.Touched:Connect(handleTouch)
