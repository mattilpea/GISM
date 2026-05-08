return function(self, character: Model, groundRayLength: number)
	groundRayLength = groundRayLength or 5
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	
	return workspace:Raycast(hrp.CFrame.Position, Vector3.yAxis * -groundRayLength, shared.noCharacterParams)
end