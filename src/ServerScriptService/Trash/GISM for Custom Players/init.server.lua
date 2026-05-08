---written by:
---@mattilpea on Roblox
--- GAME INTERNAL STATE MANAGER FOR CUSTOM PLAYERS

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players = game:GetService('Players')
local Workspace = game:GetService('Workspace')

local roundsManager = script.RoundsManager
local readyPlayers = Workspace.ReadyPlayers
local currentGame = Workspace.currentGame
local playersInGame = Workspace.playersInGame

local bindables = ReplicatedStorage.Bindables
local BallDetectBind = bindables.BallDetection

local Assets = ReplicatedStorage.Assets
local Games = Assets.Games
local Ball = Assets.Ball

local p2t = Ball.PartToTween

local headValue = ReplicatedStorage.Header
local message = "Will Load"
headValue.Value = message

-- Function to print debug messages and update header's value
local function debugPrintAndUpdate(value)
	print(value)
	headValue.Value = value
end

Players.PlayerAdded:Connect(function(plr)
	debugPrintAndUpdate(plr.Name .. " has joined the game.")

	local plrBool = Instance.new('BoolValue', plr)
	plrBool.Name = "plrBool"
	plrBool.Value = false
	
	
	plr.CharacterAdded:Connect(function(char)
		local plrBool = Instance.new('BoolValue', char)
		plrBool.Name = "plrBool"
		plrBool.Value = false
		
		
		
		if not plrBool.Value then
			char.Parent = readyPlayers
			debugPrintAndUpdate(plr.Name .. " joined and is ready.")
		else
			char.Parent = Workspace.LostPlayers
			plrBool.Value = false
			debugPrintAndUpdate(plr.Name .. " re-joined and moved to LostPlayers.")
		end
	end)
end)

local function iteratorDestroyer(instanceTable)
	for _, item in ipairs(instanceTable) do
		item:Destroy()
	end
end

