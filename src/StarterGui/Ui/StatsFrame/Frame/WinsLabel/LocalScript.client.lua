local players = game:GetService('Players')
local plr = players.LocalPlayer

local wins = plr.leaderstats.Wins
local val = wins.Value
script.Parent.Text = tostring(val)

wins.Changed:Connect(function()
	local val = wins.Value
	script.Parent.Text = tostring(val)
end)