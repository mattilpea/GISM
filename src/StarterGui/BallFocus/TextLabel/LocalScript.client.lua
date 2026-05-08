local rep = game:GetService('ReplicatedStorage')

while true do
	task.wait()
	script.Parent.Text = rep.Header.Value 
end
