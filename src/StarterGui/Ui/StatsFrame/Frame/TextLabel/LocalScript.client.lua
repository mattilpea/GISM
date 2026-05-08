local players = game:GetService('Players')
local plr = players.LocalPlayer

local wins = plr.PlayerData.Eliminations
local val = wins.Value
script.Parent.Text = tostring(val)

wins.Changed:Connect(function()
	local val = wins.Value
	script.Parent.Text = tostring(val)
end)