local repStorage = game:GetService('ReplicatedStorage')
local players = game:GetService('Players')

local roundsManager = script.RoundsManager ---Has data regarding the rounds or current Game state
local readyPlayers = workspace.ReadyPlayers ---players who are ready to play/ are in lobby
local currentGame = workspace.currentGame
local playersInGame = workspace.playersInGame

local Assets = repStorage.Assets
local Games = Assets.Games
local Ball = Assets.Ball

local p2t = Ball.PartToTween

players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function(char)
		char.Parent = readyPlayers
		
	end)
end)

local function iteratorDestroyer(InstanceTable)
	for _, items in InstanceTable do
		items:Destroy()
	end
end
local function zoneCalc(player6, sides, testPoint )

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
local testPoint = Vector3.new(testPoint.Position.X, centre.Y, testPoint.Position.Z)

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
	return triangleIndex
else
	print("The point is outside the polygon.")
end
end

local debounce = false
local restart = false


local function onGameLoop()
while true do
	task.wait(3)
	
	if #readyPlayers:GetChildren() == 1 then
		print("Ready to Play")
		wait(1)
		print("Round shall start in 3 seconds")
		wait(3)
		print("Round shall start now")
		wait(1)
		  
		if Games:FindFirstChild("Player2") then --if we found the right player one
			local matchModel = Games:FindFirstChild("Player2"):Clone()
			matchModel.Parent = currentGame
			matchModel:MoveTo(workspace.CentrePoint.Position)
			local playersSpawns = matchModel.PlayerSpawns
			
			local readyPlayerTable = readyPlayers:GetChildren()
			local playerSpawnTable = playersSpawns:GetChildren()
			
				for i, player in ipairs(readyPlayerTable) do
					local spawnPart = playerSpawnTable[i]
					if spawnPart then
						player:MoveTo(spawnPart.Position)
						zoneCalc(matchModel, )
					else
						print("Not enough spawn points for all players")
						break
					end
				end
			print("Starting in....")
			wait(1)
			print("NOW!")
			local ball_clone = p2t:Clone()
			ball_clone.Parent = workspace.currentGame
			ball_clone.CFrame = matchModel.CentrePoint.CFrame
			local traj = workspace.traj
			traj.CFrame = ball_clone.CFrame
			for i = 0, 10, 1 do
				---IF STATEMENT IF SOMEONE WON.......
				
				print(i)
				wait(1)
				
			end
			iteratorDestroyer(currentGame:GetChildren())
			print("FINISHED GAME")
			
			break
		else
			print("DID NOT FIND MATCH MODEL, STARTING LOOP AGAIN")
			break
		end
		
		
		
	else
		
		print("Need more than one player to start the game")
		wait(3)
		print("will reset loop in 3 seconds")
		wait(3)
			break
		
	end
	
end
end

while true do
	
	onGameLoop()
	task.wait()
end