local Vector3 = {}

for _, module: ModuleScript in script:GetChildren() do
	Vector3[module.Name] = require(module)
end

return setmetatable({}, {
	__index = function(self, index)
		return Vector3[index]
	end
})