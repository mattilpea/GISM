local function disconnectConnections(connections)
	for _, connection: RBXScriptConnection | {} in connections do
		if type(connection) == "table" then
			disconnectConnections(connection)
			continue
		end
		
		connection:Disconnect()
	end
end

return function(self, object : any)
	if object.connections then
		disconnectConnections(object.connections)
	end
	
	if object.tweens then
		for _, tween in object.tweens do
			tween:Pause()
			tween:Destroy()
		end
	end
	
	if object.prefabs then
		for _, prefab in object.prefabs do
			prefab:Destroy()
		end
	end

	setmetatable(object, nil)
	table.clear(object)
	table.freeze(object)
end