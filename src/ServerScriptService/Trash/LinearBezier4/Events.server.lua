local rep = game:GetService('ReplicatedStorage')

local fod = script.Parent

rep.RemoteEvents.Controller.OnServerEvent:Connect(function(plr, line , value )
	if line == "acceleration" then
		fod.acceleration.Value = value		
	elseif line == "archeight" then
		fod.archeight.Value = value
	elseif line == "velocity" then
		fod.velocity.Value = value
	elseif line == "midpoint" then
		fod.midpoint.Value = value
	elseif line == "endpoint" then
		fod.endpoint.Value = value
	end
end)