local button = script.Parent

local realSettings = script.Parent.Parent.RealShopFrame

script.Parent.Activated:Connect(function()
	if realSettings.Visible == true then
		realSettings.Visible = false
	else
		realSettings.Visible = true
	end
end)