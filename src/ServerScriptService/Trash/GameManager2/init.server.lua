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

Players.PlayerAdded:Connect(function(plr)
	local plrBool = Instance.new('BoolValue', plr)
	plrBool.Name = "plrBool"
	plrBool.Value = false

	plr.CharacterAdded:Connect(function(char)
		if not plrBool.Value then
			char.Parent = readyPlayers
		else
			char.Parent = Workspace.LostPlayers
			plrBool.Value = false
		end
	end)
end)

local function iteratorDestroyer(instanceTable)
	for _, item in ipairs(instanceTable) do
		item:Destroy()
	end
end

local function zoneCalc(player6, sides, testPoint)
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
			return i
		end
	end
	return nil
end

local ballBoolean = false
local posi
local lost_Finalist

BallDetectBind.Event:Connect(function(posit, lF)
	if typeof(posit) == "boolean" then
		posi = posit
		lost_Finalist = lF
	else
		ballBoolean = true
		posi = posit
		Workspace.dontDel.Position = posit
	end
end)

local debounce = false
local debounce2 = false

local function onGameLoop()
	task.wait()
	local readyPlayerCount = #readyPlayers:GetChildren()

	if readyPlayerCount <= 8 and readyPlayerCount >= 3 then
		debounce2 = true
		iteratorDestroyer(currentGame:GetChildren())

		local matchModel = Games:FindFirstChild("Player" .. readyPlayerCount):Clone()
		matchModel.Parent = currentGame
		matchModel:MoveTo(Workspace.RCentrePoint.Position)

		local playerSpawns = matchModel:FindFirstChild('PlayerSpawns')
		local zoneSaver = {}

		for i, player in ipairs(readyPlayers:GetChildren()) do
			local spawnPoint = playerSpawns:GetChildren()[i]
			player:MoveTo(spawnPoint.Position)
			local playerZone = zoneCalc(matchModel, readyPlayerCount, spawnPoint)
			table.insert(zoneSaver, {playerZone = playerZone, playerName = player.Name})
		end

		if Workspace:FindFirstChild('PartToTween') then
			Workspace:FindFirstChild('PartToTween'):Destroy()
		end

		local clone = p2t:Clone()
		clone.Parent = Workspace
		clone.CFrame = matchModel.CentrePoint.CFrame
		Workspace.traj.Position = clone.Position

		for i = 30, 0, -1 do
			task.wait(1)
			headValue.Value = "Waiting " .. tostring(i)
			print("Waiting " .. tostring(i))
			if ballBoolean then
				ballBoolean = false
				local zoneBallisIn = zoneCalc(matchModel, readyPlayerCount, Workspace.dontDel)

				for _, data in ipairs(zoneSaver) do
					if zoneBallisIn == data.playerZone then
						local lostPlayer = readyPlayers:FindFirstChild(data.playerName)
						if lostPlayer then
							lostPlayer.plrBool.Value = true
							lostPlayer.Humanoid.Health = 0
							print(data.playerName .. " has been eliminated.")
							headValue.Value = data.playerName .. " has been eliminated."
							onGameLoop()
							return
						end
					end
				end
			end
		end
		onGameLoop()
	elseif readyPlayerCount == 2 then
		debounce2 = true
		iteratorDestroyer(currentGame:GetChildren())

		local matchModel = Games:FindFirstChild("Player2"):Clone()
		matchModel.Parent = currentGame
		matchModel:MoveTo(Workspace.RCentrePoint.Position)

		local playerSpawns = matchModel:FindFirstChild('PlayerSpawns')

		for i, player in ipairs(readyPlayers:GetChildren()) do
			local spawnPoint = playerSpawns:GetChildren()[i]
			player:MoveTo(spawnPoint.Position)
		end

		task.wait(2)
		if Workspace:FindFirstChild('PartToTween') then
			Workspace:FindFirstChild('PartToTween'):Destroy()
		end

		local clone = p2t:Clone()
		clone.Parent = Workspace
		clone.CFrame = matchModel.CentrePoint.CFrame
		Workspace.traj.Position = clone.Position

		for i = 30, 1, -1 do
			task.wait(1)
			headValue.Value = "Waiting " .. tostring(i)
			print("Waiting " .. tostring(i))
			if posi then
				local lostPlayer = Players:FindFirstChild(lost_Finalist)
				if lostPlayer then
					lostPlayer.Character.Humanoid.Health = 0
					lostPlayer.plrBool.Value = true
					print(lost_Finalist .. " has been eliminated.")
					headValue.Value = lost_Finalist .. " has been eliminated."
				end
				break
			end
		end
		onGameLoop()
	elseif readyPlayerCount == 1 then
		if debounce2 then
			debounce2 = false
			for _, winner in ipairs(readyPlayers:GetChildren()) do
				local message = winner.Name .. " WON!"
				print(message)
				headValue.Value = message
				winner.Humanoid.WalkSpeed = 30
				winner.Parent = workspace.LostPlayers
			end
			iteratorDestroyer(currentGame:GetChildren())
			task.wait(10)
			onGameLoop()
		else
			iteratorDestroyer(currentGame:GetChildren())
			local message = "Need more players"
			print(message)
			headValue.Value = message
			
			task.wait(3)
			onGameLoop()
		end
	elseif readyPlayerCount == 0 then
		iteratorDestroyer(currentGame:GetChildren())
		for _, r in pairs(workspace.LostPlayers:GetChildren()) do
			r.Parent = readyPlayers
		end
		headValue.Value = "Waiting for players"
		print("Waiting for players")
		wait(3)
		onGameLoop()
	end
end

task.wait(10)
onGameLoop()
