-- Example assuming you're testing this within a function or script
local player6 = workspace.Player2

local centre = player6.CentrePoint.Position
local radius = player6.Radius.Position - centre
local radius2 = player6.Radius2.Position - centre

local angleIncrement = math.pi / 2 -- Diamond shape has 4 sides, 90 degrees between sides
local cornerPositions = {}

-- Calculate the four corners of the diamond
for i = 1, 4 do
	local angle = angleIncrement * (i - 1)
	local cosAngle = math.cos(angle)
	local sinAngle = math.sin(angle)
	local cornerPosition = Vector3.new(
		centre.X + radius.X * cosAngle + radius2.X * sinAngle,
		centre.Y + radius.Y * cosAngle + radius2.Y * sinAngle,
		centre.Z + radius.Z * cosAngle + radius2.Z * sinAngle
	)
	table.insert(cornerPositions, cornerPosition)
	-- Optional: Visualize the corners by cloning the radius marker (if needed)
	local rad = player6.Radius:Clone()
	rad.Parent = workspace
	rad.Position = cornerPosition
end

-- Define a function to check if a point is inside the diamond
local function pointInDiamond(point, corners)
	local AB = (corners[2] - corners[1]):Dot(point - corners[1])
	local BC = (corners[3] - corners[2]):Dot(point - corners[2])
	local CD = (corners[4] - corners[3]):Dot(point - corners[3])
	local DA = (corners[1] - corners[4]):Dot(point - corners[4])

	return (AB >= 0 and BC >= 0 and CD >= 0 and DA >= 0)
end

-- Adjust the test point to ignore the Y-coordinate (if needed)
local testPoint = Vector3.new(workspace.point.Position.X, centre.Y, workspace.point.Position.Z)

-- Check which zone the testPoint belongs to
for i = 1, #cornerPositions do
	local nextIndex = (i % 4) + 1

	-- Combine zones 1 and 4 into zone 1
	if (i == 1 or i == 4) and pointInDiamond(testPoint, {centre, cornerPositions[i], cornerPositions[nextIndex], cornerPositions[i]}) then
		print("Test point is inside zone 1")
		return 1
		-- Combine zones 2 and 3 into zone 2
	elseif (i == 2 or i == 3) and pointInDiamond(testPoint, {centre, cornerPositions[i], cornerPositions[nextIndex], cornerPositions[i]}) then
		print("Test point is inside zone 2")
		return 2
	end
end

print("Test point is outside the diamond")
return nil
