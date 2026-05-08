local BezierCurve = {}

for _, module: ModuleScript in script:GetChildren() do
	BezierCurve[module.Name] = require(module)
end

return setmetatable({}, {
	__index = function(self, index)
		return BezierCurve[index]
	end
})