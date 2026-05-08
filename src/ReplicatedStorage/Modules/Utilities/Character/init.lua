local Character = {}

for _, module: ModuleScript in script:GetChildren() do
	Character[module.Name] = require(module)
end

return setmetatable({}, {
	__index = function(self, index)
		return Character[index]
	end
})