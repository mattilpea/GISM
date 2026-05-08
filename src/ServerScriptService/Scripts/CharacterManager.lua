local CharacterManager = {}

local replicatedStorage = game:GetService("ReplicatedStorage")
local starterPlayer = game:GetService("StarterPlayer")
local players = game:GetService("Players")

local remoteEvents = replicatedStorage:WaitForChild("RemoteEvents")

local prefabs = replicatedStorage:WaitForChild("Prefabs")

function CharacterManager.PlayerAdded(player: Player)
	local function characterAdded(character: Model)
		local hrp = character:WaitForChild("HumanoidRootPart")
		
		_G.Character:SetCollissionState(character, true)
		
		local dirtPart = prefabs.ParticleEmitters.DirtPart:Clone()
		dirtPart.PlayerAttach.Part1 = hrp
		
		dirtPart.Parent = character
	end
	
	if starterPlayer:FindFirstChild("StarterCharacter") then
		player.CharacterAdded:Connect(characterAdded)
		
		if player.Character then
			characterAdded(player.Character)
		end
	else
		player.CharacterAppearanceLoaded:Connect(characterAdded)
		
		if player.Character and player:HasAppearanceLoaded() then
			characterAdded(player.Character)
		end
	end
end

function CharacterManager.ReplicateMotor6D(player: Player, motors6D, tweenInfo: TweenInfo)
	if not player.Character or not motors6D then return end
	
	local pivot = player.Character:GetPivot()
	
	for _, otherPlayer: Player in players:GetPlayers() do
		if otherPlayer == player then continue end
		
		local character = otherPlayer.Character
		if not character then continue end
		
		local otherPivot = character:GetPivot()
		
		if (pivot.Position - otherPivot.Position).Magnitude > 100 then continue end
		
		remoteEvents.Character.Motor6D.Replicate:FireClient(otherPlayer, motors6D)
	end 
end

function CharacterManager.ReplicateAttribute(player: Player, attribute: string, value: any)
 	local character = player.Character
	if not character or not attribute then return end
	if attribute ~= "ServerAction" then return end
	
	character:SetAttribute(attribute, value)
end

function CharacterManager.Initialize()
	remoteEvents.Character.Motor6D.Replicate.OnServerEvent:Connect(CharacterManager.ReplicateMotor6D)
	remoteEvents.Character.Attribute.Replicate.OnServerEvent:Connect(CharacterManager.ReplicateAttribute)
	players.PlayerAdded:Connect(CharacterManager.PlayerAdded)
end

function CharacterManager.Initiate()
	for _, player: Player in players:GetPlayers() do
		CharacterManager.PlayerAdded(player)
	end
end

return CharacterManager