local GuiObject = {}

for _, module: ModuleScript in script:GetChildren() do
	GuiObject[module.Name] = require(module)
end

return setmetatable({}, {
	__index = function(self, index)
		return GuiObject[index]
	end
})