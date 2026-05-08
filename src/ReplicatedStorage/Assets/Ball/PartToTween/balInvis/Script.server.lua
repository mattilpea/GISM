script.Parent.Touched:Connect(function(hit)
	if hit.Name == "MeshPart" then
		script.Parent.Parent.Stop:Fire()
	end
end)