local players = game:GetService('Players')

players.PlayerAdded:Connect(function(plr)
	local livesValue = Instance.new('IntValue', plr )
	livesValue.Name = "Lives"
	livesValue.Value = 2
	plr.CharacterAdded:Connect(function(char)
		local hitBox = script.HitBox:Clone()
		hitBox.Parent = char
		hitBox.CFrame = char.HumanoidRootPart.CFrame
		hitBox.WeldConstraint.Part0 = char.HumanoidRootPart
		
		local lives = script.UI:Clone()
		lives.Parent = char.Head
		lives.Main.Lives.Script.Enabled = true
		local brickColor = BrickColor.new(Color3.fromRGB(math.random(0,255),math.random(0,255),math.random(0,255)))
		lives.Main.Lives.TextColor = brickColor
		lives.Main.Lives.UIStroke.Color = Color3.fromRGB(math.random(0,255),math.random(0,255),math.random(0,255))
		
		local charTable = char:GetDescendants()
		task.wait(5)
		for _, bases in pairs(charTable) do
			if bases:IsA('BasePart') and bases.Name ~= "HitBox" then
				bases.CollisionGroup = "Players"
			end
		end
		
		
	end)
end)