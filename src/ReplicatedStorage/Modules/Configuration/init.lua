local Configuration = setmetatable({}, {
	__call = function(self, name)
		return self.Configurations[name]
	end,
})
Configuration.Configurations = {}

function Configuration.Initialize()
	for _, module in script:GetChildren() do
		if not module:IsA("ModuleScript") then continue end

		Configuration.Configurations[module.Name] = require(module)
	end
end

return Configuration