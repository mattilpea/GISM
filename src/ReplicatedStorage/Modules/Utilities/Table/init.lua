local Table = {}

for _, module: ModuleScript in script:GetChildren() do
	Table[module.Name] = require(module)
end

return setmetatable({}, {
	__index = function(self, index)
		return Table[index]
	end
})