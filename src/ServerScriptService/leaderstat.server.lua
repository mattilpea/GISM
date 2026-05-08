local players = game:GetService('Players')

players.PlayerAdded:Connect(function(plr)
	local lsClone = script.leaderstats:Clone()
	lsClone.Parent = plr
	
	local pdClone = script.PlayerData:Clone()
	pdClone.Parent = plr
	
end)