if not game:IsLoaded() then game.Loaded:Wait() end

local players = game:GetService("Players")
local replicatedFirst = game:GetService("ReplicatedFirst")
local replicatedStorage = game:GetService("ReplicatedStorage")

local localPlayer = players.LocalPlayer

local function loadModules(location : Instance)
	for _, module in location:GetDescendants() do
		if not module:IsA("ModuleScript") or module.Parent:IsA("ModuleScript") then continue end
		
		local success, result = pcall(function()
			_G[module.Name] = require(module)
		end)
		
		if not success then
			warn(result)
		end
	end
end

loadModules(replicatedFirst)
loadModules(replicatedStorage)

for _, module in _G do
	if typeof(module) ~= "table" or not module.Initialize then continue end
	
	local success, result = pcall(function()
		module.Initialize()
	end)
	
	if not success then
		warn(result)
	end
end

for _, module in _G do
	if typeof(module) ~= "table" or not module.Initiate then continue end
	
	local success, result = pcall(function()
		module.Initiate()
	end)

	if not success then
		warn(result)
	end
end