return function(self, position: Vector2 | {any}, guiObject: GuiObject)
	if type(position) == "table" then
		for _, position in position do
			if self:IsInPosition(position, guiObject) then
				return true
			end
		end
		
		return false
	end
	
	return ((position.X >= guiObject.AbsolutePosition.X and position.X <= guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X ) and ( position.Y >= guiObject.AbsolutePosition.Y and position.Y <= guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y))
end