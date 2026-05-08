local Ray = {}

for _, module: ModuleScript in script:GetChildren() do
	Ray[module.Name] = require(module)
end

return setmetatable({}, {
	__index = function(self, index)
		return Ray[index]
	end
})