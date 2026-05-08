return function(self, character: Model, state: boolean)
	state = state ~= nil and state or false

	for _, part in character:GetDescendants() do
		if not part:IsA("BasePart") then continue end
		
		part.CollisionGroup = state and "Player" or "None"
	end
end