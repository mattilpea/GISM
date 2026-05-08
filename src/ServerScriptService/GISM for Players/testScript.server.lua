if stuff2.Name == "zoneNumber" and stuff2:IsA('IntValue') then

	if stuff2.Value == zoneItHappenedIn then
		local playerNameWhoLost = stuff.Parent.Name

		local charWhoLost = playersInGame:FindFirstChild(playerNameWhoLost)

		local plrWhoLost = Players:GetPlayerFromCharacter(charWhoLost)


		local livesOfThePlayer = plrWhoLost.Lives
		debugPrintAndUpdate(livesOfThePlayer)

		if livesOfThePlayer.Value >= 2 then
			livesOfThePlayer.Value -= 1

			restartGameLogic()
			break
		elseif livesOfThePlayer.Value <= 1 then
			livesOfThePlayer.Value = 0
			charWhoLost.Humanoid.Health -= charWhoLost.Humanoid.Health
			charWhoLost.Parent = readyPlayers

			restartGameLogic()
			break
		end
	end
end
