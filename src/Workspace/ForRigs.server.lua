
while true do
	task.wait()

	local a = workspace.LostPlayers:GetChildren()
	for _, n in pairs(a) do
		
			n:MoveTo(game.Workspace.SpawnLocation.Position)
		
	end
	
	
end