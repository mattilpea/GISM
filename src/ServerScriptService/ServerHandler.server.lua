local serverScriptService = game:GetService("ServerScriptService")
local serverStorage = game:GetService("ServerStorage")
local replicatedStorage = game:GetService("ReplicatedStorage")

local function loadModules(location : Instance)
	for _, module in location:GetDescendants() do
		if not module:IsA("ModuleScript") or module.Parent:IsA("ModuleScript") then continue end

		local success, result

		if location == serverStorage then
			success, result = pcall(function()
				shared[module.Name] = require(module)
			end)
		else
			success, result = pcall(function()
				_G[module.Name] = require(module)
			end)
		end

		if not success then
			warn(result)
		end
	end
end

loadModules(serverScriptService)
loadModules(serverStorage)
loadModules(replicatedStorage:WaitForChild("Modules"))

for _, container: {} in {_G, shared} do
	for _, module in container do
		if typeof(module) ~= "table" or not module.Initialize then continue end

		local success, result = pcall(function()
			module.Initialize()
		end)

		if not success then
			warn(result)
		end
	end
end

for _, container: {} in {_G, shared} do
	for _, module in container do
		if typeof(module) ~= "table" or not module.Initiate then continue end

		local success, result = pcall(function()
			module.Initiate()
		end)

		if not success then
			warn(result)
		end
	end
end