local function zoneCalc(player6, sides, testPoint)
	debugPrintAndUpdate("Calculating zone for player with " .. sides .. " sides.")

	if sides >= 3 then
		local centre = player6.CentrePoint.Position
		local radius = (player6.Radius.Position - centre).Magnitude
		local angleIncrement = 2 * math.pi / sides
		local cornerPositions = {}

		for i = 1, sides do
			local angle = angleIncrement * (i - 1)
			local cornerPosition = Vector3.new(
				centre.X + radius * math.sin(angle),
				centre.Y,
				centre.Z + radius * math.cos(angle)
			)
			local radiusClone = player6.Radius:Clone()
			radiusClone.Parent = Workspace
			radiusClone.Position = cornerPosition
			table.insert(cornerPositions, cornerPosition)
			debugPrintAndUpdate("Corner " .. i .. " at " .. tostring(cornerPosition))
		end

		local function pointInTriangle(point, v1, v2, v3)
			local function sign(p1, p2, p3)
				return (p1.X - p3.X) * (p2.Z - p3.Z) - (p2.X - p3.X) * (p1.Z - p3.Z)
			end

			local d1 = sign(point, v1, v2)
			local d2 = sign(point, v2, v3)
			local d3 = sign(point, v3, v1)

			return not ((d1 < 0) and (d2 < 0) and (d3 < 0)) and not ((d1 > 0) and (d2 > 0) and (d3 > 0))
		end

		testPoint = Vector3.new(testPoint.Position.X, centre.Y, testPoint.Position.Z)

		for i = 1, #cornerPositions do
			local nextIndex = (i % #cornerPositions) + 1
			if pointInTriangle(testPoint, centre, cornerPositions[i], cornerPositions[nextIndex]) then
				debugPrintAndUpdate("Point " .. tostring(testPoint) .. " is in zone " .. i)
				return i
			end
		end
		debugPrintAndUpdate("Point " .. tostring(testPoint) .. " is outside the zone.")
		return nil
	elseif sides == 2 then
		local centrePosition = player6.CentrePoint.Position
		local radius = player6.Radius
		local radius2 = player6.Radius2

		local centre = player6.CentrePoint.Position
		local radius = player6.Radius.Position - centre
		local radius2 = player6.Radius2.Position - centre

		local angleIncrement = math.pi / 2 -- Diamond shape has 4 sides, 90 degrees between sides
		local cornerPositions = {}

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
			local rad = player6.Radius:Clone()
			rad.Parent = workspace
			rad.Position = cornerPosition
			debugPrintAndUpdate("Corner " .. i .. " at " .. tostring(cornerPosition))
		end

		local function pointInDiamond(point, corners)
			local AB = (corners[2] - corners[1]):Dot(point - corners[1])
			local BC = (corners[3] - corners[2]):Dot(point - corners[2])
			local CD = (corners[4] - corners[3]):Dot(point - corners[3])
			local DA = (corners[1] - corners[4]):Dot(point - corners[4])

			return (AB >= 0 and BC >= 0 and CD >= 0 and DA >= 0)
		end

		testPoint = Vector3.new(testPoint.Position.X, centre.Y, testPoint.Position.Z)

		for i = 1, #cornerPositions do
			local nextIndex = (i % 4) + 1

			if (i == 1 or i == 4) and pointInDiamond(testPoint, {centre, cornerPositions[i], cornerPositions[nextIndex], cornerPositions[i]}) then
				debugPrintAndUpdate("Point " .. tostring(testPoint) .. " is in zone 1")
				return 1
			elseif (i == 2 or i == 3) and pointInDiamond(testPoint, {centre, cornerPositions[i], cornerPositions[nextIndex], cornerPositions[i]}) then
				debugPrintAndUpdate("Point " .. tostring(testPoint) .. " is in zone 2")
				return 2
			end
		end

		debugPrintAndUpdate("Point " .. tostring(testPoint) .. " is outside the diamond.")
		return nil
	end
end

local ballBoolean = false
local posi
local lost_Finalist

BallDetectBind.Event:Connect(function(posit, lF)
	if typeof(posit) == "boolean" then
		posi = posit
		lost_Finalist = lF
		debugPrintAndUpdate("Ball detection: " .. tostring(posit))
	else
		ballBoolean = true
		posi = posit
		Workspace.dontDel.Position = posit
		debugPrintAndUpdate("Ball position updated.")
	end
end)

local debounce = false
local debounce2 = false
local zoneSaver = {}
local function onGameLoop()
	task.wait()
	local readyPlayerCount = #readyPlayers:GetChildren()

	debugPrintAndUpdate("Checking game loop with " .. readyPlayerCount .. " players.")

	if readyPlayerCount <= 8 and readyPlayerCount >= 2 then
		debounce2 = true
		iteratorDestroyer(currentGame:GetChildren())
		debugPrintAndUpdate("Starting a new game with " .. readyPlayerCount .. " players.")

		local matchModel = Games:FindFirstChild("Player" .. readyPlayerCount):Clone()
		matchModel.Parent = currentGame
		matchModel:PivotTo(Workspace.RCentrePoint.CFrame)

		debugPrintAndUpdate("Created game model for " .. readyPlayerCount .. " players.")

		local playerSpawns = matchModel:FindFirstChild('PlayerSpawns')
		

		for i, player in ipairs(readyPlayers:GetChildren()) do
			
			local spawnPoint = playerSpawns:GetChildren()[i]
			player:MoveTo(spawnPoint.Position)
			local playerZone = zoneCalc(matchModel, readyPlayerCount, spawnPoint)
			table.insert(zoneSaver, {playerZone = playerZone, playerName = player.Name})
			debugPrintAndUpdate(player.Name .. " moved to spawn point " .. i)
			
		end

		if Workspace:FindFirstChild('PartToTween') then
			Workspace:FindFirstChild('PartToTween'):Destroy()
			debugPrintAndUpdate("Destroyed old PartToTween.")
		end

		local clone = p2t:Clone()
		clone.Parent = Workspace
		clone.Position = matchModel.CentrePoint.Position +  matchModel.CentrePoint.CFrame.RightVector * 20
		clone.Position = Vector3.new(clone.Position.X,15,clone.Position.Z)
		clone.bal.Position = clone.Position
		Workspace.traj.Position = clone.Position

		debugPrintAndUpdate("Created new PartToTween.")

		for i = 30, 0, -1 do
			task.wait(1)
			debugPrintAndUpdate("Waiting " .. tostring(i))
			if ballBoolean then
				ballBoolean = false
				local zoneBallisIn = zoneCalc(matchModel, readyPlayerCount, Workspace.dontDel)

				for _, data in ipairs(zoneSaver) do
					if zoneBallisIn == data.playerZone then
						local lostPlayer = readyPlayers:FindFirstChild(data.playerName)
						if lostPlayer then
							lostPlayer.plrBool.Value = true
							lostPlayer.Parent = workspace.LostPlayers
							lostPlayer.Humanoid.Health = 0
							debugPrintAndUpdate(data.playerName .. " has been eliminated.")
							onGameLoop()
							return
						end
					end
				end
			end
		end
		onGameLoop()
	elseif readyPlayerCount == 1 then
		if debounce2 then
			debounce2 = false
			for _, winner in ipairs(readyPlayers:GetChildren()) do
				local message = winner.Name .. " WON!"
				debugPrintAndUpdate(message)
				winner.Humanoid.WalkSpeed = 30
				winner.Parent = workspace.LostPlayers
				
				if Players:GetPlayerFromCharacter(winner) then
					local winPlayer = Players:GetPlayerFromCharacter(winner)
					winPlayer.leaderstats.Wins.Value += 1
				end
			end
			iteratorDestroyer(currentGame:GetChildren())
			task.wait(10)
			onGameLoop()
		else
			iteratorDestroyer(currentGame:GetChildren())
			local message = "Need more players"
			for _, r in pairs(workspace.LostPlayers:GetChildren()) do
				r.Parent = readyPlayers
			end
			debugPrintAndUpdate(message)
			task.wait(3)
			onGameLoop()
		end
	elseif readyPlayerCount == 0 then
		iteratorDestroyer(currentGame:GetChildren())
		for _, r in pairs(workspace.LostPlayers:GetChildren()) do
			r.Parent = readyPlayers
		end
		debugPrintAndUpdate("Waiting for players")
		wait(3)
		onGameLoop()
	end
end

task.wait(10)
onGameLoop()