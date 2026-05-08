local lighting = game:GetService('Lighting')

script.Parent.Activated:Connect(function()
	lighting.GlobalShadows = true
	lighting.Bloom.Enabled = true
	lighting.DepthOfField.Enabled = true
	lighting.SunRays.Enabled = true
	lighting.Brightness = 3
	script.Parent.Visible = false
	script.Parent.Parent.On.Visible = true
	
end)