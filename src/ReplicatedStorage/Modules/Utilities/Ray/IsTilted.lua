return function(self, raycastResult: RaycastResult)
	local cf = CFrame.lookAt(raycastResult.Position, raycastResult.Position + raycastResult.Normal)
	local angle = _G.Vector3:GetAngleFromNormal(cf.UpVector)
	angle = angle == angle and angle or 0

	return angle ~= 0
end