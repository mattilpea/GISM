local ColorSequence = {}

for _, module: ModuleScript in script:GetChildren() do
	ColorSequence[module.Name] = require(module)
end

return setmetatable({}, {
	__index = function(self, index)
		return ColorSequence[index]
	end
})