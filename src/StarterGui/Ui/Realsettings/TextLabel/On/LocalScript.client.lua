local lighting = game:GetService('Lighting')

script.Parent.Activated:Connect(function()
	lighting.GlobalShadows = false
	lighting.Bloom.Enabled = false
	lighting.DepthOfField.Enabled = false
	lighting.SunRays.Enabled = false
	lighting.Brightness = 0
	script.Parent.Visible = false
	script.Parent.Parent.Off.Visible = true
	
end)