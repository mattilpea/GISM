while true do
	task.wait()
	if script.Parent.CanCollide == true then
		task.wait(0.08)
	script.Parent.CanCollide = false
	end
end