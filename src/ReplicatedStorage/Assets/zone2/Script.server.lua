local repStorage = game:GetService('ReplicatedStorage')
local serverScriptService = game:GetService('ServerScriptService')

local zonePlus = require(repStorage.Modules.Zone)

local container = zonePlus.new(script.Parent)

local zoneNumber = 2

local enteredParts = {} -- Table to keep track of parts and their delayed actions

local char

container.playerEntered:Connect(function(plr)
	char = plr.Character
	
end)

container.partEntered:Connect(function(part)
	if part.Name == "PartToTween" and not enteredParts[part] then
		local taskHandle

		-- Create a delayed task
		taskHandle = task.delay(9, function()
			if enteredParts[part] == taskHandle then
				print("Part has stayed in the zone for more than 3 seconds")
				-- Execute your desired action here
				enteredParts[part] = nil -- Clean up the table entry
				
				game:GetService('ReplicatedStorage').Bindables.BallDetection:Fire(true, game:GetService('Players'):GetPlayerFromCharacter(char).Name )
				
			end
		end)

		-- Store the task handle in the table
		enteredParts[part] = taskHandle
	end
end)

container.partExited:Connect(function(part)
	if part.Name == "PartToTween" then
		-- Cancel the delayed action if the part exits before 3 seconds
		if enteredParts[part] then
			task.cancel(enteredParts[part])
			enteredParts[part] = nil
		end
	end
end)
