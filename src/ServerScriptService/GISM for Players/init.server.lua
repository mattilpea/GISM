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
local lost_Finalist

BallDetectBind.Event:Connect(function(posit, lF)
	if ballBoolean == false then
		workspace.dontDel.Position = posit
		posit = nil
		ballBoolean = true
	end
end)

local RoundsManager = script.RoundsManager
local IsGameInSession = RoundsManager.IsGameInSession
local NumberOfstartPlayers = RoundsManager.NumberOfstartPlayers
local NumberOfPlayersInGame = RoundsManager.NumberOfPlayersInGame

local dataPlayer = RoundsManager.DataPlayer

local function restartGameLogic()
	debugPrintAndUpdate("Restarting game logic")
	iteratorDestroyer(currentGame:GetChildren())
	iteratorDestroyer(dataPlayer:GetChildren())

	if #playersInGame:GetChildren() <= 1 then
		local tab = playersInGame:GetChildren()
		local NameOfPlayerWhoWon = tab[1]
		debugPrintAndUpdate(NameOfPlayerWhoWon.Name.." Has Won")
		NameOfPlayerWhoWon.Parent = readyPlayers
		NameOfPlayerWhoWon:MoveTo(workspace.SpawnLocation.Position)
		IsGameInSession.Value = false
		task.wait(4)

	elseif #playersInGame:GetChildren() >= 2 then
		NumberOfPlayersInGame.Value = #playersInGame:GetChildren()

		local matchModel = ReplicatedStorage.Assets.Games:FindFirstChild('Player'..tostring(NumberOfPlayersInGame.Value)):Clone()
		matchModel.Parent = currentGame
		matchModel:PivotTo(workspace.RCentrePoint.CFrame)

		local playerSpawns = matchModel.PlayerSpawns

		for i, plrs2 in pairs(playersInGame:GetChildren()) do
			local plrFolder = Instance.new('Folder')
			plrFolder.Name = plrs2.Name
			plrFolder.Parent = dataPlayer

			local plrSpawnsTable = playerSpawns:GetChildren()
			local theSpawn =  plrSpawnsTable[i]

			plrs2:MoveTo(theSpawn.Position + Vector3.new(0,5,0))

			local zoneNumber = Instance.new('IntValue')
			zoneNumber.Name = "zoneNumber"
			zoneNumber.Parent = plrFolder

			local zone = zoneCalc(matchModel, #playersInGame:GetChildren(), theSpawn)
			zoneNumber.Value = zone
		end

		local p2t = Ball.PartToTween:Clone()

		if workspace:FindFirstChild('PartToTween') then
			workspace.PartToTween:Destroy()
		end
		p2t.Parent = workspace

		local plrSpawnsTable = playerSpawns:GetChildren()
		local theSpawn =  plrSpawnsTable[1]
		debugPrintAndUpdate("BALL WILL BE HERE IN 3 SECONDS")
		task.wait(1)
		debugPrintAndUpdate("3")
		task.wait(1)
		debugPrintAndUpdate("2")
		task.wait(1)
		debugPrintAndUpdate("1")
		task.wait(1)
		debugPrintAndUpdate("GO!")
		p2t.CFrame = matchModel.CentrePoint.CFrame
		workspace.traj.CFrame = p2t.CFrame
		local de = false
		for i = 60, 0 , -1 do
			wait(1)
			if de == false then
				if ballBoolean == true then
					ballBoolean = false
					local zoneItHappenedIn = zoneCalc(matchModel, #playersInGame:GetChildren(), workspace.dontDel)
					for i2, stuff2 in pairs(dataPlayer:GetDescendants()) do
						if stuff2.Name == "zoneNumber" and stuff2:IsA('IntValue') then
							if stuff2.Value == zoneItHappenedIn then
								local playerNameWhoLost = stuff2.Parent.Name
								local charWhoLost = playersInGame:FindFirstChild(playerNameWhoLost)
								debugPrintAndUpdate(charWhoLost.Name)

								local plrWhoLost = Players:GetPlayerFromCharacter(charWhoLost)
								local livesOfThePlayer = plrWhoLost.Lives

								if livesOfThePlayer.Value >= 2 then
									livesOfThePlayer.Value -= 1
									charWhoLost.Parent = playersInGame
									charWhoLost:MoveTo(workspace.SpawnLocation.Position)
									debugPrintAndUpdate(charWhoLost.Name.." has lost a life and has been teleported to spawn, will come back to game in a few seconds")
									restartGameLogic()
									de = true
									playerNameWhoLost = nil
									charWhoLost = nil
									livesOfThePlayer = nil
									zoneItHappenedIn = nil
									workspace.dontDel.Position = Vector3.new(10000,10000,10000)
									break
								elseif livesOfThePlayer.Value <= 1 then
									livesOfThePlayer.Value = 0
									charWhoLost.Humanoid.Health -= charWhoLost.Humanoid.Health
									charWhoLost.Parent = readyPlayers
									debugPrintAndUpdate(charWhoLost.Name.." has lost")
									restartGameLogic()
									de = true
									playerNameWhoLost = nil
									charWhoLost = nil
									livesOfThePlayer = nil
									zoneItHappenedIn = nil
									workspace.dontDel.Position = Vector3.new(10000,10000,10000)
									break
								end
							end
						end
					end
				end
			end
		end
	end
end

local function startGame()
	if IsGameInSession.Value == true then
		return
	else
		IsGameInSession.Value = true
		NumberOfstartPlayers.Value = #readyPlayers:GetChildren()
		
	iteratorDestroyer(currentGame:GetChildren())
		iteratorDestroyer(dataPlayer:GetChildren())
		
		debugPrintAndUpdate("STARTING GAME IN A FEW SECONDS")
		task.wait(7)
		for _, plrs1 in pairs(readyPlayers:GetChildren()) do
			plrs1.Parent = playersInGame
		end
		restartGameLogic()
		
	end
end

Players.PlayerAdded:Connect(function(plr)
	local Lives = Instance.new('IntValue', plr)
	Lives.Name = "Lives"
	Lives.Value = 2

	plr.CharacterAdded:Connect(function(char)
		local pear = Players:GetPlayerFromCharacter(char)
		if pear.Lives.Value <= 0 then
			pear.Lives.Value = 2
		elseif pear.Lives.Value == 1 then
			pear.Lives.Value = 2
		end

		char.Parent = readyPlayers
		debugPrintAndUpdate("Player " .. pear.Name .. " added to readyPlayers")
		
		if #readyPlayers:GetChildren() >= 2 then
			startGame()
		else
			debugPrintAndUpdate("Need more than one player to start game")
			return
		end
	end)
end)