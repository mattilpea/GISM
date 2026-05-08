local players = game:GetService('Players')

local char = script.Parent.Parent.Parent.Parent.Parent

while true do
	task.wait()
	local plrFromChar = players:GetPlayerFromCharacter(char)
    script.Parent.Text = tostring(plrFromChar.Lives.Value)
	
end