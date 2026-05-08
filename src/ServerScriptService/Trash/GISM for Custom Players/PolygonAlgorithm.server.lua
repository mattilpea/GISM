local player6 = workspace.Player6

local sides = 6 --Number of sides in the polygon

-- Assuming 'player6' contains the necessary properties like 'CentrePoint' and 'Radius'
local centre = player6.CentrePoint.Position
local radiusPoint = player6.Radius.Position

-- Calculate the radius (distance from center to each corner)
local radius = (radiusPoint - centre).Magnitude

-- Calculate the angle increment between each side of the polygon
local angleIncrement = 2 * math.pi / sides

-- Table to store Vector3 positions of corners
local cornerPositions = {}

-- Calculate and store the coordinates of each corner
for i = 1, sides do
	local angle = angleIncrement * (i - 1)
	local x = centre.X + radius * math.sin(angle)
	local y = centre.Y
	local z = centre.Z + radius * math.cos(angle)

	local radius = player6.Radius:Clone()
	radius.Parent = workspace 

	-- Create a Vector3 object for the corner position
	local cornerPosition = Vector3.new(x, y, z)
	radius.Position = cornerPosition
	-- Store the Vector3 object in the table
	table.insert(cornerPositions, cornerPosition)
end

-- Function to determine if a point is inside the triangle formed by three vertices
local function pointInTriangle(point, v1, v2, v3)
	local function sign(p1, p2, p3)
		return (p1.X - p3.X) * (p2.Z - p3.Z) - (p2.X - p3.X) * (p1.Z - p3.Z)
	end

	local d1 = sign(point, v1, v2)
	local d2 = sign(point, v2, v3)
	local d3 = sign(point, v3, v1)

	local hasNeg = (d1 < 0) or (d2 < 0) or (d3 < 0)
	local hasPos = (d1 > 0) or (d2 > 0) or (d3 > 0)

	return not (hasNeg and hasPos)
end

-- Test point (you can replace this with any point you want to test)
local testPoint = Vector3.new(workspace.point.Position.X, centre.Y, workspace.point.Position.Z)

-- Check if the test point is inside any of the triangles formed by the polygon's corners
local function findTriangleContainingPoint(point, corners)
	for i = 1, #corners do
		local nextIndex = (i % #corners) + 1
		if pointInTriangle(point, centre, corners[i], corners[nextIndex]) then
			return i
		end
	end
	return nil
end

local triangleIndex = findTriangleContainingPoint(testPoint, cornerPositions)

if triangleIndex then
	print(string.format("The point is inside triangle zone %d.", triangleIndex))
else
	print("The point is outside the polygon.")
end
